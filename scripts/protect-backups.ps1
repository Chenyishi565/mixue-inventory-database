$ErrorActionPreference = "Stop"

$Root = "D:\MixueBackups"
$Protected = Join-Path $Root "protected"
$SecretFile = Join-Path $Root "private\archive-password.dpapi"
$ZipExe = "C:\Program Files\7-Zip\7z.exe"
$Log = Join-Path $Root "protection.log"
$Password = $null

function Write-Log {
    param([string]$Message)
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $Message" |
        Out-File $Log -Append -Encoding utf8
}

try {
    $OneDriveRoot = (Get-ItemProperty "HKCU:\Software\Microsoft\OneDrive\Accounts\Business1").UserFolder

if (-not $OneDriveRoot -or -not (Test-Path $OneDriveRoot)) {
    throw "University OneDrive directory unavailable."
}

$Offsite = Join-Path $OneDriveRoot "Mixue_Encrypted_Backups"

    New-Item -ItemType Directory -Force $Protected | Out-Null
    New-Item -ItemType Directory -Force $Offsite | Out-Null

    if (-not (Test-Path $ZipExe)) {
        throw "7-Zip not installed."
    }

    $Secure = Get-Content $SecretFile | ConvertTo-SecureString
    $Credential = New-Object System.Management.Automation.PSCredential ("backup", $Secure)
    $Password = $Credential.GetNetworkCredential().Password

    $Files = Get-ChildItem $Root -Recurse -File -Filter "*.dump"

    foreach ($File in $Files) {
        $Hash = (Get-FileHash $File.FullName -Algorithm SHA256).Hash

        $Name = "$($File.BaseName)_$Hash.7z"
        $Archive = Join-Path $Protected $Name

        if (-not (Test-Path $Archive)) {
            $TempArchive = "$Archive.pending"

            try {
                & $ZipExe a -t7z -mhe=on "-p$Password" "$TempArchive" "$($File.FullName)" | Out-Null

                if ($LASTEXITCODE -ne 0) {
                    throw "Archive creation failed."
                }

                & $ZipExe t "-p$Password" "$TempArchive" | Out-Null

                if ($LASTEXITCODE -ne 0) {
                    throw "Archive validation failed."
                }

                Move-Item $TempArchive $Archive
            }
            finally {
                if (Test-Path $TempArchive) {
                    Remove-Item $TempArchive -Force
                }
            }
        }

        & $ZipExe t "-p$Password" "$Archive" | Out-Null

        if ($LASTEXITCODE -ne 0) {
            throw "Encrypted archive validation failed."
        }

        $LocalHash = (Get-FileHash $Archive -Algorithm SHA256).Hash
        $RemoteCopy = Join-Path $Offsite $Name

        if (-not (Test-Path $RemoteCopy)) {
            Copy-Item $Archive $RemoteCopy
        }

        $CopyHash = (Get-FileHash $RemoteCopy -Algorithm SHA256).Hash

        if ($LocalHash -ne $CopyHash) {
            throw "OneDrive folder copy checksum mismatch."
        }

        Write-Log "PASS: $Name | AES-256 archive tested | Copy SHA256 matched."
        Write-Host "PASS: $($File.Name)" -ForegroundColor Green
    }

    Write-Log "Protection workflow completed successfully."
    Write-Host "SUCCESS: All discovered backup files protected."
    Write-Host "Cloud synchronization must be verified separately."
    exit 0
}
catch {
    Write-Log "FAILED: $($_.Exception.Message)"
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
finally {
    $Password = $null
}
