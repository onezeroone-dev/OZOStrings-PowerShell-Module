# OZOStrings

OZOStrings is a PowerShell module of small string helpers: it gets part of a string by its start, its end, a position or a pair of delimiters, reverses a string, converts JSON between files and compact strings, and keeps untrusted text from running as a formula when it's written to an Excel workbook. It's aimed at administrators and script authors who need these everyday operations to behave the same in Windows PowerShell 5.1 and PowerShell 7.

## Prerequisites

- Windows PowerShell 5.1 or PowerShell 7. The unit tests are run in both, on Windows. The module has no Windows-only code, but it hasn't been tested on Linux or macOS.
- No other modules are needed.

## Installation

The module is published to the [PowerShell Gallery](https://learn.microsoft.com/powershell/gallery/overview). In an elevated (Administrator) PowerShell session, run:

```powershell
Install-Module -Name OZOStrings
Import-Module -Name OZOStrings
```

To install it for your account only, without elevation, add `-Scope CurrentUser` to `Install-Module`.

Upgrading from version 1.1.0 or earlier, which was signed with an older code-signing certificate, needs an extra step: follow [Verified upgrade across the code-signing certificate change](Documentation/Verified-Upgrade.md). The [upgrading notes in the change log](CHANGELOG.md#upgrading-from-version-110-or-earlier) explain why.

## Getting started

```powershell
Get-OZOStartSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
(Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@" -End ".dev")[0]
"abc","def" | Get-OZOReverseString
```

```Output
The quic
onezeroone
cba
fed
```

Every function that takes a string also accepts strings from the pipeline, and processes each one. `Get-OZODelimiterSubString` returns a list for each input string, so use an index such as `[0]` to get a substring from it.

## Functions

| Function | Description |
|----------|-------------|
| [Convert-OZOJsonFileToString](Documentation/Convert-OZOJsonFileToString.md) | Converts a JSON file to a compressed JSON string. |
| [Convert-OZOJsonStringToFile](Documentation/Convert-OZOJsonStringToFile.md) | Converts a JSON string to a formatted JSON file. |
| [ConvertTo-OZOExcelLiteral](Documentation/ConvertTo-OZOExcelLiteral.md) | Converts text that starts with a formula or white space character to a value that `Export-Excel` writes as plain text. |
| [Get-OZODelimiterSubString](Documentation/Get-OZODelimiterSubString.md) | Gets the substrings found between start and end delimiters. |
| [Get-OZOEndSubString](Documentation/Get-OZOEndSubString.md) | Gets the last characters of a string. |
| [Get-OZOIndexSubString](Documentation/Get-OZOIndexSubString.md) | Gets the characters of a string from a starting position. |
| [Get-OZOReverseString](Documentation/Get-OZOReverseString.md) | Reverses a string. |
| [Get-OZOStartSubString](Documentation/Get-OZOStartSubString.md) | Gets the first characters of a string. |

## Running the tests

The unit tests are in the `Tests` folder and use [Pester](https://pester.dev) 5.5 or later. They write files only to Pester's temporary test drive. From the repository root, in a session that isn't elevated, run them in both PowerShell 7 and Windows PowerShell 5.1:

```powershell
pwsh -NoProfile -File .\Tests\Invoke-UnitTests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\Invoke-UnitTests.ps1
```

The script exits with 0 only when every test passes, and refuses to run in an elevated session. If a test is skipped, the script writes a warning that gives the reason. To install Pester, run `Install-Module -Name Pester -Scope CurrentUser -Force -SkipPublisherCheck`; `-Force` is needed beside the Pester 3.4.0 that comes with Windows.

To check the code with [PSScriptAnalyzer](https://learn.microsoft.com/powershell/utility-modules/psscriptanalyzer/overview), run:

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
```

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

Copyright (C) 2024-2026 Andy Lievertz.

This module is free software, released under the [GNU General Public License, version 2 only (GPL-2.0-only)](LICENSE). It comes with no warranty, to the extent permitted by law; see sections 11 and 12 of the licence.

## Trademarks

Microsoft, Windows and PowerShell are trademarks of the Microsoft group of companies. Claude and Claude Code are trademarks of Anthropic. This project isn't affiliated with, sponsored by or endorsed by either organisation; their names are used only to identify the software that the module works with or was built with.

## Security

To report a security problem, see [SECURITY.md](SECURITY.md).

## Acknowledgements

Special thanks to my employer, [Sonic Healthcare USA](https://sonichealthcareusa.com), who supports the growth of my PowerShell skillset and enables me to contribute portions of my work product to the PowerShell community.

The maintainer wrote versions 1.0.0 to 1.2.1.

Versions 1.3.0 to 1.5.0 of this module, including their code changes, tests and documentation, were developed with Claude (Anthropic) through Claude Code, working as a consultant alongside the agents Pshelly (PowerShell code and tests), PaulBlart (security review), Contesta (test audits), Lawra (licensing review) and Commela (comments and documentation). The consultant and the agents are all Claude, run with different instructions. The maintainer directed and reviewed all of this work and remains responsible for it.
