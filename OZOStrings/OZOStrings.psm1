# Copyright (C) 2024-2026 Andy Lievertz
# This module is free software, released under the GNU General Public License,
# version 2 only (GPL-2.0-only). It comes with no warranty, to the extent permitted
# by law; see sections 11 and 12 of the licence:
# https://www.gnu.org/licenses/old-licenses/gpl-2.0.html
# SPDX-License-Identifier: GPL-2.0-only

# Use strict mode for the whole module
Set-StrictMode -Version Latest

# FUNCTIONS

# Convert-OZOJsonFileToString function
Function Convert-OZOJsonFileToString {
    <#
        .SYNOPSIS
        Converts a JSON file to a compressed JSON string.
        .DESCRIPTION
        The Convert-OZOJsonFileToString function reads a JSON file and returns its content as one compressed JSON string, with the white space between elements removed. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the Depth parameter allows are converted to their string form. The file is always read as UTF-8, as the JSON standard (RFC 8259) requires, in both Windows PowerShell 5.1 and PowerShell 7; a byte order mark, if present, is honoured, so UTF-8 and UTF-16 files with a byte order mark also read correctly. A file that is empty or holds only white space returns no output.
        .PARAMETER Path
        Specifies the path to the JSON file to convert. The path is used literally, so characters such as [ and ] aren't treated as wildcards.
        .PARAMETER Depth
        Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.
        .EXAMPLE
        Convert-OZOJsonFileToString -Path "$env:TEMP\example.json"
        This command reads the file example.json in the temporary folder and returns its content as one compressed JSON string.
        .INPUTS
        None. You can't pipe objects to this function.
        .OUTPUTS
        System.String. This function returns the compressed JSON string, or no output for an empty file.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonFileToString.md
        .NOTES
        A file saved in an ANSI code page (such as Windows-1252) that contains characters outside ASCII isn't valid UTF-8, so those characters are read as the Unicode replacement character. Save such files as UTF-8. A file holding just the JSON value null returns the text null in PowerShell 7 and no output in Windows PowerShell 5.1.
    #>

    # Parameters
    [CmdLetBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the path to the JSON file to convert. The path is used literally, so characters such as [ and ] aren't treated as wildcards.")][ValidateScript({Test-Path -LiteralPath $_})][String]$Path,
        [Parameter(Mandatory=$false,HelpMessage="Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.")][ValidateRange(1,100)][Int32]$Depth = 100
    )
    # Try to read the file and convert the JSON to a string
    Try {
        # Read the file as UTF-8 in both editions (a byte order mark, if present, selects its encoding instead); the path is resolved against the current PowerShell location, not the process's working folder
        [String]$Json = [System.IO.File]::ReadAllText($PSCmdlet.GetUnresolvedProviderPathFromPSPath($Path),(New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false))
        # Determine if the file is empty or holds only white space
        If ([String]::IsNullOrWhiteSpace($Json) -eq $true) {
            # File is empty or holds only white space; return no output, in both editions
            return
        }
        # Convert the JSON to objects
        $Object = (ConvertFrom-OZOJsonText -Json $Json)
        # Determine if the JSON is an array
        If ($Object -is [Array]) {
            # JSON is an array; drop the PSObject wrapper, which Windows PowerShell 5.1's ConvertTo-Json writes as {"value":...,"Count":...}
            $Object = $Object.PSObject.BaseObject
        }
        # Success; return the compressed JSON string
        return (ConvertTo-Json -InputObject $Object -Depth $Depth -Compress -ErrorAction Stop)
    } Catch {
        # Failure; rethrow the error to the caller
        Throw $_
    }
}

