# Knowledge

Labels: **Verified** (observed or tested, with evidence) · **Inferred**
(reasoned, not tested) · **Hypothesis** (to be tested)

## Environment and commands

- **Tests:** none exist (no `Tests/` folder, no test script). **Verified**
  (2026-12-04).
- **Static checks:** `Invoke-ScriptAnalyzer -Path . -Recurse -Severity
  Warning,Error` (no settings file). **Verified** (2026-12-04,
  PSScriptAnalyzer 1.25.0): 5 warnings, all
  PSUseProcessBlockForPipelineCommand.
- **Probing safely:** run the repo manifest in a child session inside a job
  with a timeout (`Start-Job` plus `Wait-Job -Timeout`), because
  `Get-OZODelimiterSubString` can loop forever. **Verified** (2026-12-04).

## Architecture and key facts

- One script module, manifest version 1.2.1, `PowerShellVersion = '5.1'`, no
  dependencies, explicit `FunctionsToExport` (7 functions),
  `VariablesToExport = '*'`. **Verified** (read 2026-12-04).
- Only `Get-OZODelimiterSubString` and the two JSON functions have
  `[CmdletBinding()]`; the other four use a bare `param` block.
  **Verified**.
- The README's "Logging" section says messages go to the event log through
  OZOLogger, but the module has no logging and no OZOLogger dependency.
  **Verified** by reading.

## Pitfalls and fixes

Observed on 2026-12-04 in both pwsh 7 and Windows PowerShell 5.1.26100,
using the repo copy. None is fixed yet.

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

- In 5.1, `ConvertFrom-Json` of a one-element top-level array and
  `ConvertTo-Json` of the result may not round-trip as an array.
  **Hypothesis**: add a test with `[{"a":1}]` in both editions.
