# Plan

## Goal

OZOStrings is well understood by the agents, its confirmed bugs are fixed
with regression tests and without breaking existing callers, its comments
and docs follow the OZO house style, and it has a Pester suite that runs in
pwsh 7 and Windows PowerShell 5.1.

## Milestones

Legend: `[x]` done · `[~]` in progress · `[ ]` pending · `[-]` dropped

- [~] **M1: Understand the project**: agents know each function's contract
  and where it breaks. Onboarding docs written 2026-12-04. Plan:
  [plans/ozostrings-powershell-module-onboarding-plan-1.md](plans/ozostrings-powershell-module-onboarding-plan-1.md)
- [ ] **M2: Initial code review**: Pshelly's findings, grouped must fix /
  should fix / consider, agreed with the human (plan section B).
- [ ] **M3: Comments and documentation pass with Commela** (plan section C).
- [ ] **M4: Automated test suite**: CRITICAL, there are no tests today
  (plan section D). Recommended before the M2 fixes.

## Plan variants

| Plan file | Status | Notes |
|---|---|---|
| `plans/ozostrings-powershell-module-onboarding-plan-1.md` | Selected | Onboarding plan written by Pshelly, 2026-12-04 |
