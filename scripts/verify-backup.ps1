param(
    [Parameter(Mandatory=$true)][string]$BackupFile,
    [Parameter(Mandatory=$true)][ValidatePattern('^[A-Fa-f0-9]{64}$')][string]$ExpectedSha256,
    [string]$Container = 'dba-postgres'
)
$ErrorActionPreference = 'Stop'
if (!(Test-Path -LiteralPath $BackupFile -PathType Leaf)) { throw 'Backup missing.' }
$file = Get-Item -LiteralPath $BackupFile
if ($file.Length -le 0) { throw 'Backup empty.' }
$actual = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
if ($actual -ne $ExpectedSha256) { throw 'SHA256 mismatch. Stop recovery.' }
$tmp = '/tmp/mixue_verify_' + [guid]::NewGuid().ToString('N') + '.dump'
try {
    docker cp $file.FullName "${Container}:$tmp"
    if ($LASTEXITCODE -ne 0) { throw 'Copy failed.' }
    docker exec $Container pg_restore -l $tmp | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Invalid archive listing.' }
    Write-Output "PASS: $($file.Name); $($file.Length) bytes; SHA256 $actual; archive listing valid."
} finally {
    docker exec $Container rm -f $tmp | Out-Null
}
