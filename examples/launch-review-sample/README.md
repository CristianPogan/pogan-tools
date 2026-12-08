# Launch review sample: before and after

A complete launch review of a small AI-built app, with every finding, every fix as its own commit, and tests that fail
before the fixes and pass after.

**Quotewell is fictional.** I built it for this example in the stack Lovable generates (React, Vite, Supabase), with the
mistakes AI-built apps most often have when they reach review. Every key in it is fake, including the ones committed on
purpose in the first commit.

- **Start with [REVIEW.md](REVIEW.md):** the ranked findings, all 15 checks before and after, and the questions for the owner.
- **The app:** [`app/`](app). The first commit is the app as built; each "Fix" commit after it changes one thing.
- **The evidence:** [`results/before.txt`](results/before.txt) (25 of 28 checks fail) and
  [`results/after.txt`](results/after.txt) (28 of 28 pass).

## Run the checks yourself

Needs PostgreSQL 15 or later (`initdb`, `pg_ctl`, `psql` on your PATH; the tests start their own throwaway server and
remove it) and Node 22.6 or later.

```bash
cd examples/launch-review-sample
(cd app && npm install)        # only for the bundle scan (S9)
bash run-tests.sh
```

To see the "before" results, check out the first commit of this folder and copy `tests/` and `run-tests.sh` into it.

## Check your own app

The same 15 checks run as a Claude Code skill: [`skills/launch-readiness`](../../skills/launch-readiness). Or
[book a launch review](https://www.pogan-cristian.com/vibe-coded-app-security?utm_source=github&utm_medium=repo&utm_campaign=launch-review-sample#book)
and I run it on your real codebase.

Made by [Cristian Pogan](https://www.pogan-cristian.com/?utm_source=github&utm_medium=repo&utm_campaign=launch-review-sample),
Claude Certified Architect and Certified Lovable Expert, New York.
