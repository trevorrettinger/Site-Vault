# Supabase setup

The app uses Supabase email/password authentication. Inventory rows are private by default; users whose trusted `app_metadata.role` is `admin` can manage all inventory and accounts.

1. In **Authentication → URL Configuration**, set the Site URL to `https://trevorrettinger.github.io/Site-Vault/` and add that same URL to the redirect allowlist. Update both if the Pages address changes.
2. In **Authentication → Providers → Email**, enable email/password sign-in.
3. In **SQL Editor**, run [`supabase/schema.sql`](supabase/schema.sql).
4. Create the owner account in the app using its email address, then confirm the email if prompted.
5. In SQL Editor, run [`supabase/grant-admin.sql`](supabase/grant-admin.sql) after replacing `ADMIN_EMAIL_HERE` with the owner's email. Sign out and back in so the new admin claim is included in its session.
6. Deploy the protected account-management function from this repository:

   ```sh
   supabase login
   supabase link --project-ref igmperhujgiioayikqfd
   supabase functions deploy admin-users
   ```

   Supabase supplies `SUPABASE_SERVICE_ROLE_KEY` to the function runtime. Never put a service-role or secret key in the browser app or repository.
7. If this browser has tools from the older local-only version, the app offers an explicit import and keeps the local copy as a backup.

To update an existing installation, run the current `supabase/schema.sql` again in the SQL Editor before publishing the updated app. The schema preserves existing tools and their location text.

To share an inventory, the other person must first create and confirm their own account. The inventory owner then enters that account's email under **Share inventory**. The other person signs in and accepts the invitation there; no email invitation is sent. Once accepted, members have full access to the owner's tools and saved job locations; the owner can remove access at any time. A member can belong to one shared inventory and cannot share it onward. Members' pre-existing personal tools remain their own. Sign out and back in to refresh changes to sharing.

Use **Manage job locations** to add, edit, or delete job names and addresses, then select one in the tool form. The name and address appear in the dropdown and on the tool card. Manual entry and GPS remain available. Locations are stored as text on each tool, so editing or deleting a saved location does not change existing tools. Older saved locations without an address can be edited to add one. Administrators manage locations for the inventory selected in the tool form.

The schema grants access to a user's own rows, their shared inventory, or, for admins, all rows. Admin account invitations and deletions go through the Edge Function, which validates the signed-in user's trusted admin claim. Removing an account also deletes that account's inventory.