# Convert-OZOJsonStringToFile function
Function Convert-OZOJsonStringToFile {
    <#
        .SYNOPSIS
        Converts a JSON string to a formatted JSON file.
        .DESCRIPTION
        The Convert-OZOJsonStringToFile function converts a JSON string to formatted (indented) JSON and writes it to a file, replacing any file that already exists at that path. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the Depth parameter allows are converted to their string form. The function supports the WhatIf and Confirm parameters; with WhatIf, it still checks the JSON string (and throws an error if it isn't valid) but writes no file.
        .PARAMETER Path
        Specifies the path of the JSON file to write. The folder must already exist; a bare file name is written to the current location. The path is used literally, so characters such as [ and ] aren't treated as wildcards.
        .PARAMETER JsonString
        Specifies the JSON string to convert.
        .PARAMETER Depth
        Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.
        .PARAMETER Encoding
        Specifies the encoding of the file: UTF8BOM (UTF-8 with a byte order mark), UTF8NoBOM (UTF-8 without a byte order mark) or Unicode (UTF-16 little-endian with a byte order mark). When you omit it, the file is written with the default encoding of Set-Content, which is ANSI in Windows PowerShell 5.1 and UTF-8 without a byte order mark in PowerShell 7.
        .PARAMETER WhatIf
        Shows what would happen if the function runs. The JSON string is still checked, but no file is written.
        .PARAMETER Confirm
        Prompts you for confirmation before writing the file. The function's ConfirmImpact is Medium, so it doesn't prompt unless you use Confirm or set $ConfirmPreference to Medium or Low.
        .EXAMPLE
        Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
        This command writes the two objects in the JSON string to the file example.json in the temporary folder, as formatted JSON.
        .EXAMPLE
        Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '{"Name":"Tom"}' -Encoding UTF8NoBOM
        This command writes the JSON string to the file example.json in the temporary folder, encoded as UTF-8 without a byte order mark in both Windows PowerShell 5.1 and PowerShell 7.
        .EXAMPLE
        Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '{"Name":"Tom"}' -WhatIf
        This command checks the JSON string and shows which file it would write, without writing it.
        .INPUTS
        None. You can't pipe objects to this function.
        .OUTPUTS
        None. This function returns no output.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonStringToFile.md
    #>

    # Parameters
    [CmdLetBinding(SupportsShouldProcess=$true,ConfirmImpact="Medium")]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the path of the JSON file to write. The folder must already exist; a bare file name is written to the current location. The path is used literally, so characters such as [ and ] aren't treated as wildcards.")][ValidateScript({$Parent = (Split-Path -Path $_ -Parent); [String]::IsNullOrEmpty($Parent) -Or (Test-Path -LiteralPath $Parent)})][String]$Path,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the JSON string to convert.")][String]$JsonString,
        [Parameter(Mandatory=$false,HelpMessage="Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.")][ValidateRange(1,100)][Int32]$Depth = 100,
        [Parameter(Mandatory=$false,HelpMessage="Specifies the encoding of the file: UTF8BOM, UTF8NoBOM or Unicode. When you omit it, the file is written with the default encoding of Set-Content.")][ValidateSet("UTF8BOM","UTF8NoBOM","Unicode")][String]$Encoding
    )
    # Try to convert the JSON string and write the file
    Try {
        # Convert the JSON string to objects
        $Object = (ConvertFrom-OZOJsonText -Json $JsonString)
        # Determine if the JSON is an array
        If ($Object -is [Array]) {
            # JSON is an array; drop the PSObject wrapper, which Windows PowerShell 5.1's ConvertTo-Json writes as {"value":...,"Count":...}
            $Object = $Object.PSObject.BaseObject
        }
        # Convert the objects back to formatted JSON
        [String]$Json = (ConvertTo-Json -InputObject $Object -Depth $Depth -ErrorAction Stop)
        # Determine if the caller declined to write the file (-WhatIf, or No at a -Confirm prompt)
        If ($PSCmdlet.ShouldProcess($Path,"Write JSON file") -eq $false) {
            # Caller declined; write nothing
            return
        }
        # Determine if an encoding was requested
        If ([String]::IsNullOrEmpty($Encoding) -eq $true) {
            # No encoding was requested; write the file with the default encoding of Set-Content, as earlier versions did
            Set-Content -LiteralPath $Path -Value $Json -ErrorAction Stop
        } Else {
            # An encoding was requested; switch on Encoding to create the matching .NET encoding
            Switch ($Encoding) {
                "UTF8BOM" {
                    # Encoding is UTF8BOM; create a UTF-8 encoding that writes a byte order mark
                    $TextEncoding = (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $true)
                }
                "UTF8NoBOM" {
                    # Encoding is UTF8NoBOM; create a UTF-8 encoding without a byte order mark
                    $TextEncoding = (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false)
                }
                "Unicode" {
                    # Encoding is Unicode; create a little-endian UTF-16 encoding that writes a byte order mark
                    $TextEncoding = (New-Object -TypeName System.Text.UnicodeEncoding -ArgumentList $false,$true)
                }
            }
            # Write the file, ending with a line break as Set-Content does; the path is resolved against the current PowerShell location, not the process's working folder
            [System.IO.File]::WriteAllText($PSCmdlet.GetUnresolvedProviderPathFromPSPath($Path),($Json + [System.Environment]::NewLine),$TextEncoding)
        }
        # Success
    } Catch {
        # Failure; rethrow the error to the caller
        Throw $_
    }
}

