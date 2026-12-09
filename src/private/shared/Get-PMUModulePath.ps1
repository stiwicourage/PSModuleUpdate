function Get-PMUModulePath {
    param([string]$UnavailableMessage)

    $module = $ExecutionContext.SessionState.Module
    if (-not $module -or $module.Name -ne 'PSModuleUpdate') {
        Write-PMUError 'PMU.UnsupportedProviderBehavior' $UnavailableMessage
    }
    $module.Path
}
