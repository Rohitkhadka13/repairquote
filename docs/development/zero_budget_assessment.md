# RepairQuote — Zero-Budget Assessment

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10

## 1. Principle

Zero budget means zero cash for the build phase, not zero cost forever. Free tiers can change, expire, sleep, or impose limits. Document every dependency on one and keep an exit plan.

## 2. Assessment

| Item | Free option | Reality / decision |
|---|---|---|
| Flutter, Dart, FastAPI, Python, PostgreSQL, Alembic | Open source | Suitable for the MVP |
| Git and local development | Developer machine | No recurring cash cost |
| GitHub + Actions | Free tier/public repo | Limited minutes/storage; keep CI efficient |
| Local PostgreSQL | Docker Compose | Free |
| API hosting | Free tier, local machine + tunnel | Free tiers may sleep/expire; tunnels are demos, not dependable production |
| Reliable pilot hosting | Small VPS | First likely recurring cost, typically a few dollars per month |
| Domain | Free subdomain or provider subdomain | A real domain has a yearly cost; verify renewal |
| TLS | Let’s Encrypt | Free with a domain/host |
| Android distribution | Signed APK sideload | Play Console has a one-time fee and testing requirements; verify current policy |
| Email | Free transactional tier | Daily limits and deliverability risk; verify sender/domain requirements |
| SMS OTP | Paid per message | Not used; email/password selected |
| Push notifications | FCM free | Deferred; in-app notifications first |
| Maps/geocoding | Paid/restricted | Avoided; curated districts/areas |
| AI | None | Deferred; no AI dependency |
| Monitoring | Structured logs; optional free error tier | Scrub PII; free tier not guaranteed |
| Backups | Encrypted local/off-site disk | Must test restore; provider backups later |
| Legal/privacy review | Not free | Required before public launch |

## 3. Hard truth

The MVP can be built for NPR 0. A reliable, public, production service cannot be guaranteed for NPR 0 indefinitely.

A limited pilot may run with:

- a signed APK distributed directly;
- a hosted API on a free tier or a developer machine plus a tunnel;
- local/encrypted backups;
- manual operator support.

This is acceptable for validation but not a production SLA. Do not describe it as production-ready.

## 4. Recommended spend sequence

Only after pilot demand is demonstrated:

1. Small VPS for the API and PostgreSQL/image storage.
2. Domain and TLS.
3. Google Play Console and release process.
4. Transactional email with a suitable free tier or low-cost plan.
5. External encrypted backups/monitoring if the pilot expands.

Do not spend on Redis, paid AI, SMS, maps, or a custom admin dashboard before the core marketplace is validated.

## 5. Free-tier register

For every free service, record:

- provider and service;
- quota and rate limits;
- data location and privacy terms;
- trial/expiry date;
- what breaks when the quota is reached;
- migration or paid fallback;
- owner and review date.

## 6. Cost risks

- Play Store fee and testing requirements before production distribution.
- Email deliverability and sender verification.
- Hosting/DB free tiers expiring or sleeping.
- Legal/privacy review.
- Operator time for shop onboarding and support.
- Data costs for users; keep images compressed and lists paginated.
- Subscription creep from convenience tools.

## 7. Decision

Proceed with a zero-cash build and a constrained pilot. Reassess spending after 20–30 real requests and 3–5 active shops, or earlier if security/reliability requires it.
