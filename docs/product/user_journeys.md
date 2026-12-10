# RepairQuote — User Journeys

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10

## 1. Consumer journey: first repair request

**Goal:** Receive comparable repair estimates without visiting multiple shops.

1. Installs the signed Android APK and opens the app.
2. Completes a short onboarding explaining estimates, privacy, and shop independence.
3. Registers with name, email, password, and optional phone.
4. Lands on Home and taps **Get repair estimates**.
5. Selects brand and model, or chooses “My phone model is not listed” and enters a label.
6. Selects a repair category, such as screen replacement or battery.
7. Writes a description and sees guidance not to include personal documents, addresses, or visible personal information in photos.
8. Adds zero to three photos. Client compresses; server validates, re-encodes, strips metadata, and stores privately.
9. Selects district and area. No GPS or exact address is collected.
10. Reviews all details and the disclaimer: “Estimates are not final. A physical inspection may change the price.”
11. Submits. A client-generated request UUID prevents duplicates if the network retries.
12. Sees the request detail with status **Submitted** and an empty quote state.
13. Receives in-app notification when a shop submits a quote.
14. Opens comparison, reviews totals, labour/parts split, part quality, duration, warranty, conditions, and expiry.
15. Opens shop profile and quote detail. Can call the shop; customer contact is not yet shared.
16. Accepts a quote after confirming it is an estimate and choosing whether to share their phone number with the selected shop.
17. Other open quotes close. The selected shop receives the accepted job.
18. If the shop inspects the device and the price changes, the shop submits a revision. The customer sees old total, new total, difference, and reason.
19. Approves or declines the revision. The original accepted quote remains active if the revision is declined.
20. Repair and payment happen offline.

### Alternate and failure paths

- **No quotes:** empty state explains that shops may respond later; no fabricated shop activity.
- **App closed during draft:** draft remains on the server; Home shows “Continue request”.
- **Network failure:** explicit retry; no automatic duplicate POST.
- **Image rejected:** clear reason and replacement guidance.
- **Quote expires:** cannot be accepted; customer can request a fresh quote from the shop or wait for others.
- **Request expires:** cannot be accepted; customer can create a new request.
- **Another quote accepted:** remaining shop quotes close.
- **Session expired:** refresh attempt; on failure, return to login with a non-destructive message.
- **Access attempt on another user’s request:** 404 in API; generic not-found UI.

### Consumer acceptance criteria

- A first-time user can submit a request in under five minutes on a mid-range Android phone.
- A user never sees another user’s request, quote, or photo.
- The app clearly distinguishes indicative estimates from final prices.
- The user must explicitly confirm acceptance and phone sharing.
- The user can identify which shop was selected and what happens next.
- Any post-inspection price change is visible and requires explicit approval.

## 2. Consumer journey: compare and accept

1. Opens a request with at least two quotes.
2. Comparison cards show shop name, area, total, part quality, duration, warranty, and expiry.
3. Sorts by recency, total, or duration. No “best” or “recommended” label.
4. Opens details and reads conditions and disclaimers.
5. Calls a shop if desired; the shop does not receive the customer’s number.
6. Accepts one quote in a confirmation sheet that repeats the estimate warning.
7. Sees the selected shop’s contact information and the next step.
8. The request becomes **Accepted**; non-selected shops see their quotes closed.

## 3. Shop journey: onboarding and first quote

**Goal:** Submit a useful estimate from an Android phone without training.

1. Registers as a user, then chooses shop onboarding.
2. Enters business name, description, phone, primary area/address, service areas, and repair categories.
3. Accepts shop terms: accurate estimates, no fake claims, customer privacy, prompt communication.
4. Sees **Pending approval**. Cannot access inbox or quote.
5. Operator reviews the business and approves it via CLI.
6. Shop sees **Approved** on next refresh and enters the dashboard.
7. Opens the inbox; requests are filtered by service areas and repair categories.
8. Opens a request: device, category, description, photos, area, submission time. No customer name, phone, or exact address.
9. If the shop is ineligible or the request is closed, the API returns 404.
10. Submits a quote with labour cost, parts cost, part quality, duration range, expiry, warranty, notes, and conditions.
11. Reviews the summary; the server computes total and records status history.
12. Cannot edit the submitted quote. Can withdraw or create a revision.
13. Receives an in-app notification when the customer accepts or declines.
14. If accepted and consent was given, sees customer name and phone to arrange the repair.
15. Inspects the device. If the price changes, submits a revision with a reason and new amounts.
16. Waits for customer approval before charging the revised price.
17. Reviews quote history and closed requests.

### Alternate and failure paths

- **Pending or suspended:** only status/settings; no inbox.
- **Another quote accepted:** request disappears from inbox; access to images revoked.
- **Customer cancels:** open quotes close; notification shown.
- **Quote expiry:** cannot be accepted; shop may create a new quote if request is still open and it has no current quote.
- **Duplicate submission:** unique current-quote rule prevents two open quotes.
- **Unauthorized quote modification:** 404/403 with no information about the other shop.

### Shop acceptance criteria

- A shop owner can complete onboarding without operator access except approval.
- The inbox never exposes customer identity before acceptance.
- A shop cannot quote outside its approved categories/service areas.
- A shop cannot see competitor quotes.
- A quote cannot be silently edited after submission.
- Accepted contact sharing is explicit and visible in the UI.

## 4. Operator journey

1. Bootstraps the first administrator from the server CLI.
2. Seeds device brands, models, categories, districts, and areas from versioned fixtures.
3. Reviews a pending shop; approves, suspends, or closes it with a logged reason.
4. Monitors request/quote activity and manually follows up with shops during the pilot.
5. Runs expiry processing if scheduled automation fails.
6. Restores a backup into a test environment and verifies it.
7. Never inspects private images or customer data without an operational reason and authorization.

## 5. Cross-cutting journey requirements

- Every protected route checks authentication and authorization server-side.
- Every list has loading, empty, error, and retry states.
- Successful mutations provide clear feedback and update the visible state.
- Timestamps are stored in UTC and displayed in Nepal time.
- All estimate screens repeat the disclaimer.
- No screen implies verification, certification, or guarantee without evidence.
- Logout clears tokens and private image caches.
