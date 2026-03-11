param(
    [Parameter(Mandatory=$true)]
    [string]$folderName
)

# Paths
$publishRoot = "F:/Aegis/PUBLISH/ZIP"
$frontendPath = "F:/Aegis/frontend-1"
$apiPath = "F:/Aegis/backend-1"

# Destination folder
$destFolder = Join-Path $publishRoot $folderName
$uiDest = Join-Path $destFolder "ui"
$apiDest = Join-Path $destFolder "api"

# Create folders
Write-Host "Creating folder structure..."
New-Item -ItemType Directory -Force -Path $uiDest, $apiDest | Out-Null

# Build frontend
Write-Host "Building frontend..."
Push-Location $frontendPath
npm run build
Pop-Location

# Remove config.json
$configFile = Join-Path $frontendPath "build/config.json"
if (Test-Path $configFile) { Remove-Item $configFile }

# Move frontend build
Write-Host "Copying frontend build..."
Copy-Item -Path "$frontendPath/build/*" -Destination $uiDest -Recurse -Force

# Publish .NET API
Write-Host "Publishing API..."
$publishApiTemp = Join-Path $env:TEMP "api_publish"
dotnet publish $apiPath -c Release -o $publishApiTemp

# Remove appsettings.json and DB files
Get-ChildItem -Path $publishApiTemp -Filter "appsettings.json","*.db" -Recurse | Remove-Item -Force

# Move API publish
Copy-Item -Path "$publishApiTemp/*" -Destination $apiDest -Recurse -Force
Remove-Item -Path $publishApiTemp -Recurse -Force

# Zip the final folder
Write-Host "Zipping published folder..."
$zipPath = Join-Path $publishRoot "$folderName.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath }
Compress-Archive -Path $destFolder -DestinationPath $zipPath

Write-Host "Done! Published and zipped folder: $zipPath"
