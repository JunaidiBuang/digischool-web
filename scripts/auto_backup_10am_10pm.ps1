<#
.SYNOPSIS
    Skrip Auto-Backup Sehala Google Drive & GitHub (10:00 AM & 10:00 PM) untuk DigiSchool.my.
.DESCRIPTION
    1. Sandaran sehala (One-Way Mirror) dari folder projek laptop ke Google Drive (G:\My Drive\DigiSchool_Backup\digischool_web)
       menggunakan robocopy /MIR supaya sebarang perubahan/padaman di Google Drive TIDAK menjejaskan fail asal di laptop.
    2. Sandaran ke GitHub (git status -> git add -> git commit -> git push) apabila terdapat perubahan.
    3. Merekod log terperinci ke logs\auto_backup.log dan logs\last_status.txt supaya kegagalan tidak berlaku secara senyap.
.PARAMETER RegisterTasks
    Daftarkan dua tugas berjadual Windows Task Scheduler pada jam 10:00 AM dan 10:00 PM setiap hari.
#>
[CmdletBinding()]
param(
    [switch]$RegisterTasks,
    [string]$ProjectRoot = "",
    [string]$GDriveDest = "G:\My Drive\DigiSchool_Backup\digischool_web"
)

$ErrorActionPreference = "Stop"
$ScriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $PSScriptRoot
} else {
    Split-Path -Parent $MyInvocation.MyCommand.Path
}
if ([string]::IsNullOrWhiteSpace($ProjectRoot)) {
    $ProjectRoot = Split-Path -Parent $ScriptDir
}

$LogDir = Join-Path $ProjectRoot "logs"
$LogFile = Join-Path $LogDir "auto_backup.log"
$StatusFile = Join-Path $LogDir "last_status.txt"
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

function Write-BackupLog {
    param([string]$Message, [string]$Level = "INFO")
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$ts] [$Level] $Message"
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    Write-Output $line
}

