# Velora Bank

Velora is a Flutter banking UI prototype backed by Supabase Auth and Postgres.
Transfers are **simulated between Velora demo accounts**. This project does not
connect to banks or move real money.

## Configure Supabase

1. Create a Supabase project.
2. In the Supabase SQL Editor, run [`supabase/schema.sql`](supabase/schema.sql).
   It creates the profile and transaction tables, row-level security policies,
   account creation trigger, and an atomic demo-transfer function.
3. Copy the project URL and publishable key from the Supabase project API
   settings.
4. Run the app with those values:

   ```powershell
   flutter run -d chrome --no-web-resources-cdn `
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
     --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

   The publishable key is intended for client apps and is protected by database
   row-level security. Never put a Supabase `service_role` key in a Flutter app
   or commit it.

5. Create accounts through the app. If email confirmation is enabled in
   Supabase Auth, confirm the signup email before signing in. The database
   creates each account with a **demo-only** starting balance so transfers can
   be tested.
6. To test a transfer, create two users and send from one account to the other
   using the recipient's Velora demo account number shown on their dashboard.

The database function validates the recipient and balance and performs both
sides of a transfer in one database transaction. App sessions and transaction
history are stored by Supabase; onboarding completion is stored locally.

## Run and validate

```powershell
flutter pub get
flutter analyze
flutter test
```

Real banking, bill payments, cards, and external transfers need a separately
configured regulated provider and server-side integration. They are not
implemented by this demo ledger.