# ConvertFrom-OZOJsonText function (private; not exported)
Function ConvertFrom-OZOJsonText {
    <#
        .SYNOPSIS
        Converts JSON text to objects without enumerating a top-level array.
        .DESCRIPTION
        The ConvertFrom-OZOJsonText function is a private helper; the module doesn't export it. PowerShell 7's ConvertFrom-Json enumerates a top-level array unless NoEnumerate is used, so a one-element array would lose its brackets and an empty one would vanish; Windows PowerShell 5.1 never enumerates it and has no NoEnumerate parameter. This function writes the result as one object. The caller must still unwrap an array with .PSObject.BaseObject before calling ConvertTo-Json, because output through the pipeline wraps it in a PSObject again.
        .PARAMETER Json
        Specifies the JSON text to convert.
        .INPUTS
        None. You can't pipe objects to this function.
        .OUTPUTS
        System.Object. This function returns the converted object, or the array of objects as one object.
    #>

    # Parameters
    [CmdletBinding()]
    Param (
        [Parameter(Mandatory=$true)][AllowEmptyString()][String]$Json
    )
    # Determine if ConvertFrom-Json has the NoEnumerate parameter (PowerShell 7.0 and later)
    If ((Get-Command -Name ConvertFrom-Json).Parameters.ContainsKey("NoEnumerate") -eq $true) {
        # ConvertFrom-Json has NoEnumerate; convert without enumerating
        $Object = (ConvertFrom-Json -InputObject $Json -NoEnumerate -ErrorAction Stop)
    } Else {
        # ConvertFrom-Json does not have NoEnumerate (Windows PowerShell 5.1, which doesn't enumerate); convert
        $Object = (ConvertFrom-Json -InputObject $Json -ErrorAction Stop)
    }
    # Write the result as one object, without enumerating an array
    $PSCmdlet.WriteObject($Object,$false)
}

