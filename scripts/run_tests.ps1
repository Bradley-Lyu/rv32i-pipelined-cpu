$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectRoot "build"
$rtlFiles = Get-ChildItem (Join-Path $projectRoot "rtl") -File -Filter *.v | ForEach-Object FullName

if (-not (Get-Command iverilog -ErrorAction SilentlyContinue)) {
    throw "iverilog was not found in PATH. Install Icarus Verilog first."
}
if (-not (Get-Command vvp -ErrorAction SilentlyContinue)) {
    throw "vvp was not found in PATH. Install Icarus Verilog first."
}

New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
Push-Location $projectRoot
try {
    $failedTests = @()
    $functionalExe = Join-Path $buildDir "functional.vvp"
    & iverilog -g2001 -I rtl -s riscv_sim -o $functionalExe @rtlFiles tb/functional_check_tb.v
    if ($LASTEXITCODE -ne 0) { throw "Functional testbench compilation failed." }

    $directed = @(
        @{ Id = 1; Hex = "tb/programs/functional_all.hex" },
        @{ Id = 2; Hex = "tb/programs/sw_hazard.hex" },
        @{ Id = 3; Hex = "tb/programs/functional_spaced.hex" },
        @{ Id = 4; Hex = "tb/programs/hazard_more.hex" }
    )
    foreach ($case in $directed) {
        $output = & vvp $functionalExe "+HEX=$($case.Hex)" "+TEST=$($case.Id)" 2>&1
        $output | Write-Output
        if ($LASTEXITCODE -ne 0) { throw "Directed test $($case.Id) failed to run." }
        if ($output -match "FAIL test=|TIMEOUT") {
            $failedTests += "directed-$($case.Id)"
        }
    }

    $stressExe = Join-Path $buildDir "random_stress.vvp"
    & iverilog -g2001 -I rtl -s riscv_sim -o $stressExe @rtlFiles tb/random_stress_tb.v
    if ($LASTEXITCODE -ne 0) { throw "Random-stress testbench compilation failed." }

    foreach ($id in 1..6) {
        $prefix = "tb/random_stress/stress_case_$id"
        $output = & vvp $stressExe "+HEX=$prefix.hex" "+REGEXP=${prefix}_regexp.hex" "+REGMASK=${prefix}_regmask.hex" "+DMEXP=${prefix}_dmexp.hex" "+DMMASK=${prefix}_dmmask.hex" "+MAXCYC=1000" 2>&1
        $output | Write-Output
        if ($LASTEXITCODE -ne 0) { throw "Random-stress case $id failed to run." }
        if ($output -match "FAIL errors=") {
            $failedTests += "random-stress-$id"
        }
    }

    $jumpPrefix = "tb/jump_safety_repro/jump_safety_repro"
    $output = & vvp $stressExe "+HEX=$jumpPrefix.hex" "+REGEXP=${jumpPrefix}_regexp.hex" "+REGMASK=${jumpPrefix}_regmask.hex" "+DMEXP=${jumpPrefix}_dmexp.hex" "+DMMASK=${jumpPrefix}_dmmask.hex" "+MAXCYC=222" 2>&1
    $output | Write-Output
    if ($LASTEXITCODE -ne 0) { throw "Jump-safety regression failed to run." }
    if ($output -match "FAIL errors=") {
        $failedTests += "jump-safety"
    }

    if ($failedTests.Count -ne 0) {
        throw "Regression failures: $($failedTests -join ', ')"
    }
}
finally {
    Pop-Location
}
