# RepairQuote — Product Requirements

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10
- **Product:** RepairQuote
- **Initial market:** Kathmandu Valley, Nepal
- **Initial platform:** Android
- **Budget:** NPR 0 initial build

## 1. Problem

Smartphone owners often visit several repair shops to compare prices, negotiate without reliable reference points, and receive inconsistent verbal estimates. They rarely get clear information about replacement-part quality, likely repair time, or the conditions behind a price. Shops lack a simple way to receive qualified local repair enquiries.

## 2. Product vision

RepairQuote lets a consumer describe a phone repair, attach photos, choose a locality, and receive indicative estimates from local shops. Consumers compare price, parts, time, warranty claims, and conditions before deciding whom to contact.

**Promise:** Know the estimated repair cost before visiting multiple repair shops.

**Critical disclaimer:** Estimates are not final prices. Physical inspection may change the price. Additional costs require customer approval. RepairQuote does not process payments, guarantee repairs, verify shops, or certify parts in the MVP.

## 3. Target users

### Consumer

Gen Z and young professionals in Kathmandu Valley, approximately 18–28, price-sensitive, Android-first, often on constrained mobile data. Secondary audience: smartphone users aged 29–35.

### Shop owner

Small independent mobile repair businesses, often managed from an Android phone with limited time and digital tooling. The shop must be able to understand and quote from a mobile interface.

### Platform operator

A trusted operator who seeds the catalogue, manually approves shops, monitors abuse, and supports the pilot. No admin app in the MVP.

## 4. Goals and pilot metrics

- Validate that consumers will submit repair requests with enough information for shops to quote.
- Validate that approved shops will respond within a useful timeframe.
- Validate that quote comparison and disclosed part quality influence customer decisions.
- Keep personal data and device photos private and access-controlled.
- Pilot target: 5 approved shops, 20–30 requests over four weeks.
- Liquidity target: at least 60% of requests receive a quote within 24 hours.
- Response target: median time to first quote under 4 hours.
- Acceptance target: at least 25% of quoted requests accept a quote.
- Security target: zero unauthorized request/quote/image access in the security suite.

These are pilot hypotheses, not contractual promises.

## 5. Scope

### Must have

- Consumer registration, login, refresh, logout, profile, and session handling.
- Shop-owner registration, business profile, service areas, repair categories, and manual approval state.
- Seeded device brands/models, repair categories, districts, and areas.
- Consumer repair-request wizard with draft, submission, cancellation before acceptance, area-only locality, and up to three photos.
- Approved-shop inbox filtered by active business, service areas, and repair categories.
- Shop quote submission with labour cost, parts cost, part quality, duration, expiry, warranty, notes, and conditions.
- Consumer quote comparison, quote detail, accept, decline, and contact consent.
- Quote withdrawal, immutable revisions, revision approval, and full status history.
- Server-side authorization and validation for every object and transition.
- Secure image processing and private image serving.
- In-app notifications for quote lifecycle events.
- Signed Android APK for the pilot.
- Core tests, CI, backups, and documented operations.

### Should have

- Email verification and password reset once an email sender is configured.
- Draft resume across app restarts.
- Expiry automation and operational reports.
- Basic unread notification counts.
- Shop profile screen for consumers with a quote relationship.

### Later

- Reviews and ratings.
- In-app chat.
- Push or email notifications.
- Payments, deposits, or escrow.
- Repair completion and warranty tracking.
- Multiple branches and shop employees.
- Public shop directory.
- Admin web UI.
- Web shop dashboard.
- Nepali localization.
- AI-assisted request categorization or descriptions.
- Maps/GPS and precise location.
- iOS.
- Play Store production launch.

### Explicitly excluded

- AI diagnosis from photos.
- Price guarantees.
- Verified-shop badges without a real verification process.
- Certified-part claims.
- Automatic “best quote” recommendations.
- Fake reviews, ratings, shops, or market statistics.
- Unrestricted public access to customer photos.

## 6. Roles and capabilities

