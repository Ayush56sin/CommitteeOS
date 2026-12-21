# Requires PostgreSQL 17 client tools and PGHOST, PGPORT, PGUSER, PGPASSWORD.
param(
    [Parameter(Mandatory)][string]$SourceDatabase,
    [Parameter(Mandatory)][string]$BackupDirectory
)
$ErrorActionPreference = 'Stop'
if ($SourceDatabase -notmatch '^[a-zA-Z_][a-zA-Z0-9_]*$') { throw 'Provide a database name' }
if (!$env:PGHOST -or !$env:PGPORT -or !$env:PGUSER) { throw 'Set PostgreSQL connection variables' }
$id = [guid]::NewGuid().ToString('N')
$target = "committee_restore_$id"
$archive = Join-Path (Resolve-Path -LiteralPath $BackupDirectory).Path "$SourceDatabase-$id.dump"
& pg_dump --no-password -Fc -f $archive -d $SourceDatabase
if ($LASTEXITCODE) { throw 'Backup failed' }
& createdb --no-password $target
if ($LASTEXITCODE) { throw 'Could not create isolated restore database' }
& pg_restore --no-password --single-transaction --no-owner --no-privileges -d $target $archive
if ($LASTEXITCODE) { throw "Restore failed in $target" }
$query = "select count(*) from roles where role_name in ('ADMIN','STUDENT','FACULTY'); select count(*) from event_registrations; select count(*) from users;"
$checks = & psql -X --no-password -At -v ON_ERROR_STOP=1 -d $target -c $query
if ($LASTEXITCODE -or $checks[0] -ne '3') { throw "Restored schema or role checks failed in $target" }
Write-Output "Restore verified in $target"
Write-Output "Archive $archive"
Write-Output 'The restored database and backup are retained. Protect both under the same retention policy as the source.'
