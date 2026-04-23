$rbxcloudCommand = Get-Command rbxcloud -ErrorAction SilentlyContinue
if ($rbxcloudCommand) {
    & $rbxcloudCommand.Source @args
    exit $LASTEXITCODE
}

$candidatePaths = @(
    "$env:USERPROFILE\.aftman\bin\rbxcloud.exe",
    "$env:LOCALAPPDATA\aftman\bin\rbxcloud.exe"
)

foreach ($candidatePath in $candidatePaths) {
    if (Test-Path $candidatePath) {
        & $candidatePath @args
        exit $LASTEXITCODE
    }
}

Write-Error "rbxcloud tidak ditemukan. Install lewat Aftman atau tambahkan rbxcloud ke PATH."
exit 1