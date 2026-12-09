BeforeAll {
    . "$PSScriptRoot/../../TestHelpers/Import-PMUTestSource.ps1"
}
Describe 'Invoke-ManifestAcquisition' -Tag 'PMU', 'PMUTargetManifest' {
    It 'transfers only an inspection context to the isolated worker' {
        $operation = ConvertTo-ManifestInspectionOperation (Initialize-PMUTestOperation $TestDrive)
        $operation.RepositoryName = 'owned'
        Mock Get-PMUModulePath {
            'built.psm1'
        }
        Mock Resolve-ModuleInstallationRoot {
            'fixture-root'
        }
        Mock Invoke-ManifestWorkerProcess {
        }
        Invoke-ManifestAcquisition $operation
        Should -Invoke Invoke-ManifestWorkerProcess -Times 1 -ParameterFilter {
            $Context.InspectManifest -and $Context.ModulePath -eq 'built.psm1' -and $Context.Operation.RepositoryName -eq 'owned'
        }
    }
}
