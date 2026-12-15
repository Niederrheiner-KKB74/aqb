param(
    [Parameter(Mandatory)]
    [string]$QaVolume
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $QaVolume).Path
$results = Join-Path $root 'smoke-results'
$package = Join-Path $root 'package.lha'
$hash = (Get-FileHash -LiteralPath $package -Algorithm SHA256).Hash
Write-Output "Package SHA-256 $hash"
if ($hash -ne 'D22FC1CC079640132AA75A787BD61CA7B05A98F56025EC42D3C6E1F3B76F53BA') {
    throw 'Unexpected Stage 4 reference package hash'
}

$status = Get-Content -LiteralPath (Join-Path $root 'smoke-status.log')
$expected = @(
    'AQB CORE SMOKE'
    'cond1 compile: 0'
    'cond1 run: 0'
    'ffp_regression compile: 0'
    'ffp_regression run: 0'
    'io5 compile: 0'
    'io5 run: 0'
    'AQB CORE SMOKE COMPLETE'
)
$status | Write-Output
if (($status -join "`n") -cne ($expected -join "`n")) {
    throw 'Unexpected compiler or guest return codes, or incomplete run'
}

foreach ($test in 'cond', 'ffp', 'io') {
    foreach ($phase in 'compile', 'run') {
        if (!(Test-Path -LiteralPath (Join-Path $results "$test.$phase.log") -PathType Leaf)) {
            throw "Missing $test $phase log"
        }
    }
}

$ffpRaw = [IO.File]::ReadAllBytes((Join-Path $results 'ffp.run.log'))
$ffp = ([Text.Encoding]::Latin1.GetString($ffpRaw) -replace '(?:\x9b|\x1b\[)[0-?]*[ -/]*[@-~]', '') -split '\r?\n'
if ($ffp -cnotcontains 'FFP REGRESSION PASS') {
    throw 'Missing FFP REGRESSION PASS'
}
$io = Get-Content -LiteralPath (Join-Path $results 'hubba.txt')
$expectedIo = @(
    (@(' 42', ' 255', ' 32000', ' 65000', '-1000000', ' 2000000') -join "`t")
    " 23.4200001`thubba"
)
if (($io -join "`n") -cne ($expectedIo -join "`n")) {
    throw 'Unexpected io5 file contents'
}
Write-Output 'PASS cond1 assertions, FFP marker and io5 file contents'
