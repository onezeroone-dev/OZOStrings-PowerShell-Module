# Status: resume here

Last handoff: 2026-12-08

**Released: v1.3.0** (2026-12-08, merge `25ff661`,
https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/releases/tag/v1.3.0).
On the PowerShell Gallery, fully signed (the human published it with
OZO-Publish-PowerShell 2.0.0). Verified 2026-12-08 by the consultant: the
tool's `-VerifyOnly` (package matches the tag, every code file signed) and
the independent Verified-Upgrade check (`.psd1` and `.psm1` signed by
Sectigo `19427FB7...529D`, timestamped; 0 failures).

OZOStrings **1.3.0** history: Pshelly built a
Pester suite (committed before any fix), then fixed the verified bugs B1-B12
(infinite loop with identical delimiters, undefined variables, regex
delimiters, `[Char]` widened to `[String]`, JSON truncation and arrays,
pipeline input, bracketed paths) under the consultant's broken-to-correct
rule (D3-D5, D7). Behaviour that changes output for input that works today
is held for the human (D6). Commela did the comments, help, Documentation
pages and README; Lawra passed the notices; Contesta's verdict is **Green
and sound** (her mutants are in [KNOWLEDGE.md](KNOWLEDGE.md)). Final run:
163 passed, 1 skipped (the other edition's characterisation test), exit 0,
in pwsh 7.6.10 and Windows PowerShell 5.1.26100.

Test command (repo root): `pwsh -NoProfile -File .\Tests\Invoke-UnitTests.ps1`
and `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\Invoke-UnitTests.ps1`.

**After this handoff (2026-12-08):** Commela added
`Documentation/Verified-Upgrade.md` and replaced the CHANGELOG's unsafe
upgrade steps with a pointer to it (PaulBlart's finding M2; procedure by
Pshelly, reviewed by PaulBlart). Docs only; the unit suite still passes in
both editions (Commela's run), so Contesta's verdict above stands.

**1.4.0 on `development` (2026-12-08):** Pshelly implemented D8 and D9,
each with a test; Commela reviewed the help and docs. Contesta's official
audit at `968b9fe`: **Green and sound**. 199 passed, 1 skipped (the other
edition's flag/zero-width-joiner test), exit 0, in pwsh 7.6.10 and Windows
PowerShell 5.1.26100.9818 (Pester 6.2.0); PSScriptAnalyzer 0 findings.
24 of 26 mutants killed (some in one edition only, as expected); see
[KNOWLEDGE.md](KNOWLEDGE.md). One gap: no test reads a relative or PSDrive
path in `Convert-OZOJsonFileToString` (mutant A7 survived).

## Blocker

None.

## Next steps

1. **Pshelly (recommended before merge):** add the relative and
   `TestDrive:\` path test for `Convert-OZOJsonFileToString` (kills A7).
2. **Ask the human:** "OK to run merge-release for OZOStrings v1.4.0?"

## Done but unverified

- Linux and macOS: the manifest declares Core, but the suite has only run
  on Windows (D5).

## Open questions

- The D6 and D7 questions are settled by D8 and D9 ([DECISIONS.md](DECISIONS.md)).
- New (Contesta, 2026-12-08, for the human via Pshelly):
  `Get-OZODelimiterSubString` with both delimiters, when both are found but
  every End comes before every Start (`"}a{"`, `"x}a{b"`), returns an empty
  list. That's undocumented and untested, and differs from the only-Start
  and only-End rules. Keep and document, or change?
