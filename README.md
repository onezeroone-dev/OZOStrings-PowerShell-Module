# OZO Strings PowerShell Module Installation and Usage

## Installation
This module is published to [PowerShell Gallery](https://learn.microsoft.com/en-us/powershell/scripting/gallery/overview?view=powershell-5.1). Ensure your system is configured for this repository then execute the following in an _Administrator_ PowerShell:

```powershell
Install-Module OZOStrings
```

Upgrading from version 1.1.0 or earlier, which was signed with an older code-signing certificate, needs an extra step; see [upgrading from version 1.1.0 or earlier in the change log](CHANGELOG.md#upgrading-from-version-110-or-earlier).

## Usage
Import this module in your script or console to make the functions available for use:

```powershell
Import-Module OZOStrings
```

## Functions
- [Convert-OZOJsonFileToString](Documentation/Convert-OZOJsonFileToString.md)
- [Convert-OZOJsonStringToFile](Documentation/Convert-OZOJsonStringToFile.md)
- [Get-OZODelimiterSubString](Documentation/Get-OZODelimiterSubstring.md)
- [Get-OZOEndSubString](Documentation/Get-OZOEndSubString.md)
- [Get-OZOIndexSubString](Documentation/Get-OZOIndexSubString.md)
- [Get-OZOReverseString](Documentation/Get-OZOReverseString.md)
- [Get-OZOStartSubString](Documentation/Get-OZOStartSubString.md)

## Logging
Messages as written to the Windows Event Viewer [_One Zero One_](https://github.com/onezeroone-dev/OZOLogger-PowerShell-Module/blob/main/README.md) provider when available. Otherwise, messages are written to the _Microsoft-Windows-PowerShell_ provider under event ID 4100.

## License
Copyright (C) 2024-2026 Andy Lievertz.

This module is free software, released under the [GNU General Public License, version 2 only (GPL-2.0-only)](LICENSE). It comes with no warranty, to the extent permitted by law; see sections 11 and 12 of the licence.

## Trademarks
Microsoft, Windows and PowerShell are trademarks of the Microsoft group of companies. This project isn't affiliated with, sponsored by or endorsed by Microsoft; these names are used only to identify the software that the module works with.

## Security
To report a security problem, see [SECURITY.md](SECURITY.md).

## Acknowledgements
Special thanks to my employer, [Sonic Healthcare USA](https://sonichealthcareusa.com), who supports the growth of my PowerShell skillset and enables me to contribute portions of my work product to the PowerShell community.
