BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
}

Describe "Get-OZOReverseString" {
    It "reverses a string (help example 1)" {
        Get-OZOReverseString -String "Hello, world" | Should -BeExactly "dlrow ,olleH"
    }
    It "takes the string from the pipeline (help example 2)" {
        "Hello, world" | Get-OZOReverseString | Should -BeExactly "dlrow ,olleH"
    }
    It "returns a one-character string unchanged" {
        Get-OZOReverseString -String "a" | Should -BeExactly "a"
    }
    It "rejects an empty string, because String is mandatory" {
        { Get-OZOReverseString -String "" } | Should -Throw
    }
    It "processes every string from the pipeline (B10)" {
        $Results = @("abc", "def" | Get-OZOReverseString)
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "cba"
        $Results[1] | Should -BeExactly "fed"
    }
    It "returns a String" {
        (Get-OZOReverseString -String "abc").GetType() | Should -Be ([String])
    }
    It "rejects an empty string in the pipeline with a non-terminating error and processes the others" {
        # Redirect the error stream: -ErrorVariable doesn't collect pipeline-input binding errors
        $All = @("abcdef", "", "uvwxyz" | Get-OZOReverseString 2>&1)
        $Errors = @($All | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
        $Results = @($All | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
        $Errors.Count | Should -Be 1
        $Errors[0].FullyQualifiedErrorId | Should -BeLike "ParameterArgumentValidationErrorEmptyStringNotAllowed,*"
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "fedcba"
        $Results[1] | Should -BeExactly "zyxwvu"
    }
}
