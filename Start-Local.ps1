# Restart this workstation's isolated development stack without changing system paths.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$runtime = Join-Path $env:LOCALAPPDATA 'CommitteesMS-local'
$pg = Join-Path $env:ProgramFiles 'PostgreSQL\17\bin'
$java = (Get-ChildItem "$runtime\jdk-25*\bin\java.exe" | Select-Object -First 1).FullName
$node = "$runtime\node_modules\node\bin\node.exe"
foreach ($path in @($java, $node, "$runtime\dbpass", "$runtime\data\PG_VERSION", 'target\committee-api.jar', 'committee-management\node_modules\@angular\cli\bin\ng.js')) {
    if (!$path -or !(Test-Path -LiteralPath $path)) { throw "Missing local dependency $path. See README.md." }
}
& "$pg\pg_ctl.exe" -D "$runtime\data" status
if ($LASTEXITCODE -eq 3) {
    & "$pg\pg_ctl.exe" -D "$runtime\data" -l "$runtime\pg.log" -o "-p 55432 -h 127.0.0.1" start
}
if ($LASTEXITCODE) { throw 'Local PostgreSQL unavailable' }
function Wait-LocalService([string]$url, [int]$attempts) {
    for ($i = 0; $i -lt $attempts; $i++) {
        try {
            if ((Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 3).StatusCode -eq 200) { return $true }
        } catch { Start-Sleep -Seconds 1 }
    }
    return $false
}
if (!(Wait-LocalService 'http://localhost:8080/health' 1)) {
    Copy-Item 'target\committee-api.jar' "$runtime\committee-api.jar"
    $env:DB_URL='jdbc:postgresql://127.0.0.1:55432/committees_db'
    $env:DB_USERNAME='postgres'
    $env:DB_PASSWORD=Get-Content "$runtime\dbpass"
    $env:JWT_SECRET=[guid]::NewGuid().ToString('N')+[guid]::NewGuid().ToString('N')
    $env:FRONTEND_URL='http://localhost:4300'
    $env:SPRING_JPA_HIBERNATE_DDL_AUTO='validate'
    Start-Process -WindowStyle Hidden -FilePath $java -ArgumentList ('-jar "' + $runtime + '\committee-api.jar" --server.address=127.0.0.1 --server.port=8080') -RedirectStandardOutput "$runtime\api.log" -RedirectStandardError "$runtime\apierr.log"
    Remove-Item Env:DB_PASSWORD, Env:JWT_SECRET
}
if (!(Wait-LocalService 'http://localhost:8080/ready' 90)) { throw "Check $runtime\api.log" }
if (!(Wait-LocalService 'http://localhost:4300/' 1)) {
    $env:NG_CLI_ANALYTICS='false'
    Start-Process -WindowStyle Hidden -FilePath $node -WorkingDirectory "$PSScriptRoot\committee-management" -ArgumentList 'node_modules/@angular/cli/bin/ng.js serve --port 4300 --host localhost' -RedirectStandardOutput "$runtime\web.log" -RedirectStandardError "$runtime\weberr.log"
}
if (!(Wait-LocalService 'http://localhost:4300/' 120)) { throw "Check $runtime\weberr.log" }
Write-Host 'App http://localhost:4300/   Backend http://localhost:8080/status.html'
