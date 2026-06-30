# Medical Registration Platform — منصة التسجيل الطبي

A single-file web app (`index.html`) for tracking medical product registration,
reviewer workloads, and performance. The UI is Arabic (RTL). Data is stored in
**Supabase** (cloud) with `localStorage` as an automatic offline fallback, so
multiple people can open the same link and share the same data.

- **Charts:** Chart.js (CDN)
- **Excel import/export:** SheetJS / xlsx (CDN)
- **Backend:** Supabase REST API (PostgREST) over a single `platform_data` row

---

## 1. Let other people open it (hosting)

The app is one static file, so any static host works. The simplest is
**GitHub Pages**:

1. Push this repo to GitHub (already done on this branch).
2. Merge it into your default branch (e.g. `main`).
3. Go to **Settings → Pages**.
4. Under **Build and deployment**, set **Source = Deploy from a branch**,
   **Branch = `main`**, folder = **`/ (root)`**, then **Save**.
5. After a minute your app is live at:
   `https://<your-username>.github.io/Review-list/`

Share that URL — anyone who opens it connects to the same Supabase database
and sees the same data. (Any other static host — Netlify, Vercel, Cloudflare
Pages — also works; just deploy `index.html`.)

---

## 2. Connect Supabase (one-time database setup)

The app already points at a Supabase project. You only need to create the table
it expects.

1. Open your project at <https://supabase.com> → **SQL Editor** → **New query**.
2. Paste the contents of [`supabase/schema.sql`](supabase/schema.sql) and click
   **Run**. This creates the `platform_data` table, seeds the `id = 'main'`
   row, and adds the Row Level Security policies the public site needs.
3. Reload the app. The cloud-status indicator should show it is connected, and
   data now syncs to Supabase.

### Using YOUR OWN Supabase project

The URL and public key are set near the top of the `STORE` object in
`index.html`. Replace these two values with your project's, then re-run
`schema.sql` in that project:

```js
_supabaseUrl: 'https://<your-project-ref>.supabase.co',
_supabaseKey: '<your-anon-public-key>',
```

Find them in **Supabase → Project Settings → API**
(`Project URL` and `anon` `public` key).

### The table

| column        | type          | notes                                    |
| ------------- | ------------- | ---------------------------------------- |
| `id`          | `text` (PK)   | always `'main'` — the app uses one row   |
| `products`    | `jsonb`       | product / registration records           |
| `performance` | `jsonb`       | reviewer performance entries             |
| `upload_log`  | `jsonb`       | Excel upload history                      |
| `settings`    | `jsonb`       | passwords, rules, reviewers, flags, etc. |
| `updated_at`  | `timestamptz` | last write time                          |

---

## 3. Logging in

Default credentials live in `settings` and can be changed inside the app
(admin → settings):

- **Admin** (`مدير`): password `admin123`
- **Reviewer** (`مراجع`): password `reviewer123` (pick a reviewer name)

**Change these before sharing the link.**

---

## ⚠️ Security & limitations

- The `anon` key is a **public** client key; it is meant to ship in the browser.
  Combined with the open RLS policies in `schema.sql`, anyone who has the site
  URL can read and write this shared dataset. That is by design for a shared
  internal tool — **do not put secrets in it.**
- The login passwords are a **UI gate only**, not real auth. For true
  per-user security you would migrate to Supabase Auth + stricter RLS.
- All data is one row written as a whole (last-write-wins). If two people save
  at the same moment, the later save wins. Use the in-app **Export backup**
  regularly. There is no realtime push, so reload to see others' changes.
