# Copyright (C) 2024-2026 Andy Lievertz
# This module is free software, released under the GNU General Public License,
# version 2 only (GPL-2.0-only). It comes with no warranty, to the extent permitted
# by law; see sections 11 and 12 of the licence:
# https://www.gnu.org/licenses/old-licenses/gpl-2.0.html
# SPDX-License-Identifier: GPL-2.0-only

# Use strict mode for the whole module
Set-StrictMode -Version Latest

Function Convert-OZOJsonFileToString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Converts a JSON file to a string.
        .PARAMETER Path
        The path to the JSON file to convert.
        .PARAMETER Depth
        The number of levels of nested objects to keep, from 1 to 100. The default is 100. Deeper levels are converted to their string form.
        .EXAMPLE
        Convert-OZOJsonFileToString -Path "C:\Temp\example.json"
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonFileToString.md
    #>

    # Parameters
    [CmdLetBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The path to the JSON file to convert")][ValidateScript({Test-Path -LiteralPath $_})][String]$Path,
        [Parameter(Mandatory=$false,HelpMessage="The number of levels of nested objects to keep")][ValidateRange(1,100)][Int32]$Depth = 100
    )
    # Try to convert to a string
    Try {
        # Read the file and convert the JSON to objects
        $Object = (ConvertFrom-OZOJsonText -Json (Get-Content -LiteralPath $Path -Raw -ErrorAction Stop))
        # Determine if the JSON is an array
        If ($Object -is [Array]) {
            # JSON is an array; drop the PSObject wrapper, which Windows PowerShell 5.1's ConvertTo-Json writes as {"value":...,"Count":...}
            $Object = $Object.PSObject.BaseObject
        }
        # Success; return the compressed JSON string
        return (ConvertTo-Json -InputObject $Object -Depth $Depth -Compress -ErrorAction Stop)
    } Catch {
        # Failure
        Throw $_
    }
}

Function Convert-OZOJsonStringToFile {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Converts a JSON string to a file.
        .PARAMETER JsonString
        The JSON string to convert.
        .PARAMETER Path
        The path for the output JSON file.
        .PARAMETER Depth
        The number of levels of nested objects to keep, from 1 to 100. The default is 100. Deeper levels are converted to their string form.
        .PARAMETER Encoding
        The file encoding: UTF8BOM, UTF8NoBOM or Unicode (UTF-16 LE with a byte order mark). When omitted, the file is written with the default encoding of Set-Content, which differs between Windows PowerShell 5.1 (ANSI) and PowerShell 7 (UTF-8 without a byte order mark).
        .EXAMPLE
        Convert-OZOJsonStringtoFile -Path "C:\Temp\example.json" -JsonString '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
        .EXAMPLE
        Convert-OZOJsonStringtoFile -Path "C:\Temp\example.json" -JsonString '{"Name":"Tom"}' -Encoding UTF8NoBOM
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonStringToFile.md
    #>

    # Parameters
    [CmdLetBinding()]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The path to the JSON file to convert")][ValidateScript({$Parent = (Split-Path -Path $_ -Parent); [String]::IsNullOrEmpty($Parent) -Or (Test-Path -LiteralPath $Parent)})][String]$Path,
        [Parameter(Mandatory=$true,HelpMessage="The JSON string to convert")][String]$JsonString,
        [Parameter(Mandatory=$false,HelpMessage="The number of levels of nested objects to keep")][ValidateRange(1,100)][Int32]$Depth = 100,
        [Parameter(Mandatory=$false,HelpMessage="The file encoding")][ValidateSet("UTF8BOM","UTF8NoBOM","Unicode")][String]$Encoding
    )
    # Try to export the JSON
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
        # Determine if an encoding was requested
        If ([String]::IsNullOrEmpty($Encoding) -eq $true) {
            # No encoding requested; write the file with the default encoding of Set-Content, as earlier versions did
            Set-Content -LiteralPath $Path -Value $Json -ErrorAction Stop
        } Else {
            # Encoding requested; switch on Encoding to create the .NET encoding
            Switch ($Encoding) {
                "UTF8BOM"   { $TextEncoding = (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $true) }
                "UTF8NoBOM" { $TextEncoding = (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false) }
                "Unicode"   { $TextEncoding = (New-Object -TypeName System.Text.UnicodeEncoding -ArgumentList $false,$true) }
            }
            # Write the file, ending with a line break as Set-Content does; the path is resolved against the current PowerShell location, not the process's working folder
            [System.IO.File]::WriteAllText($PSCmdlet.GetUnresolvedProviderPathFromPSPath($Path),($Json + [System.Environment]::NewLine),$TextEncoding)
        }
    } Catch {
        Throw $_
    }
}

