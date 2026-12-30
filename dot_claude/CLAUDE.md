# Personal Claude Code configuration

Rules live in `~/.claude/rules/` and are auto-discovered (no import needed). Edit those files, not this index. Each
file states its own scope and rationale.

Issue requests split three ways (`youtrack-workflow.md` section 6a):

- "Find", "continue" or "pick up" an issue, or "there should be an issue": SEARCH and read it. Never file.
- `/yt-bug`: file a bug now, unknowns included. Plain "file a bug" does the same.
- `/yt-file`: file a feature or task, complete, after every decision is answered.

- `response-style.md`
- `user-preferences.md`
- `testing.md` (MANDATORY)
- `verify-source-of-truth.md` (MANDATORY, no exceptions)
- `error-visibility.md` (MANDATORY, includes no-masking)
- `completeness-invariant-sweep.md` (MANDATORY)
- `no-internal-names.md` (MANDATORY)
- `documentation-currency.md` (MANDATORY, includes plans-roadmap)
- `spec-first.md` (MANDATORY, requirements are human decisions made before code)
- `youtrack-workflow.md` (MANDATORY compliance gate; drafting reference in the `youtrack-workflow` skill)
- `git-workflow.md` (Forgejo detail in the `forgejo-pr-workflow` skill)
- `tooling-gap-discipline.md`
- `troubleshooting.md`
- `large-writes.md` (MANDATORY)
- `nushell.md` (scoped to `**/*.nu`)
- `docker-naming.md` (scoped to Compose files)
