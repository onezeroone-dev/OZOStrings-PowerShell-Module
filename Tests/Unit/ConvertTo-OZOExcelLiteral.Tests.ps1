BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
}

Describe "ConvertTo-OZOExcelLiteral" {
    Context "Strings that start with a formula character (CWE-1236)" {
        It "wraps text that starts with <Name> in a StringBuilder and keeps the text" -ForEach @(
            @{ Name = "an equals sign"; Text = "=1+1" }
            @{ Name = "a plus sign"; Text = "+1+1" }
            @{ Name = "a minus sign"; Text = "-1+1" }
            @{ Name = "an at sign"; Text = "@SUM(A1:A2)" }
            @{ Name = "a tab"; Text = "`t=1+1" }
            @{ Name = "a carriage return"; Text = "`r=1+1" }
            @{ Name = "an equals sign alone"; Text = "=" }
            @{ Name = "a minus sign before a number"; Text = "-5" }
            @{ Name = "a HYPERLINK formula"; Text = '=HYPERLINK("http://example.com","Click")' }
        ) {
            $Result = @(ConvertTo-OZOExcelLiteral -Value $Text)
            $Result.Count | Should -Be 1
            $Result[0] | Should -BeOfType ([System.Text.StringBuilder])
            $Result[0].ToString() | Should -BeExactly $Text
        }
        It "wraps a guarded string taken from the pipeline" {
            $Result = @("=1+1" | ConvertTo-OZOExcelLiteral)
            $Result.Count | Should -Be 1
            $Result[0] | Should -BeOfType ([System.Text.StringBuilder])
            $Result[0].ToString() | Should -BeExactly "=1+1"
        }
        It "wraps a guarded string that carries a PSObject wrapper (as from Get-Content)" {
            $Wrapped = [PSObject]"=1+1"
            $Result = ConvertTo-OZOExcelLiteral -Value $Wrapped
            $Result | Should -BeOfType ([System.Text.StringBuilder])
            $Result.ToString() | Should -BeExactly "=1+1"
        }
    }

    Context "Strings that don't start with a formula character" {
        It "returns <Name> unchanged as the same String" -ForEach @(
            @{ Name = "plain text"; Text = "Plain text" }
            @{ Name = "text with a formula character later"; Text = "a=1+1" }
            @{ Name = "text that starts with a space"; Text = " =1+1" }
            @{ Name = "text that starts with a line feed"; Text = "`n=1+1" }
            @{ Name = "text that starts with an apostrophe"; Text = "'=1+1" }
            @{ Name = "a number as text"; Text = "42" }
            @{ Name = "a web address"; Text = "https://example.com" }
            @{ Name = "an e-mail address"; Text = "alice@example.com" }
            @{ Name = "a distinguished name"; Text = "CN=Alice,OU=Users,DC=example,DC=com" }
        ) {
            $Result = @(ConvertTo-OZOExcelLiteral -Value $Text)
            $Result.Count | Should -Be 1
            $Result[0] | Should -BeOfType ([String])
            $Result[0] | Should -BeExactly $Text
        }
        It "returns an empty string unchanged" {
            $Result = @(ConvertTo-OZOExcelLiteral -Value "")
            $Result.Count | Should -Be 1
            $Result[0] | Should -BeOfType ([String])
            $Result[0] | Should -BeExactly ""
        }
    }

    Context "Values that aren't strings (returned unchanged, as the source methods did)" {
        It "returns <Name> unchanged with its type" -ForEach @(
            @{ Name = "a negative integer"; Item = -5; Type = [Int32] }
            @{ Name = "a double"; Item = 1.5; Type = [Double] }
            @{ Name = "a Boolean"; Item = $true; Type = [Boolean] }
            @{ Name = "a date"; Item = [DateTime]::new(2026, 12, 15); Type = [DateTime] }
            @{ Name = "a single character that is a formula character"; Item = [Char]'='; Type = [Char] }
        ) {
            $Result = @(ConvertTo-OZOExcelLiteral -Value $Item)
            $Result.Count | Should -Be 1
            $Result[0] | Should -BeOfType $Type
            $Result[0] | Should -Be $Item
        }
        It "returns a StringBuilder unchanged (the same object)" {
            $Builder = [System.Text.StringBuilder]::new("=1+1")
            $Result = ConvertTo-OZOExcelLiteral -Value $Builder
            [Object]::ReferenceEquals($Result, $Builder) | Should -BeTrue
        }
        It "returns null for null" {
            $Result = @(ConvertTo-OZOExcelLiteral -Value $null)
            $Result.Count | Should -Be 1
            $null -eq $Result[0] | Should -BeTrue
        }
        It "returns an array given by parameter as one object, without enumerating or wrapping its items" {
            $Array = [Object[]]@("=1+1", "b")
            $Result = ConvertTo-OZOExcelLiteral -Value $Array
            [Object]::ReferenceEquals($Result, $Array) | Should -BeTrue
            $Result[0] | Should -BeOfType ([String])
        }
        It "returns a one-element array given by parameter as an array" {
            $Array = [Object[]]@("=1+1")
            $Result = ConvertTo-OZOExcelLiteral -Value $Array
            [Object]::ReferenceEquals($Result, $Array) | Should -BeTrue
        }
        It "returns an empty array given by parameter as an empty array" {
            $Array = [Object[]]@()
            $Result = ConvertTo-OZOExcelLiteral -Value $Array
            [Object]::ReferenceEquals($Result, $Array) | Should -BeTrue
        }
    }

    Context "Pipeline input" {
        It "takes Value from the pipeline" {
            @((Get-Command -Name ConvertTo-OZOExcelLiteral).Parameters["Value"].Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] -and $_.ValueFromPipeline }).Count | Should -BeGreaterThan 0
        }
        It "processes every item of a mixed pipeline, in order, guarding only the formula strings" {
            $Results = @("=1+1", "Plain", 42, "", "-x", $null, "@a", "`tb", "`rc", "+d" | ConvertTo-OZOExcelLiteral)
            $Results.Count | Should -Be 10
            $Results[0] | Should -BeOfType ([System.Text.StringBuilder])
            $Results[0].ToString() | Should -BeExactly "=1+1"
            $Results[1] | Should -BeExactly "Plain"
            $Results[1] | Should -BeOfType ([String])
            $Results[2] | Should -Be 42
            $Results[2] | Should -BeOfType ([Int32])
            $Results[3] | Should -BeExactly ""
            $Results[4].ToString() | Should -BeExactly "-x"
            $Results[4] | Should -BeOfType ([System.Text.StringBuilder])
            $null -eq $Results[5] | Should -BeTrue
            ForEach ($Index in 6..9) {
                $Results[$Index] | Should -BeOfType ([System.Text.StringBuilder])
            }
            ($Results[6..9] | ForEach-Object { $_.ToString() }) | Should -Be @("@a", "`tb", "`rc", "+d")
        }
        It "processes a long pipeline of many items" {
            $Items = ForEach ($Count in 1..1000) { If ($Count % 2 -eq 0) { "=A" + $Count } Else { "A" + $Count } }
            $Results = @($Items | ConvertTo-OZOExcelLiteral)
            $Results.Count | Should -Be 1000
            @($Results | Where-Object { $_ -is [System.Text.StringBuilder] }).Count | Should -Be 500
            @($Results | Where-Object { $_ -is [String] }).Count | Should -Be 500
            $Results[999].ToString() | Should -BeExactly "=A1000"
            $Results[998] | Should -BeExactly "A999"
        }
        It "enumerates an array piped to it and guards each item" {
            $Results = @(@("=a", "b") | ConvertTo-OZOExcelLiteral)
            $Results.Count | Should -Be 2
            $Results[0] | Should -BeOfType ([System.Text.StringBuilder])
            $Results[1] | Should -BeOfType ([String])
        }
    }

    Context "Help" {
        It "mentions NoHyperLinkConversion for ImportExcel" {
            (Get-Help -Name ConvertTo-OZOExcelLiteral -Full | Out-String) | Should -Match "NoHyperLinkConversion"
        }
    }
}
