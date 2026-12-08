# Quotewell runbook

What to do when a key leaks, a release goes wrong, or data has to be restored.
Keep this file current; it is the first thing to open in an incident.

## A key has leaked, or might have

Treat a key as leaked if it was ever committed to git, pasted into an AI chat, or built into the front end.
Deleting it from the code is not enough: it stays in git history and in every copy of the old bundle.

Follow Supabase's own guide, which changes as their key system does:
https://supabase.com/docs/guides/security/rotate-leaked-api-keys (checked 8 December 2026).

| Key | Where it lives | How to replace it | Then |
|---|---|---|---|
| Supabase secret key (`sb_secret_...`) | Supabase secrets only, never in the app | Dashboard > Settings > API Keys: create a new secret key, put it everywhere the old one was used, then delete the old one (deleting is permanent, so do it last) | Redeploy the edge functions |
| Legacy Supabase `service_role` key (a JWT, as this app had) | Should be nowhere | Move to publishable and secret keys, disable the legacy `anon` and `service_role` keys, then revoke the legacy JWT secret. Disabling the key alone is not enough: anything that still trusts the old secret accepts it | Put the publishable key (`sb_publishable_...`) in the hosting settings, rebuild and redeploy the front end |
| OpenAI API key | Supabase secrets as `OPENAI_API_KEY` | OpenAI dashboard > API keys: create a new key, then revoke the old one | `supabase secrets set OPENAI_API_KEY=...`; check the usage page for spend you do not recognise |

After any rotation: check the Supabase logs and the OpenAI usage page for the days the key was exposed.

## Roll back a bad release

- **Front end:** redeploy the previous build from the hosting provider's deployment list, or `git revert <commit>` and push.
- **Database:** migrations only go forward. Write a new migration that undoes the change; never edit one that has run.
  Test it first on a branch database (`supabase db reset` locally).
- **Edge functions:** `git checkout <previous commit> -- supabase/functions/draft-quote` and `supabase functions deploy draft-quote`.

## Restore data

Ask the owner: which Supabase plan is in use, whether daily backups or point-in-time recovery are on,
and when a restore was last tested. A backup that has never been restored is a guess.
Test a restore into a separate project once before launch and once a quarter.

## Limits that protect the bill

- `AI_DAILY_LIMIT` (Supabase secret, default 20): AI drafts per user per day.
- A monthly spend limit at OpenAI (Settings > Limits). Set it before launch.

## Who is told when something breaks

Ask the owner. Nothing in the app reports errors yet (see REVIEW.md, check 13).
