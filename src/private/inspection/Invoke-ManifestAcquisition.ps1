function Invoke-ManifestAcquisition {
    param([object]$Operation)
    $modulePath = Get-PMUModulePath 'Manifest acquisition requires the current built PMU module instance.'
    $context = ConvertTo-ManifestWorkerContext $Operation $modulePath
    Invoke-ManifestWorkerProcess $Operation $context
}
