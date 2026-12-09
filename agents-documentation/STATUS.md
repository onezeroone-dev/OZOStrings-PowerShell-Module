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

## Blocker

None.

## Next steps

1. **1.4.0:** implement the human's answers to D6 ([DECISIONS.md](DECISIONS.md) D8):
   Pshelly, each change with a test (the characterisation tests that pin
   1.3.0's behaviour are updated, not deleted); then Contesta.

## Done but unverified

- Linux and macOS: the manifest declares Core, but the suite has only run
  on Windows (D5).

## Open questions (D6 and D7)

- `Get-OZOIndexSubString`: `-Index` is 1-based and 0 means 1; past the end
  returns nothing; `-Index` equal to the length returns the last character
  whatever `-Length` is; negative `-Index` or `-Length` throws. Intended?
- `Convert-OZOJsonFileToString` on 5.1 reads BOM-less UTF-8 as ANSI.
  Fixing it changes how ANSI files read on 5.1. Change, or document only?
- `Get-OZODelimiterSubString` with both delimiters, when only End is found,
  returns the text before the **last** End; with `-End` alone, the first.
  Make them consistent?
- Smaller: `[ValidateRange]` on `-Length`/`-Index`; `SupportsShouldProcess`
  on `Convert-OZOJsonStringToFile`; surrogate pairs in
  `Get-OZOReverseString`; an empty file in `Convert-OZOJsonFileToString`.
