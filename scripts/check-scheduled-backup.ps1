$ErrorActionPreference = 'Stop'
$task = 'Mixue PostgreSQL Daily Backup'
Get-ScheduledTask -TaskName $task | Select-Object TaskName,State
Get-ScheduledTaskInfo -TaskName $task | Format-List LastRunTime,LastTaskResult,NextRunTime,NumberOfMissedRuns
Get-Content 'D:\MixueBackups\backup.log' -Tail 20
Get-ChildItem 'D:\MixueBackups' -File -Filter 'mixue_backup_*.dump' | Sort-Object LastWriteTime -Descending | Select-Object -First 5 Name,Length,LastWriteTime
Write-Output 'Check that the scheduled 02:00 run has a matching SUCCESS log and new backup. Exit code alone is insufficient.'
