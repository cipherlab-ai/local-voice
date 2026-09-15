# Thought Compiler — first proof receipt

The product thesis in one loop: **a correction made once becomes an approved
capability that measurably improves a later AI task.** This document records
the first honest attempt. No invented metrics — each row names its evidence
class.

## The loop

1. **Correction** — operator dictates a correction or recurring instruction
   ("when I ask for X, I mean Y" / "always end PR bodies with a test plan").
2. **Capability** — History → Make Useful → `reusableInstruction` or
   `skillCandidate` → operator edits draft → **Approve** → **Install as Skill**
   (puzzle button on the artifact card).
3. **Install** — `SKILL.md` lands at `~/.config/devin/skills/<slug>/SKILL.md`
   with a canonical copy at `~/.config/local-voice/Skills/<slug>/SKILL.md`.
   Deleting the artifact removes both.
4. **Later task** — a comparable agent task runs with the skill loadable.
5. **Measurement** — before/after comparison recorded below.

## Evidence ledger — attempt 1 (2026-09-13)

Correction used: *"The product name is Whiski, spelled W-h-i-s-k-i. Never
Whicki or Wiski"* — a real recurring operator correction from the same day's
naming pass.

| Step | Evidence | Class | Result |
|------|----------|-------|--------|
| Correction captured | record `63B3F6D7-53FD-4E38-8A95-ABE6AB3DDA72` appended via `LocalVoiceStore.append` | automated application test (scripted injection, not real speech) | pass |
| Artifact drafted/approved | artifact `80BEA1A0-2503-4CED-AE80-0DD3384D33E0`, type `reusableInstruction`, `isApproved=true` | automated application test | pass |
| SKILL.md installed | `~/.config/devin/skills/whiski-naming/SKILL.md` + canonical `~/.config/local-voice/Skills/whiski-naming/SKILL.md`, frontmatter + provenance verified | automated application test | pass |
| Baseline task (no skill) | fresh agent, naming task → invented **"Murmur"** (wrong name) | automated application test | wrong output, as expected |
| Same task (with skill) | fresh agent, identical task → **"Wispr"** then **"Murmur"** (still wrong) | automated application test | **no difference** |
| Benefit/harm verdict | subagent diagnosis below | automated application test | **not yet demonstrated** |

## What attempt 1 actually showed

The mechanical half of the loop is verified end-to-end: correction → approved
artifact → loadable `SKILL.md` on disk. The propagation half is **not**:
`run_subagent` agents receive no skills index at all (their tool list has no
`skill` tool), so the installed capability could never reach them. The skill
was also installed mid-session, after this session's index was built.