| Capability | Consumer | Shop owner | Operator |
|---|---|---|---|
| Register/login | Yes | Yes | Provisioned |
| Create repair request | Own only | Own consumer request | No |
| Quote a request | No | Eligible approved business only | No |
| Accept/decline quote | Own request only | No | No |
| Approve revision | Own request only | No | No |
| View customer contact | N/A | After acceptance + consent | Support only |
| Approve business | No | No | CLI |
| Seed catalogue | No | No | CLI |
| Promote administrator | No | No | CLI |

A user may be both a consumer and a shop owner. A shop cannot quote a request created by one of its own members.

## 7. Functional requirements

### Authentication and users

- **AUTH-1:** Register with name, email, password, and optional phone.
- **AUTH-2:** Login with normalized email and password; return access and refresh tokens.
- **AUTH-3:** Rotate refresh tokens on every refresh and detect reuse.
- **AUTH-4:** Logout revokes the current session; logout-all revokes all user sessions.
- **AUTH-5:** Password change revokes every session, including the current one; the user signs in again.
- **AUTH-6:** Users can update display name and phone only.
- **AUTH-7:** Email verification and password reset are supported once an email sender is configured.
- **AUTH-8:** Roles, ownership, and administrator status are derived server-side, never from request fields or JWT claims.

### Catalogue

- **CAT-1:** List active device brands.
- **CAT-2:** Search device models by brand and text, with a reasonable limit.
- **CAT-3:** List active repair categories.
- **CAT-4:** List districts and areas.
- **CAT-5:** Catalogue administration is CLI/seed based in the MVP.

### Repair requests

- **REQ-1:** Create a draft with a client-generated UUID for idempotency.
- **REQ-2:** Select a catalogue model or enter an unlisted model, never both.
- **REQ-3:** Select one repair category and one area.
- **REQ-4:** Provide a description within defined length limits.
- **REQ-5:** Upload zero to three JPEG/PNG/WebP images while the request is a draft.
- **REQ-6:** Submit an owned draft after server-side validation; repeated submission is idempotent.
- **REQ-7:** Edit drafts only.
- **REQ-8:** Cancel before acceptance; open quotes close.
- **REQ-9:** View own requests and quotes.
- **REQ-10:** Requests expire after 14 days if not accepted.

### Shop onboarding and inbox

- **SHOP-1:** Create one active business per owner in the MVP.
- **SHOP-2:** Set business name, description, phone, primary location, service areas, and repair categories.
- **SHOP-3:** New businesses are pending and cannot quote until manually approved.
- **SHOP-4:** Approved shops see only submitted, unexpired requests in their service areas and categories.
- **SHOP-5:** Shops never see customer identity, contact details, or exact address before acceptance and consent.
- **SHOP-6:** Shops cannot see their own members’ requests.
- **SHOP-7:** Suspended shops cannot access the inbox or quote.

### Quotes

- **QUOTE-1:** An eligible shop submits one current quote per request.
- **QUOTE-2:** The server computes the total from labour and parts; clients cannot set the total.
- **QUOTE-3:** A quote requires part quality, duration range, expiry, and optional warranty/conditions/notes.
- **QUOTE-4:** Submitted quotes cannot be edited.
- **QUOTE-5:** Shops can withdraw submitted quotes.
- **QUOTE-6:** Shops can create revisions; the previous submitted quote is superseded.
- **QUOTE-7:** A revision of an accepted quote requires explicit customer approval before the new price applies.
- **QUOTE-8:** The customer can accept one quote per request; other open quotes close.
- **QUOTE-9:** Only the request owner can accept or decline.
- **QUOTE-10:** Expired quotes cannot be accepted.
- **QUOTE-11:** Accepted quotes cannot be silently changed.
- **QUOTE-12:** All transitions are recorded in append-only history.
- **QUOTE-13:** Views are recorded as `viewed_at`, not as a separate lifecycle status.

### Notifications and operations

- **NOTIF-1:** In-app notifications for quote submitted, accepted, declined, revised, withdrawn, request cancelled, and request expired.
- **ADM-1:** CLI commands for catalogue seeding, business approval/suspension, admin promotion, expiry processing, and basic reports.
- **ADM-2:** No HTTP administration endpoints in the MVP.

