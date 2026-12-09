function ConvertTo-NativeWorkerContext {
    param(
        [object]$Operation,
        [object]$Snapshot,
        [bool]$AlreadyInstalled
    )

    $modulePath = Get-PMUModulePath 'The native worker requires the current built PMU module instance.'
    $copy = ConvertTo-NativeWorkerOperation $Operation $Snapshot
    [pscustomobject]@{
        Operation = $copy
        Snapshot = $Snapshot
        AlreadyInstalled = $AlreadyInstalled
        ModulePath = $modulePath
        Token = Get-NativeJournalToken $Operation
        ParentPid = $PID
        ParentStarted = Get-RepositoryProcessStart $PID
    }
}
