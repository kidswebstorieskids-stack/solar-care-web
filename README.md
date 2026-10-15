# SolarOps v2 — clean starting application

This is a clean **login and dashboard starter**, not a finished O&M management system. It contains no customer data, employee data or historical WhatsApp exports.

## What works
- Next.js App Router routes: `/login`, `/dashboard`, `/plants`, `/readings`, `/reports`.
- Supabase email/password login if environment variables are configured.
- Dashboard checks current user and reads role from `public.profiles`.
- Sign out.

## What is NOT complete
- Server-side route protection, full role-based access enforcement, plant CRUD, engineer forms, PDF/Excel reporting, historical import, and production security audit.
- The dashboard is not safe for real customer data until server-side authorization and RLS are verified.

## Deploy
1. Upload the extracted source files (not this ZIP) to the root of a PRIVATE GitHub repository.
2. Import the repo into Vercel, framework Next.js, root `./`.
3. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in Vercel.
4. Deploy. Visit `/login`.
5. For first testing use fictional data only. Never commit `.env.local`, database passwords, or private exports.
