import hashlib
import io
import os
import re
from dataclasses import dataclass
from pathlib import Path
from uuid import uuid4

from PIL import Image, ImageOps, UnidentifiedImageError

MAX_OUTPUT_DIMENSION = 1600
MAX_INPUT_PIXELS = 40_000_000
MAX_INPUT_EDGE = 12_000
OUTPUT_JPEG_QUALITY = 82
OUTPUT_CONTENT_TYPE = "image/jpeg"
_ALLOWED_FORMATS = {"JPEG", "PNG", "WEBP"}
_STORAGE_KEY_PATTERN = re.compile(r"^[0-9a-f-]{36}/[0-9a-f]{32}\.jpg$")

# Pillow raises DecompressionBombError above twice this value and warns above
# it. Treat the hard limit as an upload validation failure.
Image.MAX_IMAGE_PIXELS = MAX_INPUT_PIXELS


class ImageValidationError(Exception):
    """A safe, typed image rejection for the API layer."""

    def __init__(self, *, field: str, code: str, message: str) -> None:
        super().__init__(message)
        self.field = field
        self.code = code
        self.message = message


@dataclass(frozen=True)
class ProcessedImage:
    data: bytes
    width: int
    height: int
    sha256: str


def process_image(raw: bytes) -> ProcessedImage:
    """Verifies, re-encodes, and strips metadata from an uploaded image.

    Only JPEG, PNG, and WebP content is accepted. The returned bytes are
    always a freshly encoded JPEG with no EXIF, GPS, XMP, or ICC profile.
    """

    if not raw:
        raise ImageValidationError(
            field="file",
            code="empty",
            message="The uploaded image is empty.",
        )

    try:
        with Image.open(io.BytesIO(raw)) as probe:
            detected = (probe.format or "").upper()
            width, height = probe.size
            if detected not in _ALLOWED_FORMATS:
                raise ImageValidationError(
                    field="file",
                    code="unsupported-format",
                    message="Upload a JPEG, PNG, or WebP image.",
                )
            probe.verify()
    except ImageValidationError:
        raise
    except (Image.DecompressionBombError, Image.DecompressionBombWarning) as exc:
        raise ImageValidationError(
            field="file",
            code="image-too-large",
            message="The image dimensions are too large.",
        ) from exc
    except (UnidentifiedImageError, OSError, ValueError) as exc:
        raise ImageValidationError(
            field="file",
            code="invalid-image",
            message="The file is not a valid image.",
        ) from exc

    if width <= 0 or height <= 0:
        raise ImageValidationError(
            field="file",
            code="invalid-dimensions",
            message="The image dimensions are invalid.",
        )
    if width > MAX_INPUT_EDGE or height > MAX_INPUT_EDGE:
        raise ImageValidationError(
            field="file",
            code="image-too-large",
            message="The image dimensions are too large.",
        )
    if width * height > MAX_INPUT_PIXELS:
        raise ImageValidationError(
            field="file",
            code="image-too-large",
            message="The image dimensions are too large.",
        )

    try:
        with Image.open(io.BytesIO(raw)) as opened:
            oriented = ImageOps.exif_transpose(opened)
            oriented.thumbnail(
                (MAX_OUTPUT_DIMENSION, MAX_OUTPUT_DIMENSION),
                Image.Resampling.LANCZOS,
            )

            has_alpha = oriented.mode in {"RGBA", "LA"} or (
                oriented.mode == "P" and "transparency" in opened.info
            )
            if has_alpha:
                rgba = oriented.convert("RGBA")
                canvas = Image.new("RGB", rgba.size, (255, 255, 255))
                canvas.paste(rgba, mask=rgba.getchannel("A"))
                converted = canvas
            else:
                converted = oriented.convert("RGB")

            output = io.BytesIO()
            converted.save(
                output,
                format="JPEG",
                quality=OUTPUT_JPEG_QUALITY,
                optimize=True,
                progressive=True,
            )
            encoded = output.getvalue()
    except (Image.DecompressionBombError, OSError, ValueError) as exc:
        raise ImageValidationError(
            field="file",
            code="invalid-image",
            message="The image could not be processed.",
        ) from exc

    return ProcessedImage(
        data=encoded,
        width=converted.width,
        height=converted.height,
        sha256=hashlib.sha256(encoded).hexdigest(),
    )


class PrivateImageStorage:
    """Stores re-encoded images outside any public web root."""

    def __init__(self, root: Path) -> None:
        self._root = root.expanduser().resolve()
        self._root.mkdir(parents=True, exist_ok=True, mode=0o700)

    @property
    def root(self) -> Path:
        return self._root

    def save(self, request_id: object, data: bytes) -> str:
        key = f"{request_id}/{uuid4().hex}.jpg"
        path = self.path_for(key)
        path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
        temporary = path.with_suffix(".tmp")
        try:
            descriptor = os.open(
                temporary,
                os.O_WRONLY | os.O_CREAT | os.O_EXCL,
                0o600,
            )
            with os.fdopen(descriptor, "wb") as handle:
                handle.write(data)
                handle.flush()
                os.fsync(handle.fileno())
            os.replace(temporary, path)
        except Exception:
            temporary.unlink(missing_ok=True)
            raise
        return key

    def path_for(self, storage_key: str) -> Path:
        if not _STORAGE_KEY_PATTERN.fullmatch(storage_key):
            raise ValueError("invalid storage key")
        path = (self._root / storage_key).resolve()
        if path == self._root or self._root not in path.parents:
            raise ValueError("storage key escapes the private root")
        return path

    def read(self, storage_key: str) -> bytes:
        return self.path_for(storage_key).read_bytes()

    def exists(self, storage_key: str) -> bool:
        return self.path_for(storage_key).is_file()

    def delete(self, storage_key: str) -> None:
        self.path_for(storage_key).unlink(missing_ok=True)
