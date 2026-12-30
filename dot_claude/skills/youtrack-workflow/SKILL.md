---
name: youtrack-workflow
description: Body shape and drafting workflow for a YouTrack issue. Use before `yt issue create` or `yt issue update` with new acceptance criteria, or when wording acceptance criteria. The mandatory checklist lives in rules/youtrack-workflow.md.
---

# YouTrack issue-drafting workflow

Companion to `~/.claude/rules/youtrack-workflow.md`, which holds the MANDATORY checklist. This file covers drafting
quality only.

## Issue body conventions

A feature or task issue is a pure implementation spec. An AI agent or a human must be able to implement it end to end
without clarification. No "Open questions" section, no "TBD". Every decision the implementation needs is resolved
BEFORE filing, because an incomplete feature issue would sit in the backlog unworked.

A bug whose cause is not located is different: it is filed at once with `## Unknowns` and the shape in
`rules/youtrack-workflow.md` section 6a (`/yt-bug`). The sections below do not apply to it until the cause is located
and the body is rewritten to this spec shape.

Workflow for a feature or task:

1. Draft the body in conversation context.
2. List every decision the implementation needs: class names, threshold directions, library choices, file layouts, AC
   numbers, naming, taxonomy splits.
3. Ask the user about each open decision in plain prose, with a recommended option (never the `AskUserQuestion`
   `preview` field). Wait for the reply.
4. Fold the answers into the sections below. Cite a non-obvious choice inline ("class is named `form-scan` per the
   taxonomy choice made when filing").
5. File with `yt issue create` (MCP fallback: `mcp__youtrack__create_issue`).

Required body shape:

- `## Background`: what exists now, grounded in file paths, function names, table names.
- `## Goal`
- `## Proposed approach`
- `## Alternatives considered`
- `## Acceptance criteria`: checkbox list.

File-set AC: name the files the diff is expected to touch, then word the criterion as "`git diff --stat` shows only
these files, plus any file that must change to keep the build and tests green (a caller or test asserting a changed
signature, or a doc, lockfile, generated file or fixture the change makes stale), each named and justified in the PR
body". A strict "only these files" wording fails a PR for a necessary ripple edit; the PR-body justification still
blocks real scope creep.

Build AC: never require a local image build, full release build or container launch. Word it as "the CI build job
passes on the PR". The runner does not run `./build.nu`, `docker build` or `cargo build --release`.

Ground every claim in the codebase. Invented file paths get caught at code-read time.

A decision that can only be made during implementation (a threshold that falls out of running real fixtures) is an
explicit assumption inside `## Proposed approach`, never an "Open questions" section. Example:
`Assume panel_density_min = 0.05; revise if validation shows otherwise.`

## Gotchas

- Setting a field the project does not define fails. Run `yt project fields` first and pass only the fields it lists.
  Some projects have no `Type` field.
