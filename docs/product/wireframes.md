# RepairQuote — Low-Fidelity Wireframes and UI States

- **Status:** Stage 0 baseline
- **Last updated:** 2026-12-10
- **Fidelity:** Text wireframes and layout intent, not final visual design

## Design principles

- One clear primary action per screen.
- Estimates are always labelled as estimates.
- Large touch targets, generous spacing, and readable body text on small Android screens.
- No fabricated ratings, verification badges, activity counts, or market prices.
- Every screen defines loading, empty, success, and error states.

## Consumer screens

### 1. Home

```text
┌──────────────────────────────┐
│ RepairQuote            🔔    │
│                              │
│ Get repair estimates         │
│ before you visit the shop.   │
│                              │
│ [ Get repair estimates    ]  │
│                              │
│ Your active request          │
│ ┌──────────────────────────┐ │
│ │ iPhone 13 · Screen       │ │
│ │ Submitted · 2 quotes     │ │
│ │ [View request]           │ │
│ └──────────────────────────┘ │
│                              │
│ How it works                 │
│ 1. Describe the problem      │
│ 2. Compare local estimates   │
│ 3. Contact the shop you pick │
│                              │
│ Estimates are not final.     │
│ └──────────────────────────────┘
```

**States:** no requests (single CTA), active request, expired request, network error, loading skeleton.

### 2. Request wizard — steps

```text
┌──────────────────────────────┐
│ ←  New request        1 of 4 │
│ ██████░░░░░░░░░░░░░░░░░░░░  │
│                              │
│ Which phone needs repair?    │
│ [Brand                    ▾] │
│ [Search model…              ]│
│                              │
│ My model is not listed       │
│                              │
│ [ Continue                ]  │
└──────────────────────────────┘
```

Steps:

1. Device
2. Problem, description, photos
3. District/area
4. Review and submit

**Behaviour:** create the server draft before photo upload; preserve state on back; validate inline; disable Continue/Submit while in flight; show the disclaimer at review.

### 3. Problem and photos

```text
┌──────────────────────────────┐
│ ←  Problem            2 of 4 │
│                              │
│ What needs repair?           │
│ [Screen replacement       ▾] │
│                              │
│ Describe the problem         │
│ ┌──────────────────────────┐ │
│ │ Cracked screen on the    │ │
│ │ top-right corner…        │ │
│ └──────────────────────────┘ │
│                              │
│ Photos (optional, max 3)     │
│ [ + Add photo ]              │
│ [img] [img]                  │
│                              │
│ Do not include documents,    │
│ faces, or visible addresses. │
│                              │
│ [ Continue                ]  │
└──────────────────────────────┘
```

**States:** image uploading with progress, upload failed with retry, image too large, unsupported format, maximum reached, image removed.

### 4. Area and review

```text
┌──────────────────────────────┐
│ ←  Review             4 of 4 │
│                              │
│ iPhone 13 · Screen           │
│ Baneshwor, Kathmandu         │
│ 2 photos                     │
│                              │
│ Description                  │
│ Cracked screen on the…       │
│                              │
│ ⚠ Estimates are not final.   │
│ A shop may change the price  │
│ after physical inspection.   │
│ You must approve any extra   │
│ cost before work continues.  │
│                              │
│ [ Submit request          ]  │
└──────────────────────────────┘
```

### 5. Request detail

```text
┌──────────────────────────────┐
│ ←  Request                   │
│ iPhone 13 · Screen           │
│ Submitted · 14 Dec, 10:30    │
│                              │
│ Quotes (2)                   │
│ ┌──────────────────────────┐ │
│ │ Sunrise Mobile · Baneshwor│ │
│ │ Rs 9,500 · Aftermarket   │ │
│ │ 1–2 days · 30-day warranty│ │
│ │ Expires in 5 days         │ │
│ │ [View details]            │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ City Phone Care · Patan  │ │
│ │ Rs 11,000 · Refurbished  │ │
│ │ 1 day · No warranty       │ │
│ │ [View details]            │ │
│ └──────────────────────────┘ │
│                              │
│ Estimates are not final.     │
└──────────────────────────────┘
```

**States:** no quotes yet, quotes loading, quotes expired, request accepted (show selected shop), request cancelled, error with retry.

### 6. Quote comparison

- Sort control: Newest, Lowest total, Shortest duration.
- No “Best” label.
- Part-quality chip on every card, with an info sheet.
- Estimate disclaimer above the list.
- Acceptance only inside quote detail, never a one-tap action on the list.

### 7. Quote detail and acceptance sheet

```text
┌──────────────────────────────┐
│ ←  Sunrise Mobile            │
│ Baneshwor, Kathmandu         │
│                              │
│ Total estimate    Rs 9,500   │
│ Labour            Rs 1,500   │
│ Parts             Rs 8,000   │
│ Part quality      Aftermarket│
│ Duration          1–2 days   │
│ Warranty          30 days    │
│ Expires           19 Dec     │
│                              │
│ Conditions                   │
│ Final price may change after │
│ inspection.                  │
│                              │
│ [ Call shop ]                │
│ [ Accept estimate         ]  │
└──────────────────────────────┘

Confirmation sheet:
┌──────────────────────────────┐
│ Accept Sunrise Mobile?       │
│ Total estimate: Rs 9,500     │
│                              │
│ This is not a final price.   │
│ You approve any extra cost.  │
│                              │
│ ☑ Share my phone with this   │
│   shop after acceptance      │
│                              │
│ [ Cancel ] [ Confirm accept ]│
└──────────────────────────────┘
```

