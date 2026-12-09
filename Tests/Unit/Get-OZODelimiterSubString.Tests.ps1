BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Guid = "226da830-da5c-42af-83fd-37467b753ec6"
    $script:Timestamp = "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}"
}

Describe "Get-OZODelimiterSubString" {
    Context "Help examples" {
        It "returns the text between { and } (example 1)" {
            $List = Get-OZODelimiterSubString -String $script:Timestamp -Start "{" -End "}"
            $List[0] | Should -BeExactly $script:Guid
        }
        It "gives the substring through Select-Object -First 1 (example 2)" {
            ((Get-OZODelimiterSubString -String $script:Timestamp -Start "{" -End "}" | Select-Object -First 1) -join "") | Should -BeExactly $script:Guid
        }
        It "returns the middle parts for identical delimiters without hanging (example 3, B1)" {
            $Run = Invoke-OZOTestWithTimeout -ScriptBlock { Param($S) Get-OZODelimiterSubString -String $S -Start ":" -End ":" } -ArgumentList $script:Timestamp
            $Run.Completed | Should -BeTrue -Because "identical delimiters looped forever in 1.2.1"
            $Run.Error | Should -BeNullOrEmpty
            @($Run.Output).Count | Should -Be 1
            $List = $Run.Output[0]
            $List.Count | Should -Be 2
            $List[0] | Should -BeExactly "18"
            $List[1] | Should -BeExactly "09-05"
        }
        It "accepts a multi-character end delimiter (example 4, B4)" {
            (Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@" -End ".dev")[0] | Should -BeExactly "onezeroone"
        }
    }

    Context "Output shape (backwards compatibility)" {
        It "writes one List[String] object to the pipeline, even for <Count> result(s)" -ForEach @(
            @{ Count = 1; String = "a{b}c" }
            @{ Count = 2; String = "{a}{b}" }
            @{ Count = 0; String = "{}" }
        ) {
            $Types = @(Get-OZODelimiterSubString -String $String -Start "{" -End "}" | ForEach-Object { $_.GetType() })
            $Types.Count | Should -Be 1
            $Types[0] | Should -Be ([System.Collections.Generic.List[String]])
            (Get-OZODelimiterSubString -String $String -Start "{" -End "}").Count | Should -Be $Count
        }
    }

    Context "Behaviour that 1.2.1 got right (characterisation)" {
        It "returns <Expected> for '<String>' with <Description>" -ForEach @(
            @{ String = "a{b"; Start = "{"; End = $null; Expected = @("b"); Description = "Start only, found" }
            @{ String = "ab"; Start = "{"; End = $null; Expected = @("ab"); Description = "Start only, not found" }
            @{ String = "ab"; Start = $null; End = "}"; Expected = @("ab"); Description = "End only, not found" }
            @{ String = "a b"; Start = " "; End = $null; Expected = @("b"); Description = "a space as Start" }
            @{ String = "a{b"; Start = "{"; End = "}"; Expected = @("b"); Description = "both, only Start found" }
            @{ String = "a{b{c"; Start = "{"; End = "}"; Expected = @("b{c"); Description = "both, only Start found twice" }
            @{ String = "a{b{c"; Start = "{"; End = $null; Expected = @("b{c"); Description = "Start only, found twice" }
            @{ String = "xy"; Start = "{"; End = "}"; Expected = @("xy"); Description = "both, neither found" }
            @{ String = "{a}{b}"; Start = "{"; End = "}"; Expected = @("a", "b"); Description = "two pairs" }
            @{ String = "{a{b}"; Start = "{"; End = "}"; Expected = @("a{b"); Description = "nested Start" }
            @{ String = "{}"; Start = "{"; End = "}"; Expected = @(); Description = "an empty pair (no result)" }
            @{ String = "a:b"; Start = ":"; End = ":"; Expected = @(); Description = "identical delimiters found once (no result)" }
            @{ String = "f(x)"; Start = "("; End = ")"; Expected = @("x"); Description = "regex metacharacters" }
            @{ String = "a}b}c"; Start = "{"; End = "}"; Expected = @("a"); Description = "both, only End found twice (first End since 1.4.0, D8)" }
        ) {
            $Arguments = @{ String = $String }
            If ($null -ne $Start) { $Arguments.Start = $Start }
            If ($null -ne $End) { $Arguments.End = $End }
            $Run = Invoke-OZOTestWithTimeout -ScriptBlock { Param($A) Get-OZODelimiterSubString @A } -ArgumentList @(, $Arguments)
            $Run.Completed | Should -BeTrue
            $Run.Error | Should -BeNullOrEmpty
            $Run.HadErrors | Should -BeFalse
            # Exactly one List[String] object, so the rows that expect no result can't pass on no output
            @($Run.Output).Count | Should -Be 1
            $Run.Output[0] -is [System.Collections.Generic.List[String]] | Should -BeTrue
            $List = $Run.Output[0]
            $List.Count | Should -Be $Expected.Count
            For ($Index = 0; $Index -lt $Expected.Count; $Index++) {
                $List[$Index] | Should -BeExactly $Expected[$Index]
            }
        }
    }

    Context "Help example 5 and pipeline errors" {
        It "returns one list per piped string (example 5, as written)" {
            $Results = @("server01.contoso.com","server02.contoso.com" | Get-OZODelimiterSubString -End "." | ForEach-Object { $_[0] })
            $Results.Count | Should -Be 2
            $Results[0] | Should -BeExactly "server01"
            $Results[1] | Should -BeExactly "server02"
        }
        It "rejects an empty string in the pipeline with a non-terminating error and processes the others" {
            # Redirect the error stream: -ErrorVariable doesn't collect pipeline-input binding errors
            $All = @("a{b}", "", "c{d}" | Get-OZODelimiterSubString -Start "{" -End "}" 2>&1)
            $Errors = @($All | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
            $Lists = @(ForEach ($Item in $All) { If ($Item -isnot [System.Management.Automation.ErrorRecord]) { , $Item } })
            $Errors.Count | Should -Be 1
            $Errors[0].FullyQualifiedErrorId | Should -BeLike "ParameterArgumentValidationErrorEmptyStringNotAllowed,*"
            $Lists.Count | Should -Be 2
            $Lists[0][0] | Should -BeExactly "b"
            $Lists[1][0] | Should -BeExactly "d"
        }
    }

    Context "Fixed in 1.3.0 (each failed on 1.2.1)" {
        It "doesn't treat delimiters that differ only in case as identical" {
            # With -eq instead of -ceq, X and x would take the identical-delimiter branch and return bxc; guarded, because 1.2.1 loops forever there in pwsh 7
            $Run = Invoke-OZOTestWithTimeout -ScriptBlock { Get-OZODelimiterSubString -String "aXbxcXd" -Start "X" -End "x" }
            $Run.Completed | Should -BeTrue
            $Run.Error | Should -BeNullOrEmpty
            $Run.HadErrors | Should -BeFalse
            @($Run.Output).Count | Should -Be 1
            $List = $Run.Output[0]
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "b"
        }
        It "returns the text before End, not before the first space, when only End is given (B2)" {
            $List = Get-OZODelimiterSubString -String "alpha beta;gamma" -End ";"
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "alpha beta"
        }
        It "returns the text before the first End when only End is given" {
            (Get-OZODelimiterSubString -String "a;b;c" -End ";")[0] | Should -BeExactly "a"
        }
        It "accepts a multi-character Start on its own (B4)" {
            (Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@one")[0] | Should -BeExactly "zeroone.dev"
        }
        It "accepts a multi-character End on its own (B2, B4)" {
            (Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -End ".dev")[0] | Should -BeExactly "alievertz@onezeroone"
        }
        It "treats letter delimiters <Start> and <End> literally, not as regex escapes (B3)" -ForEach @(
            @{ Start = "d"; End = "x" }
            @{ Start = "w"; End = "s" }
            @{ Start = "b"; End = "n" }
        ) {
            $List = Get-OZODelimiterSubString -String ("Q" + $Start + "HELLO" + $End + "Q") -Start $Start -End $End
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "HELLO"
        }
        It "treats wildcard characters [ and ] literally (B3)" {
            (Get-OZODelimiterSubString -String "x[y]z" -Start "[" -End "]")[0] | Should -BeExactly "y"
        }
        It "splits on multi-character identical delimiters without hanging (B1, B4)" {
            $Run = Invoke-OZOTestWithTimeout -ScriptBlock { Get-OZODelimiterSubString -String "a--b--c--d" -Start "--" -End "--" }
            $Run.Completed | Should -BeTrue
            $Run.Error | Should -BeNullOrEmpty
            $Run.HadErrors | Should -BeFalse
            $List = $Run.Output[0]
            $List.Count | Should -Be 2
            $List[0] | Should -BeExactly "b"
            $List[1] | Should -BeExactly "c"
        }
        It "splits on identical regex metacharacters without hanging (B1)" {
            $Run = Invoke-OZOTestWithTimeout -ScriptBlock { Get-OZODelimiterSubString -String "a|b|c" -Start "|" -End "|" }
            $Run.Completed | Should -BeTrue
            $Run.Error | Should -BeNullOrEmpty
            $Run.HadErrors | Should -BeFalse
            $List = $Run.Output[0]
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "b"
        }
        It "returns the text before End with no trailing space when only End is found (B7)" {
            $List = Get-OZODelimiterSubString -String "ab}c" -Start "{" -End "}"
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "ab"
        }
        It "returns the original string when neither delimiter is given (B8)" {
            $List = Get-OZODelimiterSubString -String "abc"
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "abc"
        }
        It "matches delimiters case-sensitively" {
            (Get-OZODelimiterSubString -String "aXb" -Start "x")[0] | Should -BeExactly "aXb"
            (Get-OZODelimiterSubString -String "aXbYc" -Start "X" -End "Y")[0] | Should -BeExactly "b"
        }
        It "processes every string from the pipeline, one List each (B10)" {
            $Lists = @("a{b}", "c{d}" | Get-OZODelimiterSubString -Start "{" -End "}")
            $Lists.Count | Should -Be 2
            $Lists[0][0] | Should -BeExactly "b"
            $Lists[1][0] | Should -BeExactly "d"
        }
    }

    Context "Changed in 1.4.0 (D8; each failed on 1.3.0)" {
        It "returns the text before the first End when only End is found with both delimiters given" {
            $List = Get-OZODelimiterSubString -String "a]b]c" -Start "[" -End "]"
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "a"
        }
        It "gives the same result as End alone when only End is found: '<String>'" -ForEach @(
            @{ String = "a]b]c" }
            @{ String = "x`nab]c]d" }
            @{ String = "a]]b" }
        ) {
            $Both = Get-OZODelimiterSubString -String $String -Start "[" -End "]"
            $EndOnly = Get-OZODelimiterSubString -String $String -End "]"
            $Both.Count | Should -Be 1
            $Both[0] | Should -BeExactly $EndOnly[0]
        }
    }

    Context "Line breaks with both delimiters given (D9; each failed on 1.4.0 before D9)" {
        It "finds a pair whose text holds a line break: '<Label>'" -ForEach @(
            @{ Label = "[a LF b]"; String = "[a`nb]"; Start = "["; End = "]"; Expected = @("a`nb") }
            @{ Label = "[a CRLF b]"; String = "[a`r`nb]"; Start = "["; End = "]"; Expected = @("a`r`nb") }
            @{ Label = "two pairs, one across a line break"; String = "{x}`n{y`nz}"; Start = "{"; End = "}"; Expected = @("x", "y`nz") }
        ) {
            $List = Get-OZODelimiterSubString -String $String -Start $Start -End $End
            $List.Count | Should -Be $Expected.Count
            For ($Index = 0; $Index -lt $Expected.Count; $Index++) {
                $List[$Index] | Should -BeExactly $Expected[$Index]
            }
        }
        It "returns the rest of the string across a line break when only Start is found" {
            $List = Get-OZODelimiterSubString -String "a[b`nc" -Start "[" -End "]"
            $List.Count | Should -Be 1
            $List[0] | Should -BeExactly "b`nc"
        }
        It "gives the same result as Start alone when only Start is found: '<Label>'" -ForEach @(
            @{ Label = "LF"; String = "a[b`nc" }
            @{ Label = "CRLF and a second Start"; String = "a[b`r`nc[d" }
        ) {
            $Both = Get-OZODelimiterSubString -String $String -Start "[" -End "]"
            $StartOnly = Get-OZODelimiterSubString -String $String -Start "["
            $Both.Count | Should -Be 1
            $Both[0] | Should -BeExactly $StartOnly[0]
        }
    }

    # Characterisation: passes on 1.3.0 and 1.4.0 by design; the human decided in D10 to keep it, because an End before the Start isn't a pair
    Context "Every End before every Start (characterisation, D10)" {
        It "returns one empty list for '<String>' (no pair; passes by design)" -ForEach @(
            @{ String = "}a{" }
            @{ String = "x}a{b" }
        ) {
            # Exactly one List[String] object, so an empty list can't pass on no output
            $Output = @(Get-OZODelimiterSubString -String $String -Start "{" -End "}")
            $Output.Count | Should -Be 1
            $Output[0] -is [System.Collections.Generic.List[String]] | Should -BeTrue
            $Output[0].Count | Should -Be 0
        }
    }
}
