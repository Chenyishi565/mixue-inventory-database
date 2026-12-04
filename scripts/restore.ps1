param(
    [Parameter(Mandatory=$true)][string]$BackupFile,
    [Parameter(Mandatory=$true)][ValidatePattern('^[A-Fa-f0-9]{64}$')][string]$ExpectedSha256,
    [string]$Container = 'dba-postgres',
    [string]$ExpectedCountsFile = ''
)
$ErrorActionPreference = 'Stop'
# New unique test database only. Never accepts a production target.
$target = 'mixue_restore_test_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,6)
$tmp = '/tmp/' + $target + '.dump'
$workflow = [Diagnostics.Stopwatch]::StartNew()
& "$PSScriptRoot\verify-backup.ps1" -BackupFile $BackupFile -ExpectedSha256 $ExpectedSha256 -Container $Container
try {
    docker cp (Get-Item -LiteralPath $BackupFile).FullName "${Container}:$tmp"
    if ($LASTEXITCODE -ne 0) { throw 'Copy failed.' }
    docker exec $Container createdb -U postgres $target
    if ($LASTEXITCODE -ne 0) { throw 'New test database creation failed.' }
    $timer = [Diagnostics.Stopwatch]::StartNew()
    docker exec $Container pg_restore -U postgres -d $target --no-owner --no-acl --exit-on-error --single-transaction $tmp
    $rc = $LASTEXITCODE
    $timer.Stop()
    if ($rc -ne 0) { throw "Restore failed ($rc). Keep target for inspection." }
    $sql = "SELECT 'products',count(*) FROM products UNION ALL SELECT 'inventory',count(*) FROM inventory UNION ALL SELECT 'app_users',count(*) FROM app_users UNION ALL SELECT 'inventory_transactions',count(*) FROM inventory_transactions UNION ALL SELECT 'inventory_audit',count(*) FROM inventory_audit UNION ALL SELECT 'low_stock_items',count(*) FROM low_stock_items ORDER BY 1;"
    $counts = @(docker exec $Container psql -X -U postgres -d $target -v ON_ERROR_STOP=1 -At -c $sql)
    if ($LASTEXITCODE -ne 0) { throw 'Count query failed.' }
    $counts | Write-Output
    if ($ExpectedCountsFile) {
        $expected = @(Get-Content -LiteralPath $ExpectedCountsFile | Where-Object { $_.Trim() })
        if (Compare-Object ($expected | Sort-Object) ($counts | Sort-Object)) { throw 'Snapshot count mismatch.' }
        Write-Output 'Snapshot counts match.'
    } else { Write-Warning 'No snapshot count baseline supplied; count match not verified.' }
    docker exec $Container psql -X -U postgres -d $target -v ON_ERROR_STOP=1 -c "SELECT to_regprocedure('public.record_sale(bigint,integer)') IS NOT NULL AS procedure_exists, EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='trg_inventory_audit' AND tgrelid='public.inventory'::regclass AND NOT tgisinternal) AS trigger_exists;"
    if ($LASTEXITCODE -ne 0) { throw 'Logic inspection failed.' }
    $workflow.Stop()
    Write-Output "Test database: $target; restore exit: $rc; restore seconds: $($timer.Elapsed.TotalSeconds); workflow seconds: $($workflow.Elapsed.TotalSeconds)"
    Write-Output 'Inspect logic result, keys, data content and permissions before approval. No original database was overwritten.'
} finally {
    docker exec $Container rm -f $tmp | Out-Null
}
