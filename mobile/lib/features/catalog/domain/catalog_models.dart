/// A page of catalogue rows returned by the API.
class CatalogPage<T> {
  const CatalogPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<T> items;
  final int total;
  final int limit;
  final int offset;
}

class DeviceBrand {
  const DeviceBrand({required this.id, required this.name, required this.slug});

  final String id;
  final String name;
  final String slug;

  @override
  bool operator ==(Object other) => other is DeviceBrand && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class DeviceModel {
  const DeviceModel({
    required this.id,
    required this.brandId,
    required this.brandName,
    required this.name,
    this.releaseYear,
  });

  final String id;
  final String brandId;
  final String brandName;
  final String name;
  final int? releaseYear;

  @override
  bool operator ==(Object other) => other is DeviceModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class RepairCategory {
  const RepairCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;

  @override
  bool operator ==(Object other) => other is RepairCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class District {
  const District({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) => other is District && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Area {
  const Area({required this.id, required this.districtId, required this.name});

  final String id;
  final String districtId;
  final String name;

  @override
  bool operator ==(Object other) => other is Area && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
