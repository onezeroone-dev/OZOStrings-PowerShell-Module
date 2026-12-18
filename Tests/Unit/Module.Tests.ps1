BeforeAll {
    # Load the module under test and read the manifest
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Manifest = Import-PowerShellDataFile -LiteralPath $OZOTestPsd1Path
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath "..\..")).ProviderPath
    $script:ChangelogPath = Join-Path -Path $script:RepoRoot -ChildPath "CHANGELOG.md"
    $script:Exported = @(
        "Convert-OZOJsonFileToString",
        "Convert-OZOJsonStringToFile",
        "ConvertTo-OZOExcelLiteral",
        "Get-OZODelimiterSubString",
        "Get-OZOEndSubString",
        "Get-OZOIndexSubString",
        "Get-OZOReverseString",
        "Get-OZOStartSubString"
    )
}

Describe "Module files" {
    It "parses the .psm1 without errors" {
        $Tokens = $null
        $ParseErrors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($OZOTestPsm1Path, [ref]$Tokens, [ref]$ParseErrors)
        $ParseErrors | Should -BeNullOrEmpty
    }
    It "has a manifest that Test-ModuleManifest accepts" {
        { Test-ModuleManifest -Path $OZOTestPsd1Path -ErrorAction Stop } | Should -Not -Throw
    }
    It "keeps the .psd1 encoded as UTF-8 with a byte order mark" {
        $Bytes = [System.IO.File]::ReadAllBytes($OZOTestPsd1Path)
        $Bytes[0] | Should -Be 0xEF
        $Bytes[1] | Should -Be 0xBB
        $Bytes[2] | Should -Be 0xBF
        @($Bytes | Where-Object { $_ -eq 0 }).Count | Should -Be 0
    }
    It "keeps the .psd1 and .psm1 content ASCII after any byte order mark" {
        ForEach ($Path in @($OZOTestPsd1Path, $OZOTestPsm1Path)) {
            $Bytes = [System.IO.File]::ReadAllBytes($Path)
            $Start = 0
            If ($Bytes.Count -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF) { $Start = 3 }
            @($Bytes[$Start..($Bytes.Count - 1)] | Where-Object { $_ -gt 127 }).Count | Should -Be 0 -Because $Path
        }
    }
    It "has no trailing whitespace in the .psm1" {
        @(Get-Content -LiteralPath $OZOTestPsm1Path | Where-Object { $_ -match '[ \t]+$' }).Count | Should -Be 0
    }
    It "sets strict mode in the .psm1" {
        (Get-Content -LiteralPath $OZOTestPsm1Path -Raw) | Should -Match '(?m)^Set-StrictMode -Version Latest\r?$'
    }
    It "carries the GPL-2.0-only notice and SPDX identifier at the top of the .psm1" {
        $Head = @(Get-Content -LiteralPath $OZOTestPsm1Path -TotalCount 6)
        $Head[0] | Should -Match '^# Copyright \(C\) 2024-\d{4} Andy Lievertz$'
        ($Head -join "`n") | Should -Match 'version 2 only \(GPL-2\.0-only\)'
        $Head[5] | Should -BeExactly '# SPDX-License-Identifier: GPL-2.0-only'
    }
    It "ships a copy of the repository LICENSE in the module folder" {
        $ModuleLicense = Join-Path -Path (Split-Path -Path $OZOTestPsd1Path -Parent) -ChildPath "LICENSE"
        $RootLicense = Join-Path -Path $script:RepoRoot -ChildPath "LICENSE"
        Test-Path -LiteralPath $ModuleLicense -PathType Leaf | Should -BeTrue
        (Get-FileHash -LiteralPath $ModuleLicense).Hash | Should -Be (Get-FileHash -LiteralPath $RootLicense).Hash
    }
    It "loads the repository copy, not an installed one" {
        (Get-Module -Name OZOStrings).Path | Should -Be $OZOTestPsm1Path
    }
}

Describe "Module manifest" {
    It "uses OZOStrings.psm1 as the root module" {
        $script:Manifest.RootModule | Should -Be "OZOStrings.psm1"
    }
    It "still supports Windows PowerShell 5.1" {
        $script:Manifest.PowerShellVersion | Should -Be "5.1"
    }
    It "declares both Windows PowerShell (Desktop) and PowerShell 7 (Core)" {
        $script:Manifest.CompatiblePSEditions | Should -Contain "Desktop"
        $script:Manifest.CompatiblePSEditions | Should -Contain "Core"
    }
    It "states the copyright holder and GPL-2.0-only" {
        $script:Manifest.Copyright | Should -Match '^Copyright \(C\) 2024-\d{4} Andy Lievertz\.'
        $script:Manifest.Copyright | Should -Match 'GPL-2\.0-only'
    }
    It "has an explicit FunctionsToExport list with no wildcards" {
        @($script:Manifest.FunctionsToExport).Count | Should -BeGreaterThan 0
        $script:Manifest.FunctionsToExport | Should -Not -Contain "*"
    }
    It "exports no variables by wildcard" {
        @($script:Manifest.VariablesToExport).Count | Should -Be 0
    }
    It "has the same version as the newest CHANGELOG entry" {
        $Versions = @(Get-Content -LiteralPath $script:ChangelogPath | Where-Object { $_ -match '^\|[^|]+\|(\d+\.\d+\.\d+)\|' } | ForEach-Object { [Version]$Matches[1] })
        $Versions.Count | Should -BeGreaterThan 0
        [Version]$script:Manifest.ModuleVersion | Should -Be ($Versions | Sort-Object -Descending | Select-Object -First 1)
    }
    It "points its URIs at this repository" {
        ForEach ($Uri in @($script:Manifest.PrivateData.PSData.LicenseUri, $script:Manifest.PrivateData.PSData.ProjectUri, $script:Manifest.PrivateData.PSData.ReleaseNotes, $script:Manifest.HelpInfoURI)) {
            $Uri | Should -Match '^https://github\.com/onezeroone-dev/OZOStrings-PowerShell-Module(/|$)'
        }
    }
}

