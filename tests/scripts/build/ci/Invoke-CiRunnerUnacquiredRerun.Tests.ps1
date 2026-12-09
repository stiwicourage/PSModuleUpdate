BeforeAll {
    $root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)))
    . (Join-Path $root 'scripts/build/ci/Invoke-CiRunnerUnacquiredRerun.ps1')

    function Get-JobFixture {
        param([string]$Name, [string]$Conclusion, [string]$Runner = 'GitHub Actions 1', [int]$StepCount = 3)
        [pscustomobject]@{ name = $Name; conclusion = $Conclusion; runner_name = $Runner; steps = @(1..$StepCount) }
    }
    function Get-UnacquiredJobFixture {
        param([string]$Name)
        [pscustomobject]@{ name = $Name; conclusion = 'cancelled'; runner_name = ''; steps = @() }
    }
}

Describe 'Test-CiRunnerUnacquired' -Tag 'BuildTooling' {
    It 'accepts a run whose only unsuccessful lane jobs never received a runner' {
        $job = @(
            (Get-JobFixture 'quality' 'success'),
            (Get-JobFixture 'Linux x64 / PowerShell 7.4' 'success'),
            (Get-UnacquiredJobFixture 'macOS ARM64 / PowerShell 7.4'),
            (Get-UnacquiredJobFixture 'macOS ARM64 / PowerShell stable'),
            (Get-JobFixture 'ci-gate' 'failure')
        )
        Test-CiRunnerUnacquired -Job $job | Should -BeTrue
    }

    It 'rejects a run where a job that did start failed' {
        $job = @(
            (Get-UnacquiredJobFixture 'macOS ARM64 / PowerShell 7.4'),
            (Get-JobFixture 'Linux x64 / PowerShell 7.4' 'failure'),
            (Get-JobFixture 'ci-gate' 'failure')
        )
        Test-CiRunnerUnacquired -Job $job | Should -BeFalse
    }

    It 'rejects a job that was cancelled after it had started running' {
        $job = @(
            (Get-JobFixture 'macOS ARM64 / PowerShell 7.4' 'cancelled'),
            (Get-JobFixture 'ci-gate' 'failure')
        )
        Test-CiRunnerUnacquired -Job $job | Should -BeFalse
    }

    It 'rejects a run where only ci-gate failed, because that is a real gate failure' {
        $job = @((Get-JobFixture 'quality' 'success'), (Get-JobFixture 'ci-gate' 'failure'))
        Test-CiRunnerUnacquired -Job $job | Should -BeFalse
    }

    It 'rejects a run without any jobs' {
        Test-CiRunnerUnacquired -Job @() | Should -BeFalse
    }
}

Describe 'Get-CiRerunDecision' -Tag 'BuildTooling' {
    It 'reruns while attempts remain and the cause is a missing runner' {
        Get-CiRerunDecision -RunAttempt 1 -MaxAttempt 3 -RunnerUnacquired $true | Should -BeTrue
        Get-CiRerunDecision -RunAttempt 2 -MaxAttempt 3 -RunnerUnacquired $true | Should -BeTrue
    }

    It 'stops at the attempt limit so a persistent capacity problem stays visible' {
        Get-CiRerunDecision -RunAttempt 3 -MaxAttempt 3 -RunnerUnacquired $true | Should -BeFalse
    }

    It 'never reruns a failure with another cause' {
        Get-CiRerunDecision -RunAttempt 1 -MaxAttempt 3 -RunnerUnacquired $false | Should -BeFalse
    }
}
