function Get-LivePlanRegistry {
    param()
    if (-not (Get-Variable -Name PmuLivePlans -Scope Script -ErrorAction Ignore)) {
        $script:PmuLivePlans = [System.Runtime.CompilerServices.ConditionalWeakTable[object, object]]::new()
    }
    , $script:PmuLivePlans
}
