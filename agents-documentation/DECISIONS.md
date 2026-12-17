# Decisions

Append-only. Newest at the bottom. To change a decision, add a new entry that
supersedes the old one, and note that in the old entry.

## D1: Work on branch `development` for onboarding (2026-12-04)

- **Decision:** onboarding work (agent documentation, then review, docs and
  tests) happens on the `development` branch.
- **Alternatives:** a dedicated agent branch per milestone.
- **Why:** decided by the human, 2026-12-04; the consultant checked the
  branch out before onboarding started.
- **Revisit if:** a milestone grows large enough to want its own branch.

## D2: JSON functions fix depth by default and gain -Depth (2026-12-07)

- **Decision:** both JSON functions stop truncating at depth 2 by default
  (a deep limit such as 100) and gain an optional `-Depth` parameter. Minor
  version bump.
- **Alternatives:** keep depth 2 as the default and make `-Depth` opt-in.
- **Why:** the human, 2026-12-07. Output changes only for JSON nested
  deeper than 2, and only from silently corrupted to correct, so no working
  caller can depend on the old output.
- **Revisit if:** a caller turns out to rely on the truncated form.

## D3: Fix the verified bugs in Get-OZODelimiterSubString and Get-OZOEndSubString (2026-12-08)

- **Decision:** fix plan section B must-fix items 1 to 5: the infinite loop
  with identical delimiters (B1), the end-only branch splitting on
  whitespace through the undefined `$EndFern` (B2), unescaped regex
  delimiters (B3; now `[Regex]::Escape()`, and `String.Contains` instead of
  `-Like`, so `[`, `]`, `*` and `?` match literally), `[Char]` delimiters
  widened to `[String]` (B4; a char still binds), and the undefined `$First`
  in `Get-OZOEndSubString` (B5). Each has a regression test that failed on
  1.2.1.
- **Also fixed under the same rule** (found while writing the tests; each
  output was an error or visibly corrupt in 1.2.1): the stray trailing space
  when only End is found with both delimiters given (B7; the regex matched
  twice and the two values were joined with a space); no delimiters at all
  threw a regex error and now returns the original string (B8).
- **Delimiters are matched ordinally and case-sensitively.** 1.2.1 mixed
  case-insensitive `-Like` checks with case-sensitive `IndexOf` and regex;
  letter delimiters never worked in the regex branches. No output that
  worked in 1.2.1 changes (characterisation tests guard it).
- **Kept:** one `List[String]` object per input string; identical delimiters
  found once return an empty list; `{}` returns an empty list; with both
  delimiters and only End found, the text before the **last** End (greedy
  regex), while End alone returns the text before the **first** End. That
  inconsistency is left for the human.
- **Why:** the consultant approved items 1 to 6 under the human's "use good
  judgement" instruction, 2026-12-08: each changes behaviour only from
  broken to correct.
- **Revisit if:** a caller turns out to rely on an old broken output.

## D4: JSON functions: -Depth, arrays, literal paths and opt-in -Encoding (2026-12-08)

- **Decision:** implements D2 (`-Depth`, 1 to 100, default 100). Also: a
  one-element or empty top-level array stays an array (B9; 1.2.1 wrote
  `{"a":1}` for `[{"a":1}]` and nothing for `[]` in both editions); paths
  are used with `-LiteralPath` (B12; 1.2.1 rejected or mis-wrote names with
  `[` or `]`); `Convert-OZOJsonStringToFile` accepts a bare file name (B11);
  new opt-in `-Encoding` (`UTF8BOM`, `UTF8NoBOM`, `Unicode`), written with
  .NET so it means the same in both editions.
- **Kept:** the default file encoding (Set-Content's default: ANSI on 5.1,
  UTF-8 without BOM on 7), the 5.1 reading of a BOM-less file as ANSI, the
  formatted (not compressed) file output, and the error behaviour.
- **Why:** consultant-approved (D2, plan B items 6 and the `-LiteralPath`
  and `-Encoding` should-fixes), 2026-12-08. B9 and B11 weren't listed by
  name; they follow the same broken-to-correct rule and are flagged for the
  human's confirmation in the report.
- **Revisit if:** the human wants the default encoding unified (a
  behaviour change for non-ASCII text).

## D5: Pipeline input, advanced functions, strict mode, manifest (2026-12-08)

- **Decision:** every function is an advanced function (`[CmdletBinding()]`,
  `[OutputType()]`); the five pipeline functions process each item in a
  `Process` block (B10: 1.2.1 processed only the last). A single,
  non-pipeline call gives identical output. `Set-StrictMode -Version Latest`
  for the module. Manifest: version 1.3.0, `CompatiblePSEditions = @('Desktop',
  'Core')` (the suite passes on 5.1 and 7; Linux and macOS are untested, so
  no platform tags), `VariablesToExport = @()`, GPL-2.0-only copyright,
  UTF-8 with BOM. Licence copied into the module folder; GPL header in the
  `.psm1`.
- **Note:** functions with a `[Parameter()]` attribute were already advanced,
  so adding `[CmdletBinding()]` changes no binding behaviour.
- **Why:** consultant-approved, 2026-12-08; licence notices per Lawra's
  sweep (2026-12-07).

## D6: Left for the human (2026-12-08)

- `Get-OZOIndexSubString`: `-Index` is 1-based and 0 means the same as 1;
  an index past the end returns nothing; a negative index throws. Kept and
  covered by characterisation tests.
- Windows PowerShell 5.1 reads a BOM-less UTF-8 JSON file as ANSI in
  `Convert-OZOJsonFileToString`; fixing it changes how ANSI files read on
  5.1. The test is skipped on 5.1 with that reason.
