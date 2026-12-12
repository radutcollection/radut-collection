# RĂDUȚ Collection

Site static (un singur `index.html`) găzduit pe Cloudflare (Workers, fișiere statice), cu baza de date, pozele și login-ul de admin în Supabase.

## Fișiere
- `public/index.html` – tot site-ul
- `public/config.js` – adresa proiectului Supabase și cheia publică (anon)
- `public/media/` – pozele existente la mutare
- `supabase/1-schema.sql` – tabele, reguli de acces, stocare poze
- `supabase/2-content.sql` – conținutul actual (aparate, mărci, setări)
- `supabase/3-admin.sql` – îți dă drepturi de admin
- `.github/workflows/keepalive.yml` – ține proiectul Supabase activ pe planul gratuit

- `wrangler.jsonc` – setările pentru Cloudflare

## Admin
Intră pe `/#login` cu emailul și parola create în Supabase > Authentication > Users.