# ConvertTo-OZOExcelLiteral function
Function ConvertTo-OZOExcelLiteral {
    <#
        .SYNOPSIS
        Converts text that starts with a formula or white space character to a value that Export-Excel writes as plain text.
        .DESCRIPTION
        The ConvertTo-OZOExcelLiteral function guards against formula injection (CWE-1236) when you write text from an untrusted source, such as Active Directory attributes or file names, to an Excel workbook with the Export-Excel command of the ImportExcel module. A string that starts with an equals sign (=), a plus sign (+), a minus sign (-), an at sign (@), a tab, a line feed, a vertical tab, a form feed, a carriage return or a space is returned wrapped in a System.Text.StringBuilder; Export-Excel writes a StringBuilder as the text of its ToString() method, so the cell shows exactly the original text and is never run as a formula or converted to a number. The white space characters are guarded because Export-Excel skips them when it reads text as a number, so text such as a line feed followed by 5 would otherwise become the number 5. Every other value is returned unchanged: a string that starts with any other character (including other Unicode spaces, such as a no-break space, which Export-Excel doesn't skip), an empty string, $null, and any value that isn't a string, such as a number, a date, a Boolean or a single character; an array passed to Value is returned as one object without being enumerated. The function doesn't put an apostrophe in front of the text, because an apostrophe shows in an .xlsx cell. Export-Excel also turns text that looks like a web address into a hyperlink; use its NoHyperLinkConversion parameter with the value * (ImportExcel 7.8.5 and later) to prevent that.
        .PARAMETER Value
        Specifies the value to convert. You can pipe values to this function.
        .EXAMPLE
        ConvertTo-OZOExcelLiteral -Value "=HYPERLINK(""http://example.com"",""Click"")"
        This command returns the text wrapped in a StringBuilder, so Export-Excel writes it as plain text instead of a formula.
        .EXAMPLE
        Get-ADUser -Filter * -Properties Description | Select-Object -Property Name,@{Name="Description";Expression={ConvertTo-OZOExcelLiteral -Value $_.Description}} | Export-Excel -Path "$env:TEMP\Users.xlsx" -NoHyperLinkConversion "*"
        This command writes each user's name and description to a workbook. Descriptions that start with a formula or white space character are written as plain text, and no text is turned into a hyperlink.
        .EXAMPLE
        "=1+1","Plain text",42 | ConvertTo-OZOExcelLiteral
        This command pipes three values to the function. It returns a StringBuilder holding =1+1, then the string Plain text and the number 42 unchanged.
        .INPUTS
        System.Object. You can pipe any value to this function.
        .OUTPUTS
        System.Text.StringBuilder or System.Object. This function returns a StringBuilder for each string that starts with a formula or white space character, and each other value unchanged.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/ConvertTo-OZOExcelLiteral.md
        .NOTES
        The formula characters checked are those listed by the OWASP guidance on CSV injection (https://owasp.org/www-community/attacks/CSV_Injection). The white space characters checked are the ones .NET skips at the start of a number in every culture (tab, line feed, vertical tab, form feed, carriage return and space), which Export-Excel in ImportExcel 7.8.10 was seen to convert to numbers. A string that holds only a number, such as 5, is returned unchanged, so Export-Excel still writes it as a number. A string that starts with a minus or plus sign and holds a number, such as -5, is also written as text rather than as a number. The PowerShell console shows a StringBuilder as a blank line; call its ToString() method to see the text. The guard protects the workbook as written: if someone edits the cell in Excel and presses Enter, or saves the workbook as CSV, Excel reads the text again and may treat it as a formula.
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([System.Text.StringBuilder],[Object])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the value to convert. You can pipe values to this function.",ValueFromPipeline=$true)][AllowNull()][AllowEmptyString()][AllowEmptyCollection()][Object]$Value
    )
    Process {
        # Determine if the value is a string that starts with a formula character, or with white space that Export-Excel skips when it reads a number (tab, line feed, vertical tab, form feed, carriage return or space)
        If ($Value -is [String] -And $Value -match '^[=+\-@\t\n\v\f\r\x20]') {
            # Value starts with a formula or white space character; return it wrapped in a StringBuilder so it is written as plain text
            return [System.Text.StringBuilder]::new([String]$Value)
        }
        # Return the value unchanged, as one object, without enumerating an array
        $PSCmdlet.WriteObject($Value,$false)
    }
}

# Get-OZODelimiterSubString function
Function Get-OZODelimiterSubString {
    <#
        .SYNOPSIS
        Gets the substrings found between start and end delimiters.
        .DESCRIPTION
        The Get-OZODelimiterSubString function returns a list of the substrings found between the Start and End delimiters. The delimiters can be single characters or longer strings, and can be identical or different. They're matched literally and case-sensitively, so characters such as [, ], * and ? and letters such as d or x have no special meaning. Substrings can span line breaks. If only one of the delimiters is found in the input string, the list contains one substring, as described for the Start and End parameters. If neither delimiter is found, or neither is given, the list contains the original string. If the delimiters are identical and appear only once, the list is empty. If both delimiters are found but every End comes before every Start (such as }a{), the list is empty, because an End before a Start isn't a pair. The function returns one list for each input string, so use an index such as [0] to get a substring.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Start
        Specifies the start delimiter. When you use Start without End, the function returns the text after the first Start, or the original string if it doesn't contain Start. When you use Start with End and the string doesn't contain Start, the function returns the text before End.
        .PARAMETER End
        Specifies the end delimiter. When you use End without Start, the function returns the text before the first End, or the original string if it doesn't contain End. When you use End with Start and the string doesn't contain End, the function returns the text after the first Start. When you use End with Start and the string contains End but not Start, the function returns the text before the first End, as it does for End alone.
        .EXAMPLE
        $subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}"
        $subStringsList[0]
        This command returns the list of substrings between { and }, and the second command shows the first one: 226da830-da5c-42af-83fd-37467b753ec6.
        .EXAMPLE
        Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}" | Select-Object -First 1
        This command shows 226da830-da5c-42af-83fd-37467b753ec6. The function writes the whole list as one object, so Select-Object -First 1 selects the list rather than its first item; it shows one substring here only because the list holds one.
        .EXAMPLE
        $subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start ":" -End ":"
        $subStringsList[0]
        $subStringsList[1]
        This command uses identical delimiters, so the list holds the text between each pair of neighbouring colons: 18 and 09-05.
        .EXAMPLE
        (Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@" -End ".dev")[0]
        This command uses a delimiter longer than one character and returns onezeroone.
        .EXAMPLE
        "server01.contoso.com","server02.contoso.com" | Get-OZODelimiterSubString -End "." | ForEach-Object { $_[0] }
        This command returns one list for each piped string and shows the text before the first full stop in each: server01 and server02.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.Collections.Generic.List[String]. This function returns one list of substrings for each input string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZODelimiterSubString.md
        .NOTES
        Thanks to a Stack Overflow question about returning a List[String] (https://stackoverflow.com/questions/67626879/system-collections-generic-liststring-as-return-value) for explaining how to write a function that consistently returns a List.
    #>

    # Parameters
    [CmdLetBinding()]
    [OutputType([System.Collections.Generic.List[String]])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to process. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$false,HelpMessage="Specifies the start delimiter.")][String]$Start,
        [Parameter(Mandatory=$false,HelpMessage="Specifies the end delimiter.")][String]$End
    )
    Process {
        # Create the results list
        [System.Collections.Generic.List[String]]$Results = @()
        # Note which delimiters were provided
        [Boolean]$HaveStart = ([String]::IsNullOrEmpty($Start) -eq $false)
        [Boolean]$HaveEnd = ([String]::IsNullOrEmpty($End) -eq $false)
        # Determine if only Start was provided
        If ($HaveStart -eq $true -And $HaveEnd -eq $false) {
            # Only Start was provided; determine if String contains Start
            If ($String.Contains($Start) -eq $true) {
                # String contains Start; add the substring following the first Start to the list
                $Results.Add($String.Substring($String.IndexOf($Start,[System.StringComparison]::Ordinal) + $Start.Length))
            } Else {
                # String does not contain Start; add the original unaltered string to the list
                $Results.Add($String)
            }
        # ElseIf determine if only End was provided
        } ElseIf ($HaveStart -eq $false -And $HaveEnd -eq $true) {
            # Only End was provided; determine if String contains End
            If ($String.Contains($End) -eq $true) {
                # String contains End; add the substring leading up to the first End to the list
                $Results.Add($String.Substring(0,$String.IndexOf($End,[System.StringComparison]::Ordinal)))
            } Else {
                # String does not contain End; add the original unaltered string to the list
                $Results.Add($String)
            }
        # ElseIf determine if neither Start nor End was provided
        } ElseIf ($HaveStart -eq $false -And $HaveEnd -eq $false) {
            # Neither was provided; add the original unaltered string to the list
            $Results.Add($String)
        } Else {
            # Start and End were both provided; escape them for use in regular expressions, so they match literally
            [String]$StartPattern = [Regex]::Escape($Start)
            [String]$EndPattern = [Regex]::Escape($End)
            # Split the string on Start; .NET Framework has no String.Split(String) overload, so use the String[] overload in both editions
            [String[]]$Parts = $String.Split([String[]]@($Start),[System.StringSplitOptions]::None)
            # Determine if Start and End are identical and appear at least twice in String
            If ($Start -ceq $End -And $Parts.Count -ge 3) {
                # Start and End are identical and appear at least twice; iterate over the middle parts, which lie between neighbouring delimiters
                For ($Count = 1; $Count -lt ($Parts.Count - 1); $Count++) {
                    # Add the part to the list
                    $Results.Add($Parts[$Count])
                }
            # ElseIf determine if String contains Start and End
            } ElseIf ($String.Contains($Start) -eq $true -And $String.Contains($End) -eq $true) {
                # String contains Start and End; iterate over the matches between them, with Singleline so a match can cross line breaks
                ForEach ($Match in [Regex]::Matches($String,("(?<=" + $StartPattern + ").+?(?=" + $EndPattern + ")"),[System.Text.RegularExpressions.RegexOptions]::Singleline)) {
                    # Add the match to the list
                    $Results.Add($Match.Value)
                }
            # ElseIf determine if String contains only Start
            } ElseIf ($String.Contains($Start) -eq $true) {
                # String contains only Start; add the substring following the first Start to the list, as when Start is used alone
                $Results.Add($String.Substring($String.IndexOf($Start,[System.StringComparison]::Ordinal) + $Start.Length))
            # ElseIf determine if String contains only End
            } ElseIf ($String.Contains($End) -eq $true) {
                # String contains only End; add the substring leading up to the first End to the list, as when End is used alone
                $Results.Add($String.Substring(0,$String.IndexOf($End,[System.StringComparison]::Ordinal)))
            } Else {
                # String contains neither Start nor End; add the original unaltered string to the list
                $Results.Add($String)
            }
        }
        # Return the list as one object
        $PSCmdlet.WriteObject($Results)
    }
}