### 8. Revision approval

```text
┌──────────────────────────────┐
│ ←  Revised estimate          │
│                              │
│ Previous accepted  Rs 9,500  │
│ Revised estimate  Rs 12,000  │
│ Difference         +Rs 2,500 │
│                              │
│ Reason                       │
│ Screen connector damage      │
│ found during inspection.     │
│                              │
│ The original estimate remains│
│ active if you decline.       │
│                              │
│ [ Decline ] [ Approve ]      │
└──────────────────────────────┘
```

### 9. Shop profile

- Business name, area, description, repair categories, member-since date.
- Phone/contact only in the context of the quote relationship.
- No ratings, fake reviews, “verified” badge, or fabricated completed-job counts.
- Link to current quote(s) on the customer’s request.

### 10. Profile and settings

- Name, email (read-only identity), phone.
- Change password.
- Notification preferences (in-app only for MVP).
- Privacy notice, terms, estimate disclaimer.
- Logout and logout-all.

## Shop screens

### 11. Business onboarding

```text
┌──────────────────────────────┐
│  Set up your shop            │
│                              │
│ Shop name                    │
│ [                          ] │
│ Description                  │
│ [                          ] │
│ Phone                        │
│ [                          ] │
│ Primary area                 │
│ [Baneshwor, Kathmandu     ▾] │
│ Address / landmark           │
│ [                          ] │
│                              │
│ Service areas                │
│ ☑ Baneshwor  ☑ Koteshwor    │
│ ☐ Patan      ☐ Bhaktapur    │
│                              │
│ Repair categories            │
│ ☑ Screen ☑ Battery           │
│ ☐ Water damage               │
│                              │
│ [ Submit for approval     ]  │
└──────────────────────────────┘
```

### 12. Pending approval

- Clear explanation: the business is not yet visible for quoting.
- What the operator will review.
- Ability to edit profile while pending.
- No fake estimated approval time unless operationally guaranteed.

### 13. Shop dashboard and inbox

```text
┌──────────────────────────────┐
│ Shop dashboard               │
│ New requests       3         │
│ Open quotes        2         │
│ Accepted jobs      1         │
│                              │
│ [ View request inbox      ]  │
│                              │
│ Inbox                        │
│ ┌──────────────────────────┐ │
│ │ iPhone 13 · Screen       │ │
│ │ Baneshwor · 2h ago       │ │
│ │ No quote submitted       │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

No customer identity is displayed at this stage.

### 14. Shop request detail

- Device, category, area, description, photos, submitted time.
- Customer name/phone/address are absent.
- **Submit estimate** CTA if eligible.
- Closed/ineligible state with an explanation and a link back to inbox.

### 15. Quote form

```text
┌──────────────────────────────┐
│ ←  Submit estimate           │
│ iPhone 13 · Screen           │
│                              │
│ Labour cost (NPR)            │
│ [ 1500                     ] │
│ Parts cost (NPR)             │
│ [ 8000                     ] │
│ Total: Rs 9,500              │
│                              │
│ Part quality                ▾ │
│ Estimated duration           │
│ [1] to [2] days              │
│ Quote valid for              │
│ [7] days                     │
│ Warranty days (optional)     │
│ [30]                         │
│ Warranty terms (optional)    │
│ [                          ] │
│ Notes                        │
│ [                          ] │
│ Conditions                   │
│ [                          ] │
│                              │
│ [ Review estimate         ]  │
└──────────────────────────────┘
```

The review step repeats the customer-visible terms and warns that submitted quotes are immutable.

### 16. Shop quote detail/history

- Status, submitted amount, expiry, revision chain.
- Customer contact only when accepted and consent exists.
- Withdraw/revision actions only when allowed by state.
- No competitor quote data.

## Shared states and components

### Loading

- Skeletons for lists/cards; inline spinner for actions.
- Never an endless spinner: after timeout, show retry and support information.

### Empty

- One short explanation and one relevant action.
- No fake activity to fill space.

### Error

- Human-readable summary.
- Retry for safe operations.
- No stack traces, status-code dumps, or internal identifiers.
- Session-expired message routes to login.

### Success

- Clear confirmation, updated state, and next step.
- Acceptance shows shop contact and what to do next.
- Submission shows request status and expected next event.

### Offline/slow network

- Non-blocking offline banner.
- Preserve draft fields locally between steps and on the server.
- Retry uploads explicitly.
- Do not retry POST automatically except the single-flight token refresh.

## Design tokens (summary)

- Primary `#0F6B5C`; accent `#F2B441`; background `#F7FAF8`; ink `#14201C`.
- Inter for Latin; Noto Sans Devanagari if Nepali is added.
- 4-point spacing scale; 16 px body; 48 dp minimum touch targets.
- 12 px cards/inputs; 16 px bottom sheets.
- Flat surfaces with 1 px borders; shadows only for overlays.
- Status chips always include text, never colour alone.

## Trust and copy rules

Use: “indicative estimate,” “final price may change after inspection,” “you approve any extra cost,” “part quality as stated by the shop,” “not specified.”

Avoid: “guaranteed,” “verified shop,” “certified part,” “best price,” “safe repair,” “trusted” without evidence.

## Accessibility checks

- Contrast AA.
- 48 dp targets.
- Screen-reader labels and logical focus order.
- Errors programmatically associated with fields.
- 200% text scaling on every core screen.
- No colour-only status communication.
- Reduced-motion support.
