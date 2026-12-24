# RepairQuote — Pilot Onboarding and Measurement Plan

- **Status:** Plan ready; shop onboarding and the four-week measurement window have not started
- **Last updated:** 2026-12-24
- **Scope:** Invited Kathmandu Valley pilot with 3–5 manually approved repair shops and 20–30 real repair requests over four weeks

## 1. Pilot goals and guardrails

Targets from [product requirements](../product/product_requirements.md):

| Signal | Target |
|---|---|
| Approved shops completing onboarding | 3–5 |
| Real customer requests over four weeks | 20–30 |
| Requests receiving a quote within 24 hours | at least 60% |
| Median time to first quote | under 4 hours |
| Quoted requests accepting a quote | at least 25% |
| Unauthorized request/quote/image access | zero |
| Restore from encrypted backup | demonstrated |
| Security findings | no open critical finding |

The pilot is English-first with invited users and direct APK distribution. No payments, escrow, chat, reviews, or verification claims are added. Estimate disclaimers remain visible: estimates are indicative, a physical inspection may change the price, and any extra cost requires customer approval before work continues.

## 2. Roles

- **Platform operator:** owns shop review, CLI approvals, support, incident response, backups, and weekly metrics. Uses a named operator account with platform-admin access; never shares credentials.
- **Shop owner/staff:** installs the pilot APK, creates the shop profile, selects service areas and repair categories, and responds to eligible requests from the inbox.
- **Customer:** installs the pilot APK, submits a private request, compares estimates, and accepts only if they choose. Phone sharing is optional and explicit.

## 3. Before inviting users (go-live gate)

Complete and record these items before the first pilot request:

- [ ] Production/pilot API is reachable over HTTPS with HSTS and a valid certificate; `APP_ENV=production`; docs/OpenAPI routes return `404`.
- [ ] Production database uses separate owner/migrator/runtime credentials; migrations are applied and `alembic check` is clean.
- [ ] Production JWT secret and signing keystore are generated, stored in the operator password manager/secret store, and excluded from Git.
- [ ] A signed release APK is built from a clean commit with `APP_ENV=production` and the real `https://.../api/v1` URL, verified with `apksigner verify`, and distributed only through the agreed pilot channel.
- [ ] Weekly encrypted off-host backup is scheduled, a restore into a fresh scratch database has been drilled from off-host storage, and passphrase/keystore custody is recorded with the operator.
- [ ] `expire_quotes` is scheduled or assigned as a daily operator task.
- [ ] Privacy notice, terms, estimate disclaimer, and support contact are approved and shared with pilot users.
- [ ] End-of-Stage-6 human authorization-matrix and quote state-machine review is signed off.
- [ ] Screen-reader (TalkBack) and physical-device 200% text pass are completed by a human reviewer; remaining manual QA items in [test strategy](../testing/test_strategy.md) are closed or accepted.
- [ ] Pilot accounts, shops, requests, and test data from development are not copied into production.
- [ ] Operator knows the suspend/close/incident runbook and can reach every pilot shop by phone.

## 4. Shop onboarding (3–5 shops)

Recruit shops in the active pilot area (initially New Baneshwor/Kathmandu) that handle the seeded repair categories, starting with screen and battery replacement. Never invent quotes, reviews, or market activity.

For each shop:

1. **Invite and train (15–20 minutes):** explain the product, privacy rules, estimate disclaimers, no-payment model, response expectations, and support channel. Confirm the owner has an Android phone compatible with the APK and data access for the pilot.
2. **Create account and shop:** shop owner registers in the app, opens **Shop tools**, enters the public business name, brief description (no customer details), shop phone, primary district/area, landmark, service areas, and repair categories.
3. **Verify the profile:** operator reviews the business name, phone, area, and categories against the application/recruitment notes. Operator does not ask for customer PII.
4. **Approve with CLI:** on the API host, promote an operator once if needed and approve the business:

   ```bash
   cd backend
   uv run python -m app.cli.manage_business list --status pending
   uv run python -m app.cli.manage_business promote-admin ops@example.com   # first operator only
   uv run python -m app.cli.manage_business approve <BUSINESS_ID> --operator-email ops@example.com
   ```

5. **Verify approved access on the shop phone:** refresh **Your shop**, confirm **Approved**, open **View request inbox** (privacy note visible, no customer names/phones), and submit one quote to a real request only when ready. If the shop cannot respond in the first week, suspend or close it with the CLI and document why:

   ```bash
   uv run python -m app.cli.manage_business suspend <BUSINESS_ID> --operator-email ops@example.com --reason "Pilot pause"
   uv run python -m app.cli.manage_business close <BUSINESS_ID> --operator-email ops@example.com --reason "Owner requested closure"
   ```

