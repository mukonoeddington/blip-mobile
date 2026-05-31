# Blip Mobile App Data Integration Guide

This guide explains how to build the future Flutter mobile app so it fits the API and
Firestore structure already used by the WhatsApp backend.

The mobile app should not duplicate the WhatsApp webhook. It should use Firebase Auth
and Firestore directly for normal app screens, and call Cloud Functions only for
business operations that must stay consistent across channels.

## Recommended Architecture

Use a hybrid Firebase architecture:

- Use Firebase Auth for sign-in and user identity.
- Use Firestore directly for real-time reads and simple edits.
- Use Cloud Functions for finance actions that require server-side rules or shared
  business logic.

```text
Flutter App
  -> Firebase Auth
  -> Firestore direct reads and simple edits
  -> Cloud Functions for finance actions

WhatsApp
  -> Firebase HTTP Function
  -> Same finance services
  -> Firestore
```

## Firestore Data Shape

The app should treat `users/{userId}` as the root for all private user data.

```text
users/{userId}
users/{userId}/spaces/{spaceId}
users/{userId}/spaces/{spaceId}/transactions/{transactionId}
users/{userId}/spaces/{spaceId}/debts/{debtId}
users/{userId}/spaces/{spaceId}/debtPayments/{paymentId}
users/{userId}/spaces/{spaceId}/contacts/{contactId}
users/{userId}/spaces/{spaceId}/categories/{categoryId}
users/{userId}/spaces/{spaceId}/paymentMethods/{paymentMethodId}
users/{userId}/spaces/{spaceId}/smartShortcuts/{shortcutId}
users/{userId}/spaces/{spaceId}/botSessions/{channel}
users/{userId}/spaces/{spaceId}/reports/{reportId}
users/{userId}/botActions/{messageId}
```

`botActions` is currently used by the backend for WhatsApp idempotency and undo. The
mobile app should not depend on it for UI features.

## Authentication

The app should use Firebase Auth:

- Phone auth for WhatsApp-linked users.
- Google Sign-In for app users.

The important rule is that the app user UID must match the Firestore `users/{userId}`
document it reads. Right now WhatsApp users are stored with IDs like `wa_<phone>`.
Before shipping the app, add an account-linking strategy so a Firebase Auth UID can
claim or link to the WhatsApp profile.

Recommended future shape:

```text
users/{authUid}
  phoneNumber
  whatsappId
  linkedChannelIds: {
    whatsapp: "263..."
  }
```

Until linking is implemented, the app and WhatsApp may create separate user roots.

## Core Models

### User

