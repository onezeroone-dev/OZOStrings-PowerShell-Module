# Session log

Newest first. Use 3–6 lines per session.

## 2026-12-19 (README credit: Claude only)

Agents: the consultant, Commela (README edit), Lawra (wording review).
- Acknowledgements in the root README now credits Claude (Anthropic) and Claude Code only,
  not individual agents (the human's decision; wording rules in Orchestrator
  `claude/agents/commela.md`). Contributors below stays the internal record.
- Documentation only; no tests run. Before a release, check the credit's versions
  ("Version N was" versus "and later") still match.

## 2026-12-18 (release v1.5.0, consolidation Phase 4)

- Agents: consultant (merge-release, the human approved the drafts).
- Squash-merged `development` into `main` (PR #6, merge `66baac2`); release v1.5.0: https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.5.0.
- `development` rebuilt from `main`. Next: the human publishes to the Gallery with OZO-Publish-PowerShell 2.0.1, then the consultant verifies (`-VerifyOnly` and the Verified-Upgrade check).

## 2026-12-17 (Contesta: pre-publication re-run of 1.5.0 at `ae1c814`; green and sound)

- Agents: Contesta. Code and tests not edited.
- Official run, unelevated, the documented commands from the repo root: **256 passed, 1 skipped on Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.11** (Pester 6.2.0, Windows 11 10.0.26300), exit 0. The skip is the edition-specific `Get-OZOReverseString` flags and zero-width-joiner test, by design.
- Audit of D12's new tests (`700a2e7`), mutants on a copy outside the repo, each in a fresh pwsh 7 process (the test helper doesn't re-import a changed module within one session), `ConvertTo-OZOExcelLiteral.Tests.ps1` only, unmutated control 50/50: **S1** drop LF, **S2** drop VT, **S3** drop FF, **S4** drop space, **S5** widen the class to `\s`: all killed (S5 by the U+00A0, U+0085, U+2003 and U+3000 "unchanged" rows). Confirms Pshelly's E12-E15.

## 2026-12-17 (1.5.0, leading white space guard)

- Agents: consultant, Pshelly
- D12: `ConvertTo-OZOExcelLiteral` now also guards a leading line feed, vertical tab, form feed and space, the characters real ImportExcel 7.8.10 converted to numbers (probe in both editions; Unicode spaces stay text). Tests first (10 failed on the old code), help, Documentation page, CHANGELOG.
- Pshelly's mutants E12-E15 killed (KNOWLEDGE.md). Suite 256 passed, 1 skipped in pwsh 7.6.11 and 5.1; analyzer 0. Needs Contesta's re-audit before publication.

## 2026-12-15 (1.5.0 development, function consolidation)

- Agents: consultant, Pshelly, PaulBlart, Commela, Contesta
- Added `ConvertTo-OZOExcelLiteral` (from the OZO AD report scripts) for the Orchestrator function consolidation; version 1.5.0 on `development`.
- PaulBlart: character set and StringBuilder approach sufficient for .xlsx; an ImportExcel integration test belongs in the AD scripts (Phase 2).
- Contesta: Green and sound, 242 passed, 1 skipped per edition; her mutants C1-C15 in KNOWLEDGE.md (C9, C10 equivalent).

## 2026-12-08 (release 1.4.0)

- Agents: consultant
- merge-release: PR #5 squash-merged as `9877c71`; release v1.4.0 at https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.4.0. `development` rebuilt from `main`. The human published 1.4.0 to the Gallery with OZO-Publish-PowerShell 2.0.0; the consultant verified it (`-VerifyOnly`: Verified; Verified-Upgrade check: 0 failures). The human checked the README credits and asked for Lawra's review in the next cycle.

## 2026-12-08 (1.4.0 handoff)

- Agents: consultant, Pshelly, Commela, Contesta
- The human answered D6 (D8), then D9 and D10, each on the consultant's recommendation after examples run on 1.3.0 in both editions. Pshelly implemented them (failing tests first), Commela reviewed the docs, Contesta audited (A7 and A25 survived; Pshelly added tests; recheck killed both) and gave the final run: Green and sound, 204 passed, 1 skipped in each edition.
- General pitfalls added to `~/Git/Orchestrator/claude/knowledge/powershell-pitfalls.md`: StringInfo text elements differ between 5.1 and 7; clearing PSModulePath for 5.1 from the agent's PowerShell tool fails (use Bash `env -u PSModulePath`).
- Next: merge-release v1.4.0, then the human publishes.

