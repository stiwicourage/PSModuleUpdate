BeforeAll {
    . "$PSScriptRoot/../../TestHelpers/Import-PMUTestSource.ps1"

    function Import-PMUVersionTestModule {
        param([string]$Directory, [string]$Version, [string]$Prerelease)

        $moduleRoot = Join-Path $Directory 'PSModuleUpdate'
        $null = New-Item -ItemType Directory -Path $moduleRoot -Force
        $sourcePath = (Resolve-Path -LiteralPath "$PSScriptRoot/../../../src/private/shared/Get-PMUVersion.ps1").Path
        $escapedSourcePath = $sourcePath.Replace("'", "''")
        Set-Content -LiteralPath (Join-Path $moduleRoot 'PSModuleUpdate.psm1') -Value ". '$escapedSourcePath'"
        $manifest = @{
            Path = Join-Path $moduleRoot 'PSModuleUpdate.psd1'
            RootModule = 'PSModuleUpdate.psm1'
            ModuleVersion = $Version
            FunctionsToExport = @('Get-PMUVersion')
        }
        if ($Prerelease) {
            $manifest.Prerelease = $Prerelease
        }
        New-ModuleManifest @manifest
        Import-Module $manifest.Path -Force -PassThru
    }
}

Describe 'Get-PMUVersion' -Tag 'PMU' {
    AfterEach {
        Remove-Module PSModuleUpdate -Force -ErrorAction SilentlyContinue
    }

    It 'returns the stable module version of the built module' {
        $null = Import-PMUVersionTestModule -Directory $TestDrive -Version '2.3.4'

        PSModuleUpdate\Get-PMUVersion | Should -Be '2.3.4'
    }

    It 'appends the prerelease label of the built module' {
        $null = Import-PMUVersionTestModule -Directory $TestDrive -Version '2.3.4' -Prerelease 'beta'

        PSModuleUpdate\Get-PMUVersion | Should -Be '2.3.4-beta'
    }

    It 'reports unknown outside the built PMU module instead of failing planning' {
        Get-PMUVersion | Should -Be 'unknown'
    }
}
