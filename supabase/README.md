# Backend (Supabase)

Database, sign-in, storage and server functions for Al Marmoom Oasis. Two environments:

- **local**: the whole Supabase stack in Docker on your Mac, for building and testing.
- **live**: the hosted project `yfqcponscwduapjpmilh` (`https://yfqcponscwduapjpmilh.supabase.co`).

Every database change is a file in `migrations/`. A change goes to live only after it passes on local,
and nobody edits the live database by hand, so local and live always match.

## What is here

| Path | What it is |
|---|---|
| `config.jsonc` | Local stack settings (ports, sign-in, seed) |
| `migrations/` | Database changes, applied in order |
| `seed.sql` | Sample menu, bites, rides, henna and offers (from the app's fixtures) |
| `tests/database/` | pgTAP tests for tables, access rules and seed data |

Tables and who may read or change them: `../docs/api.md`.

## One-time setup on the Mac

1. Install and open Docker Desktop.
2. Install the Supabase CLI: `brew install supabase/tap/supabase`.
3. Check both: `docker --version` and `supabase --version`.

## Local (run from the repository root)

```
supabase start          # starts the local stack; prints the API URL and keys
supabase status         # shows them again
supabase db reset       # rebuilds the local database from migrations/ and seed.sql
supabase test db        # runs the database tests
supabase stop           # stops the stack
```

For the app, copy `env/local.example.json` to `env/local.json` and paste the publishable key
from `supabase status`. Local Studio (the dashboard) is at http://127.0.0.1:54323.

To add a database change: `supabase migration new <short_name>`, write the SQL, then
`supabase db reset` and `supabase test db` until everything passes.

## Bring live up to date

Only after `supabase db reset` and `supabase test db` pass on local:

```
supabase login                                          # once; opens the browser
supabase link --project-ref yfqcponscwduapjpmilh        # once; asks for the database password
supabase db push --remote --dry-run                     # shows which migrations would run; read it
supabase db push --remote --include-seed                # first push only: migrations plus the sample catalog
supabase db push --remote                               # every later push: migrations only
supabase migration list --remote                        # local and live should list the same migrations
```

`db push` targets the local database unless you add `--remote`. Never add `--include-seed`
after the first push: the live catalog is then edited by admins.

The database password and any secret keys stay on your Mac (password manager, `supabase secrets set`).
Never commit them or paste them into a chat.
