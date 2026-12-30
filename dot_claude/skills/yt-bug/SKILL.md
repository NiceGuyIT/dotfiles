---
name: yt-bug
description: File a YouTrack bug from a short free-text report in the same turn, even when the cause and the repro are unknown, then STOP (no branch, no code, no PR). Invoke as `/yt-bug <description> [link] [logs or log path] [image path or pasted image]`.
argument-hint: <description> [link] [logs] [image]
---

# /yt-bug: file a bug now, unknowns included

The user's arguments are a raw bug report: a description, plus optionally a link, logs, and an image. "File" means
create the issue and STOP. Do not create a branch, edit code, or open a PR. Do not ask questions before filing.

A bug has no clear path to a fix yet, and finding one may take sessions on several computers. The issue is the handoff
that carries the context. Missing information never blocks filing. A feature or task belongs to `/yt-file`.

The mandatory rules live in `~/.claude/rules/youtrack-workflow.md`, section 6a, and apply in full (no internal names,
ASCII only, no em-dash).

## 1. Sort the arguments

- Description: the report itself. It becomes `## Symptom`.
- Link: goes under `## Related issues` or `## Evidence`. A link to another tracker issue also gets a `yt issue link`
  after creation.
- Logs: inline text or a file path. Read the file. Put the relevant lines in a fenced block under `## Evidence`,
  sanitized per `no-internal-names.md` (replace hostnames, IPs, people and tenants with roles or reserved
  placeholders; keep the message text).
- Image: a pasted image or a path. Attach it after creation with `yt issue attachment add` (confirm syntax with
  `yt issue attachment add --help`). A pasted image with no file on disk cannot be attached: say so, describe it in
  the body, and ask for a path after filing. Never skip it silently. If `yt` cannot attach, that is a tooling gap, not a
  reason to hit the REST API (`tooling-gap-discipline.md`).

## 2. Search first

Run `yt issue search "project: <KEY> <keywords>"` with two or three distinct keywords from the report, and read the
nearest matches. If an open issue already covers the symptom, report its key and file nothing. Name the nearest
unrelated matches in the body under `## Related issues`.

## 3. Pick the project

Infer the key from the current repo (CLAUDE.md, recent commit trailers, branch names). Confirm it with
`yt project list`. If it cannot be inferred, ask in plain prose. Never guess a key.

## 4. Draft the body

Use this shape. Write "unknown" where a fact is unknown. Ground every claim in a file, command or log read this turn.

- `## Symptom`: what the user sees, in their words.
- `## Environment`: version, build, platform, as far as known.
- `## Reproduction`: the known steps. "Unknown" where unknown.
- `## Evidence`: sanitized logs, the screenshot, attached.
- `## Hypotheses`: each one labelled unverified, with the code location it points at.
- `## Unknowns`: each missing fact and how to collect it.
- `## Related issues`: tracker keys read this turn.

## 5. File

1. Write the body to a temp file and pass `--description-file`.
2. Confirm the field names with `yt project fields`, then create:
   `yt issue create --project <KEY> --type Bug --summary "<summary>" --description-file <path>`
   Leave `AI Agent` and `Estimation` unset: the cause is unknown, so the issue is not workable or sizeable yet. File it
   top-level with no parent.
3. Attach the image, add any link, then re-read the issue with `yt issue inspect` this turn.

## 6. Report and follow up

One short block: issue key and URL, what was attached, and `Resume anywhere: yt issue inspect <KEY>`. State that
`AI Agent` is unset because the cause is not located.

Then ask the follow-up questions in plain prose (no `AskUserQuestion` preview field): the repro steps, the logs, the
build. Record each answer the user gives with `yt issue comment <KEY>`.
