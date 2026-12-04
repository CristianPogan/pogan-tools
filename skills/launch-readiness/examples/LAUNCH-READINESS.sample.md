<!-- SAMPLE: a made-up app, written to show the report format. Not a real customer or a real scan. -->

# Launch readiness: Bookly (sample)

**Checked:** 2026-12-04 · **Stack:** Vite + React, Supabase (Postgres, auth, edge functions), OpenAI, hosted on Lovable
**Score:** 7 / 15 · **Verdict:** Not safe to launch yet. Start with secrets and access.

> A first check from the code only, not a security audit. "Ask the owner" items need an answer from whoever runs the app.

## Fix first
1. **An OpenAI key is in the browser bundle** (`src/lib/ai.ts:4`, `sk-p…`). Anyone can open DevTools, copy it and spend on your account. Rotate it at OpenAI today, move the call into a Supabase edge function, and keep the key in Supabase secrets.
2. **The `bookings` table has no row-level security** (`supabase/migrations/20261102_init.sql:31`). Any signed-in user can read every booking. Enable RLS and add a policy limiting rows to `auth.uid() = user_id`; test with a second account.
3. **The admin page is protected only in React** (`src/pages/Admin.tsx:12`). The `delete-booking` edge function doesn't check the role (`supabase/functions/delete-booking/index.ts:8`). Check the caller's role in the function before deleting.

## All 15 checks
| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | No secret key ever committed to git | Fail | `sk-p…` in commit `a1b2c3d` and in the current code |
| 2 | No secret key in front-end code | Fail | `src/lib/ai.ts:4`, `dangerouslyAllowBrowser: true` |
| 3 | Credentials in a vault or host secret store | Pass | Edge functions read `Deno.env.get(...)` |
| 4 | Server checks the role on admin routes | Fail | `supabase/functions/delete-booking/index.ts:8` |
| 5 | Database rules deny by default | Fail | `bookings` and `invoices` have no RLS |
| 6 | Keys have least privilege | Ask the owner | Key scopes live at the provider |
| 7 | Rate limit and spend cap on AI calls | Fail | No rate limit; `max_tokens` not set in `src/lib/ai.ts` |
| 8 | Model output validated | Pass | `zod` schema in `supabase/functions/summarize/index.ts:20` |
| 9 | User content untrusted to the model | Pass | Summaries are shown only; the model takes no actions |
| 10 | Daily backups, tested restore | Ask the owner | Plan and restore test not visible in code |
| 11 | No personal data in logs | Pass | No logging of request bodies found |
| 12 | Uploads checked | Pass | No uploads in the app |
| 13 | Errors alert a person | Fail | Only `console.error` |
| 14 | Deploys run from git | Pass | Lovable GitHub sync |
| 15 | Rotation and rollback written; tight AI tool approvals | Pass | `RUNBOOK.md`; `.env` in `.gitignore`; no blanket allow rules |

## Questions for the owner
- Which plan is the Supabase project on, does it take daily backups, and has a restore ever been tested?
- Is there a monthly spend cap on the OpenAI account?
- Do the keys in Supabase secrets have only the permissions the functions need?

## Next steps
- The full checklist explained: https://www.pogan-cristian.com/vibe-coded-app-security?utm_source=github&utm_medium=skill&utm_campaign=launch-readiness
- Want it fixed and deployed for you? https://www.pogan-cristian.com/ai-built-apps-into-production?utm_source=github&utm_medium=skill&utm_campaign=launch-readiness