# Get-OZOEndSubString function
Function Get-OZOEndSubString {
    <#
        .SYNOPSIS
        Gets the last characters of a string.
        .DESCRIPTION
        The Get-OZOEndSubString function returns the last Length characters of a string. If Length is greater than the length of the string, the function returns the original string.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Length
        Specifies the number of characters to return, from 0 up. A negative Length is rejected when the parameters are bound.
        .EXAMPLE
        Get-OZOEndSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
        This command returns the last 8 characters of the string: azy dog.
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOEndSubString -Length 8
        This command pipes the string to the function and returns the same result.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.String. This function returns one string for each input string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOEndSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to process. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return, from 0 up.")][ValidateRange(0,[Int32]::MaxValue)][Int32]$Length
    )
    Process {
        # Determine if Length is less than or equal to the length of String
        If ($Length -le $String.Length) {
            # Length is less than or equal to the length of String; return the last Length characters
            return $String.Substring($String.Length - $Length)
        } Else {
            # Length is greater than the length of String; return the original string
            return $String
        }
    }
}

# Get-OZOIndexSubString function
Function Get-OZOIndexSubString {
    <#
        .SYNOPSIS
        Gets the characters of a string from a starting position.
        .DESCRIPTION
        The Get-OZOIndexSubString function returns up to Length characters of a string, starting with the character at position Index. Positions start at 1, and an Index of 0 means the same as 1. If fewer than Length characters remain from Index to the end of the string, the function returns the rest of the string. A Length of 0 returns an empty string. If Index is greater than the length of the string, the function returns no output.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Index
        Specifies the position of the first character to return, where the first character of the string is at position 1. An Index of 0 means the same as 1. A negative Index is rejected when the parameters are bound.
        .PARAMETER Length
        Specifies the number of characters to return, from 0 up. A negative Length is rejected when the parameters are bound.
        .EXAMPLE
        Get-OZOIndexSubString -String "The quick brown fox jumps over the lazy dog." -Index 8 -Length 4
        This command returns 4 characters starting with the eighth: ck b.
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOIndexSubString -Index 8 -Length 4
        This command pipes the string to the function and returns the same result.
        .EXAMPLE
        Get-OZOIndexSubString -String "Hello" -Index 5 -Length 3
        This command starts at the last character, so only one character remains, and returns o.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.String. This function returns one string for each input string whose length is at least Index, and no output for a shorter string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOIndexSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to process. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the position of the first character to return, where the first character of the string is at position 1. An Index of 0 means the same as 1.")][ValidateRange(0,[Int32]::MaxValue)][Int32]$Index,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return, from 0 up.")][ValidateRange(0,[Int32]::MaxValue)][Int32]$Length
    )
    Process {
        # Determine if Index is 0 or 1
        If ($Index -eq 0 -Or $Index -eq 1) {
            # Index is 0 or 1; return the result of Get-OZOStartSubString
            return (Get-OZOStartSubString -String $String -Length $Length)
        # ElseIf determine if Index is less than or equal to the length of String
        } ElseIf ($Index -le $String.Length) {
            # Index is within String; convert it to a zero-based start in a new variable, because Index must stay unchanged for the next pipeline item
            [Int32]$StartIndex = $Index - 1
            # Determine if Length characters remain from StartIndex to the end of String
            If ($Length -le ($String.Length - $StartIndex)) {
                # Length characters remain; return Length characters from StartIndex
                return $String.Substring($StartIndex,$Length)
            } Else {
                # Fewer than Length characters remain; return the rest of String from StartIndex
                return $String.Substring($StartIndex)
            }
        }
        # Index is past the end of String; return no output
    }
}

