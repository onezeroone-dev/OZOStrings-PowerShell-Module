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
    Context "Changed in 1.4.0 (D8; the 5.1 rows and the empty file on 7 failed on 1.3.0)" {
        It "keeps Unicode text from a UTF-8 file without a byte order mark, in both editions" {
            # 1.3.0 read this as ANSI on Windows PowerShell 5.1; 1.4.0 always reads UTF-8 (RFC 8259)
            $Path = Write-OZOTestJsonFile -Json ('{"name":"' + [char]0x00E9 + [char]0x4E2D + '"}')
            ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).name | Should -BeExactly ([String][char]0x00E9 + [char]0x4E2D)
        }
        It "honours a UTF-16 byte order mark" {
            $Path = Join-Path -Path $TestDrive -ChildPath "utf16.json"
            [System.IO.File]::WriteAllText($Path, ('{"name":"' + [char]0x00E9 + [char]0x4E2D + '"}'), (New-Object -TypeName System.Text.UnicodeEncoding -ArgumentList $false, $true))
            ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).name | Should -BeExactly ([String][char]0x00E9 + [char]0x4E2D)
        }
        It "reads an ANSI file with non-ASCII text as UTF-8, in both editions (documented in the CHANGELOG)" {
            # 0xE9 is e-acute in Windows-1252 but not valid UTF-8, so it becomes the replacement character
            $Path = Join-Path -Path $TestDrive -ChildPath "ansi.json"
            [System.IO.File]::WriteAllBytes($Path, [Byte[]]@(0x7B, 0x22, 0x6E, 0x22, 0x3A, 0x22, 0xE9, 0x22, 0x7D))
            ((Convert-OZOJsonFileToString -Path $Path) | ConvertFrom-Json).n | Should -BeExactly ([String][char]0xFFFD)
        }
        It "returns nothing for an empty file<Label>" -ForEach @(
            @{ Label = ""; Bytes = [Byte[]]@() }
            @{ Label = " with a byte order mark only"; Bytes = [Byte[]]@(0xEF, 0xBB, 0xBF) }
            @{ Label = " holding only white space"; Bytes = [Byte[]]@(0x20, 0x0D, 0x0A, 0x09, 0x20) }
        ) {
            $Path = Join-Path -Path $TestDrive -ChildPath ("empty-" + [Guid]::NewGuid().ToString("N") + ".json")
            [System.IO.File]::WriteAllBytes($Path, $Bytes)
            [System.IO.File]::ReadAllBytes($Path).Count | Should -Be $Bytes.Count
            $Results = @(Convert-OZOJsonFileToString -Path $Path)
            $Results.Count | Should -Be 0
        }
        It "returns the text null in PowerShell 7 and nothing in Windows PowerShell 5.1 for a file holding just null (characterisation, D9)" {
            # Kept and documented by the human's decision D9: valid JSON, rare, and either unification would be a guess
            $Path = Write-OZOTestJsonFile -Json 'null'
            $Results = @(Convert-OZOJsonFileToString -Path $Path)
            If ($PSVersionTable.PSEdition -eq "Core") {
                $Results.Count | Should -Be 1
                $Results[0] | Should -BeExactly "null"
            } Else {
                $Results.Count | Should -Be 0
            }
        }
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

    Context "Path resolution (Contesta's mutant A7)" {
        BeforeAll {
            # A unique name, so a regression that resolves against the process's folder (normally the repository root) can't find a file of the same name there
            $script:RelativeName = "rel-" + [Guid]::NewGuid().ToString("N") + ".json"
            $null = Write-OZOTestJsonFile -Json '{"a":1}' -Name $script:RelativeName
        }
        It "resolves a relative path against the current PowerShell location, not the process's folder" {
            Test-Path -LiteralPath (Join-Path -Path ([System.Environment]::CurrentDirectory) -ChildPath $script:RelativeName) | Should -BeFalse
            Push-Location -LiteralPath $TestDrive
            Try {
                $Result = Convert-OZOJsonFileToString -Path $script:RelativeName
            } Finally {
                Pop-Location
            }
            $Result | Should -BeExactly '{"a":1}'
        }
        It "reads a path on a PowerShell drive (TestDrive:)" {
            Convert-OZOJsonFileToString -Path ("TestDrive:\" + $script:RelativeName) | Should -BeExactly '{"a":1}'
        }
    }
}