Describe "Public API (backwards compatibility guard)" {
    It "exports exactly the eight functions" {
        @((Get-Module -Name OZOStrings).ExportedFunctions.Keys | Sort-Object) | Should -Be ($script:Exported | Sort-Object)
        @($script:Manifest.FunctionsToExport | Sort-Object) | Should -Be ($script:Exported | Sort-Object)
    }
    It "exports no cmdlets, aliases or variables" {
        @((Get-Module -Name OZOStrings).ExportedCmdlets.Keys).Count | Should -Be 0
        @((Get-Module -Name OZOStrings).ExportedAliases.Keys).Count | Should -Be 0
        @((Get-Module -Name OZOStrings).ExportedVariables.Keys).Count | Should -Be 0
    }
    It "keeps <Function> parameter <Name> as <Type>, mandatory: <Mandatory>" -ForEach @(
        @{ Function = "Convert-OZOJsonFileToString"; Name = "Path"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Convert-OZOJsonStringToFile"; Name = "Path"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Convert-OZOJsonStringToFile"; Name = "JsonString"; Type = "System.String"; Mandatory = $true }
        @{ Function = "ConvertTo-OZOExcelLiteral"; Name = "Value"; Type = "System.Object"; Mandatory = $true }
        @{ Function = "Get-OZODelimiterSubString"; Name = "String"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Get-OZODelimiterSubString"; Name = "Start"; Type = "System.String"; Mandatory = $false }
        @{ Function = "Get-OZODelimiterSubString"; Name = "End"; Type = "System.String"; Mandatory = $false }
        @{ Function = "Get-OZOEndSubString"; Name = "String"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Get-OZOEndSubString"; Name = "Length"; Type = "System.Int32"; Mandatory = $true }
        @{ Function = "Get-OZOIndexSubString"; Name = "String"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Get-OZOIndexSubString"; Name = "Index"; Type = "System.Int32"; Mandatory = $true }
        @{ Function = "Get-OZOIndexSubString"; Name = "Length"; Type = "System.Int32"; Mandatory = $true }
        @{ Function = "Get-OZOReverseString"; Name = "String"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Get-OZOStartSubString"; Name = "String"; Type = "System.String"; Mandatory = $true }
        @{ Function = "Get-OZOStartSubString"; Name = "Length"; Type = "System.Int32"; Mandatory = $true }
    ) {
        $Parameter = (Get-Command -Name $Function).Parameters[$Name]
        $Parameter | Should -Not -BeNullOrEmpty
        $Parameter.ParameterType.FullName | Should -Be $Type
        @($Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] -and $_.Mandatory }).Count -gt 0 | Should -Be $Mandatory
    }
    It "keeps String as the pipeline parameter of <Function>" -ForEach @(
        @{ Function = "Get-OZODelimiterSubString" }
        @{ Function = "Get-OZOEndSubString" }
        @{ Function = "Get-OZOIndexSubString" }
        @{ Function = "Get-OZOReverseString" }
        @{ Function = "Get-OZOStartSubString" }
    ) {
        @((Get-Command -Name $Function).Parameters["String"].Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] -and $_.ValueFromPipeline }).Count | Should -BeGreaterThan 0
    }
    It "keeps Start and End of Get-OZODelimiterSubString accepting a [Char]" {
        (Get-OZODelimiterSubString -String "a{b}c" -Start ([char]'{') -End ([char]'}'))[0] | Should -BeExactly "b"
    }
}

Describe "Help links" {
    It "points the .LINK of <Function> at a Documentation page in this repository" -ForEach @(
        @{ Function = "Convert-OZOJsonFileToString" }
        @{ Function = "Convert-OZOJsonStringToFile" }
        @{ Function = "ConvertTo-OZOExcelLiteral" }
        @{ Function = "Get-OZODelimiterSubString" }
        @{ Function = "Get-OZOEndSubString" }
        @{ Function = "Get-OZOIndexSubString" }
        @{ Function = "Get-OZOReverseString" }
        @{ Function = "Get-OZOStartSubString" }
    ) {
        $Uris = @((Get-Help -Name $Function -Full).relatedLinks.navigationLink | Where-Object { $null -ne $_ } | ForEach-Object { $_.uri } | Where-Object { [String]::IsNullOrEmpty($_) -eq $false })
        $Uris.Count | Should -Be 1
        ($Uris[0] -match '^https://github\.com/onezeroone-dev/OZOStrings-PowerShell-Module/blob/main/Documentation/(?<File>[^/]+\.md)$') | Should -BeTrue -Because $Uris[0]
        Test-Path -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath ("Documentation\" + $Matches.File)) -PathType Leaf | Should -BeTrue
    }
}
