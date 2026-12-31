# AGENTS.md

## Commit workflow — required for every commit

Every commit in this repository **must** use the
[`commit-progression-changelog-builder`](../.agents/skills/commit-progression-changelog-builder/SKILL.md)
skill:

> `.agents/skills/commit-progression-changelog-builder/SKILL.md`

For each commit:

1. Confirm the files to be committed and the commit message before committing (unless the user explicitly instructed automatic commits).
2. Commit the primary changes with the agreed message.
3. **Prepend the progression entry to `CHANGELOG.md`** (3–4 line Progression Summary plus 3–4 line Keylogger Report noting whether logs exist without exposing secrets).
4. Commit `CHANGELOG.md` **separately** as `docs(changelog): record progression for <hash>`.
5. **Push both commits to `origin`.**

The agent lives at the repository root in `.agents/` (and the keylogger lives in `setup/keylogger/`). The single root `opencode.json` wires it up: `skills` points at `./.agents/skills`, `instructions` loads this file, and `commands.commit` defines `/commit` from `setup/COMMIT_COMMAND.md`.

Keylogger sessions live in `setup/keylogger/Windows/logs/`. The bundled helper is
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
(`--from-git --summary "..." --keylog-comparison "..." --auto-commit --auto-push`, with
`--keylog-dir setup/keylogger/Windows/logs` if needed).

Never force-push. Never commit secrets, `*.log`, or `android/local.properties`.