Function ConvertFrom-OZOJsonText {
    <#
        .SYNOPSIS
        Converts JSON text to objects without enumerating a top-level array. Not exported.
        .DESCRIPTION
        PowerShell 7's ConvertFrom-Json enumerates a top-level array unless -NoEnumerate is given, so a one-element array would lose its brackets and an empty one would vanish; Windows PowerShell 5.1 never enumerates it and has no -NoEnumerate. The function writes the result as one object. The caller must still unwrap an array with .PSObject.BaseObject before ConvertTo-Json, because output through the pipeline wraps it in a PSObject again.
        .PARAMETER Json
        The JSON text to convert.
    #>
    [CmdletBinding()]
    Param (
        [Parameter(Mandatory=$true)][AllowEmptyString()][String]$Json
    )
    # Determine if ConvertFrom-Json has -NoEnumerate (PowerShell 7.0 and later)
    If ((Get-Command -Name ConvertFrom-Json).Parameters.ContainsKey("NoEnumerate") -eq $true) {
        # It has; convert without enumerating
        $Object = (ConvertFrom-Json -InputObject $Json -NoEnumerate -ErrorAction Stop)
    } Else {
        # It hasn't (Windows PowerShell 5.1, which doesn't enumerate); convert
        $Object = (ConvertFrom-Json -InputObject $Json -ErrorAction Stop)
    }
    # Write the result as one object, without enumerating an array
    $PSCmdlet.WriteObject($Object,$false)
}

