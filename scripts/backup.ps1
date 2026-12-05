
# ==========================================
# Mixue PostgreSQL Automatic Backup Script
# Database: school_db
# Container: dba-postgres
# Backup folder: D:\MixueBackups
# ==========================================

$ErrorActionPreference = "Stop"

$backupFolder = "D:\MixueBackups"
$logFile = Join-Path $backupFolder "backup.log"
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

$backupFile = "mixue_backup_$timestamp.dump"
$destinationPath = Join-Path $backupFolder $backupFile
$containerPath = "/tmp/mixue_backup_$timestamp.dump"

function Write-Log {
    param([string]$Message)

    $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$time - $Message" | Out-File -FilePath $logFile -Append -Encoding utf8
}

try {
    Write-Log "Starting backup of school_db."

    if (-not (Test-Path $backupFolder)) {
        New-Item -ItemType Directory -Force -Path $backupFolder | Out-Null
    }

    # Step 1: Check Docker container
    docker inspect dba-postgres | Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw "Docker container dba-postgres is unavailable."
    }

    # Step 2: Create PostgreSQL custom-format backup
    docker exec dba-postgres pg_dump `
        -U postgres `
        -d school_db `
        -F c `
        -f $containerPath

    if ($LASTEXITCODE -ne 0) {
        throw "pg_dump failed."
    }

    # Step 3: Copy backup to Windows
    docker cp "dba-postgres:$containerPath" $destinationPath

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to copy backup to Windows."
    }

    # Step 4: Verify file size
    if (-not (Test-Path $destinationPath)) {
        throw "Backup file was not created."
    }

    $file = Get-Item $destinationPath

    if ($file.Length -le 0) {
        throw "Backup file is empty."
    }

    # Step 5: Verify PostgreSQL archive
    docker exec dba-postgres pg_restore -l $containerPath | Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw "Backup archive validation failed."
    }

    # Step 6: Compare SHA256 hashes
    $sourceHash = (docker exec dba-postgres sha256sum $containerPath).Split(' ')[0].ToUpper()

    if ($LASTEXITCODE -ne 0) {
        throw "Cannot calculate source SHA256."
    }

    $destHash = (Get-FileHash $destinationPath -Algorithm SHA256).Hash

    if ($sourceHash -ne $destHash) {
        throw "SHA256 integrity check failed."
    }

    Write-Log "SUCCESS: $backupFile | Size: $($file.Length) bytes | SHA256 verified."

    # Step 7: Remove temporary container backup
    docker exec dba-postgres rm -f $containerPath

    if ($LASTEXITCODE -ne 0) {
        Write-Log "WARNING: Temporary backup file could not be removed."
    }
# Encrypt backups and copy protected archives to offsite storage
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\MixueBackups\protect-backups.ps1"

if ($LASTEXITCODE -ne 0) {
    throw "Backup encryption or offsite copy failed."
}

Write-Log "SUCCESS: Backup encryption and offsite folder copy completed."
    # Step 8: Keep backups for 30 days
    $cutoffDate = (Get-Date).AddDays(-30)

    Get-ChildItem -Path $backupFolder -Filter "mixue_backup_*.dump" -File |
        Where-Object { $_.LastWriteTime -lt $cutoffDate } |
        Remove-Item -Force

    Write-Log "Backup process completed successfully."

    Write-Host "SUCCESS: Backup completed!" -ForegroundColor Green
    Write-Host "File: $destinationPath"
    Write-Host "Size: $($file.Length) bytes"
}
catch {
    Write-Log "FAILED: $($_.Exception.Message)"

    Write-Host "BACKUP FAILED: $($_.Exception.Message)" -ForegroundColor Red

    # Clean up temporary file if possible
    docker exec dba-postgres rm -f $containerPath 2>$null

    exit 1
}

