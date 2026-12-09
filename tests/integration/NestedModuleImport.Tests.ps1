BeforeAll {
    $script:manifest = Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'dist/PSModuleUpdate/PSModuleUpdate.psd1'
}

Describe 'PMU imported by a consuming module' -Tag 'Integration', 'PMUNestedImport' {
    BeforeEach {
        Get-Module PSModuleUpdate | Remove-Module -Force
        $script:consumer = New-Module -Name PMUNestedConsumer -ArgumentList $script:manifest -ScriptBlock {
            param($ManifestPath)
            Import-Module $ManifestPath -Force
        }
    }
    AfterEach {
        Remove-Module PMUNestedConsumer -Force -ErrorAction SilentlyContinue
        Get-Module PSModuleUpdate | Remove-Module -Force
    }
    It 'resolves its own module path although it is not visible from the global scope' {
        @(Get-Module PSModuleUpdate).Count | Should -Be 0
        $pmu = & $script:consumer { Get-Module PSModuleUpdate }
        $path = & $pmu { Get-PMUModulePath 'Not running inside PMU.' }
        $path | Should -BeExactly (Join-Path (Split-Path $script:manifest) 'PSModuleUpdate.psm1')
    }
}