Function Get-OZODelimiterSubString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Returns a list of strings found between Start and End delimiters. The delimiters may be characters or strings, and may be identical or different. If only the Start or End delimiter is found in the input string, the resulting list will contain a single substring (see parameters below for more detail). If neither delimiter is found in the input string, the returned list will contain the original unaltered string. Delimiters are matched exactly and case-sensitively.
        .PARAMETER String
        The string to process. Accepts pipeline input.
        .PARAMETER Start
        The start delimiter string. When "Start" is provided and "End" is not provided, the string following "Start" is returned; and if the input string does not contain "Start", the original string is returned. When "Start" is used with "End" and the input string does not contain "Start", the string leading up to "End" is returned.
        .PARAMETER End
        The end delimiter string. When "End" is provided and "Start" is not provided, the string leading up to "End" is returned; and if the input string does not contain "End", the original string is returned. When "End" is used with "Start" and the input string does not contain "End", the string following "Start" is returned.
        .EXAMPLE
        $subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}"
        $subStringsList[0]
        226da830-da5c-42af-83fd-37467b753ec6
        .EXAMPLE
        Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}" | Select-Object -First 1
        226da830-da5c-42af-83fd-37467b753ec6
        .EXAMPLE
        $subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start ":" -End ":"
        $subStringsList[0]
        18
        $subStringsList[1]
        09-05
        .EXAMPLE
        (Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@" -End ".dev")[0]
        onezeroone
        .OUTPUTS
        System.Collections.Generic.List[String]
        .NOTES
        Thanks to this Stack Overflow post (https://stackoverflow.com/questions/67626879/system-collections-generic-liststring-as-return-value that helped me understand how to write a function that consistently returns a List.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZODelimiterSubstring.md
    #>

    # Parameters
    [CmdLetBinding()]
    [OutputType([System.Collections.Generic.List[String]])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The string to parse",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$false,HelpMessage="The starting delimiter string")][String]$Start,
        [Parameter(Mandatory=$false,HelpMessage="The ending delimiter string")][String]$End
    )
    Process {
        # Variables
        [System.Collections.Generic.List[String]]$Results = @()
        [Boolean]$HaveStart = ([String]::IsNullOrEmpty($Start) -eq $false)
        [Boolean]$HaveEnd = ([String]::IsNullOrEmpty($End) -eq $false)
        # Determine if we have Start and not have End
        If ($HaveStart -eq $true -And $HaveEnd -eq $false) {
            # We have Start and not have End; determine if String contains Start
            If ($String.Contains($Start) -eq $true) {
                # String contains Start; return the substring following the first Start
                $Results.Add($String.Substring($String.IndexOf($Start,[System.StringComparison]::Ordinal) + $Start.Length))
            } Else {
                # String does not contain Start; return the original unaltered string
                $Results.Add($String)
            }
        # Determine if we not have Start and have End
        } ElseIf ($HaveStart -eq $false -And $HaveEnd -eq $true) {
            # We have End and not have Start; determine if String contains End
            If ($String.Contains($End) -eq $true) {
                # String contains End; return the substring leading up to the first End
                $Results.Add($String.Substring(0,$String.IndexOf($End,[System.StringComparison]::Ordinal)))
            } Else {
                # String does not contain End; return the original unaltered string
                $Results.Add($String)
            }
        # Determine if we have neither Start nor End
        } ElseIf ($HaveStart -eq $false -And $HaveEnd -eq $false) {
            # We have neither; return the original unaltered string
            $Results.Add($String)
        # We have Start and End
        } Else {
            # Escape the delimiters for use in regular expressions, so they match literally
            [String]$StartPattern = [Regex]::Escape($Start)
            [String]$EndPattern = [Regex]::Escape($End)
            # Split the string on Start; .NET Framework has no String.Split(String) overload, so use the String[] overload in both editions
            [String[]]$Parts = $String.Split([String[]]@($Start),[System.StringSplitOptions]::None)
            # Determine if Start and End are identical, and appears at least twice in the input string
            If ($Start -ceq $End -And $Parts.Count -ge 3) {
                # Start and End are identical and appears at least twice in the string; return the middle set
                For ($Count = 1; $Count -lt ($Parts.Count - 1); $Count++) {
                    $Results.Add($Parts[$Count])
                }
            # Determine if the string contains Start and End
            } ElseIf ($String.Contains($Start) -eq $true -And $String.Contains($End) -eq $true) {
                # String contains Start and End; add each of the results to the List
                ForEach ($Match in [Regex]::Matches($String,("(?<=" + $StartPattern + ").+?(?=" + $EndPattern + ")"))) {
                    $Results.Add($Match.Value)
                }
            # Determine if String contains only Start
            } ElseIf ($String.Contains($Start) -eq $true) {
                # String contains only Start; add the string following the first instance of Start to the list
                $Results.Add([Regex]::Match($String,("(?<=" + $StartPattern + ").*")).Value)
            # Determine if String contains only End
            } ElseIf ($String.Contains($End) -eq $true) {
                # String contains only End; add the string leading up to End to the list
                $Results.Add([Regex]::Match($String,(".*(?=" + $EndPattern + ")")).Value)
            # None of the above apply
            } Else {
                # Neither Start or End appear in String; return the original unaltered string
                $Results.Add($String)
            }
        }
        # Return the list as one object
        $PSCmdlet.WriteObject($Results)
    }
}

Function Get-OZOEndSubString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Returns the last "Length" characters of a string. If Length is longer than String, the original string is returned.
        .PARAMETER String
        The string to parse. Accepts pipeline input.
        .PARAMETER Length
        The number of characters to return.
        .EXAMPLE
        Get-OZOEndSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
        azy dog.
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOEndSubString -Length 8
        azy dog.
        .OUTPUTS
        System.String
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOEndSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The string to parse",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="The number of characters to return")][Int32]$Length
    )
    Process {
        # Determine if Length is shorter than or equal to String length
        If ($Length -le $String.Length) {
            # Length is shorter than or equal to String length; return the desired substring
            return $String.Substring($String.Length - $Length)
        } Else {
            # Length is *not* shorter than or equal to String length
            return $String
        }
    }
}

