# Status: resume here

Last handoff: 2026-12-08

**Released: v1.5.0** (2026-12-18, PR #6, merge `66baac2`, https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.5.0),
consolidation Phase 4. **On the PowerShell Gallery, fully signed** (the human
published it with OZO-Publish-PowerShell 2.0.1). Verified 2026-12-18 by the
consultant: the tool's `-VerifyOnly` (Verified) and the independent
Verified-Upgrade check on a fresh `Save-Module` (every `.psd1`/`.psm1` signed
by Sectigo `19427FB7...529D`; every row Pass).
The notes below on v1.4.0 are history.

**Released: v1.4.0** (2026-12-08, merge `9877c71`,
https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.4.0).
On the PowerShell Gallery, fully signed (the human published it with
OZO-Publish-PowerShell 2.0.0). Verified 2026-12-08 by the consultant: the
tool's `-VerifyOnly` (Verified) and the independent Verified-Upgrade check
(`.psd1` and `.psm1` signed by Sectigo `19427FB7...529D`, timestamped; 0
failures).

1.4.0 history: it implements the
human's answers to the D6 behaviour questions (D8), two follow-ups (D9) and
keeps End-before-Start (D10); see [DECISIONS.md](DECISIONS.md). Pshelly
wrote each change with a test that failed on 1.3.0; Commela reviewed the
help, Documentation pages, CHANGELOG 1.4.0 row and README credits.
Contesta's final official run: **Green and sound**, 204 passed, 1 skipped
(the other edition's flag/zero-width-joiner test), exit 0, in pwsh 7.6.10
and Windows PowerShell 5.1.26100.9818 (Pester 6.2.0); PSScriptAnalyzer 0
findings; all 27 mutants killed (A1-A26, D10a; some in one edition only, as
expected). Mutant IDs are in [KNOWLEDGE.md](KNOWLEDGE.md).

**Released before this:** v1.3.0 (2026-12-08), on GitHub and on the
PowerShell Gallery, fully signed and verified by the consultant (the tool's
`-VerifyOnly` and the independent Verified-Upgrade check).

Test commands (repo root): `pwsh -NoProfile -File '.\Tests\Invoke-UnitTests.ps1'`;
for 5.1 from an agent's Bash tool, `env -u PSModulePath powershell.exe
-NoProfile -ExecutionPolicy Bypass -File '.\Tests\Invoke-UnitTests.ps1'`
(the `cmd /c "set "PSModulePath=" ..."` form fails from the agent's
PowerShell tool; see `~/Git/Orchestrator/claude/knowledge/powershell-pitfalls.md`).

## Blocker

None.

## Next steps

**1.5.0 cycle open on `development` (2026-12-15):** `ConvertTo-OZOExcelLiteral`, part of the Orchestrator function consolidation (`~/Git/Orchestrator/claude/plans/orchestrator-function-consolidation-plan-1.md`). Pshelly wrote it, PaulBlart found the character set sufficient, Commela wrote the docs, Contesta: Green and sound, 242 passed, 1 skipped in each of pwsh 7.6.11 and 5.1, analyzer 0, mutants E1-E11 and C1-C15 killed (C9, C10 equivalent). Waits for the publication party (the human publishes). **2026-12-17, D12:** the guard now also covers a leading line feed, vertical tab, form feed and space (Pshelly; 256 passed, 1 skipped in each edition; mutants E12-E15 killed). This is a module change after Contesta's audit, so **Contesta re-audits before publication**, and Commela checks the new help and Documentation wording. Earlier note for the next cycle:

1. **Lawra, at the start of the next development cycle:** a light review
   of the README Acknowledgements, which now credit 1.3.0 and 1.4.0 under
   one agent list. The human checked them on 2026-12-08 and found them
   correct, and asked for Lawra's look to come with the next cycle.

## Done but unverified

- Linux and macOS: the manifest declares Core, but the suite has only run
  on Windows (D5).
- `Convert-OZOJsonFileToString` with a non-filesystem provider path (such
  as `Variable:`) no longer reads through that provider in 1.4.0 (Pshelly,
  inferred, untested; not a supported use).

## Open questions

None. D6, D7 and Contesta's End-before-Start question are settled by D8-D10.
