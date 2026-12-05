# Status: resume here

Last handoff: 2026-12-04

The project is in **onboarding**. Agents had not worked on it before
2026-12-04. Pshelly read the module, manifest and docs, ran
PSScriptAnalyzer, and probed every function in child sessions. Several bugs
are confirmed, the worst being an **infinite loop** in
`Get-OZODelimiterSubString` when start and end delimiters are the same (one
of its own documented examples), and **silent JSON truncation** in both JSON
functions (see [KNOWLEDGE.md](KNOWLEDGE.md#pitfalls-and-fixes)). The repo
has **no automated tests**. No code or project docs have been changed.

## Blocker

None.

## Next steps

1. Read the onboarding plan,
   [plans/ozostrings-powershell-module-onboarding-plan-1.md](plans/ozostrings-powershell-module-onboarding-plan-1.md),
   and confirm its scope with the human.
2. Do milestone M4 (Pester suite), plan section D, starting with
   characterisation tests for the verified bugs. CRITICAL.
3. Do milestone M2 (initial code review), plan section B; agree the fix
   list with the human first.
4. Do milestone M3 with Commela, plan section C.

## Done but unverified

- Nothing. No code changed.

## Open questions

- The JSON functions truncate anything nested deeper than 2 levels (the
  `ConvertTo-Json` default). Fixing it changes the output for deep JSON
  (from wrong to right). Fix by default, or behind a `-Depth` parameter?
- `Get-OZOIndexSubString` treats `-Index` as 1-based (0 and 1 mean the same
  thing). Is that the intended contract? The docs don't say.