## 2026-12-08 (1.4.0, D8)

- Agents: Pshelly
- Failing tests first (`b56888f`: 25 failures on 7, 24 on 5.1 against 1.3.0), then D8 items 1-7 in `b9fb18a`; characterisation tests updated, not deleted; the 5.1/7 skips are gone. Manifest 1.4.0, CHANGELOG row, help and Documentation pages updated (Commela to review).
- Suite: 191 passed, 0 skipped, exit 0 in pwsh 7.6.10 and 5.1.26100. PSScriptAnalyzer 1.25.0: 0 findings. Not merged or released; Contesta not yet run.
- D9 (Pshelly): failing tests `8c10180` (6 failures in each edition), then `Get-OZODelimiterSubString` pair case uses `RegexOptions.Singleline` and only-Start uses ordinal `IndexOf`/`Substring`; literal `null` JSON documented and pinned per edition; Reverse flag/ZWJ tests (7 whole, 5.1 split pinned). Suite 199 passed, 1 skipped (the other edition's Reverse pin), exit 0 in both; PSScriptAnalyzer 0.
- After Contesta's audit (Pshelly, tests only): relative-path and `TestDrive:` tests for `Convert-OZOJsonFileToString` (kill A7), a `-WhatIf` message test in a same-edition child process (kills A25), Index Context renamed to "Index contract (D8)". Mutants checked on scratch copies: A7 and A25 killed in both editions. Suite 202 passed, 1 skipped, exit 0 in both; PSScriptAnalyzer 0.
- D10 (Pshelly, tests only): characterisation test that every End before every Start (`"}a{"`, `"x}a{b"`) returns one empty list; passes by design. Mutant (text after the last Start when no pair) killed by both rows in 7 and 5.1 (scratch copy). Suite 204 passed, 1 skipped, exit 0 in both.
- Commela (D10 docs): End-before-Start (empty list) documented in the `Get-OZODelimiterSubString` help description and as a row in its page's results table; no CHANGELOG entry (behaviour unchanged). Suite 204 passed, 1 skipped, exit 0 in both.
- Commela (docs review): `.PARAMETER WhatIf`/`Confirm` added to `Convert-OZOJsonStringToFile` help; its page lists `-Confirm` and `-WhatIf` alphabetically with Parameter sets tables; Notes on every page ordered current notes first, then version history newest first; `Get-OZOReverseString` 5.1 caveat moved to `.NOTES` so help and page descriptions match; stale "one test is skipped in 5.1" removed from README; credits now cover 1.3.0 and 1.4.0. Help and Markdown only; suite 191 passed, 0 skipped, exit 0 in both editions.
## 2026-12-08 (release)

- Agents: consultant
- merge-release: PR #4 squash-merged as `25ff661`; release v1.3.0 at https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.3.0. `development` rebuilt from `main`. Docs rename confirmed on GitHub (only `Get-OZODelimiterSubString.md`). The human then published 1.3.0 to the Gallery with OZO-Publish-PowerShell 2.0.0; the consultant verified it (`-VerifyOnly`: Verified; Verified-Upgrade check: 0 failures).

## 2026-12-08 (night, docs only)

- Agents: consultant
- `Documentation/Verified-Upgrade.md` updated from the shared copy (`~/Git/Orchestrator/claude/knowledge/verified-module-upgrade-public.md`): it now also pins OZO 1.9.0's unsigned `OZO.psd1` (SHA-256 6E8CCD72...663E). OZO 1.9.1, OZOLogger 1.2.1 and OZOAD 1.1.1 were republished fully signed the same night (OZO-Publish-PowerShell's LOG). Docs only; no test run needed. This repo's next merge-release publishes with OZO-Publish-PowerShell 2.0.0.

## 2026-12-08

- Agents: consultant, Pshelly, Commela, Lawra, Contesta
- Pshelly: Pester suite (committed before the fixes; 53/55 failures on
  1.2.1), version 1.3.0 fixing B1-B12, licence notices, UTF-8 manifest.
- Commela: comments, help, Documentation pages and README; Lawra: notices
  pass, credit added. Contesta audited twice; Pshelly closed every gap.
- Final: 163 passed, 1 skipped, exit 0 in pwsh 7 and 5.1. Ready for release.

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
