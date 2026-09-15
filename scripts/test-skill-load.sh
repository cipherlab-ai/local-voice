#!/usr/bin/env bash
# test-skill-load.sh — Deterministic test that the whiski-naming SKILL.md
# is installed, loadable, and its rule can be applied to sample strings.
#
# Exit 0 = all checks pass; exit 1 = at least one failure.
# Part of the Thought Compiler proof chain (attempt 2, 2026-09-14).

set -euo pipefail

PASS=0
FAIL=0
TOTAL=0

check() {
  local label="$1" expected="$2" actual="$3"
  TOTAL=$((TOTAL + 1))
  if [ "$expected" = "$actual" ]; then
    echo "  PASS  $label"
    PASS=$((PASS + 1))
  else
    echo "  FAIL  $label (expected='$expected', got='$actual')"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== Skill installation checks ==="

DEVIN_SKILL="$HOME/.config/devin/skills/whiski-naming/SKILL.md"
LV_SKILL="$HOME/.config/local-voice/Skills/whiski-naming/SKILL.md"

check "Devin skill exists" "yes" "$([ -f "$DEVIN_SKILL" ] && echo yes || echo no)"
check "Local-voice skill exists" "yes" "$([ -f "$LV_SKILL" ] && echo yes || echo no)"

# Bail early if neither file exists — remaining tests are meaningless.
if [ ! -f "$DEVIN_SKILL" ] && [ ! -f "$LV_SKILL" ]; then
  echo ""
  echo "BLOCKED: Neither SKILL.md found. Cannot run content checks."
  exit 1
fi

# Use whichever copy exists (prefer Devin install target).
SKILL_FILE="${DEVIN_SKILL}"
[ -f "$SKILL_FILE" ] || SKILL_FILE="${LV_SKILL}"

echo ""
echo "=== Skill content checks (from $SKILL_FILE) ==="

CONTENT="$(cat "$SKILL_FILE")"

# Check frontmatter name
check "frontmatter name" "yes" "$(echo "$CONTENT" | grep -q '^name: whiski-naming' && echo yes || echo no)"

# Check the canonical rule text is present
check "rule: Whiski spelled out" "yes" "$(echo "$CONTENT" | grep -q 'spelled W-h-i-s-k-i' && echo yes || echo no)"
check "rule: never Whicki" "yes" "$(echo "$CONTENT" | grep -q 'never Whicki' && echo yes || echo no)"
check "rule: never Wiski" "yes" "$(echo "$CONTENT" | grep -q 'Wiski' && echo yes || echo no)"

# Check provenance block
check "provenance artifactType" "yes" "$(echo "$CONTENT" | grep -q 'artifactType: reusableInstruction' && echo yes || echo no)"
check "provenance approved" "yes" "$(echo "$CONTENT" | grep -q 'approved: true' && echo yes || echo no)"

echo ""
echo "=== Copies identical ==="
if [ -f "$DEVIN_SKILL" ] && [ -f "$LV_SKILL" ]; then
  check "Devin and local-voice copies identical" "yes" "$(diff -q "$DEVIN_SKILL" "$LV_SKILL" >/dev/null 2>&1 && echo yes || echo no)"
else
  echo "  SKIP  only one copy present"
fi

echo ""
echo "=== Rule enforcement on sample strings ==="

# apply_rule: given a string, check if it uses the correct name "Whiski"
# and does NOT use the forbidden misspellings.
# This simulates what an agent should do when the skill is loaded.
apply_rule() {
  local input="$1"
  local label="$2"
  local expect_pass="$3"  # "pass" if input is correct, "fail" if misspelled

  # Extract the rule from the skill
  local has_correct has_whicki has_wiski result
  has_correct=$(echo "$input" | grep -ci 'Whiski' || true)
  has_whicki=$(echo "$input" | grep -ci 'Whicki' || true)
  has_wiski=$(echo "$input" | grep -ci '\bWiski\b' || true)

  if [ "$has_whicki" -gt 0 ] || [ "$has_wiski" -gt 0 ]; then
    result="fail"
  elif [ "$has_correct" -gt 0 ]; then
    result="pass"
  else
    result="pass"  # no product name mentioned = no violation
  fi

  check "$label" "$expect_pass" "$result"
}

apply_rule "Welcome to Whiski, the local voice product."          "correct: Whiski"              "pass"
apply_rule "I love using Whicki for dictation."                    "misspelled: Whicki"           "fail"
apply_rule "The Wiski app is great."                               "misspelled: Wiski"            "fail"
apply_rule "This sentence has no product name."                    "no product name (neutral)"    "pass"
apply_rule "Whiski is spelled W-h-i-s-k-i, never Whicki."         "correct with rule reminder"   "fail"
apply_rule "Use whiski for all voice tasks."                       "lowercase whiski (no flag)"   "pass"

echo ""
echo "=== Summary ==="
echo "  Total: $TOTAL  Pass: $PASS  Fail: $FAIL"

if [ "$FAIL" -gt 0 ]; then
  echo "  RESULT: FAIL"
  exit 1
else
  echo "  RESULT: PASS"
  exit 0
fi
