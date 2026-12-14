# Specification First (MANDATORY, every repo with docs/specification.md or docs/standards.md)

A requirement is a human decision made BEFORE code. The agent never decides one, never writes one unasked, and never
implements one that is not yet on `main`. Normative source: `common` `docs/specification.md` section 11.5
(SPEC-11.10 to SPEC-11.30) and `docs/standards.md` section 10 (STD-10). This file is the agent-side form.

## The order (no deviation; a step never starts before the previous one is complete)

1. The requirement is written on the `specification` branch, by a person or by me when their current message asks.
2. `main` is merged into `specification` (a merge commit), by a person or by me when their current message asks.
3. The PR from `specification` is opened (by the person, or by me in their interactive session when their current
   message asks), then a person merges it to `main` with a merge commit. The PR carries the Forgejo label
   `specification` and a title starting `SPEC: ` (or `STD: ` when only `docs/standards.md` changes).
4. The implementing issue is filed, naming the `SPEC-` / `STD-` ids it implements. Every id is already on `origin/main`.
5. The issue is queued (`AI Agent = Queued`).
6. The change is made on a different branch and cites the ids.

The merge in step 3 is human only. Everything I do on `specification` stops at opening the PR. The claude-run runner
and the `AI Agent` lifecycle never perform any step.

## What the agent does

- Never edit `docs/specification.md` or `docs/standards.md`, create or push `specification`, open or label a PR from it,
  or file an issue or PR tagged `specification` or titled `SPEC:` / `STD:`, except as the next bullets allow. Never
  merge a PR from it.
- Writing the requirement: only when the user's current message asks me to. I edit only on the branch the user names and
  write only the requirement they asked for.
- Submitting it: when the user's current message asks me to ("commit it and open the PR", "submit the spec PR"), in
  their interactive session and with their `fj` credentials, I may commit on `specification`, merge `main` into it with
  a merge commit, push it with an ordinary push, and open the PR. Without that request I leave the edit uncommitted and
  stop. Write the title and body from the diff (`SPEC: ` when `docs/specification.md` changes, including both; `STD: `
  when only `docs/standards.md`), list every `SPEC-` / `STD-` id the PR adds, changes or removes, and apply the
  `specification` label. If a PR from `specification` is already open, the push updates it; update its title and body
  to match. Never rebase or force-push the branch, and never merge the PR. Everything stops at opening the PR.
  Normative: `common` SPEC-11.29, STD-10.10.
- Before any code change or issue filing: `git fetch origin`, then find the id on `origin/main` in the document. No id,
  or the id is only on a branch, a PR or in my head -> STOP. Tell the user the missing decision in plain prose. Do not
  draft the requirement, do not file an implementing issue, do not start the code.
- A gap in the spec, a spec that is wrong, or code that contradicts the spec is NOT an orphan note. `youtrack-workflow.md`
  section 3 does not apply to it. Report it to the user and file nothing; the user takes it to step 1. The same goes for
  a stale statement in a spec document found mid-change: do not fix it, do not file it.
- A queued or in-progress issue naming an id that is not on `origin/main`: do not work it. Tell the user which ids are
  missing. Do not edit the tracker unless asked.
- A repo that has not created its `specification` branch yet: the same rules hold. A spec document changes only when
  the user's current message asks for it, never as part of implementing something.
- `documentation-currency.md` does not extend to these two documents: a change never updates them to match itself.

**Why:** an agent wrote the requirement and the code together, and the spec only described the code. A CI throttle
reached production with no decision behind it, and an issue was filed to implement a requirement that was not yet merged.
