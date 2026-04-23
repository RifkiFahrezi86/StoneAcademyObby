$rojoCommand = Get-Command rojo -ErrorAction SilentlyContinue
if ($rojoCommand) {
    & $rojoCommand.Source @args
    exit $LASTEXITCODE
}

$candidatePaths = @(
    "$env:LOCALAPPDATA\Microsoft\WinGet\Links\rojo.exe",
    "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Rojo.Rojo_Microsoft.Winget.Source_8wekyb3d8bbwe\rojo.exe"
)

foreach ($candidatePath in $candidatePaths) {
    if (Test-Path $candidatePath) {
        & $candidatePath @args
        exit $LASTEXITCODE
    }
}

$packageRoot = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
if (Test-Path $packageRoot) {
    $installedRojo = Get-ChildItem $packageRoot -Filter rojo.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($installedRojo) {
        & $installedRojo.FullName @args
        exit $LASTEXITCODE
    }
}

Write-Error "rojo.exe tidak ditemukan. Install Rojo CLI atau restart VS Code agar PATH terbaru terbaca."
exit 1