# Sarvavahana Website Deployment

This folder is ready to push to GitHub and import into Vercel.

## 1. Supabase

1. Open your Supabase project.
2. Go to **SQL Editor**.
3. Open `supabase/schema.sql` from this folder.
4. Replace `REPLACE_WITH_YOUR_ADMIN_EMAIL@example.com` with the email you want for admin login.
5. Run the SQL.
6. Go to **Authentication > Users** and create a user with the same admin email and a strong password.
7. Go to **Settings > API Keys** or the project **Connect** dialog and copy:
   - Project URL
   - anon/public key

Do not use the `service_role` key in Vercel or in the website.

## 2. GitHub

Create a new repository and upload/push this whole `sarvavahana-site` folder.

## 3. Vercel

1. In Vercel, click **New Project**.
2. Import the GitHub repository.
3. Use these settings:
   - Framework Preset: **Other**
   - Build Command: `npm run build`
   - Output Directory: `dist`
4. Add these environment variables for Production, Preview, and Development:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `ADMIN_EMAIL`
5. Deploy.

## 4. Domain

In Vercel, open the project, then **Settings > Domains**.

Add both:

- `yourdomain.com`
- `www.yourdomain.com`

At your domain registrar, set the DNS records Vercel shows. Usually:

- Apex/root domain: `A` record, host `@`, value `76.76.21.21`
- `www`: `CNAME` record, host `www`, value `cname.vercel-dns-0.com`

Vercel may show slightly different records for your exact domain, so follow the records shown in its Domains screen.

## 5. Quick test after deployment

1. Submit one public booking from the website.
2. Open **Admin Login**.
3. Log in with the Supabase admin email/password.
4. Confirm the booking appears in the inbox.
5. Generate a quotation or invoice and test printing.
