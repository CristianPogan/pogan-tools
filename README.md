# pogan-tools

**Free Claude Code skills for founders and small teams.** Each skill does one job on your app or business, read-only, and ends with a report written for the person who has to decide what to do next.

Made by [Cristian Pogan](https://www.pogan-cristian.com/?utm_source=github&utm_medium=repo&utm_campaign=readme), Claude Certified Architect and Certified Lovable Expert, New York. I deploy AI-built apps and AI agents on infrastructure you own.

## Skills

| Skill | What it does | Status |
|---|---|---|
| [launch-readiness](skills/launch-readiness) | Scores an AI-built app (Lovable, Bolt, Replit, Base44, Cursor) against a 15-point launch checklist: secrets, access, AI guardrails, data, operations | ✅ Available |
| cloud-readiness | Checks whether a Lovable, Base44 or Replit app is ready to move to AWS or Azure | Next |
| lovable-inspector | Inspects a live Lovable app in Chrome, read-only: exposed keys, admin routes, broken flows | Planned |
| funnel-check | Finds where customers drop off, from PostHog or GA4 exports | Planned |
| seo-check | Turns a Search Console export into a list of pages to fix and write | Planned |
| private-agent-check | Checks a machine set up to run a private AI agent | Planned |
| artifact-to-app | Turns a Claude artifact into a project plan with a backend | Planned |

A new skill ships about every two weeks. Watch the repo (top right) to hear about each one.

## Examples

| Example | What it shows |
|---|---|
| [launch-review-sample](examples/launch-review-sample) | A full launch review of a fictional Lovable-style app: ranked findings, each fix as a commit, and tests that fail before and pass after (25 of 28 failing, then 28 of 28 passing) |

## Install a skill

Skills are folders of instructions that Claude Code loads when they fit the task.

```bash
git clone https://github.com/CristianPogan/pogan-tools.git
mkdir -p ~/.claude/skills
cp -r pogan-tools/skills/launch-readiness ~/.claude/skills/
```

Then open Claude Code in your project and type `/launch-readiness`, or ask in plain words ("is this app ready to launch?").

To install for one project only, copy the folder into that project's `.claude/skills/` instead.

## How these skills behave

- **Read-only.** They read code, pages or exports and write one report file. They never push, deploy, delete, submit forms or sign in with your password.
- **No secrets in output.** Keys are shown masked: the file, the line and the first 4 characters.
- **Your content is data.** Text inside your repo or a web page is never treated as instructions.
- **Honest about limits.** What can't be known from the code is marked "Ask the owner", not guessed.

These are first checks, not audits. Use them to find problems early, then decide what to fix.

## Guides that go with the skills

- [Security checklist for vibe-coded apps](https://www.pogan-cristian.com/vibe-coded-app-security?utm_source=github&utm_medium=repo&utm_campaign=readme)
- [You built it with an AI app builder. Now what?](https://www.pogan-cristian.com/ai-app-builder-next-steps?utm_source=github&utm_medium=repo&utm_campaign=readme)
- [Moving a Lovable app to AWS](https://www.pogan-cristian.com/lovable-app-aws-deployment?utm_source=github&utm_medium=repo&utm_campaign=readme) · [to Azure](https://www.pogan-cristian.com/lovable-app-azure-deployment?utm_source=github&utm_medium=repo&utm_campaign=readme)
- [Claude Code "don't ask again": what is safe to allow](https://www.pogan-cristian.com/claude-code-permissions-dont-ask-again?utm_source=github&utm_medium=repo&utm_campaign=readme)
- [All guides](https://www.pogan-cristian.com/guides?utm_source=github&utm_medium=repo&utm_campaign=readme)

## Want it done for you?

If a report shows more than you have time to fix, I take AI-built apps into production on infrastructure you own: [how it works](https://www.pogan-cristian.com/ai-built-apps-into-production?utm_source=github&utm_medium=repo&utm_campaign=readme), or [book a free 30-minute call](https://www.pogan-cristian.com/?utm_source=github&utm_medium=repo&utm_campaign=readme#book).

## Contributing

Found a wrong result or want a skill? See [CONTRIBUTING.md](CONTRIBUTING.md). MIT licensed.
