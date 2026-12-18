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
  **Verified** 2026-12-08 by Contesta's final 1.4.0 run at `6efa2e9`:
  pwsh 7.6.10 and Windows PowerShell 5.1.26100.9818 (Pester 6.2.0) each 204
  passed, 1 skipped (the other edition's flag/zero-width-joiner test in
  `Get-OZOReverseString.Tests.ps1`), both exit 0. (1.3.0: 163 passed, 1
  skipped.) Start the 5.1 run with a clean `PSModulePath`; started from
  pwsh 7 it inherits 7's module paths and `Module.Tests.ps1` fails to load
  (`Import-PowerShellDataFile` not found), see the shared pitfalls file.
- **Calls that could hang** go through `Invoke-OZOTestWithTimeout` in
  `Tests/Support/Import-OZOStringsUnderTest.ps1` (new runspace, 5 s timeout,
  then `Stop()` and a garbage collection; `Error` also carries
  non-terminating errors and `HadErrors` is returned). Every call that can
  reach the identical-delimiter loop must be guarded: an unguarded one
  (`aXbxcXd`, `X`/`x`) hung the whole pwsh 7 run on 1.2.1. With 10 s
  timeouts, Windows
  PowerShell 5.1 exited (code 2, no summary) after two runaway calls on
  1.2.1, presumably from the runaway list's memory (**Inferred**).
- **Test IDs:** titles carry the bug IDs B1 to B12 from DECISIONS.md D3 to
  D5; the tests in each "Fixed in 1.3.0" context failed on 1.2.1. First
  characterisation run (commit "Add Pester suite..."): 53 failures on 7, 55
  on 5.1. Current suite on 1.2.1 (2026-12-08): exit 74 on 7; exit 103 on 5.1
  (an earlier 5.1 run gave 74; the runaway calls make 5.1 vary), including
  module and licence checks.
- **Mutation check** (2026-12-08, both editions, Pester in a child process
  per mutant, `.psm1` restored from its bytes by absolute path): 12 mutants
  (ValidateRange removed x2, `-ceq` to `-eq`, no `-NoEnumerate`, no
  `BaseObject` unwrap, default encoding to UTF-8 BOM, appending instead of
  overwriting x2, Start-only on the last Start, nothing written for an empty
  list, a stray `Write-Error`, Index equal to Length honouring Length 0) all
  killed; `-NoEnumerate` only matters on 7 and the unwrap only on 5.1.
- **Static checks:** `Invoke-ScriptAnalyzer -Path . -Recurse -Settings
  .\PSScriptAnalyzerSettings.psd1`. **Verified** 2026-12-08
  (PSScriptAnalyzer 1.25.0): 0 findings, also at Information severity.
- **Shared pitfalls:** read
  `~/Git/Orchestrator/claude/knowledge/powershell-pitfalls.md` before
  PowerShell or Pester work.

## Architecture and key facts

- One script module, manifest version 1.4.0 (UTF-8 with BOM),
  `PowerShellVersion = '5.1'`, `CompatiblePSEditions` Desktop and Core, no
  dependencies, explicit `FunctionsToExport` (7 functions),
  `VariablesToExport = @()`. One private helper, `ConvertFrom-OZOJsonText`.
  Strict mode on. **Verified** 2026-12-08.
- All functions are advanced, with `Process` blocks for pipeline input
  (D5). **Verified** by tests.
- The module does no logging and has no OZOLogger dependency; Commela
  removed the README's misleading "Logging" section on 2026-12-08.
  **Verified** by reading.
- **Help convention (HelpMessage):** a parameter's `HelpMessage` may be
  shorter than its `.PARAMETER` text. It keeps the sentences that help
  someone answering the mandatory-parameter prompt and drops the rest
  (delimiter behaviour on `-Start`/`-End`, "A negative X is rejected when
  the parameters are bound" on `-Index`/`-Length`); `-Encoding` keeps the
  value names but not their descriptions. Otherwise its wording is taken
  from `.PARAMETER`, never rewritten.
  This module's deliberate exception to the house rule that the two match
  (Commela, 2026-12-08).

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
- **Settled in 1.4.0 (D8, D9), formerly open under D6:** JSON files are
  always read as UTF-8 (BOM honoured) in both editions; the
  `Get-OZOIndexSubString` contract (`-Length` always honoured, negative
  values rejected at binding); only-End with both delimiters takes the
  first End; every `Get-OZODelimiterSubString` case crosses line breaks.
  Each has a test, proven by Contesta's 1.4.0 mutants below. Still by
  design: a JSON file holding just `null` returns `null` on 7 and nothing
  on 5.1 (D9, pinned per edition).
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

## Mutants (2026-12-08; harnesses in the scratchpad, not kept)

Contesta's official rerun at 075face (full suite per mutant, both editions,
child-process Pester on a scratch copy): **M1/M2** ValidateRange removed
from -Depth (each JSON function); **M3** `-ceq` to `-eq` (identical
delimiters); **M4** no `-NoEnumerate` (killed on 7 only, expected); **M5**
no BaseObject unwrap (5.1 only, expected); **M6** default encoding UTF-8
with BOM; **M7/M8** append instead of overwrite; **M9** Start-only uses the
last Start; **M10** nothing written for an empty list; **M11** stray
Write-Error; **M12** Index equal to Length honours Length 0; **N1** unwrap
removed in FileToString (5.1 only); **N2** `-Compress` dropped; **N3**
`-Path` instead of `-LiteralPath`; **N4** bare file name rejected; **N5/N6**
catch swallows the error; **N7/N8** default Depth 2; **N9** Unicode without
BOM; **N10** UTF8NoBOM writes a BOM; **N11** `-Encoding` path not resolved;
**N12** final line break dropped; **N13** greedy pair match; **N14**
identical loop includes the last part; **N16** Start not escaped; **N17**
End-only uses the last End; **N18** Start-only not found returns ""; **N20**
neither found returns ""; **N21** Index 0 differs from 1; **N22** Index off
by one; **N23** rest-of-string returns the whole string; **N24** Reverse
doesn't reverse; **N25** Process block becomes End; **N26** strict mode
removed; **N27** Reverse not exported; **N28** helper enumerates; **N30**
EndSubString altered; **N31** StartSubString one short: all **killed**.
Survivors: **N15** identical branch at `-ge 2` and **N29** EndSubString
`-le` to `-lt` (both equivalent); **N19** (first End instead of last) and
**N32** (ValidateSet removed from `-Encoding`) survived, and Pshelly then
added tests that kill both (4b4f149, verified in both editions).