```json
{
  "phoneNumber": "string?",
  "whatsappId": "string?",
  "activeSpaceId": "personal",
  "onboarded": true,
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

### Space

```json
{
  "name": "Personal",
  "slug": "personal",
  "isActive": true,
  "settings": {},
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

### Transaction

```json
{
  "spaceId": "personal",
  "type": "expense",
  "amount": 500,
  "currency": "ZAR",
  "description": "Fuel",
  "category": "transport",
  "paymentMethod": "cash",
  "createdVia": "whatsapp",
  "updatedVia": "mobile_app",
  "rawMessage": "Fuel R500",
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

Supported currencies:

- `USD`
- `ZAR`
- `ZiG`
- `BWP`

Do not allow a financial record without both `amount` and `currency`.

### Debt

```json
{
  "spaceId": "personal",
  "direction": "user_owes",
  "personName": "Peter",
  "amount": 500,
  "currency": "USD",
  "originalAmount": 500,
  "outstandingAmount": 300,
  "status": "open",
  "createdVia": "whatsapp",
  "updatedVia": "mobile_app",
  "rawMessage": "I owe Peter $500",
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

Debt direction values:

- `user_owes`
- `owed_to_user`

### Debt Payment

```json
{
  "spaceId": "personal",
  "debtId": "abc123",
  "personName": "Peter",
  "direction": "paid_by_user",
  "amount": 200,
  "currency": "USD",
  "createdVia": "whatsapp",
  "rawMessage": "Paid Peter $200",
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

Payment direction values:

- `paid_by_user`
- `received_by_user`

### Category

```json
{
  "spaceId": "personal",
  "name": "car_fixes",
  "type": "expense",
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

Categories may be stored as slugs, such as `car_fixes`, but the app should display
them as labels, such as `Car Fixes`.

### Smart Shortcut

```json
{
  "spaceId": "personal",
  "trigger": "x",
  "actionType": "borrowed_from_someone",
  "personName": "Tinashe",
  "detectCurrency": true,
  "detectAmount": true,
  "detectPaymentMethod": true,
  "usageCount": 0,
  "isActive": true,
  "isDeleted": false,
  "createdAt": "timestamp",
  "updatedAt": "timestamp?"
}
```

Shortcut action types:

- `expense`
- `income`
- `borrowed_from_someone`
- `lent_to_someone`
- `payment_made`
- `payment_received`
- `transfer`

## What The App Should Read Directly

Use Firestore streams or queries for:

- Spaces list.
- Active Space document.
- Transactions in the active Space.
- Debts and debt payments in the active Space.
- Categories and payment methods.
- Smart Shortcuts list.
- Dashboard data for simple local summaries.

Example query patterns:

```text
users/{uid}/spaces
  where isDeleted == false
  orderBy createdAt asc

users/{uid}/spaces/{spaceId}/transactions
  where isDeleted == false
  orderBy createdAt desc

users/{uid}/spaces/{spaceId}/debts
  where isDeleted == false
  where status == open
  orderBy createdAt desc

users/{uid}/spaces/{spaceId}/categories
  where isDeleted == false
  orderBy name asc
```

## What The App Can Write Directly

Direct Firestore writes are fine for simple management features:

- Rename a Space.
- Change active Space.
- Edit a transaction description/category/payment method.
- Soft-delete a transaction from an edit screen.
- Create, rename, or soft-delete categories.
- Create or update payment methods.
- Update Smart Shortcut settings from a form.

When the app writes directly, always set:

- `updatedVia: "mobile_app"` for editable financial records.
- `updatedAt` to server timestamp.
- `isDeleted: true` for deletes instead of deleting documents.

## What Should Use Cloud Functions

Use Functions instead of direct Firestore writes for actions that must reuse the same
business logic as WhatsApp:

- Create a transaction from natural text.
- Create debt from text.
- Apply a debt payment and update outstanding balance.
- Execute Smart Shortcuts.
- Undo last captured financial record.
- Generate expensive reports if client-side summaries become too slow.
- AI parsing, receipt extraction, or any external API call.

Recommended future callable functions:

```text
createMoneyEvent(input)
createDebtPayment(input)
executeShortcut(input)
undoLastAction(input)
generateReport(input)
```

Each function should accept:

```json
{
  "spaceId": "personal",
  "createdVia": "mobile_app",
  "payload": {}
}
```

## App Navigation Model

Suggested screens:

- Auth
- Onboarding / Create First Space
- Space Switcher
- Dashboard
- Transactions
- Transaction Details / Edit
- Debts
- Debt Details / Payments
- Categories
- Payment Methods
- Smart Shortcuts
- Reports
- Settings

The active Space should drive most screens. Read it from:

```text
users/{uid}.activeSpaceId
```

Then subscribe to:

```text
users/{uid}/spaces/{activeSpaceId}
```

## Flutter Module Structure

A clean Flutter structure could look like:

```text
lib/
  app/
    app.dart
    router.dart
  features/
    auth/
    spaces/
    dashboard/
    transactions/
    debts/
    categories/
    shortcuts/
    reports/
    settings/
  shared/
    models/
    repositories/
    services/
    widgets/
    utils/
```

Recommended package responsibilities:

- `models`: Firestore document models and converters.
- `repositories`: Firestore query/write APIs.
- `services`: Cloud Functions calls and app-level orchestration.
- `features`: UI and state management per product area.

## Data Display Rules

Use these presentation rules in the app:

- Show category slugs as labels: `car_fixes` -> `Car Fixes`.
- Hide records where `isDeleted == true`.
- Show `createdVia` and `updatedVia` only in detail/debug/admin views.
- Group transaction summaries by currency. Do not add currencies together.
- Treat `outstandingAmount <= 0` debts as settled.
- Show WhatsApp-created records as fully editable in the app.

## Reports

For MVP app dashboards, compute simple reports client-side from Firestore queries:

- Today income and expenses.
- Month income and expenses.
- Open debts.
- Recent transactions.

For larger datasets, move report generation into Cloud Functions or maintain summary
documents under:

```text
users/{uid}/spaces/{spaceId}/reports/{reportId}
```

## Security Rules Expectations

Firestore rules should enforce:

- Users can only access `users/{auth.uid}`.
- No hard deletes from the client.
- Required fields on creates and updates.
- Valid currencies and transaction/debt types.
- Users cannot write another user's Space data.

The current rules are prototype rules. Before building the app broadly, tighten the
rules per collection and validate each model explicitly.

## Important Future Work

Before launching the mobile app:

- Implement WhatsApp-to-Firebase-Auth account linking.
- Replace broad prototype security rules with strict per-collection validators.
- Decide whether `botActions` remains, or split it into `processedMessages` and
  `undoStack`.
- Add callable Functions for app-driven finance actions.
- Add emulator tests for mobile write paths and security rules.