6. **Record onboarding in the operator sheet:** shop ID, business name, approved date, areas/categories, owner contact (stored outside Git), and training completed date.

## 5. Customer onboarding

Invite customers through the pilot support channel only. For each participant:

1. Confirm Android device compatibility and install the signed pilot APK; verify the APK SHA-256 matches the release record.
2. Register/sign in, open **Start a repair request**, choose a seeded device or enter the unlisted model, category, description, area, and up to three optional photos.
3. Explain privacy before submission: shops never see name, phone, or exact address; contact is shared only after acceptance and explicit phone-sharing consent; requests expire after 14 days.
4. Encourage real requests only. Operator support should not coach specific answers, submit fake requests, or create quotes on a shop's behalf.
5. Before closing support contact, confirm the customer can see estimates, compare details (labour, parts, part quality, duration, expiry), accept or decline, and report problems.

## 6. Pilot operations and support

- **Daily operator check (10 minutes):** review new requests, shops needing approval, reported issues, expired/abandoned requests, and whether the expiry job ran. Use aggregate metrics only in shared updates.
- **Response follow-up:** if a request has no quote after 24 hours, contact eligible shops by phone to ask whether the request is clear and within their services. Do not reveal customer identity or pressure a specific price; log the follow-up.
- **Incident logging:** record security/privacy incidents (unauthorized access, exposed contact/photo, lost device, credential exposure), availability incidents (API down, failed backup), abuse (spam, harassment, fake shop), and payment/legal concerns. Never put PII or secrets in the incident log.
- **Rollback/safety:** suspend or close a shop, revoke sessions/change passwords, rotate secrets, restore from backup per [security design](../security/security_design.md), and pause invitations if a critical finding is open.
- **Backup check:** confirm the nightly encrypted backup ran and was copied off-host each week; perform a fresh-database restore drill monthly and record date, backup timestamp, operator, and result.

## 7. Measurement

### Definitions

- **Pilot window:** four consecutive weeks, `[pilot_start, pilot_end)` in Nepal time (`+05:45`), filtered by `repair_requests.submitted_at`.
- **Submitted request:** all requests submitted in the window. **Eligible request:** submitted request that the customer did not cancel.
- **Response rate:** eligible requests with at least one submitted estimate (including later superseded/withdrawn/declined estimates) ÷ eligible requests.
- **Time to first quote:** earliest estimate `created_at` minus request `submitted_at`, reported in hours (median and p90).
- **24-hour quote rate:** eligible requests whose first estimate arrives within 24 hours ÷ eligible requests.
- **Acceptance rate:** eligible requests with an accepted estimate ÷ eligible requests with at least one submitted estimate; also report accepted ÷ eligible.
- **Revisions:** estimates with `revision_no > 1` on eligible requests, including counts on requests that ended accepted.
- **Incidents:** separately logged counts of security/privacy, availability, and abuse incidents, with open critical/High findings.

### Weekly aggregate report

Run the aggregate-only SQL in [`infra/sql/pilot_metrics.sql`](../../infra/sql/pilot_metrics.sql) against a read-only reporting connection or backup restore, never by giving customers/shops database access:

```bash
psql "$PILOT_REPORTING_DATABASE_URL" \
  -v pilot_start='2026-12-22 00:00:00+05:45' \
  -v pilot_end='2027-01-19 00:00:00+05:45' \
  -f infra/sql/pilot_metrics.sql
```

For a weekly checkpoint, use the Monday window start and the report date as `pilot_end`. The query returns aggregate counts/rates and revisions only; it selects no customer, shop, phone, or email fields. Avoid sharing slices small enough to identify a person or shop.

Record each week in the operator report (outside Git): week ending date, submitted/eligible requests, response rate, 24-hour quote rate, median/p90 time to first quote, acceptance rate, revisions, active shops, incidents, support themes, and actions for the next week. At the end of week four, compare against the goals in section 1, document customer and shop feedback, and decide whether to expand, adjust, or stop.

## 8. Pilot exit and cleanup

- Export the final aggregate metrics and de-identified feedback summary.
- Review open incidents and ensure no critical finding remains open.
- Close/suspend pilot shops that leave the pilot; do not delete audit/history rows.
- Handle account deletion requests through the documented anonymization path.
- Remove pilot data from production only under an explicit retention/legal decision after backups; never commit exports containing PII.
- Record strengths, gaps, and next-stage recommendations in the development log and roadmap.
