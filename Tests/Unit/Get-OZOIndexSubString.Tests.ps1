BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Fox = "The quick brown fox jumps over the lazy dog."
}

Describe "Get-OZOIndexSubString" {
    It "returns 4 characters starting at character 8 (help example 1)" {
        Get-OZOIndexSubString -String $script:Fox -Index 8 -Length 4 | Should -BeExactly "ck b"
    }
    It "takes the string from the pipeline (help example 2)" {
        $script:Fox | Get-OZOIndexSubString -Index 8 -Length 4 | Should -BeExactly "ck b"
    }
    It "processes every string from the pipeline (B10)" {
        $Results = @("abcdef", "uvwxyz" | Get-OZOIndexSubString -Index 2 -Length 2)
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "bc"
        $Results[1] | Should -BeExactly "vw"
    }
    It "rejects an empty string in the pipeline with a non-terminating error and processes the others" {
        # Redirect the error stream: -ErrorVariable doesn't collect pipeline-input binding errors
        $All = @("abcdef", "", "uvwxyz" | Get-OZOIndexSubString -Index 2 -Length 2 2>&1)
        $Errors = @($All | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
        $Results = @($All | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
        $Errors.Count | Should -Be 1
        $Errors[0].FullyQualifiedErrorId | Should -BeLike "ParameterArgumentValidationErrorEmptyStringNotAllowed,*"
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "bc"
        $Results[1] | Should -BeExactly "vw"
    }
    # Characterisation of 1.2.1 behaviour that is kept unchanged until the human decides the contract (see STATUS.md open questions)
    Context "Index contract as in 1.2.1 (characterisation; open question)" {
        It "treats Index as 1-based, so Index 0 and Index 1 both start at the first character" {
            Get-OZOIndexSubString -String $script:Fox -Index 0 -Length 4 | Should -BeExactly "The "
            Get-OZOIndexSubString -String $script:Fox -Index 1 -Length 4 | Should -BeExactly "The "
            Get-OZOIndexSubString -String $script:Fox -Index 2 -Length 4 | Should -BeExactly "he q"
        }
        It "returns the last character when Index equals the string length and Length runs past the end" {
            Get-OZOIndexSubString -String "abc" -Index 3 -Length 4 | Should -BeExactly "c"
        }
        It "returns the rest of the string when Length runs past the end" {
            Get-OZOIndexSubString -String "abc" -Index 2 -Length 10 | Should -BeExactly "bc"
        }
        It "returns nothing when Index is past the end of the string" {
            @(Get-OZOIndexSubString -String "abc" -Index 4 -Length 1).Count | Should -Be 0
        }
        It "throws for a negative Index" {
            { Get-OZOIndexSubString -String "abc" -Index -1 -Length 1 } | Should -Throw
        }
        It "throws for a negative Length" {
            { Get-OZOIndexSubString -String "abc" -Index 2 -Length -1 } | Should -Throw
        }
    }

    # Every test here failed on 1.3.0 except the guards for -Length 3 on "Hello" and the lower bounds, which pin behaviour 1.3.0 already had
    Context "Changed in 1.4.0 (D8)" {
        It "honours Length when Index equals the string length: '<String>' -Index <Index> -Length <Length> returns '<Expected>'" -ForEach @(
            @{ String = "Hello"; Index = 5; Length = 0; Expected = "" }
            @{ String = "Hello"; Index = 5; Length = 3; Expected = "o" }
            @{ String = "abc"; Index = 3; Length = 0; Expected = "" }
        ) {
            # Exactly one string, so an empty result can't pass on no output
            $Results = @(Get-OZOIndexSubString -String $String -Index $Index -Length $Length)
            $Results.Count | Should -Be 1
            $Results[0] | Should -BeExactly $Expected
        }
        It "returns an empty string for Length 0 inside the string" {
            $Results = @(Get-OZOIndexSubString -String "Hello" -Index 2 -Length 0)
            $Results.Count | Should -Be 1
            $Results[0] | Should -BeExactly ""
        }
        It "rejects a negative <Name> at parameter binding" -ForEach @(
            @{ Name = "Index"; Arguments = @{ String = "abc"; Index = -1; Length = 1 } }
            @{ Name = "Length"; Arguments = @{ String = "abc"; Index = 2; Length = -1 } }
        ) {
            { Get-OZOIndexSubString @Arguments } | Should -Throw -ErrorId "ParameterArgumentValidationError,Get-OZOIndexSubString"
        }
        It "still accepts Index 0 and Length 0 (the lower bounds)" {
            @(Get-OZOIndexSubString -String "abc" -Index 0 -Length 0) | Should -BeExactly @("")
        }
    }
}
