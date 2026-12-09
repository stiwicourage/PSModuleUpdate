BeforeAll {
    . "$PSScriptRoot/../../TestHelpers/Import-PMUTestSource.ps1"
}

Describe 'Get-PMUModulePath' -Tag 'PMU' {
    It 'rejects execution outside the built PMU module with the caller message' {
        { Get-PMUModulePath 'The worker requires the built module.' } |
            Should -Throw -ErrorId 'PMU.UnsupportedProviderBehavior' -ExpectedMessage 'The worker requires the built module.'
    }
}
