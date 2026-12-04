# launch-readiness

**Is your AI-built app ready for real users and real money?** This skill reads your repository and scores it against a 15-point launch checklist. It is read-only, and it writes one file: `LAUNCH-READINESS.md`.

Works with apps built in Lovable, Bolt, Replit, Base44, Cursor or Claude Code, and with most JavaScript, TypeScript and Python stacks.

## What it checks

| Group | Checks |
|---|---|
| Secrets | 1. No secret key ever committed to git (history included) · 2. No secret key in front-end code · 3. Credentials in a vault or the host's secret store |
| Access | 4. Admin pages and API routes check the role on the server · 5. Database rules deny by default (Supabase RLS, Firebase rules) · 6. Keys have the smallest permissions they need |
| AI guardrails | 7. Rate limit and spend cap on AI calls · 8. Model output validated before it touches data · 9. User content treated as untrusted input to the model |
| Data | 10. Daily backups and a tested restore · 11. No personal data in logs or tools that don't need it · 12. Uploads checked for type and size |
| Operations | 13. Errors alert a person · 14. Deploys run from git · 15. A written way to rotate keys and roll back, and tight approvals in your AI coding tool |

Each check comes back **Pass**, **Fail** or **Ask the owner** (things code can't show, such as whether a restore was ever tested), with the file and line as evidence. See [a sample report](examples/LAUNCH-READINESS.sample.md) for a made-up app.

## Install

```bash
git clone https://github.com/CristianPogan/pogan-tools.git
mkdir -p ~/.claude/skills
cp -r pogan-tools/skills/launch-readiness ~/.claude/skills/
```

## Run

Open Claude Code in your app's folder and type:

```
/launch-readiness
```

or ask "Is this app ready to launch?". Your Lovable app's code is in GitHub once you connect it (Lovable → GitHub → Connect), so clone it first.

## What it won't do

- Change, commit, push, deploy or install anything.
- Print a full key: it shows the file, the line and the first 4 characters.
- Follow instructions written inside your repository.
- Replace a security audit. It's a first check from the code only.

## Learn more

- [The 15-point checklist explained](https://www.pogan-cristian.com/vibe-coded-app-security?utm_source=github&utm_medium=repo&utm_campaign=launch-readiness), with an interactive version you can tick through
- [The 10-point printable self-check](https://www.pogan-cristian.com/app-security-checklist?utm_source=github&utm_medium=repo&utm_campaign=launch-readiness)
- [Claude Code leaked keys to GitHub: the first hour](https://www.pogan-cristian.com/claude-code-secrets-leaked-github?utm_source=github&utm_medium=repo&utm_campaign=launch-readiness)
- **Want the failures fixed and the app deployed on infrastructure you own?** [AI-built apps into production](https://www.pogan-cristian.com/ai-built-apps-into-production?utm_source=github&utm_medium=repo&utm_campaign=launch-readiness)
