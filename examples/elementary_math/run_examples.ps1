$ErrorActionPreference = "Stop"
$exampleRoot = $PSScriptRoot
$projectRoot = Split-Path -Parent (Split-Path -Parent $exampleRoot)
$buildDir = Join-Path $projectRoot "build/math_examples"
$cases = @("chicken_rabbit", "cow_grass", "han_xin")

if (-not (Get-Command python -ErrorAction SilentlyContinue)) { throw "Python was not found in PATH." }
if (-not (Get-Command iverilog -ErrorAction SilentlyContinue)) { throw "iverilog was not found in PATH." }
if (-not (Get-Command vvp -ErrorAction SilentlyContinue)) { throw "vvp was not found in PATH." }

New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
Push-Location $projectRoot
try {
    foreach ($case in $cases) {
        & python examples/elementary_math/assemble.py "examples/elementary_math/$case/program.s" "examples/elementary_math/$case/program.hex"
        if ($LASTEXITCODE -ne 0) { throw "Assembly failed: $case" }
    }
    $rtl = Get-ChildItem rtl -File -Filter *.v | ForEach-Object FullName
    $sim = Join-Path $buildDir "math_examples.vvp"
    & iverilog -g2001 -I rtl -s math_examples_tb -o $sim @rtl examples/elementary_math/math_examples_tb.v
    if ($LASTEXITCODE -ne 0) { throw "Math testbench compilation failed." }
    $failures = @()
    for ($i = 0; $i -lt $cases.Count; $i++) {
        $id = $i + 1
        $case = $cases[$i]
        $output = & vvp $sim "+HEX=examples/elementary_math/$case/program.hex" "+CASE=$id" 2>&1
        $output | Select-String "MATH_PASS|MATH_MIX|MATH_FAIL|MATH_TIMEOUT" | ForEach-Object { $_.Line } | Write-Output
        if (-not ($output -match "MATH_PASS")) { $failures += $case }
    }
    if ($failures.Count) { throw "Math example failures: $($failures -join ', ')" }
}
finally { Pop-Location }
