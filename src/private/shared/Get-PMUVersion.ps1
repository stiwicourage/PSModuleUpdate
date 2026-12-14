function Get-PMUVersion {
    param()

    $module = $ExecutionContext.SessionState.Module
    if (-not $module -or $module.Name -ne 'PSModuleUpdate') {
        return 'unknown'
    }
    $prerelease = $module.PrivateData.PSData.Prerelease
    if ([string]::IsNullOrWhiteSpace($prerelease)) {
        return "$($module.Version)"
    }
    "$($module.Version)-$prerelease"
}
