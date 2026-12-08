BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Example = '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
    # Define a function that reads a file back as compressed JSON, so tests don't depend on each edition's indentation
    Function Get-OZOTestCompressedJson {
        Param ([String]$Path)
        $Object = ConvertFrom-Json -InputObject ([System.IO.File]::ReadAllText($Path))
        # Determine if the JSON is an array; Windows PowerShell 5.1 wraps it in a PSObject that ConvertTo-Json writes as {"value":...,"Count":...}
        If ($Object -is [Array]) {
            $Object = $Object.PSObject.BaseObject
        }
        return (ConvertTo-Json -InputObject $Object -Depth 100 -Compress)
    }
}

Describe "Convert-OZOJsonStringToFile" {
    BeforeEach {
        $script:Path = Join-Path -Path $TestDrive -ChildPath ("out-" + [Guid]::NewGuid().ToString("N") + ".json")
    }
    It "writes the help example to a file" {
        Convert-OZOJsonStringToFile -Path $script:Path -JsonString $script:Example
        Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly $script:Example
    }
    It "writes nothing to the pipeline" {
        @(Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}').Count | Should -Be 0
    }
    It "writes no byte order mark by default and ends with a line break" {
        Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}'
        $Bytes = [System.IO.File]::ReadAllBytes($script:Path)
        $Bytes[0] | Should -Be ([Byte][char]'{')
        [System.IO.File]::ReadAllText($script:Path) | Should -Match '\r?\n$'
    }
    It "throws for invalid JSON" {
        { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":' } | Should -Throw
    }
    It "rejects a path whose folder doesn't exist" {
        { Convert-OZOJsonStringToFile -Path (Join-Path -Path $TestDrive -ChildPath "missing\out.json") -JsonString '{"a":1}' } | Should -Throw
    }

    Context "Fixed in 1.3.0 (each failed on 1.2.1)" {
        It "keeps JSON nested deeper than 2 levels by default (B6)" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":{"b":{"c":{"d":{"e":1}}}}}' -WarningAction SilentlyContinue
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '{"a":{"b":{"c":{"d":{"e":1}}}}}'
        }
        It "honours an explicit -Depth (B6)" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":{"b":{"c":{"d":1}}}}' -Depth 2 -WarningAction SilentlyContinue
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '{"a":{"b":{"c":"@{d=1}"}}}'
        }
        It "keeps a one-element top-level array as an array (B9)" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '[{"a":1}]'
            ([System.IO.File]::ReadAllText($script:Path)).Trim() | Should -Match '^\[[\s\S]*\]$'
        }
        It "writes a file whose name contains square brackets (B12)" {
            $BracketPath = Join-Path -Path $TestDrive -ChildPath "out[1].json"
            Convert-OZOJsonStringToFile -Path $BracketPath -JsonString '{"a":1}'
            Test-Path -LiteralPath $BracketPath | Should -BeTrue
            Get-OZOTestCompressedJson -Path $BracketPath | Should -BeExactly '{"a":1}'
        }
        It "accepts a bare file name in the current location (B11)" {
            Push-Location -LiteralPath $TestDrive
            Try {
                Convert-OZOJsonStringToFile -Path "bare.json" -JsonString '{"a":1}'
                Convert-OZOJsonStringToFile -Path "bare-utf8.json" -JsonString '{"a":1}' -Encoding UTF8NoBOM
            } Finally {
                Pop-Location
            }
            Get-OZOTestCompressedJson -Path (Join-Path -Path $TestDrive -ChildPath "bare.json") | Should -BeExactly '{"a":1}'
            Get-OZOTestCompressedJson -Path (Join-Path -Path $TestDrive -ChildPath "bare-utf8.json") | Should -BeExactly '{"a":1}'
        }
    }

    Context "Opt-in -Encoding (new in 1.3.0)" {
        It "writes <Encoding> with the expected first bytes and text" -ForEach @(
            @{ Encoding = "UTF8BOM"; Prefix = @(0xEF, 0xBB, 0xBF) }
            @{ Encoding = "UTF8NoBOM"; Prefix = @([Byte][char]'{') }
            @{ Encoding = "Unicode"; Prefix = @(0xFF, 0xFE) }
        ) {
            $Text = [String][char]0x00E9 + [char]0x4E2D
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString ('{"name":"' + $Text + '"}') -Encoding $Encoding
            $Bytes = [System.IO.File]::ReadAllBytes($script:Path)
            For ($Index = 0; $Index -lt $Prefix.Count; $Index++) {
                $Bytes[$Index] | Should -Be $Prefix[$Index]
            }
            ([System.IO.File]::ReadAllText($script:Path) | ConvertFrom-Json).name | Should -BeExactly $Text
            [System.IO.File]::ReadAllText($script:Path) | Should -Match '\r?\n$'
        }
        It "writes UTF8NoBOM text as UTF-8 bytes" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString ('"' + [char]0x00E9 + '"') -Encoding UTF8NoBOM
            $Bytes = [System.IO.File]::ReadAllBytes($script:Path)
            $Bytes[1] | Should -Be 0xC3
            $Bytes[2] | Should -Be 0xA9
        }
        It "rejects an unknown encoding" {
            { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}' -Encoding "EBCDIC" } | Should -Throw
        }
    }
}