Function Get-OZOIndexSubString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Returns the inner part of a string based on a starting index and length. If the length between the start index and the end of the string is longer than Length, the string trailing the start index is returned. If Length is longer than String, the original string is returned.
        .PARAMETER String
        The string to process. Accepts pipeline input.
        .PARAMETER Index
        The starting character index.
        .PARAMETER Length
        The number of characters to return.
        .EXAMPLE
        Get-OZOIndexSubString -String "The quick brown fox jumps over the lazy dog." -Index 8 -Length 4
        ck b
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOIndexSubString -Index 8 -Length 4
        ck b
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOIndexSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The string to parse",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="The starting character number")][Int32]$Index,
        [Parameter(Mandatory=$true,HelpMessage="The number of characters to return")][Int32]$Length
    )
    Process {
        # Determine if Start = or Start = 1
        If ($Index -eq 0 -Or $Index -eq 1) {
            # Start is 0 or 1; call Get-OZOStartSubString
            return (Get-OZOStartSubString -String $String -Length $Length)
        } ElseIf ($Index -eq $String.Length) {
            # Start character is equal to the length of String; return the last character
            return $String.Substring($String.Length - 1)
        } ElseIf ($Index -lt $String.Length) {
            # Shift Start to be inclusive, in a new variable, because Index must stay unchanged for the next pipeline item
            [Int32]$StartIndex = $Index - 1
            # Determine that the start character is shorter than String length
            If ($StartIndex -lt $String.Length) {
                # Start character shorter than String length; determine that the difference length is less than or equal to Length
                If ($Length -le ($String.Length - $StartIndex)) {
                    # Difference length is less than or equal to Length; return the desired substring
                    return $String.Substring($StartIndex,$Length)
                } Else {
                    # Difference length is *not* less than or equal to Length; return the substring starting at StartCharacter
                    return $String.Substring($String.Length - ($String.Length - $StartIndex))
                }
            } Else {
                # Start character is *not* less than the length of the string; return the original String
                return $String
            }
        }
    }
}

Function Get-OZOReverseString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Returns the reverse of a given string.
        .PARAMETER String
        The string to reverse
        .EXAMPLE
        Get-OZOReverseString -String "Hello, world"
        dlrow ,olleH
        .EXAMPLE
        "Hello, world" | Get-OZOReverseString
        dlrow ,olleH
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOReverseString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param(
        [Parameter(Mandatory=$true,HelpMessage="The string to reverse",ValueFromPipeline=$true)][String]$String
    )
    Process {
        # Convert the string to a character array
        [Array]$Gnirts = $String.ToCharArray()
        # Reverse the character array
        [Array]::Reverse($Gnirts)
        # return the joined elements of the character array
        return -Join $Gnirts
    }
}

Function Get-OZOStartSubString {
    <#
        .SYNOPSIS
        See description.
        .DESCRIPTION
        Returns the first "Length" characters of a string. If Length is longer than String, the original string is returned.
        .PARAMETER String
        The string to parse. Accepts pipeline input.
        .PARAMETER Length
        The number of characters to return.
        .EXAMPLE
        Get-OZOStartSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
        The quic
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOStartSubString -Length 8
        The quic
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOStartSubString.md
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="The string to parse",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="The number of characters to return")][Int32]$Length
    )
    Process {
        # Determine if Length shorter than or or equal to String length
        If ($Length -le $String.Length) {
            # Length is shorter than or equal to String length; return the desired substring
            return $String.Substring(0,$Length)
        } Else {
            # Length is *not* shorter tahn equal to String length; return String
            return $String
        }
    }
}

Export-ModuleMember -Function `
    Convert-OZOJsonFileToString,
    Convert-OZOJsonStringToFile,
    Get-OZODelimiterSubString,
    Get-OZOEndSubString,
    Get-OZOIndexSubString,
    Get-OZOReverseString,
    Get-OZOStartSubString
