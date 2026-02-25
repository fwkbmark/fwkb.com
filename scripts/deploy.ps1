# Deploy Hello World app to an existing EC2 instance.
# Usage: .\deploy.ps1 -Host "ec2-xx-xx-xx-xx.compute-1.amazonaws.com" -KeyPath "C:\Users\Mark\fwkbec2.pem"
param(
    [Parameter(Mandatory=$true)] [string] $Host,
    [Parameter(Mandatory=$true)] [string] $KeyPath,
    [string] $User = "ec2-user"
)

$ErrorActionPreference = "Stop"
$AppDir = Split-Path $PSScriptRoot -Parent

# Copy app files to EC2
$RemoteDir = "/var/www/hello-world"
scp -i $KeyPath -o StrictHostKeyChecking=no (Join-Path $AppDir "server.js"), (Join-Path $AppDir "package.json") "${User}@${Host}:${RemoteDir}/"
scp -i $KeyPath -o StrictHostKeyChecking=no -r (Join-Path $AppDir "public") "${User}@${Host}:${RemoteDir}/"

# Install deps and start app (simple run; for production use systemd or pm2)
$StartCmd = @"
cd $RemoteDir && npm install && (pkill -f 'node server.js' 2>/dev/null; nohup node server.js > server.log 2>&1 &)
"@
ssh -i $KeyPath -o StrictHostKeyChecking=no "${User}@${Host}" $StartCmd

Write-Host "Deployed. App should be at http://${Host}:3000"
