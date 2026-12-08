# OZO Strings PowerShell Module Change Log

## Upgrading from version 1.1.0 or earlier
Version 1.2.1 and later are signed with a new code-signing certificate, `CN=Lievertz Andrew Hubert` (issued by Sectigo). Version 1.1.0 and earlier were signed with `CN=Andrew Lievertz` (issued by SSL.com); that certificate expired on 2025-11-16, but its signatures stay valid through their timestamps. Because the publisher changed, `Install-Module` and `Update-Module` refuse to replace an installed version 1.1.0 or earlier: the error says the new version "is not catalog signed" and suggests `-SkipPublisherCheck`. This is PowerShellGet's guard against another publisher taking over a module, and it applies to the module's dependencies in the same way.

To upgrade, either uninstall the older versions first:

```powershell
Uninstall-Module -Name OZOStrings -AllVersions
Install-Module -Name OZOStrings
```

Or check the new version's signature first, and then install it with the publisher check skipped:

```powershell
Save-Module -Name OZOStrings -RequiredVersion 1.2.1 -Path "$env:TEMP\OZOStrings-Check"
Get-ChildItem -Path "$env:TEMP\OZOStrings-Check\OZOStrings" -Filter '*.psm1' -Recurse | Get-AuthenticodeSignature | Format-List -Property Status, SignerCertificate
Install-Module -Name OZOStrings -RequiredVersion 1.2.1 -SkipPublisherCheck
```

Skip the check only when the `Status` is `Valid` and the signer is `CN=Lievertz Andrew Hubert`.

## Versions
|Date|Version|Comment|
|----|-------|-------|
|2026-Dec-08|1.3.0|Fixed `Get-OZODelimiterSubString`: identical delimiters no longer loop forever; delimiters are matched literally and case-sensitively (letters such as `d` or `x`, and `[` or `]`, no longer act as regular-expression or wildcard characters); `-Start` and `-End` accept strings of more than one character, as the documentation shows (a single character still works); with only `-End`, the text before the first `-End` is returned instead of the text before the first space; the stray trailing space is gone when only `-End` is found; with neither delimiter, the original string is returned instead of an error. Fixed `Get-OZOEndSubString` throwing when `-Length` is longer than the string. Every function that takes pipeline input now processes every item, not only the last. The JSON functions no longer cut JSON off below 2 levels (the new `-Depth` parameter defaults to 100), keep one-element and empty top-level arrays as arrays, and accept paths containing `[` or `]`; `Convert-OZOJsonStringToFile` accepts a bare file name and has a new opt-in `-Encoding` parameter. Declared Desktop and Core editions; added strict mode and Pester tests. Clarified licence notices: GPL-2.0-only (unchanged in substance from earlier versions, which named GPL version 2), and added a copyright line and a copy of the licence in the module folder. Renamed `Documentation/Get-OZODelimiterSubstring.md` to `Get-OZODelimiterSubString.md` to match the function name; update any bookmarks.|
|2026-Sep-10|1.2.1|Minor bugfix.|
|2026-Aug-16|1.2.0|Added `Convert-OZOJsonStringToFile` and `Convert-OZOJsonFileToString`.|
|2025-Jun-04|1.1.0|Added `Get-OZOReverseString`, revised `Get-OZODelimiterSubstring`, and revised documentation.|
|2024-Dec-08|1.0.0|Initial release; added `Get-OZODelimiterSubString`, `Get-OZOEndSubString`, `Get-OZOIndexSubString`, and `Get-OZOStartSubString`.|
