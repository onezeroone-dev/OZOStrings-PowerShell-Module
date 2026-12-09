# Status: resume here

Last handoff: 2026-12-08

**1.4.0 is ready for merge-release on `development`.** It implements the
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

None. The human asked (2026-12-08) for merge-release to follow this
handoff once Contesta's results were good; they approve the drafts.

## Next steps

1. **merge-release v1.4.0** (the `merge-release` skill): draft the squash
   message and release notes from the CHANGELOG 1.4.0 row and D8-D10,
   get the human's approval, merge, release, rebuild `development`. The
   CHANGELOG is dated 2026-Dec-08; correct it if the release is later.
2. **The human:** sign and publish 1.4.0 with OZO-Publish-PowerShell 2.0.0
   (its config already says OZOStrings 1.4.0). Then verify as for 1.3.0:
   `powershell.exe -NoProfile -File .\ozo-publish-powershell.ps1 -Name
   OZOStrings -VerifyOnly` in that repo, plus the Verified-Upgrade steps
   1-3 (`Documentation/Verified-Upgrade.md`) on a fresh `Save-Module`.
3. Optional, Lawra: a light look at the README credits, which now cover
   1.3.0 and 1.4.0 under one agent list (no licence changes in 1.4.0).

## Done but unverified

- Linux and macOS: the manifest declares Core, but the suite has only run
  on Windows (D5).
- `Convert-OZOJsonFileToString` with a non-filesystem provider path (such
  as `Variable:`) no longer reads through that provider in 1.4.0 (Pshelly,
  inferred, untested; not a supported use).

## Open questions

None. D6, D7 and Contesta's End-before-Start question are settled by D8-D10.
