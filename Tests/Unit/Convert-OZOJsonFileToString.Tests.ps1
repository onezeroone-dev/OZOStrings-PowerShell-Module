BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    # Define a function that writes a JSON file in TestDrive and returns its path
    Function Write-OZOTestJsonFile {
        Param ([String]$Json, [String]$Name = "test.json", [Switch]$ByteOrderMark)
        $Path = Join-Path -Path $TestDrive -ChildPath $Name
        [System.IO.File]::WriteAllText($Path, $Json, (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $ByteOrderMark.IsPresent))
        return $Path
    }
}

Describe "Convert-OZOJsonFileToString" {
    It "converts the help example's file to a compressed string" {
        $Path = Write-OZOTestJsonFile -Json "[`r`n  {`"Name`": `"Tom`", `"EmployeeID`": 10},`r`n  {`"Name`": `"Jerry`", `"EmployeeID`": 20}`r`n]"
        Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
    }
    It "returns a String" {
        $Path = Write-OZOTestJsonFile -Json '{"a":1}'
        (Convert-OZOJsonFileToString -Path $Path).GetType() | Should -Be ([String])
    }
    It "keeps a top-level scalar" {
        $Path = Write-OZOTestJsonFile -Json '"x"'
        Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '"x"'
    }
    It "keeps a two-element array" {
        $Path = Write-OZOTestJsonFile -Json '[1,2]'
        Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '[1,2]'
    }
    It "keeps Unicode text from a UTF-8 file with a byte order mark" {
        $Path = Write-OZOTestJsonFile -Json ('{"name":"' + [char]0x00E9 + [char]0x4E2D + '"}') -ByteOrderMark
        ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).name | Should -BeExactly ([String][char]0x00E9 + [char]0x4E2D)
    }
    It "keeps Unicode text from a UTF-8 file without a byte order mark (PowerShell 7 only)" {
        # Windows PowerShell 5.1's Get-Content reads a file without a byte order mark as ANSI, so the text is garbled there; fixing it would change how 5.1 reads ANSI files that work today, so it waits for the human (KNOWLEDGE.md)
        If ($PSVersionTable.PSEdition -ne "Core") {
            Set-ItResult -Skipped -Because "Windows PowerShell 5.1 reads UTF-8 without a byte order mark as ANSI; open question for the human"
            return
        }
        $Path = Write-OZOTestJsonFile -Json ('{"name":"' + [char]0x00E9 + [char]0x4E2D + '"}')
        ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).name | Should -BeExactly ([String][char]0x00E9 + [char]0x4E2D)
    }
    It "reads a UTF-8 file without a byte order mark as ANSI on Windows PowerShell 5.1 (characterisation; open question)" {
        # Pins the 5.1 behaviour that D6 leaves for the human, so a change to it is a decision, not an accident
        If ($PSVersionTable.PSEdition -eq "Core") {
            Set-ItResult -Skipped -Because "this characterises Windows PowerShell 5.1 only"
            return
        }
        $Text = [String][char]0x00E9 + [char]0x4E2D
        $Path = Write-OZOTestJsonFile -Json ('{"name":"' + $Text + '"}')
        $Expected = [System.Text.Encoding]::Default.GetString([System.Text.Encoding]::UTF8.GetBytes($Text))
        $Expected | Should -Not -BeExactly $Text
        ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).name | Should -BeExactly $Expected
    }
    It "keeps a nested one-element array as an array" {
        $Path = Write-OZOTestJsonFile -Json '{"a":[{"b":[1]}]}'
        Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '{"a":[{"b":[1]}]}'
    }
    It "throws for invalid JSON" {
        $Path = Write-OZOTestJsonFile -Json '{"a":'
        { Convert-OZOJsonFileToString -Path $Path } | Should -Throw -ErrorId "System.ArgumentException,Microsoft.PowerShell.Commands.ConvertFromJsonCommand"
    }
    It "rejects a path that doesn't exist" {
        { Convert-OZOJsonFileToString -Path (Join-Path -Path $TestDrive -ChildPath "missing.json") } | Should -Throw -ErrorId "ParameterArgumentValidationError,Convert-OZOJsonFileToString"
    }

    Context "Fixed in 1.3.0 (each failed on 1.2.1)" {
        It "keeps JSON nested deeper than 2 levels by default (B6)" {
            $Path = Write-OZOTestJsonFile -Json '{"a":{"b":{"c":{"d":{"e":1}}}}}'
            Convert-OZOJsonFileToString -Path $Path -WarningAction SilentlyContinue | Should -BeExactly '{"a":{"b":{"c":{"d":{"e":1}}}}}'
        }
        It "honours an explicit -Depth (B6)" {
            $Path = Write-OZOTestJsonFile -Json '{"a":{"b":{"c":{"d":1}}}}'
            Convert-OZOJsonFileToString -Path $Path -Depth 2 -WarningAction SilentlyContinue | Should -BeExactly '{"a":{"b":{"c":"@{d=1}"}}}'
        }
        It "rejects a -Depth of <Depth>" -ForEach @(
            @{ Depth = 0 }
            @{ Depth = 101 }
        ) {
            # Assert the validation error itself: 1.2.1 also threw (no -Depth parameter), and so would ConvertTo-Json without the ValidateRange
            $Path = Write-OZOTestJsonFile -Json '{"a":1}'
            { Convert-OZOJsonFileToString -Path $Path -Depth $Depth } | Should -Throw -ErrorId "ParameterArgumentValidationError,Convert-OZOJsonFileToString"
        }
        It "accepts a -Depth of <Depth> and returns <Expected>" -ForEach @(
            @{ Depth = 1; Expected = '{"a":{"b":"@{c=1}"}}' }
            @{ Depth = 100; Expected = '{"a":{"b":{"c":1}}}' }
        ) {
            $Path = Write-OZOTestJsonFile -Json '{"a":{"b":{"c":1}}}'
            Convert-OZOJsonFileToString -Path $Path -Depth $Depth -WarningAction SilentlyContinue | Should -BeExactly $Expected
        }
        It "keeps a one-element top-level array as an array (B9)" {
            $Path = Write-OZOTestJsonFile -Json '[{"a":1}]'
            Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '[{"a":1}]'
        }
        It "keeps a top-level array of one array (B9)" {
            $Path = Write-OZOTestJsonFile -Json '[[1]]'
            Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '[[1]]'
        }
        It "keeps an empty top-level array (B9)" {
            $Path = Write-OZOTestJsonFile -Json '[]'
            Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '[]'
        }
        It "reads a file whose name contains square brackets (B12)" {
            $Path = Write-OZOTestJsonFile -Json '{"a":1}' -Name "test[1].json"
            Convert-OZOJsonFileToString -Path $Path | Should -BeExactly '{"a":1}'
        }
    }
}
