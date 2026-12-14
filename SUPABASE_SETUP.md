# Supabase setup

The app uses Supabase email/password authentication and keeps each account's inventory private with row-level security.

1. In Supabase, open **SQL Editor**, paste and run [`supabase/schema.sql`](supabase/schema.sql).
2. In **Authentication → URL Configuration**, set the Site URL to `https://trevorrettinger.github.io/Site-Vault/` and add that same URL to the redirect URL allowlist. If the repository URL changes, update these values.
3. In **Authentication → Providers → Email**, enable email/password sign-in. Email confirmation is recommended; users must confirm their address before signing in.
4. Open **Project Settings → API Keys** and confirm `supabase-config.js` contains this project's Project URL and its public `anon` or publishable key. Those values are intended for browser apps. Never put a `service_role` or secret key in this repository.
5. After the site deploys, open it and use **Create an account**. If the browser has tools saved from the older local-only app, the app offers an explicit import; it keeps the local copy as a backup.

The SQL policy permits authenticated users to read and change only rows whose `user_id` matches their own Supabase user ID. Do not remove or weaken row-level security.
