# Session log

Newest first. Use 3–6 lines per session.

## 2026-12-04

- Agents: consultant, Pshelly
- Onboarding: Pshelly read the module and docs, ran PSScriptAnalyzer (5
  warnings, missing `Process` blocks), and probed every function in pwsh 7
  and 5.1: infinite loop with identical delimiters, End-only splitting on
  whitespace, unescaped regex, negative Substring, JSON truncated at depth
  2, pipeline keeps only the last item. No tests exist.
- Created `agents-documentation/` and the onboarding plan; added the agent
  documentation pointer to the repo-root `CLAUDE.md`. No code or project
  docs changed.
