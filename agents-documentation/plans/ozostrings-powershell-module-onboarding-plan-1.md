# OZOStrings PowerShell Module: onboarding plan (variant 1)

Status: **Done** 2026-12-08. M1 to M5 finished; later work is in STATUS.md.

Written by Pshelly, 2026-12-04.

OZOStrings is published to the PowerShell Gallery, so **backwards
compatibility is a hard constraint**: names, parameters and output types
stay; widened parameter types are fine; anything that changes output for
existing input goes to the human first.

## A. Read and understand the project (M1)

Done in onboarding on 2026-12-04, recorded in
[../KNOWLEDGE.md](../KNOWLEDGE.md). To refresh it:

1. Read `README.md`, `CHANGELOG.md`, the manifest and `OZOStrings.psm1`.
2. Skim `Documentation/`.
3. Probe only inside a job with a timeout (see KNOWLEDGE.md).

## B. Initial code review (M2, Pshelly)

**Scope:** `OZOStrings/OZOStrings.psm1` and the manifest.

**Checks:** PSScriptAnalyzer (add a settings file); 5.1 and 7 (this module
could honestly be cross-platform: decide and declare
`CompatiblePSEditions`); `[CmdletBinding()]` and `Process` blocks; strict
mode (it would have caught `$EndFern` and `$First` at once); error handling
(`Catch { Throw $_ }` adds nothing).

**Public API to protect:** the 7 exported functions with their parameters;
`Get-OZODelimiterSubString` returns one `List[String]` object
(`$PSCmdlet.WriteObject($Results)` without enumeration), so callers index it
with `[0]`.

**Must fix candidates already verified** (details in KNOWLEDGE.md):

1. Infinite loop with identical delimiters (`For` with no increment).
2. End-only branch uses undefined `$EndFern` and splits on whitespace.
3. Delimiters not regex-escaped; use `[Regex]::Escape()`.
4. `[Char]` delimiters contradict the docs' multi-character examples; widen
   to `[String]` (compatible: a char still binds).
5. `Get-OZOEndSubString` uses undefined `$First`.
6. JSON functions truncate at depth 2 (silently in 5.1); see the open
   question in STATUS.md on default versus opt-in `-Depth`.

**Should fix / consider candidates:** `Process` blocks for pipeline input
(only the last item is processed today); `[CmdletBinding()]` on the four
bare functions; `Get-OZOIndexSubString` returns nothing for an index past
the end and treats 0 and 1 alike; `Convert-OZOJsonStringToFile` rejects a
bare file name and writes edition-dependent encodings (opt-in `-Encoding`);
`ValidateScript` uses `Test-Path` without `-LiteralPath`; remove dead
commented code; `VariablesToExport = '*'`.

**Output:** findings grouped **must fix / should fix / consider**, each with
`path:line`, why and the fix, to the human before changes.

## C. Comments and documentation pass (M3, with Commela)

- Comments in the OZOTaskScheduler house style; real `.SYNOPSIS` text;
  `.OUTPUTS` everywhere.
- Every `.LINK` in `OZOStrings.psm1` points at the **OZO-PowerShell-Module**
  repo instead of OZOStrings; fix the URLs.
- The README's "Logging" section describes logging the module doesn't do.
- The CHANGELOG's 1.2.0 entry names `Convert-JsonStringToFile` (missing
  `OZO`); the README links `Get-OZODelimiterSubstring.md` with a lowercase
  "s" that matches the file but not the function name; check consistency.
- Help examples must actually run (one currently hangs, one fails binding).
- Add the README credits section from the Contributors list.

## D. Automated test suite (M4): CRITICAL

There are **no automated tests**. Under the global testing standard that is
a critical gap. Pure string functions are the easiest code in the whole OZO
family to test, so this suite should be quick and thorough.

Proposed Pester 5 suite:

- `Tests/Invoke-UnitTests.ps1` (Pester 5.5+ imported explicitly; runs under
  `pwsh -NoProfile -File` and `powershell.exe -NoProfile -ExecutionPolicy
  Bypass -File`; exits with the failure count). Document the command in the
  README and KNOWLEDGE.md.
- One file per function with table-driven cases (`-ForEach`): empty
  strings, lengths 0, equal to and beyond the string, every help example,
  regex metacharacters and letters as delimiters, identical delimiters
  (guarded by a timeout, for example by running the call in a job or a
  runspace with `Wait`), pipeline input of several items.
- JSON tests in `TestDrive:`: deep nesting, arrays (including one-element
  top-level arrays in 5.1), Unicode content and the resulting file
  encoding per edition.
- Module test: manifest exports match the code; every `.LINK` points at
  this repo.
- Characterisation tests for the verified bugs first, then a regression
  test per fix.

## Teammates

- **Commela:** section C.
- **Lawra:** licence and attribution check before the next Gallery release.
- **Contesta:** once the suite is meant to be complete.
