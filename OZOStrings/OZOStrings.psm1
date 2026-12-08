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
        The Convert-OZOJsonFileToString function reads a JSON file and returns its content as one compressed JSON string, with the white space between elements removed. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the Depth parameter allows are converted to their string form.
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
        System.String. This function returns the compressed JSON string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonFileToString.md
        .NOTES
        Known issue: Windows PowerShell 5.1 reads a UTF-8 file that has no byte order mark as ANSI, so characters outside ASCII are garbled there. PowerShell 7 reads it correctly.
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
        The Convert-OZOJsonStringToFile function converts a JSON string to formatted (indented) JSON and writes it to a file, replacing any file that already exists at that path. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the Depth parameter allows are converted to their string form.
        .PARAMETER Path
        Specifies the path of the JSON file to write. The folder must already exist; a bare file name is written to the current location. The path is used literally, so characters such as [ and ] aren't treated as wildcards.
        .PARAMETER JsonString
        Specifies the JSON string to convert.
        .PARAMETER Depth
        Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.
        .PARAMETER Encoding
        Specifies the encoding of the file: UTF8BOM (UTF-8 with a byte order mark), UTF8NoBOM (UTF-8 without a byte order mark) or Unicode (UTF-16 little-endian with a byte order mark). When you omit it, the file is written with the default encoding of Set-Content, which is ANSI in Windows PowerShell 5.1 and UTF-8 without a byte order mark in PowerShell 7.
        .EXAMPLE
        Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
        This command writes the two objects in the JSON string to the file example.json in the temporary folder, as formatted JSON.
        .EXAMPLE
        Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '{"Name":"Tom"}' -Encoding UTF8NoBOM
        This command writes the JSON string to the file example.json in the temporary folder, encoded as UTF-8 without a byte order mark in both Windows PowerShell 5.1 and PowerShell 7.
        .INPUTS
        None. You can't pipe objects to this function.
        .OUTPUTS
        None. This function returns no output.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Convert-OZOJsonStringToFile.md
    #>

    # Parameters
    [CmdLetBinding()]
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