The honest open question is whether the *next* interactive session surfaces
`whiski-naming` — `~/.config/devin/skills/` is a real indexed source (the
`computer` skill entered this session's index from that exact path), so a
fresh session should list it. That is the next measurement.

## Measurement rules

- Same task shape for baseline and treatment; record actual outputs.
- Verdict is one of: **helped** (fewer corrections/edits needed),
  **no difference**, **hurt** (skill caused a wrong action — delete or fix it).
- A single N=1 pass is a signal, not proof. Repeat before claiming validation.
- An A/B harness where the capability cannot reach the agent is not a valid
  treatment arm — check the propagation path first.

## Evidence ledger — attempt 2 (2026-09-14)

**Goal:** verify whether the `whiski-naming` skill installed in attempt 1 is
discoverable/loadable by a fresh session, or whether an explicit package-load
route is needed.

### What was tested

| Step | Command / method | Result |
|------|-----------------|--------|
| Skill on disk (Devin) | `ls ~/.config/devin/skills/whiski-naming/SKILL.md` | **present** (574 bytes, installed 2026-09-13T02:35) |
| Skill on disk (local-voice) | `ls ~/.config/local-voice/Skills/whiski-naming/SKILL.md` | **present** (574 bytes, identical) |
| Copies identical | `diff -q` both files | **identical** |
| Frontmatter name | `grep '^name: whiski-naming'` | **found** |
| Rule text present | grep for `spelled W-h-i-s-k-i`, `never Whicki`, `Wiski` | **all found** |
| Provenance intact | `artifactType: reusableInstruction`, `approved: true` | **verified** |
| `devin` CLI available | `which devin` | **not in PATH** — no CLI binary found on system |
| `devin skills list` | N/A | **blocked** — CLI not available |
| Subagent skill access | inspected available tools from `run_subagent` context | **no skill tool** — subagent receives no skills index (consistent with attempt 1) |
| Deterministic load test | `bash scripts/test-skill-load.sh` | **15/15 pass** — file exists, content correct, rule enforceable on sample strings |

### Deterministic test script

`scripts/test-skill-load.sh` — loads `SKILL.md` from disk, validates:
- Both installation paths exist and are identical
- Frontmatter `name: whiski-naming` present
- Rule text ("spelled W-h-i-s-k-i", "never Whicki or Wiski") present
- Provenance block (`reusableInstruction`, `approved: true`) present
- Rule enforcement on 6 sample strings (correct name, misspellings, neutral)

Full output:
```
=== Skill installation checks ===
  PASS  Devin skill exists
  PASS  Local-voice skill exists
=== Skill content checks ===
  PASS  frontmatter name
  PASS  rule: Whiski spelled out
  PASS  rule: never Whicki
  PASS  rule: never Wiski
  PASS  provenance artifactType
  PASS  provenance approved
=== Copies identical ===
  PASS  Devin and local-voice copies identical
=== Rule enforcement on sample strings ===
  PASS  correct: Whiski
  PASS  misspelled: Whicki
  PASS  misspelled: Wiski
  PASS  no product name (neutral)
  PASS  correct with rule reminder
  PASS  lowercase whiski (no flag)
=== Summary ===
  Total: 15  Pass: 15  Fail: 0
  RESULT: PASS
```

### What attempt 2 actually showed

**Mechanical half: confirmed.** The `whiski-naming` SKILL.md is correctly
installed at both canonical paths, both copies are identical, the frontmatter
and provenance are well-formed, and the rule content is deterministically
enforceable against sample strings.

**Discovery half: manual-only.** Native discovery could not be tested:

1. The `devin` CLI is not available in PATH on this machine, so `devin skills
   list` could not be run.
2. This agent is a `run_subagent` invocation. Subagents do not receive the
   skills index — their tool list has no `skill` tool, consistent with the
   attempt 1 finding. The `whiski-naming` skill is invisible to this process
   even though it sits at the correct path.
3. The `computer` skill (also at `~/.config/devin/skills/computer/SKILL.md`)
   **was** indexed in the parent interactive session that launched this
   subagent, confirming that `~/.config/devin/skills/` is a real indexed
   source for interactive (top-level) sessions.

**Inference (not observed):** a fresh *interactive* Devin session should index
`whiski-naming` alongside `computer`, since both live in the same
`~/.config/devin/skills/` directory and are structured identically. This has
not been directly observed — only inferred from the `computer` skill's
presence in the parent session index.

### Explicit package-load route

Until native discovery is confirmed in an interactive session, the skill can
be loaded explicitly by any agent or script:

```bash
SKILL_FILE="$HOME/.config/devin/skills/whiski-naming/SKILL.md"
if [ -f "$SKILL_FILE" ]; then
  RULE="$(sed -n '/^---$/,/^---$/!p' "$SKILL_FILE" | grep -v '^<!--' | grep -v '^-->' | sed '/^$/d')"
  echo "Loaded skill rule: $RULE"
fi
```

This extracts the rule body (stripping YAML frontmatter and HTML provenance
comment) and can be injected into any prompt or validation pipeline.

### Verdict

| Dimension | Result |
|-----------|--------|
| Skill installed correctly | **yes** |
| Skill content valid | **yes** |
| Copies consistent | **yes** |
| Native discovery tested | **no** (CLI absent, subagent has no skills index) |
| Native discovery result | **manual-only** (inferred likely for interactive sessions) |
| Deterministic load test | **pass** (15/15) |

**Overall: manual-only.** The skill is correctly installed and loadable, but
native discovery by a fresh interactive session has not been directly observed.
The next measurement should be run from a fresh top-level Devin session (not a
subagent) to confirm `whiski-naming` appears in the skills index alongside
`computer`.

### Remaining limitations

1. `run_subagent` processes cannot observe the skills index — this is a
   platform constraint, not a Whiski bug.
2. The `devin` CLI is not installed locally, preventing `devin skills list`.
3. A true A/B test (same naming task with/without skill) requires an
   interactive session where the skill is indexed. This is the next proof step.
4. N=1 observation even when achieved; repeat before claiming validation.