# Get-OZOReverseString function
Function Get-OZOReverseString {
    <#
        .SYNOPSIS
        Reverses a string.
        .DESCRIPTION
        The Get-OZOReverseString function returns the characters of a string in reverse order. It reverses text elements rather than single UTF-16 code units, so a character made of a surrogate pair (such as an emoji) or a base character with combining marks (such as e with a combining acute accent) stays intact.
        .PARAMETER String
        Specifies the string to reverse. You can pipe strings to this function.
        .EXAMPLE
        Get-OZOReverseString -String "Hello, world"
        This command returns the reversed string: dlrow ,olleH.
        .EXAMPLE
        "Hello, world" | Get-OZOReverseString
        This command pipes the string to the function and returns the same result.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.String. This function returns one string for each input string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOReverseString.md
        .NOTES
        Windows PowerShell 5.1 uses the .NET Framework's older text-element rules, so emoji sequences joined with a zero-width joiner, flags and skin-tone modifiers can still be split there. PowerShell 7 keeps them together.
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param(
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to reverse. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String
    )
    Process {
        # Find where each text element starts, so surrogate pairs and combining marks are kept together (works in .NET Framework and .NET)
        [Int32[]]$Starts = [System.Globalization.StringInfo]::ParseCombiningCharacters($String)
        # Create a string builder for the reversed text
        $Gnirts = (New-Object -TypeName System.Text.StringBuilder -ArgumentList $String.Length)
        # Iterate over the text elements from the last to the first
        For ($Count = $Starts.Count - 1; $Count -ge 0; $Count--) {
            # Determine if this is the last text element
            If ($Count -eq ($Starts.Count - 1)) {
                # Text element is the last; it runs to the end of String
                [Int32]$ElementEnd = $String.Length
            } Else {
                # Text element is not the last; it runs to the start of the next one
                [Int32]$ElementEnd = $Starts[$Count + 1]
            }
            # Append the text element to the string builder
            $null = $Gnirts.Append($String,$Starts[$Count],($ElementEnd - $Starts[$Count]))
        }
        # Return the reversed text elements as one string
        return $Gnirts.ToString()
    }
}

