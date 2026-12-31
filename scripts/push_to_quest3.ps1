# push_to_quest3.ps1 - Push Beat Saber custom song folders directly to Quest 3 SongCore\CustomLevels via Windows MTP.
# Safely evacuates any existing folder of the same name via MoveHere to a local backup dir (no MTP overwrite dialog!)
# before creating a clean folder and checking every copied file's size.
# Every local song folder is checked before anything on the headset is touched. The backup is deleted only when
# every file of every song was verified and nothing was pruned; otherwise it is kept and its path is printed.
param(
    [Parameter(Mandatory=$true)]
    [hashtable]$Songs,  # @{ "FolderNameOnQuest" = "C:\local\path\to\song\dir" }
    [string[]]$PrunePrefixes = @()  # Optional folder prefixes (e.g. "Roxy") to move to the backup if NOT in $Songs.Keys
)

function Child($folder, $name) {
    @($folder.Items()) | Where-Object { $_.Name -eq $name } | Select-Object -First 1
}

$requiredFiles = @("Info.dat", "song.egg", "cover.jpg", "HardStandard.dat", "ExpertStandard.dat", "ExpertPlusStandard.dat")

# Check every local folder first, so a mistyped path can never cost you the map already on the headset
$problems = @()
foreach ($name in $Songs.Keys) {
    $dir = $Songs[$name]
    if (-not $dir -or -not (Test-Path -LiteralPath $dir -PathType Container)) { $problems += "'$name': folder not found: $dir"; continue }
    foreach ($fn in @("Info.dat", "song.egg")) {
        if (-not (Test-Path -LiteralPath (Join-Path $dir $fn) -PathType Leaf)) { $problems += "'$name': missing $fn in $dir" }
    }
    $levels = @($requiredFiles | Where-Object { $_ -like '*Standard.dat' -and (Test-Path -LiteralPath (Join-Path $dir $_) -PathType Leaf) })
    if ($levels.Count -eq 0) { $problems += "'$name': no difficulty files in $dir" }
}
if ($problems.Count -gt 0) {
    Write-Host "Nothing on the Quest was changed. Fix these first:"
    $problems | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
$allVerified = $true
$pruned = $false

$sh = New-Object -ComObject Shell.Application
$q = @($sh.Namespace(17).Items()) | Where-Object { $_.Name -match 'Quest' } | Select-Object -First 1
if (-not $q) { Write-Error "Quest 3 not found in Windows (check USB cable & allow file access)"; exit 1 }

$store = @($q.GetFolder.Items()) | Select-Object -First 1
if (-not $store) { Write-Error "Quest 3 Internal shared storage not visible"; exit 1 }

$modData = Child $store.GetFolder 'ModData'
$bs      = Child $modData.GetFolder 'com.beatgames.beatsaber'
$mods    = Child $bs.GetFolder 'Mods'
$sc      = Child $mods.GetFolder 'SongCore'
$cl      = Child $sc.GetFolder 'CustomLevels'
if (-not $cl) { Write-Error "Could not find ModData\com.beatgames.beatsaber\Mods\SongCore\CustomLevels"; exit 1 }

$evacDir = Join-Path $PSScriptRoot ("_quest_evac_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
New-Item -ItemType Directory -Force -Path $evacDir | Out-Null
$evacNS = $sh.NameSpace($evacDir)

# Optional stale-folder cleanup: evacuate any Quest 3 CustomLevels folder matching $PrunePrefixes that isn't in $Songs.Keys
if ($PrunePrefixes.Count -gt 0) {
    $keep = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($k in $Songs.Keys) { [void]$keep.Add($k) }
    $stale = @($cl.GetFolder.Items()) | Where-Object {
        $n = $_.Name
        $matchesPrefix = $false
        foreach ($p in $PrunePrefixes) { if ($n -like "$p*") { $matchesPrefix = $true; break } }
        $matchesPrefix -and (-not $keep.Contains($n))
    }
    foreach ($old in $stale) {
        $oldName = $old.Name
        Write-Host "=== Evacuating stale Quest folder: '$oldName' ==="
        $pruned = $true
        $evacNS.MoveHere($old, 16)
        for ($w = 0; $w -lt 20; $w++) {
            Start-Sleep -Milliseconds 500
            if (-not (Child $cl.GetFolder $oldName)) { break }
        }
        if (-not (Child $cl.GetFolder $oldName)) {
            Write-Host "  [MOVED TO BACKUP] $oldName"
        } else {
            Write-Warning "  [STILL PRESENT] $oldName (delete manually if needed)"
        }
    }
}

foreach ($songKey in $Songs.Keys) {
    $questFolderName = $songKey
    $localDir = $Songs[$songKey]
    Write-Host "`n=== Pushing '$questFolderName' from $localDir ==="
    $existingDir = Child $cl.GetFolder $questFolderName
    if ($existingDir) {
        Write-Host "  Evacuating old Quest folder via MoveHere (zero-prompt MTP replace)..."
        $evacNS.MoveHere($existingDir, 16)
        for ($w = 0; $w -lt 20; $w++) {
            Start-Sleep -Milliseconds 500
            if (-not (Child $cl.GetFolder $questFolderName)) { break }
        }
        if (Child $cl.GetFolder $questFolderName) {
            Write-Warning "  Old folder still present on Quest; will push to fresh folder name instead!"
            $questFolderName = $questFolderName + " [v2]"
        }
    }

    $cl.GetFolder.NewFolder($questFolderName)
    $dst = $null
    for ($w = 0; $w -lt 15 -and -not $dst; $w++) {
        Start-Sleep -Milliseconds 500
        $dst = Child $cl.GetFolder $questFolderName
    }
    if (-not $dst) {
        Write-Host "Your old Quest folders are safe in: $evacDir"
        Write-Error "Failed to create folder $questFolderName on Quest 3"
        exit 1
    }

    foreach ($fn in $requiredFiles) {
        $srcPath = Join-Path $localDir $fn
        if (-not (Test-Path -LiteralPath $srcPath)) { Write-Warning "Missing local file: $srcPath"; $allVerified = $false; continue }
        $fi = Get-Item -LiteralPath $srcPath
        $stem = [IO.Path]::GetFileNameWithoutExtension($fi.Name)
        $dst.GetFolder.CopyHere($fi.FullName, 16)
        $ok = $false
        for ($i = 0; $i -lt 30 -and -not $ok; $i++) {
            Start-Sleep -Milliseconds 500
            $on = @($dst.GetFolder.Items()) | Where-Object { $_.Name -eq $fi.Name -or $_.Name -eq $stem } | Select-Object -First 1
            if ($on -and [int64]$on.ExtendedProperty('Size') -eq $fi.Length) {
                $ok = $true
            }
        }
        if ($ok) {
            Write-Host "  [OK] $fn ($($fi.Length) bytes verified)"
        } else {
            Write-Warning "  [UNCONFIRMED] $fn (expected $($fi.Length) bytes)"
            $allVerified = $false
        }
    }
}
# Clear SongCore CachedSongData.json so Beat Saber always re-hashes updated maps & Info.dat on next launch!
$cacheFile = @($sc.GetFolder.Items()) | Where-Object { $_.Name -like 'CachedSongData*' } | Select-Object -First 1
if ($cacheFile) {
    Write-Host "`nClearing SongCore CachedSongData.json so Quest 3 reloads fresh audio & metadata..."
    $evacNS.MoveHere($cacheFile, 16)
    for ($w = 0; $w -lt 10; $w++) {
        Start-Sleep -Milliseconds 300
        if (-not (@($sc.GetFolder.Items()) | Where-Object { $_.Name -like 'CachedSongData*' })) { break }
    }
}
# Delete the backup only when it is certain that nobody needs it
if ($allVerified -and -not $pruned) {
    Remove-Item -LiteralPath $evacDir -Recurse -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "`nBackup of your old Quest folders kept in: $evacDir"
    Write-Host "Delete it yourself once the new maps play correctly."
}
if ($allVerified) {
    Write-Host "`nALL PUSHES COMPLETE! Total CustomLevels now:" (@($cl.GetFolder.Items()).Count)
} else {
    Write-Warning "PUSH FINISHED WITH PROBLEMS: some files are missing or unconfirmed (see above)."
}
Write-Host "NOTE: Fully Quit & relaunch Beat Saber on Quest 3 (Meta button -> Quit) if it was open/suspended!"
if (-not $allVerified) { exit 2 }
