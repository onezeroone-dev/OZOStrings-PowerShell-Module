<#
    .SYNOPSIS
    Loads the OZOStrings module from this repository for the unit tests.
    .DESCRIPTION
    Imports OZOStrings\OZOStrings.psd1 from the repository, only once per session. If an OZOStrings module from another path (for example the copy installed from the PowerShell Gallery) is already loaded, the script throws, so the tests can never run against the wrong copy.

    It also sets $OZOTestPsd1Path and $OZOTestPsm1Path, the full paths of the manifest and module file, and defines Invoke-OZOTestWithTimeout, which runs a call in a separate runspace and stops it after a timeout. Use it for any call that could loop forever (for example Get-OZODelimiterSubString with identical delimiters in version 1.2.1), so a regression fails the test instead of hanging the run.
    .EXAMPLE
    . (Join-Path -Path $PSScriptRoot -ChildPath "..\Support\Import-OZOStringsUnderTest.ps1")
    Dot-source this script in a BeforeAll block to load the module under test.
#>
# Get the full paths of the module manifest and module file
$OZOTestPsd1Path = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath "..\..\OZOStrings\OZOStrings.psd1")).ProviderPath
$OZOTestPsm1Path = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath "..\..\OZOStrings\OZOStrings.psm1")).ProviderPath
# Get any OZOStrings module that is already loaded
$OZOTestLoaded = @(Get-Module -Name OZOStrings)
# Determine if no OZOStrings module is loaded
If ($OZOTestLoaded.Count -eq 0) {
    # Not loaded; import the repository copy into the global scope
    Import-Module -Name $OZOTestPsd1Path -Global -ErrorAction Stop
} ElseIf (@($OZOTestLoaded | Where-Object { $_.Path -ne $OZOTestPsm1Path }).Count -gt 0) {
    # Another copy is loaded; refuse to test it
    throw ("An OZOStrings module from another path is loaded (" + (($OZOTestLoaded | ForEach-Object { $_.Path }) -join ", ") + "). Run the tests in a new session with -NoProfile.")
}

Function Invoke-OZOTestWithTimeout {
    <#
        .SYNOPSIS
        Runs a script block in a new runspace that has the module under test loaded, and stops it after a timeout.
        .DESCRIPTION
        Returns an object with Completed (false when the timeout stopped the call), Output (the objects the script block wrote, unenumerated in a list), Error (the terminating error's message and the text of every non-terminating error, joined; empty when there were none) and HadErrors (true when the call wrote or threw any error).
        .PARAMETER ScriptBlock
        The code to run. It receives ArgumentList as its arguments.
        .PARAMETER ArgumentList
        The arguments to pass to the script block.
        .PARAMETER TimeoutSeconds
        How long to wait before stopping the call. The default is 5 seconds, which leaves room for a slow runspace start; a runaway call grows memory quickly (Windows PowerShell 5.1 exited after two 10-second runaway calls), so keep it short.
    #>
    [CmdletBinding()]
    Param (
        [Parameter(Mandatory = $true)][ScriptBlock]$ScriptBlock,
        [Parameter(Mandatory = $false)][Object[]]$ArgumentList = @(),
        [Parameter(Mandatory = $false)][Int32]$TimeoutSeconds = 5
    )
    # Create a PowerShell instance in a new runspace, import the module under test, then add the script block and its arguments
    $PowerShell = [PowerShell]::Create()
    Try {
        $null = $PowerShell.AddCommand("Import-Module").AddParameter("Name", $OZOTestPsd1Path).AddParameter("ErrorAction", "Stop").AddStatement()
        $null = $PowerShell.AddScript($ScriptBlock.ToString())
        ForEach ($Argument in $ArgumentList) {
            $null = $PowerShell.AddArgument($Argument)
        }
        # Start the call and wait for it, up to the timeout
        $Handle = $PowerShell.BeginInvoke()
        If ($Handle.AsyncWaitHandle.WaitOne([TimeSpan]::FromSeconds($TimeoutSeconds)) -eq $false) {
            # Timed out; stop the call. Stop() blocks until the call ends; a PowerShell loop checks for stopping between statements, so it ends
            $PowerShell.Stop()
            return [PSCustomObject]@{ Completed = $false; Output = $null; Error = ("Timed out after " + $TimeoutSeconds + " seconds"); HadErrors = $true }
        }
        # Finished; collect the output, or the terminating error, then the non-terminating errors
        $Output = $null
        $Messages = New-Object -TypeName System.Collections.Generic.List[String]
        Try {
            $Output = $PowerShell.EndInvoke($Handle)
        } Catch {
            $Messages.Add($_.Exception.Message)
        }
        ForEach ($ErrorRecord in @($PowerShell.Streams.Error)) {
            $Messages.Add($ErrorRecord.ToString())
        }
        return [PSCustomObject]@{ Completed = $true; Output = $Output; Error = ($Messages -join "; "); HadErrors = ($PowerShell.HadErrors -or $Messages.Count -gt 0) }
    } Finally {
        $PowerShell.Dispose()
        # Release the memory that a runaway call may have taken
        [System.GC]::Collect()
    }
}
