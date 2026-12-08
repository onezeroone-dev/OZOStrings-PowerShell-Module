# Status: resume here

Last handoff: 2026-12-08

OZOStrings **1.3.0** is ready for release on `development`. Pshelly built a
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

None. merge-release waits for the human's go-ahead.

## Next steps

1. **Ask the human:** "OK to run merge-release for OZOStrings v1.3.0?" If
   yes, run the `merge-release` skill (CHANGELOG 1.3.0 is dated
   2026-Dec-08; correct it if the release is later). The human signs and
   publishes to the PowerShell Gallery.
2. After the human answers the D6 questions below, implement any agreed
   change in a 1.4.0 (each with a test; the characterisation tests that
   pin today's behaviour show exactly what changes).

## Done but unverified

- Linux and macOS: the manifest declares Core, but the suite has only run
  on Windows (D5).
- Commela renamed `Documentation/Get-OZODelimiterSubstring.md` to
  `Get-OZODelimiterSubString.md`; check on GitHub after the merge that only
  the new name exists (Windows is case-insensitive).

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
