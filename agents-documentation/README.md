# Agent documentation: OZOStrings PowerShell Module

OZOStrings (`OZOStrings` on the PowerShell Gallery) is One Zero One's string
helper module: substrings by start, end, index or delimiters, string
reversal, and converting JSON between files and compact strings.

These files carry project state between sessions. They're written for an
agent, but they're readable by the human. They're maintained by the
`handoff` skill.

## Reading order for a new session

1. [STATUS.md](STATUS.md): where things stand and what to do next. Start here.
2. [PLAN.md](PLAN.md): goals and milestones, done and pending.
3. [KNOWLEDGE.md](KNOWLEDGE.md): facts, commands, pitfalls and expertise.
4. [DECISIONS.md](DECISIONS.md): why things are the way they are.
5. [SOURCES.md](SOURCES.md): research references.
6. [LOG.md](LOG.md): session history, if you need more context.

Approved plans are kept in [plans/](plans/), named
`ozostrings-powershell-module-<subject>-plan-<variant>.md`.

## Other project docs

- [../README.md](../README.md): installation and the function list.
- [../Documentation/](../Documentation/): one page per function, plus
  `example.json`.
- [../CHANGELOG.md](../CHANGELOG.md): release history.
- [../OZOStrings/OZOStrings.psd1](../OZOStrings/OZOStrings.psd1): module
  manifest.

## Contributors

Agents who have worked on this project, with their role. Each handoff adds
anyone new. Commela builds the credits in the repo's root README from this
list, so keep it accurate and don't remove past contributors.

- Claude (consultant): onboarding setup and coordination; 1.3.0 release and Gallery verification; 1.4.0 decisions with the human (D8-D10)
- Pshelly: PowerShell expert; onboarding plan, 1.3.0 code fixes and Pester suite, 1.4.0 (D8-D10) changes and tests
- Commela: comments and documentation; 1.3.0 comment, help, README and Documentation pass; 1.4.0 documentation review
- Lawra: licensing review; 2026-12-07 licence sweep and 1.3.0 pre-release licence and notices check
- Contesta: 1.3.0 and 1.4.0 official test runs and audits, mutation testing (2026-12-08)
- PaulBlart: security review of `ConvertTo-OZOExcelLiteral` (1.5.0, 2026-12-15)
- 2026-12-15 (1.5.0): Pshelly wrote `ConvertTo-OZOExcelLiteral` and its tests; Commela its help and page; Contesta audited
- 2026-12-17 (1.5.0): Pshelly guarded leading white space (D12); Commela reviewed its help, page and CHANGELOG row, and updated the README credits

## Project handoff rules

- **Backwards compatibility:** the module is published. Keep the 7
  exported functions, their parameter names and output types (including
  `Get-OZODelimiterSubString` returning a `List[String]` as one object).
  Widening a parameter type (for example `[Char]` to `[String]` for the
  delimiters, which the docs already promise) is compatible; narrowing is
  not. Changing JSON output (depth, encoding) changes file contents, so
  agree it with the human first.
- **Tests:** once a suite exists, run it in pwsh 7 and Windows PowerShell
  5.1 before every handoff that changed logic. Wrap any test that could hang
  (the delimiter loop) in a timeout.