# Get-OZOStartSubString function
Function Get-OZOStartSubString {
    <#
        .SYNOPSIS
        Gets the first characters of a string.
        .DESCRIPTION
        The Get-OZOStartSubString function returns the first Length characters of a string. If Length is greater than the length of the string, the function returns the original string.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Length
        Specifies the number of characters to return, from 0 up. A negative Length is rejected when the parameters are bound.
        .EXAMPLE
        Get-OZOStartSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
        This command returns the first 8 characters of the string: The quic.
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOStartSubString -Length 8
        This command pipes the string to the function and returns the same result.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.String. This function returns one string for each input string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOStartSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to process. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return, from 0 up.")][ValidateRange(0,[Int32]::MaxValue)][Int32]$Length
    )
    Process {
        # Determine if Length is less than or equal to the length of String
        If ($Length -le $String.Length) {
            # Length is less than or equal to the length of String; return the first Length characters
            return $String.Substring(0,$Length)
        } Else {
            # Length is greater than the length of String; return the original string
            return $String
        }
    }
}

# Export the public functions
Export-ModuleMember -Function `
    Convert-OZOJsonFileToString,
    Convert-OZOJsonStringToFile,
    ConvertTo-OZOExcelLiteral,
    Get-OZODelimiterSubString,
    Get-OZOEndSubString,
    Get-OZOIndexSubString,
    Get-OZOReverseString,
    Get-OZOStartSubString
