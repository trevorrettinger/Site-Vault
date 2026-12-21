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

To update an existing installation, run the current `supabase/schema.sql` again in the SQL Editor before publishing the updated app. The schema preserves existing tools and their location text, and adds support for the Damaged / Broken and In Warehouse statuses.

Open **Manage job locations** to enter a job name and address and select **Save location**. You can edit or delete saved locations, then select one in the tool form. The name and address appear in the dropdown and on the tool card. Manual entry and GPS remain available. Locations are stored as text on each tool, so editing or deleting a saved location does not change existing tools. Older saved locations without an address can be edited to add one. Administrators manage locations for the inventory selected in the tool form.

Use **View tools by job location** above the totals to show the tools and totals for a location, or choose **All locations**. Locations match the exact text saved on the tool within its inventory; older text, manual addresses, or GPS entries remain separate options. Search, status, and category filters affect the tool list but not the totals.

Under **Log Tool**, use **Take photo + AI Scan** to add tool photos one at a time. Each new photo is scanned if a Gemini API key is configured in Settings, and the photos save with the tool. Existing field values are kept. Edit a tool to remove individual photos, or tap a saved photo to enlarge it and see the tool status. Multiple photos use the existing photo field and need no database update, but older app versions cannot display them correctly; update all devices before editing these tools. Previously saved location photos remain available under **Previously saved location photos** when their location is selected; they are deleted automatically if that location is deleted. Run the current `supabase/schema.sql` in the SQL Editor to create the private `job_location_photos` table if needed.

Open **Share inventory** to invite a coworker by their confirmed account email. They must sign in and accept the invitation in **Share inventory**; the app does not send an invitation email. Shared members can add, edit, and delete the owner's tools and locations. The owner can cancel an invitation or remove access there. Each person keeps their own sign-in and existing personal tools remain separate. Use **Refresh sharing** to check for invitations or access changes. This feature requires the sharing tables, policies, and functions in the current `supabase/schema.sql`; the frontend deployment does not apply the SQL automatically.

The schema grants access to a user's own rows, accepted shared inventory rows, or, for admins, all rows. Admin account invitations and deletions go through the Edge Function, which validates the signed-in user's trusted admin claim. Removing an account also deletes that account's inventory.
