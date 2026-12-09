BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Example = '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
    # Define a function that reads a file back as compressed JSON, so tests don't depend on each edition's indentation
    Function Get-OZOTestCompressedJson {
        Param ([String]$Path)
        # Read without enumerating a top-level array where ConvertFrom-Json can (PowerShell 7), so a one-element or empty array stays an array
        If ((Get-Command -Name ConvertFrom-Json).Parameters.ContainsKey("NoEnumerate") -eq $true) {
            $Object = ConvertFrom-Json -InputObject ([System.IO.File]::ReadAllText($Path)) -NoEnumerate
        } Else {
            $Object = ConvertFrom-Json -InputObject ([System.IO.File]::ReadAllText($Path))
        }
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
    It "keeps the default encoding of 1.2.1 for non-ASCII text (D4: ANSI on 5.1, UTF-8 without BOM on 7)" {
        Convert-OZOJsonStringToFile -Path $script:Path -JsonString ('{"n":"' + [char]0x00E9 + '"}')
        $Bytes = [System.IO.File]::ReadAllBytes($script:Path)
        $Bytes[0] | Should -Be ([Byte][char]'{')
        If ($PSVersionTable.PSEdition -eq "Core") {
            $Expected = [System.Text.Encoding]::UTF8.GetBytes([String][char]0x00E9)
        } Else {
            $Expected = [System.Text.Encoding]::Default.GetBytes([String][char]0x00E9)
        }
        # Find the bytes of the e-acute in the file
        $Text = ($Bytes | ForEach-Object { $_.ToString("X2") }) -join " "
        $Text | Should -BeLike ("*" + (($Expected | ForEach-Object { $_.ToString("X2") }) -join " ") + "*")
        If ($PSVersionTable.PSEdition -ne "Core") {
            $Bytes | Should -Not -Contain 0xC3
        }
    }
    It "overwrites an existing file<Label>" -ForEach @(
        @{ Label = ""; Encoding = $null }
        @{ Label = " with -Encoding UTF8NoBOM"; Encoding = "UTF8NoBOM" }
        @{ Label = " with -Encoding Unicode"; Encoding = "Unicode" }
    ) {
        $Arguments = @{ Path = $script:Path }
        If ($null -ne $Encoding) { $Arguments.Encoding = $Encoding }
        Convert-OZOJsonStringToFile @Arguments -JsonString '{"long":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}'
        Convert-OZOJsonStringToFile @Arguments -JsonString '{"b":2}'
        Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '{"b":2}'
    }
    It "throws for invalid JSON" {
        { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":' } | Should -Throw -ErrorId "System.ArgumentException,Microsoft.PowerShell.Commands.ConvertFromJsonCommand"
        Test-Path -LiteralPath $script:Path | Should -BeFalse
    }
    It "rejects a path whose folder doesn't exist" {
        { Convert-OZOJsonStringToFile -Path (Join-Path -Path $TestDrive -ChildPath "missing\out.json") -JsonString '{"a":1}' } | Should -Throw -ErrorId "ParameterArgumentValidationError,Convert-OZOJsonStringToFile"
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
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '[{"a":1}]'
        }
        It "keeps an empty top-level array (B9)" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '[]'
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '[]'
        }
        It "rejects a -Depth of <Depth>" -ForEach @(
            @{ Depth = 0 }
            @{ Depth = 101 }
        ) {
            # Assert the validation error itself: 1.2.1 also threw (no -Depth parameter), and so would ConvertTo-Json without the ValidateRange
            { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}' -Depth $Depth } | Should -Throw -ErrorId "ParameterArgumentValidationError,Convert-OZOJsonStringToFile"
            Test-Path -LiteralPath $script:Path | Should -BeFalse
        }
        It "accepts a -Depth of <Depth> and writes <Expected>" -ForEach @(
            @{ Depth = 1; Expected = '{"a":{"b":"@{c=1}"}}' }
            @{ Depth = 100; Expected = '{"a":{"b":{"c":1}}}' }
        ) {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":{"b":{"c":1}}}' -Depth $Depth -WarningAction SilentlyContinue
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly $Expected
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
        It "writes a file whose name contains square brackets" {
            $BracketPath = Join-Path -Path $TestDrive -ChildPath "enc[1].json"
            Convert-OZOJsonStringToFile -Path $BracketPath -JsonString '{"a":1}' -Encoding UTF8BOM
            Test-Path -LiteralPath $BracketPath | Should -BeTrue
            [System.IO.File]::ReadAllBytes($BracketPath)[0] | Should -Be 0xEF
            Get-OZOTestCompressedJson -Path $BracketPath | Should -BeExactly '{"a":1}'
        }
        It "rejects an unknown encoding" {
            { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}' -Encoding "EBCDIC" } | Should -Throw -ErrorId "ParameterArgumentValidationError,Convert-OZOJsonStringToFile"
            Test-Path -LiteralPath $script:Path | Should -BeFalse
        }
    }

    Context "-WhatIf and -Confirm (new in 1.4.0, D8; each failed on 1.3.0)" {
        It "declares SupportsShouldProcess with a ConfirmImpact of Medium" {
            $Command = Get-Command -Name Convert-OZOJsonStringToFile
            $Command.Parameters.ContainsKey("WhatIf") | Should -BeTrue
            $Command.Parameters.ContainsKey("Confirm") | Should -BeTrue
            $Binding = $Command.ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
            $Binding.ConfirmImpact | Should -Be ([System.Management.Automation.ConfirmImpact]::Medium)
        }
        It "writes no new file with -WhatIf<Label>" -ForEach @(
            @{ Label = ""; Encoding = $null }
            @{ Label = " and -Encoding UTF8BOM"; Encoding = "UTF8BOM" }
        ) {
            $Arguments = @{ Path = $script:Path; JsonString = '{"a":1}'; WhatIf = $true }
            If ($null -ne $Encoding) { $Arguments.Encoding = $Encoding }
            $Output = @(Convert-OZOJsonStringToFile @Arguments)
            $Output.Count | Should -Be 0
            Test-Path -LiteralPath $script:Path | Should -BeFalse
        }
        It "leaves an existing file unchanged with -WhatIf<Label>" -ForEach @(
            @{ Label = ""; Encoding = $null }
            @{ Label = " and -Encoding Unicode"; Encoding = "Unicode" }
        ) {
            [System.IO.File]::WriteAllText($script:Path, '{"old":true}')
            $Before = (Get-FileHash -LiteralPath $script:Path).Hash
            $Arguments = @{ Path = $script:Path; JsonString = '{"new":true}'; WhatIf = $true }
            If ($null -ne $Encoding) { $Arguments.Encoding = $Encoding }
            Convert-OZOJsonStringToFile @Arguments
            (Get-FileHash -LiteralPath $script:Path).Hash | Should -Be $Before
        }
        It "still checks the JSON under -WhatIf" {
            { Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":' -WhatIf } | Should -Throw -ErrorId "System.ArgumentException,Microsoft.PowerShell.Commands.ConvertFromJsonCommand"
        }
        It "writes the file with -Confirm:`$false" {
            Convert-OZOJsonStringToFile -Path $script:Path -JsonString '{"a":1}' -Confirm:$false
            Get-OZOTestCompressedJson -Path $script:Path | Should -BeExactly '{"a":1}'
        }
        It "names the operation and the target file in the -WhatIf message (Contesta's mutant A25)" {
            # The message goes to the host, not a stream, so run the call in a child process of the same edition and read its standard output
            $Target = Join-Path -Path $TestDrive -ChildPath "whatif-target.json"
            $Script = Join-Path -Path $TestDrive -ChildPath "whatif.ps1"
            Set-Content -LiteralPath $Script -Value @(
                'Param ([String]$Manifest, [String]$Target)'
                'Import-Module -Name $Manifest -Force -ErrorAction Stop'
                'Convert-OZOJsonStringToFile -Path $Target -JsonString ''{"a":1}'' -WhatIf'
            )
            $Executable = (Get-Process -Id $PID).Path
            $Output = @(& $Executable -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $Script -Manifest $OZOTestPsd1Path -Target $Target 2>&1)
            $LASTEXITCODE | Should -Be 0
            $Text = $Output -join "`n"
            $Text | Should -Not -BeNullOrEmpty
            $Text | Should -Match ('What if: Performing the operation "Write JSON file" on target "' + [Regex]::Escape($Target) + '"')
            Test-Path -LiteralPath $Target | Should -BeFalse
        }
    }
}
