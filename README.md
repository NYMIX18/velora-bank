# Velora Bank

Velora is a responsive Flutter banking-app prototype with Supabase
authentication and a persistent, simulated ledger. It demonstrates how a
mobile-first banking experience can connect to a real backend without
pretending to be a real bank: **transfers only move demo balances between
Velora accounts and never move real money.**

> **Project status:** portfolio/demo application. Do not use it to store or
> transfer real funds or sensitive financial information.

## Contents

- [The problem](#the-problem)
- [What the app does](#what-the-app-does)
- [Mobile previews](#mobile-previews)
- [Architecture](#architecture)
- [Technology](#technology)
- [Run the project](#run-the-project)
- [Try a transfer](#try-a-transfer)
- [Database and security](#database-and-security)
- [Project structure](#project-structure)
- [Tests and builds](#tests-and-builds)
- [Limitations and next steps](#limitations-and-next-steps)
- [Troubleshooting](#troubleshooting)

## The problem

Banking interfaces can be difficult to understand when essential information
is buried in menus, balances and account activity are hard to scan, or a
transfer flow does not clearly show what will happen before the user confirms
it. For a developer learning to build a full-stack application, a static
mockup also leaves unanswered questions: where does sign-in happen, where is
account data stored, and how is a transfer kept consistent?

Velora addresses these learning and usability problems with a clean,
responsive interface and an end-to-end demo flow. A user can create an account,
see a backend-loaded demo balance and account number, submit a simulated
transfer, and view the resulting ledger activity. The app is designed to make
the frontend/backend boundary visible and understandable.

### Project goals

- Keep the dashboard, balance, and recent activity easy to scan.
- Demonstrate a complete email/password authentication flow.
- Persist profiles, balances, and transfer records in Supabase.
- Validate and confirm a transfer before submitting it.
- Keep the experience usable on both phone-sized and desktop layouts.
- Clearly separate implemented demo functionality from real banking services.

## What the app does

| Area | Behavior |
| --- | --- |
| Onboarding | Introduces the app and saves completion locally on the device. |
| Authentication | Supports email/password sign-up, sign-in, and sign-out through Supabase Auth. |
| Account | Loads the signed-in user's name, demo account number, and balance from Supabase. |
| Dashboard | Shows the account balance, quick actions, a monthly summary, and recent activity. |
| Transfers | Sends a simulated KES transfer to another Velora demo account after confirmation. |
| Activity | Shows the signed-in user's persisted incoming and outgoing ledger entries. |
| Cards and bills | Shows clearly marked visual placeholders; these are not connected to payment services. |

When email confirmation is enabled in Supabase, a new user must confirm their
email before signing in. The profile trigger creates a demo profile when a
user is registered.

## Mobile previews

The images below are **original illustrative UI previews**, not photographs or
runtime screenshots. They use fictional names, balances, and account numbers
to show how the responsive experience is intended to look on a phone.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/mobile-dashboard.svg" alt="Illustrative Velora mobile dashboard preview" width="240"><br><strong>Overview</strong></td>
    <td align="center"><img src="docs/screenshots/mobile-transfer.svg" alt="Illustrative Velora mobile transfer preview" width="240"><br><strong>Transfer</strong></td>
    <td align="center"><img src="docs/screenshots/mobile-activity.svg" alt="Illustrative Velora mobile activity preview" width="240"><br><strong>Activity</strong></td>
  </tr>
</table>

## Architecture

### Application components

```mermaid
flowchart LR
    U[User] --> UI[Flutter screens]
    UI --> G[App gate]
    G -->|Onboarding not complete| O[Onboarding]
    G -->|No active session| A[Sign in / sign up]
    G -->|Active session| D[Dashboard]
    O --> P[SharedPreferences]
    A --> AS[Supabase Auth]
    D --> BS[BankState]
    BS -->|Read own profile and activity| DB[(Supabase Postgres)]
    BS -->|Call transfer_funds RPC| RPC[Atomic transfer function]
    RPC --> DB
    AS -->|User creation trigger| DB
    DB -->|Row-level security| BS
```

Flutter owns presentation, form state, and navigation. Supabase Auth manages
user identity and sessions. `BankState` loads the signed-in user's profile and
transaction history, and calls the database function for transfers. The
database—not the client—updates both balances and creates both ledger entries
within one transaction.

### Transfer sequence

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter app
    participant RPC as transfer_funds()
    participant DB as Supabase Postgres

    User->>App: Enter recipient, amount, optional note
    App->>User: Show confirmation prompt
    User->>App: Confirm
    App->>RPC: Call with authenticated session
    RPC->>DB: Read auth.uid(), validate recipient, lock profiles
    RPC->>DB: Debit sender and credit recipient
    RPC->>DB: Insert outgoing and incoming ledger entries
    DB-->>RPC: Commit all changes together
    RPC-->>App: Return success
    App->>DB: Reload signed-in profile and activity
    App-->>User: Show updated balance and confirmation
```

If validation fails (for example, the recipient does not exist or the sender
has insufficient funds), the database raises an error and the transfer does
not partially complete.

### Data model

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "creates"
    PROFILES ||--o{ TRANSACTIONS : "owns"
    PROFILES {
        uuid id PK
        text full_name
        text account_number UK
        numeric balance
        timestamptz created_at
    }
    TRANSACTIONS {
        uuid id PK
        uuid user_id FK
        text category
        text description
        text counterparty
        numeric amount
        text note
        timestamptz created_at
    }
```

Each transfer writes one transaction row for the sender (negative amount) and
one for the recipient (positive amount). Users can read only their own profile
and transaction rows.

## Technology

- **Flutter / Dart** — responsive cross-platform UI.
- **Supabase Auth** — email/password authentication and managed sessions.
- **Supabase Postgres** — profiles, demo balances, and transaction history.
- **PostgreSQL functions and row-level security** — server-side transfer
  validation, atomic ledger updates, and per-user read access.
- **SharedPreferences** — local onboarding completion state.

## Run the project

### 1. Prerequisites

- Flutter SDK compatible with the Dart constraint in [`pubspec.yaml`](pubspec.yaml).
- A Supabase project.
- Chrome for the web version, or an Android/iOS device or emulator for mobile.

Check that Flutter is available:

```powershell
flutter doctor
```

### 2. Configure Supabase

1. Create a Supabase project.
2. Open the project's **SQL Editor**.
3. Run [`supabase/schema.sql`](supabase/schema.sql). This creates the tables,
   access policies, account-creation trigger, and transfer function.
4. In the Supabase project settings, copy the **Project URL** and
   **publishable key** (older projects may label the client key `anon`).

### 3. Install packages and launch

From the project root, run:

```powershell
flutter pub get
flutter run -d chrome --no-web-resources-cdn `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Replace the example URL and key with your own Supabase project's values. The
`--no-web-resources-cdn` option bundles the web renderer resources locally,
which is useful when a network/CDN restriction would otherwise leave the web
app blank.

To run on a connected phone or emulator, first check `flutter devices`, then
use its device ID in place of `chrome` and pass the same two `--dart-define`
values. Keep your Supabase project URL reachable from that device.

If the app opens to **Connect your backend**, the build was started without
both required `--dart-define` values or Supabase initialization failed.

### 4. Create an account

Use **New to Velora? Create an account** with a name, email, and password of at
least six characters. If email confirmation is enabled in Supabase, confirm
the message sent to your inbox, then sign in. The database creates a
demo-only starting balance of KES 248,650.00 for each new profile.

## Try a transfer

1. Create two separate Velora users so there is a sender and recipient.
2. Sign in as the recipient and copy the demo account number from the
   dashboard.
3. Sign out, then sign in as the sender.
4. Open **Transfers**, enter the recipient account number, a positive KES
   amount, and an optional note.
5. Select **Continue**, review the confirmation, and select **Send**.
6. Check the sender's updated balance and **Activity**. Sign in as the
   recipient to see the matching incoming entry.

Transfers are limited to accounts in the same Velora demo database. A
successful transfer updates both demo balances and creates both activity
records atomically.

## Database and security

- Row-level security is enabled for both `profiles` and `transactions`.
- Authenticated users can select only their own profile and transactions.
- Clients do not receive direct write permissions to those tables.
- `transfer_funds()` gets the sender identity from the authenticated session,
  checks the amount, blocks self-transfers, verifies available funds, locks
  both profiles, and applies both sides of the transfer in one transaction.
- The Flutter app uses a Supabase **publishable** client key. Never put a
  `service_role` or other secret key in client code, `--dart-define` values,
  screenshots, or a public repository.

These controls are part of a learning demo, not a production security review.
Do not use real credentials, real financial data, or this project to process
real payments.

## Project structure

```text
lib/
  core/
    constants/       # Brand colors and shared constants
    theme/           # Flutter theme
  screens/
    authentication/  # Sign-in and sign-up
    dashboard/       # Overview, transfers, activity, cards, and profile
    onboarding/      # First-run introduction
  services/
    auth_service.dart    # Auth, onboarding state, and BankState data access
    backend_config.dart  # Backend configuration state
  widgets/           # Reusable UI components
supabase/
  schema.sql         # Tables, RLS policies, signup trigger, transfer RPC
docs/
  screenshots/       # Illustrative mobile UI previews (not runtime captures)
test/
  widget_test.dart   # Flutter widget smoke test
```

## Tests and builds

Run the analyzer and widget tests:

```powershell
flutter analyze
flutter test
```

Build the web app with the same Supabase configuration:

```powershell
flutter build web --no-web-resources-cdn `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

## Limitations and next steps

Velora is a prototype and does not provide or connect to:

- Real bank accounts, payment rails, or external transfers.
- Real cards, card controls, or bill payments.
- Production-grade identity verification, fraud monitoring, or regulatory
  compliance.
- A production deployment pipeline or managed secrets service.

The **My Cards**, **Receive**, and **Pay bills** experiences are UI
placeholders. To build a real financial product, integrate a properly
authorized provider through a trusted server-side service, add operational
security controls, and obtain the required legal and compliance reviews.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Blank web page or renderer/network error | Retry with `--no-web-resources-cdn`; check the browser console and ensure the web build completed. |
| “Connect your backend” screen | Pass both `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` when running/building. |
| Sign-up succeeds but sign-in does not | Confirm the email if email confirmation is enabled in Supabase Auth. |
| Profile or activity fails to load | Run the complete `supabase/schema.sql` in the intended Supabase project and verify the signed-in user's profile exists. |
| Transfer reports account not found | Use the recipient's exact Velora demo account number from the same Supabase project. |
| Transfer is rejected | Check the amount is positive, has no more than two decimal places, is not being sent to the same account, and does not exceed the sender's balance. |
