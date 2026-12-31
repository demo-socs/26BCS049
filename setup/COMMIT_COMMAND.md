Use the `commit-progression-changelog-builder` skill (`.agents/skills/commit-progression-changelog-builder/SKILL.md`) for this commit.

Follow it exactly:

1. Confirm the staged files and commit message with the user before committing.
2. Commit the primary files (do not commit secrets, `*.log`, or `android/local.properties`).
3. Prepend the progression entry, including a 2-3 line Progression Summary and a 2-3 line Keylogger Report, to `CHANGELOG.md`.
4. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
5. Push both commits to `origin`.
