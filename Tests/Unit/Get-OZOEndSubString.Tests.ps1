BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Fox = "The quick brown fox jumps over the lazy dog."
}

Describe "Get-OZOEndSubString" {
    It "returns the last 8 characters (help example 1)" {
        Get-OZOEndSubString -String $script:Fox -Length 8 | Should -BeExactly "azy dog."
    }
    It "takes the string from the pipeline (help example 2)" {
        $script:Fox | Get-OZOEndSubString -Length 8 | Should -BeExactly "azy dog."
    }
    It "returns an empty string for Length 0" {
        Get-OZOEndSubString -String "abc" -Length 0 | Should -BeExactly ""
    }
    It "returns the whole string when Length equals its length" {
        Get-OZOEndSubString -String "abc" -Length 3 | Should -BeExactly "abc"
    }
    It "returns the original string when Length is longer than the string (B5)" {
        Get-OZOEndSubString -String "abc" -Length 10 | Should -BeExactly "abc"
    }
    It "processes every string from the pipeline (B10)" {
        $Results = @("abcdef", "uvwxyz" | Get-OZOEndSubString -Length 2)
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "ef"
        $Results[1] | Should -BeExactly "yz"
    }
    It "returns a String" {
        (Get-OZOEndSubString -String "abc" -Length 1).GetType() | Should -Be ([String])
    }
    It "rejects an empty string in the pipeline with a non-terminating error and processes the others" {
        # Redirect the error stream: -ErrorVariable doesn't collect pipeline-input binding errors
        $All = @("abcdef", "", "uvwxyz" | Get-OZOEndSubString -Length 2 2>&1)
        $Errors = @($All | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
        $Results = @($All | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
        $Errors.Count | Should -Be 1
        $Errors[0].FullyQualifiedErrorId | Should -BeLike "ParameterArgumentValidationErrorEmptyStringNotAllowed,*"
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "ef"
        $Results[1] | Should -BeExactly "yz"
    }
    It "throws for a negative Length" {
        { Get-OZOEndSubString -String "abc" -Length -1 } | Should -Throw
    }
    It "rejects a negative Length at parameter binding (D8; failed on 1.3.0)" {
        { Get-OZOEndSubString -String "abc" -Length -1 } | Should -Throw -ErrorId "ParameterArgumentValidationError,Get-OZOEndSubString"
    }
}
