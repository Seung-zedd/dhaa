# Session Handoff — Resume Block

Ported 2026-10-11 from the PillWriter app repo's
`.claude/rules/local/session-handoff.md`, which was itself ported 2026-09-02
from the moai-adk v3.1.2 session-handoff doctrine.
Slim adaptation — the v3 zone registry, output-style render surface, and
`handoff.yaml` auto-inject flow are NOT ported. Git is authoritative for repository state.
The block is a minimal bootstrap instruction for the next session, not a
Handoff summary. Keep history, rationale, verification evidence and original
approvals in their existing authoritative records; reference them as needed.

This file lives in `.claude/rules/local/` on purpose: `.claude/rules/moai/` is
a managed path that `moai update` replaces (see the `moai update` warning in
`development_pipeline_guideline.md`).

## When

On the session-end routine (the user says "세션을 마무리할게", "오늘은 여기까지",
asks for a "재개블록", or equivalent), emit a paste-ready resume message in a
fenced text block.

## Authority

The block neither grants execution permission nor proves that an existing
approval is valid. Before acting, check the original Founder approval, its
scope and conditions against current state and required controls. If uncertain,
pause the affected action. Preserve security, data-transfer and Git boundaries.

## Format (cut-line bounded)

```text
✂──── 여기부터 복사 ────✂

<SPEC-ID or task> <phase> 진입.
참조: <existing Handoff or authoritative record>
경계: <essential security and approval limits>

전제 조건:
1) <verifiable check> → <expected outcome>   (max 4)

실행:
<single work-starting command or first action>

후속:
<exactly one queued next action; omit block if nothing queued>

✂──── 여기까지 복사 ────✂
```

- Render labels and phase verbs in `conversation_language`; preserve literal
  SPEC IDs, paths and commands. Never add model or harness effort directives.
- Omit `applied lessons` and `source_session_id` by default; include only if
  needed, available and safe to share.
- Use at most four independently verifiable checks with expected results,
  exactly one actionable start and at most one follow-up (omit if none).
- Before emitting, check the rendered block's structure and count lines from
  the first cut line through the last, including both and all blank lines.
  Use existing tools when available. Default maximum: 20 lines. Trim optional
  context first; exceed the limit only to preserve essential security
  information or approval boundaries.

## Proactive trigger — context threshold

Also emit the block WITHOUT waiting for the session-end phrase when the
`ccstatusline` gauge reaches the compaction threshold defined in
`development_pipeline_guideline.md` Section 3, BEFORE running `/clear` or
`/compact`.

When in doubt, hand off early: a wide window is a reason to fold sooner and keep
cache headroom, not to run to the ceiling.

## Persistence (fail-open) [HARD]

After emitting, optionally `moai handoff save` (record:
`.moai/state/handoff/pending.json`). If the CLI is absent or exits non-zero,
emit the block unchanged and move on — the save never gates the handoff.
Without `handoff.mode: auto` in project config the record is inert; paste is
the activation path.

## Output order

fenced block → memory/save note (one line) → one-sentence next-session summary.
