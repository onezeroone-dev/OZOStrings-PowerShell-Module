# Knowledge

Labels: **Verified** (observed or tested, with evidence) · **Inferred**
(reasoned, not tested) · **Hypothesis** (to be tested)

## Environment and commands

- **Tests** (Pester 5.5 or later; Pester 6.2.0 used), from the repository
  root, in both editions:
  - `pwsh -NoProfile -File .\Tests\Invoke-UnitTests.ps1`
  - `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\Invoke-UnitTests.ps1`

  Exit 0 only when the whole run passed; refuses an elevated session; warns
  about each skipped test. Files are written only in TestDrive.
  **Verified** 2026-12-08: pwsh 7.6.10 138 passed; 5.1 137 passed, 1 skipped
  (the BOM-less UTF-8 read, D6); both exit 0.
- **Calls that could hang** go through `Invoke-OZOTestWithTimeout` in
  `Tests/Support/Import-OZOStringsUnderTest.ps1` (new runspace, 5 s timeout,
  then `Stop()` and a garbage collection). With 10 s timeouts, Windows
  PowerShell 5.1 exited (code 2, no summary) after two runaway calls on
  1.2.1, presumably from the runaway list's memory (**Inferred**).
- **Test IDs:** titles carry the bug IDs B1 to B12 from DECISIONS.md D3 to
  D5; the tests in each "Fixed in 1.3.0" context failed on 1.2.1
  (characterisation run, commit "Add Pester suite...": 53 failures on 7, 55
  on 5.1, including module and licence checks).
- **Static checks:** `Invoke-ScriptAnalyzer -Path . -Recurse -Settings
  .\PSScriptAnalyzerSettings.psd1`. **Verified** 2026-12-08
  (PSScriptAnalyzer 1.25.0): 0 findings, also at Information severity.
- **Shared pitfalls:** read
  `~/Git/Orchestrator/claude/knowledge/powershell-pitfalls.md` before
  PowerShell or Pester work.

## Architecture and key facts

- One script module, manifest version 1.3.0 (UTF-8 with BOM),
  `PowerShellVersion = '5.1'`, `CompatiblePSEditions` Desktop and Core, no
  dependencies, explicit `FunctionsToExport` (7 functions),
  `VariablesToExport = @()`. One private helper, `ConvertFrom-OZOJsonText`.
  Strict mode on. **Verified** 2026-12-08.
- All functions are advanced, with `Process` blocks for pipeline input
  (D5). **Verified** by tests.
- The README's "Logging" section says messages go to the event log through
  OZOLogger, but the module has no logging and no OZOLogger dependency.
  **Verified** by reading.

## Pitfalls and fixes

Observed on 2026-12-04 in both pwsh 7 and Windows PowerShell 5.1.26100,
using the repo copy. **All fixed in 1.3.0 on 2026-12-08** (D3 to D5),
except where noted, each with a regression test; the entries below
describe 1.2.1.

- **New 2026-12-08, fixed:** with both delimiters and only End found,
  1.2.1 returned the text plus a trailing space (B7); with no delimiters it
  threw a regex error (B8); JSON top-level arrays of one element lost their
  brackets and `[]` became nothing (B9); paths with `[` or `]` failed
  (B12). Every `.LINK` URL pointed at OZO-PowerShell-Module and, because a
  `# Parameters` comment followed each `#>` directly, Get-Help appended
  "Parameters" to the URL; fixed with a blank line. **Verified**.
- **Still open (D6):** 5.1 reads a BOM-less UTF-8 JSON file as ANSI;
  `Get-OZOIndexSubString` contract; greedy versus first End.
- **Watch for:** don't change a parameter variable inside a `Process`
  block; the change carries to the next pipeline item (`$Index` in
  `Get-OZOIndexSubString` did, caught by its pipeline test).

- **Infinite loop:** `Get-OZODelimiterSubString -String 'a:b:c' -Start ':'
  -End ':'` never returns (killed after 10 s). The `For` loop for identical
  delimiters has no increment, and it keeps adding to a list, so memory
  grows too. The function's own third help example uses identical
  delimiters. **Verified**.
- **End-only splits on whitespace:** `-String 'alpha beta;gamma' -End ';'`
  returns `alpha`, not `alpha beta`. The code calls
  `$String.Split($EndFern)`; `$EndFern` is undefined, and `Split($null)`
  splits on whitespace. **Verified**.
- **Delimiters aren't regex-escaped:** `-Start 'd' -End 'x'` builds the
  pattern `(?<=\d).+?(?=\x)` and throws "Insufficient hexadecimal digits";
  letters such as `d`, `w` or `s` silently become character classes.
  **Verified**.
- **Multi-character delimiters are rejected:** the parameters are `[Char]`,
  so the documented example `-End ".dev"` fails with "String must be exactly
  one character long." **Verified**.
- **`Get-OZOEndSubString` throws when `-Length` exceeds the string:** it
  tests an undefined `$First` instead of `$Length`, then calls `Substring`
  with a negative index. The help says it returns the original string.
  **Verified**.
- **Pipeline input processes only the last item:** `'abc','def' |
  Get-OZOReverseString` returns only `fed`. No function has a `Process`
  block. **Verified** for `Get-OZOReverseString`; the same pattern is in the
  other pipeline functions (**Inferred**).
- **JSON is silently truncated at depth 2:** a file containing
  `{"a":{"b":{"c":{"d":1}}}}` comes back from `Convert-OZOJsonFileToString`
  as `{"a":{"b":{"c":"@{d=1}"}}}`. pwsh 7 warns; Windows PowerShell 5.1
  doesn't. `Convert-OZOJsonStringToFile` uses the same default.
  **Verified**.
- **`Get-OZOIndexSubString` returns nothing when `-Index` is past the end**
  of the string (no branch handles it). **Inferred** by reading.
- **`Convert-OZOJsonStringToFile -Path 'out.json'`** (no folder part) fails
  validation, because `Split-Path -Parent` returns an empty string.
  **Inferred** (the same pattern was verified in OZOFiles). Its file
  encoding differs by edition (`Set-Content` defaults). **Inferred**.

## Hypotheses to test

- None open. (The one-element top-level array hypothesis was confirmed in
  both editions on 2026-12-08 and fixed as B9.)
