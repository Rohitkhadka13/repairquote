# RepairQuote screenshots

All screenshots were captured from the Android build on a physical 720×1544
device at 100% font scale, connected to the local development backend. Every
account, email address (`@example.com`), phone number, shop, request, estimate,
and photo shown is synthetic pilot/demo data. No real customer details,
credentials, or personal photos are included.

Screenshots are grouped by experience:

- [Authentication and session](#authentication-and-session) — welcome, login, registration, and sign-out
- [Customer app](#customer-app) — home, requests, estimates, acceptance, notifications, and the request wizard
- [Shop owner app](#shop-owner-app) — onboarding, profile editing, inbox, estimate submission, revisions, and withdrawal

For a curated subset, see the [root README](../../README.md#screenshots).

## Authentication and session

| Welcome | Sign in | Create account |
|---|---|---|
| <img src="auth/01-welcome.png" width="240" alt="Signed-out welcome page"><br>Signed-out landing page | <img src="auth/02-login.png" width="240" alt="Sign-in form"><br>Sign-in form; signing out returns here | <img src="auth/03-register.png" width="240" alt="Create account form"><br>Registration with optional phone number |

| Customer account and sign-out | Shop owner account and sign-out | Sign out everywhere dialog |
|---|---|---|
| <img src="customer/02-home-account-sign-out.png" width="240" alt="Customer account section with sign-out buttons"><br>Account section with Sign out and Sign out of all devices | <img src="shop/02-owner-home-account.png" width="240" alt="Shop owner account section with sign-out buttons"><br>Shop owner account section with sign-out actions | <img src="auth/04-sign-out-all-dialog.png" width="240" alt="Sign out everywhere confirmation dialog"><br>Confirmation before ending every session |

## Customer app

### Home, requests, and notifications

| Home | My requests | Request detail |
|---|---|---|
| <img src="customer/01-home.png" width="240" alt="Customer home"><br>Home with new-request card and latest request | <img src="customer/03-my-requests.png" width="240" alt="My requests list"><br>Request history | <img src="customer/04-request-detail-top.png" width="240" alt="Request detail top"><br>Device, problem, area, and timestamps |

| Private photos | Estimates summary | Cancel request dialog |
|---|---|---|
| <img src="customer/05-request-detail-photos.png" width="240" alt="Request detail with private photos"><br>Request detail with private photos and privacy note | <img src="customer/07-request-detail-estimates.png" width="240" alt="Request detail estimates section"><br>Estimates entry on an open request | <img src="customer/06-cancel-request-dialog.png" width="240" alt="Cancel request confirmation dialog"><br>Confirmation before cancelling an open request |

| Compare estimates | Estimate detail | Accept estimate sheet |
|---|---|---|
| <img src="customer/08-compare-estimates.png" width="240" alt="Estimate comparison sorted by lowest total"><br>Comparison with sort controls | <img src="customer/09-quote-detail.png" width="240" alt="Estimate detail"><br>Costs, part quality, validity, warranty, and notes | <img src="customer/10-accept-estimate-sheet.png" width="240" alt="Accept estimate sheet with phone sharing consent"><br>Accept with optional phone-sharing consent |

| Decline estimate sheet | Accepted request | Accepted estimates |
|---|---|---|
| <img src="customer/11-decline-estimate-sheet.png" width="240" alt="Decline estimate sheet"><br>Decline with optional reason | <img src="customer/12-accepted-request-detail.png" width="240" alt="Accepted request detail"><br>Accepted request detail | <img src="customer/13-accepted-estimates.png" width="240" alt="Accepted request estimates"><br>Accepted estimate card with revision info |

| Accepted estimate detail | Notifications |
|---|---|
| <img src="customer/14-accepted-quote-detail.png" width="240" alt="Accepted estimate detail"><br>Accepted estimate with sharing status and revision reason | <img src="customer/15-notifications.png" width="240" alt="Notifications list"><br>In-app notifications with unread indicator |

### Request wizard

| Step 1: device | Brand picker | Model picker |
|---|---|---|
| <img src="customer/16-wizard-device.png" width="240" alt="Wizard step 1 device"><br>Choose brand and model | <img src="customer/17-wizard-brand-picker.png" width="240" alt="Brand picker"><br>Brand picker sheet | <img src="customer/18-wizard-model-picker.png" width="240" alt="Model picker"><br>Model picker with unlisted-device option |

| Step 2: problem | Step 2: filled | Step 3: location |
|---|---|---|
| <img src="customer/19-wizard-problem.png" width="240" alt="Wizard step 2 problem categories"><br>Choose repair category | <img src="customer/20-wizard-problem-filled.png" width="240" alt="Wizard step 2 filled"><br>Description counter and photo section | <img src="customer/21-wizard-location.png" width="240" alt="Wizard step 3 location"><br>Choose district and area |

| District picker | Area picker | Step 4: review |
|---|---|---|
| <img src="customer/22-wizard-district-picker.png" width="240" alt="District picker"><br>District picker sheet | <img src="customer/23-wizard-area-picker.png" width="240" alt="Area picker"><br>Area picker sheet | <img src="customer/24-wizard-review.png" width="240" alt="Wizard step 4 review"><br>Review details before submitting |

| Draft actions menu | Discard draft dialog |
|---|---|
| <img src="customer/25-wizard-discard-menu.png" width="240" alt="Draft actions menu"><br>Draft actions menu | <img src="customer/26-wizard-discard-confirm.png" width="240" alt="Discard draft confirmation dialog"><br>Confirmation before discarding a draft |

## Shop owner app

### Onboarding, dashboard, and profile

| Shop owner home | Dashboard | Dashboard actions |
|---|---|---|
| <img src="shop/01-owner-home.png" width="240" alt="Shop owner home"><br>Home with shop tools entry | <img src="shop/03-dashboard.png" width="240" alt="Approved shop dashboard"><br>Approved shop dashboard and profile summary | <img src="shop/04-dashboard-actions.png" width="240" alt="Shop dashboard actions"><br>Navigation to inbox, estimates, and profile editing |

| Onboarding form | Edit profile | Service areas |
|---|---|---|
| <img src="shop/23-onboarding-form.png" width="240" alt="Shop onboarding form"><br>New-shop setup before operator approval | <img src="shop/20-edit-profile.png" width="240" alt="Edit shop profile"><br>Name, description, phone, and primary location | <img src="shop/21-edit-profile-areas.png" width="240" alt="Service areas checklist"><br>Service-area checklist |

| Repair categories and save |
|---|
| <img src="shop/22-edit-profile-categories.png" width="240" alt="Repair categories and save"><br>Repair-category checklist and Save changes |

### Request inbox and request details

| Request inbox | Request details | Current estimate on request |
|---|---|---|
| <img src="shop/05-request-inbox.png" width="240" alt="Shop request inbox"><br>Matching open requests with hidden customer identity | <img src="shop/06-request-detail.png" width="240" alt="Shop request details"><br>Privacy-safe request details | <img src="shop/07-request-detail-current-estimate.png" width="240" alt="Current estimate on request detail"><br>Existing estimate summary and actions |

| Request photos and estimate CTA |
|---|
| <img src="shop/08-request-detail-photos.png" width="240" alt="Request photos and submit estimate action"><br>Eligible-shop photos and Submit estimate action |

### Estimate form, detail, and revision

| New estimate form | Filled costs and part quality | Filled timing and terms |
|---|---|---|
| <img src="shop/09-quote-form-new.png" width="240" alt="New estimate form"><br>Request summary, costs, and part quality | <img src="shop/10-quote-form-filled-costs.png" width="240" alt="Filled estimate costs"><br>Calculated total and selected part quality | <img src="shop/11-quote-form-filled-terms.png" width="240" alt="Filled estimate terms"><br>Validity, warranty, notes, and conditions |

| Submitted estimate detail | Estimate actions and history | Withdraw dialog |
|---|---|---|
| <img src="shop/12-quote-detail-submitted.png" width="240" alt="Submitted estimate detail"><br>Submitted estimate breakdown | <img src="shop/13-quote-detail-actions.png" width="240" alt="Submitted estimate actions"><br>Revision and withdrawal actions with history | <img src="shop/14-withdraw-dialog.png" width="240" alt="Withdraw estimate dialog"><br>Confirmation before withdrawing an estimate |

| Revision form | Revision form filled | Your estimates |
|---|---|---|
| <img src="shop/15-quote-form-revise.png" width="240" alt="Revision form"><br>Revision form prefilled from the previous estimate | <img src="shop/16-quote-form-revise-filled.png" width="240" alt="Revision form filled"><br>Revision reason and costs | <img src="shop/17-your-estimates.png" width="240" alt="Shop estimates list"><br>Submitted and accepted estimates |

| Accepted estimate detail | Accepted contact and history |
|---|---|
| <img src="shop/18-quote-detail-accepted.png" width="240" alt="Accepted estimate detail"><br>Accepted estimate with revision information | <img src="shop/19-quote-detail-accepted-contact-history.png" width="240" alt="Accepted estimate contact and history"><br>Contact details after acceptance and consent, plus history |
