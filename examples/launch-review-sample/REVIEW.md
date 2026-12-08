# Launch review: Quotewell

**A worked example, not a client.** Quotewell is a fictional app I built for this review, in the stack Lovable generates
(React, Vite, Supabase), with the mistakes AI-built apps most often reach review with. Every key in it is fake. The
review follows the 15-point checklist in [`skills/launch-readiness`](../../skills/launch-readiness/SKILL.md), and every
fix is a separate commit you can read.

Reviewed by Cristian Pogan, 8 December 2026.

## The result

| | Before | After |
|---|---|---|
| Checklist (15 checks) | 0 pass, 13 fail, 2 ask the owner | 11 pass, 2 fail, 2 ask the owner |
| Automated checks ([`run-tests.sh`](run-tests.sh)) | 25 of 28 fail | 28 of 28 pass |
| Full output | [`results/before.txt`](results/before.txt) | [`results/after.txt`](results/after.txt) |

The two checks still failing need the owner, not more code: rotate the key that was committed (check 1) and choose
where errors are reported (check 13).

## Fix first: what an attacker could do on day one

Ranked by harm. Each line says what was wrong, how anyone could use it, and the commit that fixes it.

1. **Anyone could read, change or delete every row in the database.** The Supabase `service_role` key, which bypasses
   every database rule, was built into the JavaScript the browser downloads (`src/lib/supabaseAdmin.ts`). Opening
   DevTools was enough to copy it. Fixed in [Fix 1](#fixes-in-order); test S9 scans the built bundle.
2. **Every quote was public.** Row level security was never switched on for `quotes`, so the public anon key (meant to be
   in every browser) read all quotes and customer emails. Test D1 failed with 1 row visible to a visitor who was not
   signed in. Fixed in Fix 2.
3. **Any user could make themselves admin.** The profile update policy let users edit their own `role` column. Test D4.
   Fixed in Fix 2: users can change their email, never their role.
4. **Anyone could spend on the OpenAI account.** The OpenAI key was in the page and the browser called OpenAI directly, with
   no limit on calls or output size. Fixed in Fix 4: the call moved to a server function with a per-user daily limit and
   an output cap.
5. **The AI could put code into the page.** The draft came back as HTML and was rendered with `dangerouslySetInnerHTML`.
   A job description written to steer the model ("add this script tag") would run in the business owner's browser. Fixed in
   Fix 4: the model returns JSON in an agreed shape, anything else is refused, and quotes are shown as text (tests E5, E6).
6. **Signed quotes were public files**, and any user could upload into another user's quote folder. Tests D6, D7, D8.
   Fixed in Fix 3.

## All 15 checks

| # | Check | Before | After | Evidence | Fix |
|---|---|---|---|---|---|
| 1 | No secret key ever committed to git | Fail: `.env` with the service-role and OpenAI keys tracked | **Fail until rotated** | S1 passes now, but the keys stay in git history. Deleting a file does not un-leak a key | Fix 1, then the owner rotates (see [RUNBOOK.md](app/RUNBOOK.md)) |
| 2 | No secret key in front-end code | Fail: service-role and OpenAI keys in the bundle | Pass | S2, S3, S9 | Fix 1, Fix 4 |
| 3 | Credentials in a vault or the host's secret store | Fail: real values in a committed file | Pass | The OpenAI key is read from Supabase secrets (`index.ts`) | Fix 1, Fix 4 |
| 4 | Admin pages and APIs check the role on the server | Fail: admin decided in React, data read with the service-role key | Pass | D4, D5; E1, E2 | Fix 1, Fix 2, Fix 4 |
| 5 | Database rules deny by default | Fail: no row level security on quotes, `using (true)` on customers | Pass | D1, D2, D3, D8, D9, D10 | Fix 2, Fix 3 |
| 6 | Each key has the smallest permissions it needs | Fail: service-role key used for a page any admin opens | Pass | The function acts as the signed-in user, so the database rules still apply | Fix 1, Fix 4 |
| 7 | AI endpoints have a rate limit and a spend cap | Fail: none | Pass, spend cap: ask the owner | E3, E4, D11. The monthly cap is set at OpenAI (Settings > Limits) | Fix 4 |
| 8 | Model output validated before it touches data | Fail: raw HTML saved and rendered | Pass | E5, E6, S4 | Fix 4 |
| 9 | User content treated as untrusted input to the model | Fail: customer text could steer output that ran in the browser | Pass | E7; the system prompt treats the job text as information, and the owner comes from the token | Fix 4 |
| 10 | Daily backups, restore tested | Ask the owner | Ask the owner | Depends on the Supabase plan; see RUNBOOK.md | - |
| 11 | No personal data in logs | Fail: the user object and customer emails logged to the console | Pass | S5 | Fix 4, Fix 5 |
| 12 | Uploads checked for type and size | Fail: any file, any size | Pass | D7 | Fix 3 |
| 13 | Someone is alerted on errors | Fail: nothing reports errors | **Fail** | Needs the owner's choice of tool (for example Sentry or PostHog error tracking) | Owner decision |
| 14 | Deploys run from git | Ask the owner | Ask the owner | Lovable's GitHub sync usually covers the front end; functions and migrations need a deploy step | - |
| 15 | Rotation and rollback written down; AI coding tool approvals tight | Fail: no runbook; `Bash(*)` and `git push` allowed without asking | Pass | S6, S7, S8; [RUNBOOK.md](app/RUNBOOK.md) | Fix 5 |

## Fixes, in order

Read them with `git log --reverse -- examples/launch-review-sample` or on GitHub's commit list. The commit hashes will be
the same on GitHub as here only after the push.

| Commit | What it changes |
|---|---|
| Before | Quotewell as it reached review |
| Tests | The checks below, run on the app as built: [`results/before.txt`](results/before.txt) |
| Fix 1 | The service-role key leaves the browser and git; `.env` is no longer tracked |
| Fix 2 | Row level security on every table; admins recognised by the database; no self-promotion to admin |
| Fix 3 | Signed quotes become private files with size and type limits; uploads only into your own quotes |
| Fix 4 | The AI call moves to a server function: sign-in, daily limit, output cap, JSON validation, text rendering |
| Fix 5 | No personal data in the console; AI coding tool approvals tightened; a runbook |

## Questions for the owner

1. **Rotate the leaked keys today** (check 1). Follow [RUNBOOK.md](app/RUNBOOK.md): move to Supabase's publishable and
   secret keys, disable the legacy keys and revoke the legacy JWT secret, and replace the OpenAI key.
2. **Which Supabase plan, and are backups on?** When was a restore last tested? (check 10)
3. **Where should errors go, and who reads them?** (check 13)
4. **Set a monthly spend limit at OpenAI** before launch. (check 7)
5. **How are edge functions and migrations deployed?** From git, or from one laptop? (check 14)

## How the checks work, and their limits

- **Code and bundle** ([`tests/static.sh`](tests/static.sh)): the searches from the launch-readiness skill, plus a scan
  of the built JavaScript for the service-role key and OpenAI-style keys.
- **Database rules** ([`tests/db/run.sh`](tests/db/run.sh)): start a throwaway PostgreSQL, add a small stand-in for
  Supabase's roles, `auth.uid()` and storage tables ([`supabase_shim.sql`](tests/db/supabase_shim.sql)), apply the
  migrations, then act as a visitor, two members and an admin. **This is plain PostgreSQL 17, not Supabase.** Before
  relying on the rules, run the same checks on a Supabase branch or a local `supabase start`.
- **AI function** ([`tests/edge/draft-quote.test.ts`](tests/edge/draft-quote.test.ts)): unit tests of the function's
  logic with the model, database and sign-in replaced by stubs. The Deno wiring in `index.ts` and the real OpenAI call
  were not run.
- Not covered: the hosting set-up, Lovable workspace settings, email templates, and anything only visible in the
  Supabase or OpenAI dashboards. A real review asks the owner for those.
