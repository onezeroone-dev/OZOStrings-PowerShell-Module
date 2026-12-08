BeforeAll {
    # Load the module under test
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    $script:Fox = "The quick brown fox jumps over the lazy dog."
}

Describe "Get-OZOStartSubString" {
    It "returns the first 8 characters (help example 1)" {
        Get-OZOStartSubString -String $script:Fox -Length 8 | Should -BeExactly "The quic"
    }
    It "takes the string from the pipeline (help example 2)" {
        $script:Fox | Get-OZOStartSubString -Length 8 | Should -BeExactly "The quic"
    }
    It "returns an empty string for Length 0" {
        Get-OZOStartSubString -String "abc" -Length 0 | Should -BeExactly ""
    }
    It "returns the whole string when Length equals its length" {
        Get-OZOStartSubString -String "abc" -Length 3 | Should -BeExactly "abc"
    }
    It "returns the original string when Length is longer than the string" {
        Get-OZOStartSubString -String "abc" -Length 10 | Should -BeExactly "abc"
    }
    It "processes every string from the pipeline (B10)" {
        $Results = @("abcdef", "uvwxyz" | Get-OZOStartSubString -Length 2)
        $Results.Count | Should -Be 2
        $Results[0] | Should -BeExactly "ab"
        $Results[1] | Should -BeExactly "uv"
    }
}