## 8. Business rules

- Estimates are indicative; final prices may change after inspection.
- Customers must approve additional costs before work proceeds.
- A shop may not modify another shop’s quote.
- A shop may not accept its own quote.
- A user cannot grant themselves shop ownership or administrator status.
- One accepted quote per request.
- Accepting one quote closes other open quotes as `closed`, not “rejected”.
- Submitted quote amounts and terms are immutable.
- Quote revisions preserve the complete history.
- Customer contact is shared only with the selected shop after acceptance and explicit consent.
- Non-selected shops lose access to request details and images when the request closes.
- The cheapest quote is never automatically labelled best.

## 9. Non-functional requirements

### Security and privacy

- Server-side object, property, and function-level authorization.
- Argon2id password hashing; short-lived access JWT; hashed rotating refresh tokens.
- Rate limits, request-size limits, pagination limits, and upload restrictions.
- Private image storage, content validation, re-encoding, metadata stripping, and authenticated serving.
- No secrets in source control; no PII in logs.
- Generic external errors; detailed internal logs with request IDs.
- Least-privilege database roles and tested backups.
- Data minimization: no IMEI, serial number, national ID, exact address, or payment data.

### Reliability

- Database transactions for quote acceptance and revision approval.
- Idempotent draft creation and state-aware transitions.
- Explicit loading, empty, error, and retry states.
- Backups with a tested restore process.
- No silent duplicate submissions.

### Accessibility and usability

- Mobile-first layouts from 360×640 upward.
- WCAG AA contrast, 48 dp touch targets, screen-reader semantics, 200% text scaling.
- Plain language and honest estimate disclaimers.
- Low data usage through compressed images and pagination.

### Performance

- Comfortable use on entry-level Android devices and slow networks.
- No heavy animations or unnecessary background work.
- Image output bounded to approximately 1600 px and compressed.

## 10. Assumptions and constraints

- Nepal’s data-protection law and enforcement are evolving; obtain local legal review before public launch.
- No paid SMS, maps, AI, or push infrastructure in the MVP.
- Email delivery will use a free transactional tier with documented limits.
- Google Play distribution may require fees and testing requirements; the pilot uses a signed APK.
- Shops are manually vetted but not legally verified; the product must not imply otherwise.
- The operator will provide manual support during the pilot.

## 11. Key risks

| Risk | Mitigation |
|---|---|
| No shops respond | Manual onboarding and follow-up; measure response; recruit before requests |
| Low consumer trust | Clear estimates, part-quality disclosure, no fake badges, honest limitations |
| Customer privacy leakage | Area-only location, hidden contact, private images, access revocation |
| Malicious shops or scrapers | Manual approval, rate limits, access expiry, terms, audit logs |
| Fake or spam requests | Rate limits, account blocking, operational review |
| Scope creep | Hard MVP cut line; reviews/chat/payments/AI deferred |
| Legal/privacy non-compliance | Minimize data, document retention, obtain legal review before launch |

## 12. Pilot definition of success

- 3–5 approved shops complete onboarding and respond to requests.
- 20–30 real requests are submitted.
- At least 60% receive a quote within 24 hours.
- Customers can complete comparison, acceptance, and revision approval without operator intervention.
- No critical security finding remains open.
- Restore from backup has been demonstrated.
- Feedback from consumers and shop owners is documented for the next stage.

## 13. Roadmap summary

| Stage | Focus |
|---|---|
| 0 | Decisions and documentation |
| 1 | Repository, PostgreSQL, FastAPI and Flutter foundations, CI |
| 2 | Authentication and users |
| 3 | Device/category/area catalogue |
| 4 | Repair requests and image pipeline |
| 5 | Shop onboarding and inbox |
| 6 | Quotes, comparison, acceptance, revisions, notifications |
| 7 | Hardening and pilot |

Estimated total: 10–14 weeks at 2–3 focused hours per day, including buffer.