# Get-OZODelimiterSubString function
Function Get-OZODelimiterSubString {
    <#
        .SYNOPSIS
        Gets the substrings found between start and end delimiters.
        .DESCRIPTION
        The Get-OZODelimiterSubString function returns a list of the substrings found between the Start and End delimiters. The delimiters can be single characters or longer strings, and can be identical or different. They're matched literally and case-sensitively, so characters such as [, ], * and ? and letters such as d or x have no special meaning. If only one of the delimiters is found in the input string, the list contains one substring, as described for the Start and End parameters. If neither delimiter is found, or neither is given, the list contains the original string. If the delimiters are identical and appear only once, the list is empty. The function returns one list for each input string, so use an index such as [0] to get a substring.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Start
        Specifies the start delimiter. When you use Start without End, the function returns the text after the first Start, or the original string if it doesn't contain Start. When you use Start with End and the string doesn't contain Start, the function returns the text before End.
        .PARAMETER End
        Specifies the end delimiter. When you use End without Start, the function returns the text before the first End, or the original string if it doesn't contain End. When you use End with Start and the string doesn't contain End, the function returns the text after the first Start.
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
        Known issue: with both delimiters given and only End found, the function returns the text before the last End, while End alone returns the text before the first End. Thanks to a Stack Overflow question about returning a List[String] (https://stackoverflow.com/questions/67626879/system-collections-generic-liststring-as-return-value) for explaining how to write a function that consistently returns a List.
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
                # String contains Start and End; iterate over the matches between them
                ForEach ($Match in [Regex]::Matches($String,("(?<=" + $StartPattern + ").+?(?=" + $EndPattern + ")"))) {
                    # Add the match to the list
                    $Results.Add($Match.Value)
                }
            # ElseIf determine if String contains only Start
            } ElseIf ($String.Contains($Start) -eq $true) {
                # String contains only Start; add the string following the first Start to the list
                $Results.Add([Regex]::Match($String,("(?<=" + $StartPattern + ").*")).Value)
            # ElseIf determine if String contains only End
            } ElseIf ($String.Contains($End) -eq $true) {
                # String contains only End; add the string leading up to the last End to the list
                $Results.Add([Regex]::Match($String,(".*(?=" + $EndPattern + ")")).Value)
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
        Specifies the number of characters to return.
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
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return.")][Int32]$Length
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
        The Get-OZOIndexSubString function returns up to Length characters of a string, starting with the character at position Index. Positions start at 1, and an Index of 0 means the same as 1. If fewer than Length characters remain from Index to the end of the string, the function returns the rest of the string.
        .PARAMETER String
        Specifies the string to process. You can pipe strings to this function.
        .PARAMETER Index
        Specifies the position of the first character to return, where the first character of the string is at position 1. An Index of 0 means the same as 1.
        .PARAMETER Length
        Specifies the number of characters to return.
        .EXAMPLE
        Get-OZOIndexSubString -String "The quick brown fox jumps over the lazy dog." -Index 8 -Length 4
        This command returns 4 characters starting with the eighth: ck b.
        .EXAMPLE
        "The quick brown fox jumps over the lazy dog." | Get-OZOIndexSubString -Index 8 -Length 4
        This command pipes the string to the function and returns the same result.
        .INPUTS
        System.String. You can pipe strings to this function.
        .OUTPUTS
        System.String. This function returns one string for each input string.
        .LINK
        https://github.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/Get-OZOIndexSubString.md
        .NOTES
        Known issues: when Index is greater than the length of the string, the function returns no output; a negative Index causes an error.
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param (
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to process. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the position of the first character to return, where the first character of the string is at position 1. An Index of 0 means the same as 1.")][Int32]$Index,
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return.")][Int32]$Length
    )
    Process {
        # Determine if Index is 0 or 1
        If ($Index -eq 0 -Or $Index -eq 1) {
            # Index is 0 or 1; return the result of Get-OZOStartSubString
            return (Get-OZOStartSubString -String $String -Length $Length)
        # ElseIf determine if Index equals the length of String
        } ElseIf ($Index -eq $String.Length) {
            # Index equals the length of String; return the last character
            return $String.Substring($String.Length - 1)
        # ElseIf determine if Index is less than the length of String
        } ElseIf ($Index -lt $String.Length) {
            # Index is less than the length of String; convert it to a zero-based start in a new variable, because Index must stay unchanged for the next pipeline item
            [Int32]$StartIndex = $Index - 1
            # Determine if StartIndex is less than the length of String
            If ($StartIndex -lt $String.Length) {
                # StartIndex is less than the length of String; determine if Length characters remain from StartIndex to the end of String
                If ($Length -le ($String.Length - $StartIndex)) {
                    # Length characters remain; return Length characters from StartIndex
                    return $String.Substring($StartIndex,$Length)
                } Else {
                    # Fewer than Length characters remain; return the rest of String from StartIndex
                    return $String.Substring($String.Length - ($String.Length - $StartIndex))
                }
            } Else {
                # StartIndex is not less than the length of String; return the original string
                return $String
            }
        }
    }
}

# Get-OZOReverseString function
Function Get-OZOReverseString {
    <#
        .SYNOPSIS
        Reverses a string.
        .DESCRIPTION
        The Get-OZOReverseString function returns the characters of a string in reverse order.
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
    #>

    # Parameters
    [CmdletBinding()]
    [OutputType([String])]
    Param(
        [Parameter(Mandatory=$true,HelpMessage="Specifies the string to reverse. You can pipe strings to this function.",ValueFromPipeline=$true)][String]$String
    )
    Process {
        # Convert the string to a character array
        [Array]$Gnirts = $String.ToCharArray()
        # Reverse the character array
        [Array]::Reverse($Gnirts)
        # Return the reversed characters joined as one string
        return -Join $Gnirts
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
        Specifies the number of characters to return.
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
        [Parameter(Mandatory=$true,HelpMessage="Specifies the number of characters to return.")][Int32]$Length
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
    Get-OZODelimiterSubString,
    Get-OZOEndSubString,
    Get-OZOIndexSubString,
    Get-OZOReverseString,
    Get-OZOStartSubString
