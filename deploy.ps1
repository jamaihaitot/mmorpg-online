# Deployment script for MMORPG Online SpacetimeDB module (Windows)

param(
    [Parameter(Position = 0)]
    [ValidateSet("local", "cloud")]
    [string]$ServerType = "cloud",
    
    [string]$ModuleName = "mmorpg-online",
    [string]$SpacetimeCli = "spacetimedb-cli"
)

# Color functions
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Info { param($Message) Write-Host "📋 $Message" -ForegroundColor Cyan }

Write-Host "🚀 MMORPG Online Deployment Script" -ForegroundColor Green
Write-Host "Module: $ModuleName"
Write-Host "Target: $ServerType"
Write-Host "----------------------------------------"

# Check prerequisites
Write-Info "Checking prerequisites..."

# Check if cargo is available
if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Error "Cargo is not installed. Please install Rust."
    exit 1
}

# Check if SpacetimeDB CLI is available
$spacetimeCliPath = Get-Command $SpacetimeCli -ErrorAction SilentlyContinue
if (-not $spacetimeCliPath) {
    # Try alternative paths
    $cargoPath = "$env:USERPROFILE\.cargo\bin\spacetimedb-cli.exe"
    if (Test-Path $cargoPath) {
        $SpacetimeCli = $cargoPath
        Write-Warning "Using SpacetimeDB CLI from: $cargoPath"
    }
    else {
        Write-Warning "SpacetimeDB CLI not found. Installing..."
        cargo install spacetimedb-cli
        $SpacetimeCli = "$env:USERPROFILE\.cargo\bin\spacetimedb-cli.exe"
    }
}

Write-Success "Prerequisites satisfied"

# Navigate to server directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$serverDir = Join-Path $scriptDir "spacetimedb-server"
Set-Location $serverDir

# Build the module
Write-Info "Building SpacetimeDB module..."
& $SpacetimeCli build

if ($LASTEXITCODE -eq 0) {
    Write-Success "Module built successfully"
}
else {
    Write-Error "Build failed"
    exit 1
}

# Deploy based on server type
if ($ServerType -eq "local") {
    Write-Info "Deploying to local SpacetimeDB..."
    
    # Check if local server is running (simplified check)
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/health" -TimeoutSec 5 -ErrorAction Stop
        Write-Success "Local SpacetimeDB is running"
    }
    catch {
        Write-Warning "Local SpacetimeDB not running. Please start it manually with: spacetimedb-cli start"
        Write-Warning "Continuing with deployment attempt..."
    }
    
    # Deploy to local
    & $SpacetimeCli publish --server local $ModuleName
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Module deployed to local SpacetimeDB"
        Write-Host "🔗 Connection URL: ws://localhost:3000" -ForegroundColor Green
        Write-Host "🗄️  Database: $ModuleName" -ForegroundColor Green
    }
    else {
        Write-Error "Local deployment failed"
        exit 1
    }
    
}
elseif ($ServerType -eq "cloud") {
    Write-Info "Deploying to SpacetimeDB Cloud..."
    
    # Check if user is logged in (simplified check)
    & $SpacetimeCli list > $null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Please log in to SpacetimeDB Cloud:"
        & $SpacetimeCli login
    }
    
    # Deploy to cloud
    & $SpacetimeCli publish $ModuleName
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Module deployed to SpacetimeDB Cloud"
        Write-Host "🔗 Connection URL: wss://$ModuleName.spacetimedb.com" -ForegroundColor Green
        Write-Host "🗄️  Database: $ModuleName" -ForegroundColor Green
    }
    else {
        Write-Error "Cloud deployment failed"
        exit 1
    }
}

# Generate client configuration
Write-Info "Generating client configuration..."

$configFile = Join-Path $scriptDir "client_config.ps1"
if ($ServerType -eq "local") {
    @"
# Client configuration for local SpacetimeDB
`$env:SPACETIMEDB_URL='ws://localhost:3000'
`$env:SPACETIMEDB_DB='$ModuleName'
# Remove debug seed for live connection
Remove-Item env:SPACETIMEDB_DEBUG_SEED -ErrorAction SilentlyContinue
Write-Host "Client configured for local SpacetimeDB" -ForegroundColor Green
"@ | Out-File -FilePath $configFile -Encoding UTF8
}
else {
    @"
# Client configuration for SpacetimeDB Cloud
`$env:SPACETIMEDB_URL='wss://$ModuleName.spacetimedb.com'
`$env:SPACETIMEDB_DB='$ModuleName'
# Remove debug seed for live connection
Remove-Item env:SPACETIMEDB_DEBUG_SEED -ErrorAction SilentlyContinue
Write-Host "Client configured for SpacetimeDB Cloud" -ForegroundColor Green
"@ | Out-File -FilePath $configFile -Encoding UTF8
}

Write-Success "Configuration saved to $configFile"
Write-Warning "To configure your client, run: . $configFile"

# Final instructions
Write-Host ""
Write-Host "🎉 Deployment completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Warning "Next steps:"
Write-Host "1. Configure your client:"
Write-Host "   . $configFile"
Write-Host "2. Run the Godot client:"
Write-Host "   cd godot-client && godot"
Write-Host "3. Test the connection:"
if ($ServerType -eq "local") {
    Write-Host "   godot --headless --path godot-client --quit-after 10"
}
else {
    Write-Host "   `$env:SPACETIMEDB_URL='wss://$ModuleName.spacetimedb.com'; godot --headless --path godot-client --quit-after 10"
}
Write-Host ""
Write-Host "Happy gaming! 🎮" -ForegroundColor Green
