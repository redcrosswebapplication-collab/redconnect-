# RedCross Connect+

Flutter app (`app/`) and the optional Node REST API (`backend/`) use Supabase Auth, Postgres, and private Storage. Both share the same Supabase project and application data.

## Set up the Supabase backend

The Flutter app is configured for the existing [Supabase project](https://supabase.com/dashboard/project/rndykhrrautjdpnszgcv).

1. Open that project and go to **SQL Editor → New query**.
2. Copy and run [`supabase/schema.sql`](./supabase/schema.sql). It creates the profiles, appointments, blood requests, donor verification, card, and notification tables; indexes; signup and donor-verification triggers; booking/request/notification functions; row-level security policies and grants; seed card types; and the private `donor-ids` Storage bucket. The script uses `create or replace`, `if not exists`, and conflict-safe inserts so it can be re-run without deleting application rows.
   To update an existing project's donor card catalog without rerunning the full schema, run [`supabase/update_donor_card_prices.sql`](./supabase/update_donor_card_prices.sql) in the SQL Editor. It updates the Safe and Silver card catalog rows in place.
   If an existing project reports `Upgrade required: use the secure blood request form` when submitting a request, run [`supabase/refresh_blood_request_rpc.sql`](./supabase/refresh_blood_request_rpc.sql) in the SQL Editor to replace the outdated RPC with the authenticated function.
3. Keep the app's Supabase URL and publishable key from the same project. To override the defaults for another environment, pass `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` as Dart defines. Never use a `service_role` key in the Flutter app.
4. In **Authentication → Sign In / Providers → Email**, turn off **Confirm email** to let users sign in immediately after signup. To use Google sign-in, enable Google in **Authentication → Sign In / Providers → Google** and configure Google OAuth credentials for this project. Add `io.supabase.flutter://login-callback/` to **Authentication → URL Configuration → Redirect URLs** for mobile. The app checks whether Google is enabled before opening the provider flow; enabling it still requires valid Google OAuth credentials in Supabase. For password recovery, set the recovery email template to include `{{ .Token }}` so the app's six-digit-code form can verify it.
5. To grant an account admin access for review workflows, run this in the SQL Editor after it has signed up:
   ```sql
   update public.profiles set role = 'admin'
   where email = lower('admin@example.com');
   ```

## Run the Node API

The Flutter app accesses Supabase directly. To run the separate REST API for other clients, copy `backend/.env.example` to `backend/.env` and set the project URL, publishable key, and server-only service-role key. Then run `npm install` and `npm start` from `backend/`. Never put the service-role key in the Flutter app or commit it. The API validates bearer tokens with Supabase Auth and uses the same tables, RPCs, and private Storage bucket as the app.

The previous Node API stored data in `backend/data/redcross.db`; that file is left untouched but is no longer read. Its local account used a legacy password hash that Supabase Auth cannot import. The bundled database contains only the seeded admin and welcome notification, so create the admin in Supabase using the SQL above.

Supabase Auth creates each `profiles` row through a database trigger. RLS restricts user records to their owner; donor ID images are stored in the private `donor-ids` bucket.

## Run the Android app

Requires Flutter 3.22+.

```powershell
cd app
flutter pub get
flutter run
```

The app is supported on Android phones and tablets only. Other platforms show an unsupported-device message. Build an APK with `flutter build apk --release`, or a Google Play App Bundle with `flutter build appbundle --release`.

The publishable key is intended for client apps; database security depends on the RLS policies in the schema. Do not put database passwords or the Supabase `service_role` key in Dart defines.

The app and Node API support email/password sign-in, email OTP password recovery, appointment booking, blood requests, donor verification uploads, membership card requests, and notifications.

## Android permissions

Verify `android/app/src/main/AndroidManifest.xml` includes `INTERNET` and `CAMERA` permissions.
