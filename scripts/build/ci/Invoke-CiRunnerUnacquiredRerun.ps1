[CmdletBinding()]
param(
    [string]$Repository = $env:GITHUB_REPOSITORY,
    [string]$RunId,
    [int]$RunAttempt,
    [int]$MaxAttempt = 3
)

function Test-CiRunnerUnacquired {
    [OutputType([bool])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Job
    )

    $unsuccessful = @($Job | Where-Object { $_.name -ne 'ci-gate' -and $_.conclusion -ne 'success' })
    if ($unsuccessful.Count -eq 0) {
        return $false
    }

    return @($unsuccessful | Where-Object { -not (Test-CiJobNeverStarted -Job $_) }).Count -eq 0
}

function Test-CiJobNeverStarted {
    [OutputType([bool])]
    param($Job)
    return $Job.conclusion -eq 'cancelled' -and [string]::IsNullOrEmpty($Job.runner_name) -and @($Job.steps).Count -eq 0
}

function Get-CiRerunDecision {
    [OutputType([bool])]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][int]$RunAttempt,
        [Parameter(Mandatory)][int]$MaxAttempt,
        [Parameter(Mandatory)][bool]$RunnerUnacquired
    )

    return $RunnerUnacquired -and $RunAttempt -lt $MaxAttempt
}

function Invoke-CiRunnerUnacquiredRerun {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][string]$RunId,
        [Parameter(Mandatory)][int]$RunAttempt,
        [Parameter(Mandatory)][int]$MaxAttempt
    )

    $job = @((gh api "repos/$Repository/actions/runs/$RunId/attempts/$RunAttempt/jobs" --paginate --jq '.jobs[]' | ConvertFrom-Json))
    $unacquired = Test-CiRunnerUnacquired -Job $job
    if (-not (Get-CiRerunDecision -RunAttempt $RunAttempt -MaxAttempt $MaxAttempt -RunnerUnacquired $unacquired)) {
        Write-Information "No rerun: runnerUnacquired=$unacquired, attempt $RunAttempt of $MaxAttempt." -InformationAction Continue
        return
    }
    Write-Information "A hosted runner was never acquired; rerunning attempt $RunAttempt of $MaxAttempt." -InformationAction Continue
    gh run rerun $RunId --repo $Repository
    if ($LASTEXITCODE -ne 0) {
        throw "gh run rerun failed with exit code $LASTEXITCODE."
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    Invoke-CiRunnerUnacquiredRerun -Repository $Repository -RunId $RunId -RunAttempt $RunAttempt -MaxAttempt $MaxAttempt
}