if ($RegisterTasks) {
    $ScriptPath = Join-Path $ScriptDir "auto_backup_10am_10pm.ps1"
    $ArgLine = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`""
    $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $ArgLine -WorkingDirectory $ProjectRoot
    $Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

    $Trig10AM = New-ScheduledTaskTrigger -Daily -At "10:00"
    $Trig10PM = New-ScheduledTaskTrigger -Daily -At "22:00"

    try {
        Register-ScheduledTask -TaskName "DigiSchool_AutoBackup_10AM" -Action $Action -Trigger $Trig10AM -Settings $Settings -Description "DigiSchool Auto-Backup ke Google Drive & GitHub (10:00 AM)" -Force | Out-Null
        Register-ScheduledTask -TaskName "DigiSchool_AutoBackup_10PM" -Action $Action -Trigger $Trig10PM -Settings $Settings -Description "DigiSchool Auto-Backup ke Google Drive & GitHub (10:00 PM)" -Force | Out-Null
        Write-BackupLog "Berjaya mendaftar tugas Windows Task Scheduler: DigiSchool_AutoBackup_10AM & DigiSchool_AutoBackup_10PM." "OK"
        exit 0
    } catch {
        Write-BackupLog "Gagal mendaftar Windows Task Scheduler: $($_.Exception.Message)" "ERROR"
        exit 1
    }
}

function Invoke-Native {
    param(
        [string]$Exe,
        [string[]]$Arguments
    )
    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $raw = & $Exe @Arguments 2>&1
        $exit = $LASTEXITCODE
        $lines = @($raw | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) {
                $_.Exception.Message
            } else {
                "$_"
            }
        })
        return [pscustomobject]@{
            ExitCode = $exit
            Output   = (($lines -join " | ").Trim())
        }
    } finally {
        $ErrorActionPreference = $oldEap
    }
}

Write-BackupLog "=== MULA AUTO-BACKUP DIGISCHOOL ($ProjectRoot) ==="

$GDriveStatus = "FAIL"
$GDriveDetail = ""
$GitHubStatus = "FAIL"
$GitHubDetail = ""

# -------------------------------------------------------------------------
# 1. SANDARAN SEHALA KE GOOGLE DRIVE (SOURCE -> GDRIVE SAHAJA)
# -------------------------------------------------------------------------
try {
    $GDriveRoot = Split-Path -Parent (Split-Path -Parent $GDriveDest)
    if (-not (Test-Path "G:\My Drive")) {
        throw "Pemacu Google Drive (G:\My Drive) tidak ditemui. Pastikan Google Drive for Desktop sedang berjalan dan log masuk."
    }
    if (-not (Test-Path $GDriveDest)) {
        New-Item -ItemType Directory -Path $GDriveDest -Force | Out-Null
    }

    # /MIR = cerminan sehala dari $ProjectRoot ke $GDriveDest; /FFT = toleransi cap masa DriveFS
    $roboArgs = @(
        $ProjectRoot,
        $GDriveDest,
        "/MIR",
        "/FFT",
        "/R:2",
        "/W:3",
        "/NP",
        "/NFL",
        "/NDL",
        "/XD", ".git", "logs", ".vscode",
        "/XF", "*.tmp", "~$*"
    )
    $roboRes = Invoke-Native -Exe "robocopy" -Arguments $roboArgs
    $roboExit = $roboRes.ExitCode
    if ($roboExit -ge 8) {
        throw "Robocopy gagal dengan kod keluar $roboExit. Butiran: $($roboRes.Output)"
    }

    $GDriveStatus = "OK"
    $GDriveDetail = "Sandaran sehala ke '$GDriveDest' berjaya (robocopy exit=$roboExit)."
    Write-BackupLog $GDriveDetail "OK"
} catch {
    $GDriveStatus = "FAIL"
    $GDriveDetail = $_.Exception.Message
    Write-BackupLog "Google Drive GAGAL: $GDriveDetail" "ERROR"
}

# -------------------------------------------------------------------------
# 2. SANDARAN KE GITHUB (git status, add, commit, push)
# -------------------------------------------------------------------------
function Find-GitExe {
    $cmd = Get-Command git -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "C:\Program Files\Git\cmd\git.exe",
        "C:\Program Files (x86)\Git\cmd\git.exe",
        "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe",
        "$env:USERPROFILE\scoop\shims\git.exe"
    )
    return ($candidates | Where-Object { Test-Path $_ } | Select-Object -First 1)
}

try {
    $GitExe = Find-GitExe
    if (-not $GitExe) {
        throw "Perisian Git (git.exe) belum dipasang pada sistem. Jalankan: winget install --id Git.Git -e"
    }
    if (-not (Test-Path (Join-Path $ProjectRoot ".git"))) {
        throw "Folder projek belum mempunyai repositori Git (.git tiada). Jalankan 'git init' dan pautkan remote 'origin' GitHub."
    }

    Push-Location $ProjectRoot
    try {
        $env:GIT_TERMINAL_PROMPT = "0"
        $env:GCM_INTERACTIVE = "never"

        $remoteRes = Invoke-Native -Exe $GitExe -Arguments @("remote", "get-url", "origin")
        $remoteUrl = $remoteRes.Output
        if ($remoteRes.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($remoteUrl)) {
            throw "Remote 'origin' GitHub belum ditetapkan. Jalankan: git remote add origin https://github.com/<username>/digischool-web.git"
        }

        $branchRes = Invoke-Native -Exe $GitExe -Arguments @("rev-parse", "--abbrev-ref", "HEAD")
        $branch = $branchRes.Output
        if ($branchRes.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($branch) -or $branch -eq "HEAD") {
            $branch = "main"
        }

        $statusRes = Invoke-Native -Exe $GitExe -Arguments @("status", "--porcelain")
        if ($statusRes.ExitCode -ne 0) {
            throw "Arahan 'git status' gagal: $($statusRes.Output)"
        }

        if (-not [string]::IsNullOrWhiteSpace($statusRes.Output)) {
            $addRes = Invoke-Native -Exe $GitExe -Arguments @("add", "-A")
            if ($addRes.ExitCode -ne 0) { throw "Arahan 'git add -A' gagal: $($addRes.Output)" }

            $commitMsg = "Auto-backup " + (Get-Date -Format "yyyy-MM-dd HH:mm")
            $commitRes = Invoke-Native -Exe $GitExe -Arguments @("commit", "-m", $commitMsg)
            if ($commitRes.ExitCode -ne 0) {
                throw "Arahan 'git commit' gagal: $($commitRes.Output)"
            }

            $pushRes = Invoke-Native -Exe $GitExe -Arguments @("push", "-u", "origin", $branch)
            if ($pushRes.ExitCode -ne 0) {
                throw "Arahan 'git push origin $branch' gagal (semak kelayakan log masuk GitHub / sambungan internet): $($pushRes.Output)"
            }
            $GitHubStatus = "OK"
            $GitHubDetail = "Perubahan dikesan, commit & push ke '$remoteUrl' ($branch) berjaya."
            Write-BackupLog $GitHubDetail "OK"
        } else {
            # Semak jika upstream belum ditetapkan atau ada commit tempatan yang belum di-push
            $upRes = Invoke-Native -Exe $GitExe -Arguments @("rev-parse", "--abbrev-ref", "--symbolic-full-name", "@{u}")
            $needsPush = $false
            $unpushed = 0
            if ($upRes.ExitCode -ne 0) {
                $needsPush = $true
            } else {
                $revRes = Invoke-Native -Exe $GitExe -Arguments @("rev-list", "--count", "@{u}..HEAD")
                if ($revRes.ExitCode -eq 0 -and $revRes.Output -match '^\d+$') {
                    $unpushed = [int]$revRes.Output
                    if ($unpushed -gt 0) { $needsPush = $true }
                }
            }

            if ($needsPush) {
                $pushRes = Invoke-Native -Exe $GitExe -Arguments @("push", "-u", "origin", $branch)
                if ($pushRes.ExitCode -ne 0) {
                    throw "Arahan 'git push origin $branch' gagal: $($pushRes.Output)"
                }
                $GitHubStatus = "OK"
                $GitHubDetail = if ($unpushed -gt 0) {
                    "$unpushed commit tempatan berjaya di-push ke '$remoteUrl' ($branch)."
                } else {
                    "Commit tempatan berjaya di-push & dipautkan ke '$remoteUrl' ($branch)."
                }
            } else {
                $GitHubStatus = "OK"
                $GitHubDetail = "Tiada perubahan baharu pada repositori ($branch) — sudah selari dengan '$remoteUrl'."
            }
            Write-BackupLog $GitHubDetail "OK"
        }
    } finally {
        Pop-Location
    }
} catch {
    $GitHubStatus = "FAIL"
    $GitHubDetail = $_.Exception.Message
    Write-BackupLog "GitHub GAGAL: $GitHubDetail" "ERROR"
}

# -------------------------------------------------------------------------
# 3. REKOD STATUS TERKINI & PULANGKAN KOD KELUAR JELAS (ANTI-SILENT FAIL)
# -------------------------------------------------------------------------
$summary = @(
    "Kemaskini Terakhir: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
    "Google Drive: [$GDriveStatus] $GDriveDetail",
    "GitHub      : [$GitHubStatus] $GitHubDetail"
)
Set-Content -Path $StatusFile -Value $summary -Encoding UTF8

if ($GDriveStatus -ne "OK" -or $GitHubStatus -ne "OK") {
    Write-BackupLog "=== AUTO-BACKUP SELESAI DENGAN AMARAN/RALAT (GDrive=$GDriveStatus, GitHub=$GitHubStatus) ===" "WARN"
    exit 1
}

Write-BackupLog "=== AUTO-BACKUP SELESAI SEMPURNA (GDrive=OK, GitHub=OK) ===" "OK"
exit 0