## Mutants, 1.4.0 (2026-12-08; harness in the scratchpad, not kept)

Contesta's official audit at `968b9fe`: full suite per mutant, both
editions, Pester in a child process (`-NonInteractive`) on a scratch copy,
restored from saved bytes and hash-checked. Baseline on the copy: 199
passed, 1 skipped in each edition.

- **Killed in both editions:** **A1** restore the 1.3.0 Index==Length
  branch; **A2** no ValidateRange on `-Index`; **A3/A4/A5** no ValidateRange
  on `-Length` (Index, Start, End functions); **A10** greedy `.*(?=End)` for
  only-End; **A11** ShouldProcess call removed (only the `-Encoding` rows
  catch it: without `-Encoding`, `Set-Content` honours the inherited
  `-WhatIf` itself); **A12** ShouldProcess moved before the conversion;
  **A13** `ToCharArray` reversal; **A14** Singleline dropped from the pair
  regex; **A15** only-Start back to a regex without Singleline; **A16**
  (test mutant) per-edition `null` expectations swapped; **A18**
  ConfirmImpact High; **A19** Reverse drops the first element; **A20**
  `-le` to `-lt` (Index==Length returns nothing); **A21** rest-of-string
  off by one; **A22** reverse by code point (surrogates kept, graphemes
  split: the combining-mark test catches it in both, the flag/ZWJ test on
  7 too); **A23/A24** lower bound 1 on `-Index` / `-Length`.
- **Killed in one edition, equivalent in the other (expected):** **A6**
  read with `Get-Content` again and **A26** read with
  `[Text.Encoding]::Default` (both killed on 5.1; on 7 both already read
  UTF-8); **A8** empty-file guard removed and **A9** guard as
  `IsNullOrEmpty` (killed on 7; 5.1 already returns nothing); **A17**
  literal `null` returns nothing on 7 too (killed on 7).
- **Survived in Contesta's run, then killed (Pshelly, `a707035`, both
  editions, checked on scratch copies):** **A7** `ReadAllText($Path)` instead of
  `GetUnresolvedProviderPathFromPSPath($Path)` in
  `Convert-OZOJsonFileToString`: no test reads a relative or PSDrive
  (`TestDrive:\`) path, so a regression that resolves against the
  process's folder went unseen; now killed by the "Path resolution"
  Context. **A25** the ShouldProcess target and action text changed; now
  killed by the child-process `-WhatIf` message test. Contesta rechecked
  both at `6efa2e9` (both editions): A7 kills both "Path resolution" tests,
  A25 kills the message test; A11 now also kills the message test.
- **Added at `6efa2e9` (D10), killed in both editions:** **D10a**
  End-before-Start falls through to the only-Start branch (pair branch
  taken only when the first Start precedes the last End): kills both rows
  of the "Every End before every Start" Context (and the identical
  delimiters found once row). Pshelly's own D10 mutant (text after the last
  Start) was killed on his scratch copy; not rerun by Contesta.

## Mutants, 1.5.0 `ConvertTo-OZOExcelLiteral` (2026-12-15; harness in the scratchpad, not kept)

Pshelly, before commit: `ConvertTo-OZOExcelLiteral.Tests.ps1` only, pwsh 7
only, Pester in a child process (`-NonInteractive`) on a scratch copy;
baseline 36 passed. Full suite on the working tree: 241 passed, 1 skipped
in each edition (pwsh 7.6, Windows PowerShell 5.1), both exit 0. Not yet
audited by Contesta.

- **Killed:** **E1** tab dropped from the guard; **E2** carriage return
  dropped; **E3** `@` dropped; **E4** `+` dropped; **E5** `-` dropped;
  **E6** `=` dropped; **E7** `-is [String]` check removed (a `[Char]'='`
  gets wrapped); **E8** `WriteObject($Value,$true)` (arrays enumerated);
  **E9** `Process` block becomes `End`; **E10** `^` anchor removed (match
  anywhere); **E11** apostrophe prefix instead of a StringBuilder.
- **Not yet in the suite:** the "Help links" `-ForEach` in
  `Module.Tests.ps1` has no row for `ConvertTo-OZOExcelLiteral`, because
  `Documentation/ConvertTo-OZOExcelLiteral.md` doesn't exist yet; add the
  row with the page.
- **2026-12-17 (D12), Pshelly, `ConvertTo-OZOExcelLiteral.Tests.ps1` only,
  pwsh 7, mutating the working tree and restoring it:** **E12** line feed
  dropped (3 failed); **E13** vertical tab dropped (1); **E14** form feed
  dropped (1); **E15** space dropped (4). All killed. Widening to `\s` is
  caught by the Unicode-space rows (no-break space, ideographic space and
  others) in "Strings that don't start with a formula character".
