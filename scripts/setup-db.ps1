$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$bin='C:\Program Files\MySQL\MySQL Server 8.0\bin'
$datadir=Join-Path $root 'data\mysql'
if (!(Test-Path (Join-Path $datadir 'mysql'))) { throw 'MySQL data directory missing; initialize MySQL first.' }
$running=Get-NetTCPConnection -State Listen -LocalPort 3307 -ErrorAction SilentlyContinue
if (!$running) {
 Start-Process -FilePath (Join-Path $bin 'mysqld.exe') -ArgumentList @('--no-defaults','--port=3307','--bind-address=127.0.0.1','--basedir="C:\Program Files\MySQL\MySQL Server 8.0"',"--datadir=$datadir",'--mysqlx=OFF') -WindowStyle Hidden
 $ready=$false; for($i=0;$i -lt 40;$i++){Start-Sleep -Milliseconds 500; & (Join-Path $bin 'mysqladmin.exe') --host=127.0.0.1 --port=3307 -uroot ping 2>$null | Out-Null;if($LASTEXITCODE -eq 0){$ready=$true;break}}
 if(!$ready){throw 'MySQL did not start; inspect data/mysql/*.err'}
}
Get-Content (Join-Path $root 'backend\db\schema.sql') -Raw | & (Join-Path $bin 'mysql.exe') --host=127.0.0.1 --port=3307 -uroot
if($LASTEXITCODE -ne 0){throw 'Schema install failed'}
Get-Content (Join-Path $root 'backend\db\seed.sql') -Raw | & (Join-Path $bin 'mysql.exe') --host=127.0.0.1 --port=3307 -uroot
if($LASTEXITCODE -ne 0){throw 'Seed failed'}
Write-Host 'Database schema and demo data installed.'