- Greedy versus first End (D3).

## D7: Remove the dead Else in Get-OZOIndexSubString (2026-12-08)

- **Decision:** remove the unreachable `Else` (StartIndex is always less
  than the string length in that branch). No behaviour change.
- **Why:** dead-code removal is approved (consultant, 2026-12-08); found in
  Contesta's audit.
- **Also for the human (adds to D6):** when `-Index` equals the string
  length, the last character is returned whatever `-Length` is
  (`-Index 3 -Length 0` on `abc` gives `c`); negative `-Length` throws in
  the three substring functions. Both pinned by characterisation tests.

## D8: The human's answers to D6, for 1.4.0 (2026-12-08)

The human took the consultant's recommendation on every D6 and D7 item
("go with your recommendations"), after reviewing examples run on 1.3.0 in
both editions.

- **`Get-OZOIndexSubString`:** `-Length` is always honoured; the special
  case that returns the last character when `-Index` equals the string
  length goes (`-Index 5 -Length 0` on `Hello` returns an empty string, and
  `-Index 5 -Length 3` returns `o`). Kept: 1-based, 0 means 1, past the end
  returns nothing.
- **Negative `-Index` or `-Length`:** `[ValidateRange]` on `-Length` in the
  three substring functions and on `-Index`, so they fail at parameter
  binding with a clear message instead of a .NET exception (both already
  failed).
- **`Convert-OZOJsonFileToString` encoding:** always read as UTF-8 (BOM
  honoured if present), in both editions, as JSON's standard (RFC 8259)
  requires. ANSI files with non-ASCII characters then read wrongly on 5.1,
  as they already do on 7. Note in the CHANGELOG.
- **Empty JSON file:** returns nothing in both editions (7 returned the
  text `null`).
- **`Get-OZODelimiterSubString`, only End found with both delimiters
  given:** the text before the **first** End, as with `-End` alone (was the
  last End).
- **`Convert-OZOJsonStringToFile`:** `SupportsShouldProcess` (`-WhatIf`,
  `-Confirm`).
- **`Get-OZOReverseString`:** reverse by text element (grapheme), so
  surrogate pairs and combining marks stay intact.
- **Why:** each either fixes output that was wrong or makes the two
  editions agree; the human, 2026-12-08. Minor version (1.4.0): the changes
  touch edge cases only, and the human chose them knowingly.

## D9: Line breaks in Get-OZODelimiterSubString; literal null JSON (2026-12-08)

Two follow-ups Pshelly found while implementing D8; the human took the
consultant's recommendation on both.

- **Every `Get-OZODelimiterSubString` case crosses line breaks**, as
  `-Start` alone, `-End` alone and the only-End case already do after D8.
  With both delimiters given, the only-Start and pair cases stopped at the
  first line break (regex `.` without Singleline), so `"[a`nb]"` found no
  pair. Goes into 1.4.0 with a test.
- **A JSON file holding just `null`** returns the text `null` in
  PowerShell 7 and nothing in 5.1. Left as it is (valid JSON, rare) and
  documented.
- **Why:** completes D8's consistency fix; for `null`, either change would
  be a guess. The human, 2026-12-08.

## D10: Keep End-before-Start returning nothing (2026-12-08)

- **Decision:** `Get-OZODelimiterSubString` with both delimiters, when
  both are found but every End comes before every Start (`"}a{"`,
  `"x}a{b"`), keeps returning an empty list: an End before the Start isn't
  a pair. Pin it with a characterisation test and document it in the help
  and the Documentation page.
- **Why:** found by Contesta in the 1.4.0 audit; unchanged since at least
  1.3.0, and defensible as "no pair found". The human, on the consultant's
  recommendation, 2026-12-08.

## D11: The Excel guard also covers tab and carriage return (2026-12-15)

- **Decision:** `ConvertTo-OZOExcelLiteral` guards strings starting with `= + - @`, tab or carriage return (OWASP's CSV-injection list), not only `= + - @`.
- **Alternatives:** the four characters the plan named.
- **Why:** the consultant's call; no cost, and PaulBlart judged the wider set harmless defence in depth for .xlsx.
- **Revisit if:** a report needs a leading tab kept as typed data.

## D12: The Excel guard also covers leading white space that Export-Excel reads as a number (2026-12-17)

- **Decision:** `ConvertTo-OZOExcelLiteral` also guards strings starting with a line feed, vertical tab, form feed or space, so the set is `= + - @` and every character .NET skips before a number (U+0009 to U+000D and U+0020).
- **Why:** PaulBlart found real ImportExcel 7.8.10 writes line feed + `5` as the number 5, a quiet data change in a report cell. The human decided to guard the line feed before 1.5.0 is published, and to guard any other leading white space that really converts. Pshelly's probe (Export-Excel 7.8.10, pwsh 7.6.11 and 5.1, en-US) converted exactly those six characters; 15 other Unicode spaces (U+0085, U+00A0, U+1680, U+2000, U+2002, U+2007, U+2009, U+200A, U+200B, U+2028, U+2029, U+202F, U+205F, U+3000, U+FEFF) stayed text. `[Double]::TryParse` with `NumberStyles.Any` accepted the same six, and no others, in eight cultures on both editions. Export-Excel never converts strings to dates.
- **Alternatives:** line feed only (leaves space + `5` converting); `\s` (would also wrap Unicode spaces that never convert).
- **Cost:** a string starting with a space is now returned as a `StringBuilder`; the cell text is unchanged.
