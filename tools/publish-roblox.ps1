param(
    [Parameter(Mandatory = $true)]
    [string]$UniverseId,

    [Parameter(Mandatory = $true)]
    [string]$PlaceId,

    [ValidateSet("published", "saved")]
    [string]$VersionType = "published",

    [string]$ProjectFile = "default.project.json",

    [string]$OutputFile = "StoneAcademyObby.rbxlx",

    [string]$ApiKey = $env:ROBLOX_API_KEY
)

if (-not $ApiKey) {
    Write-Error "ROBLOX_API_KEY belum diisi. Set environment variable ROBLOX_API_KEY atau pass -ApiKey."
    exit 1
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$rojoScript = Join-Path $PSScriptRoot "run-rojo.ps1"
$rbxcloudScript = Join-Path $PSScriptRoot "run-rbxcloud.ps1"

Push-Location $repoRoot
try {
    & $rojoScript build $ProjectFile -o $OutputFile
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    & $rbxcloudScript experience publish --api-key $ApiKey --universe-id $UniverseId --place-id $PlaceId --version-type $VersionType --filename $OutputFile
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}