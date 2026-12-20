@echo off
setlocal
title Apply Macquish Tweaks
set "MQ_SELF=%~f0"
set "MQ_DIR=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t = [System.IO.File]::ReadAllText($env:MQ_SELF, [System.Text.Encoding]::UTF8); $m = '#__MACQUISH_PS1__'; $i = $t.IndexOf($m + [char]13 + [char]10); if ($i -lt 0) { $i = $t.IndexOf($m + [char]10) }; if ($i -lt 0) { throw 'Script body marker missing' }; Invoke-Expression $t.Substring($i)"
set "RC=%ERRORLEVEL%"
echo.
if "%MQ_NO_PAUSE%"=="" pause
exit /b %RC%
#__MACQUISH_PS1__
$ErrorActionPreference = 'Stop'
$dryRun = ($env:MQ_DRYRUN -eq '1')
$tag = Get-Date -Format 'yyyyMMdd-HHmmss'

Write-Host "=== Macquish One-Click Tweaks ===" -ForegroundColor Cyan
if ($dryRun) { Write-Host "[DRY RUN] No files or system settings will be modified." -ForegroundColor Yellow }

$cfgDir     = Join-Path $env:APPDATA 'Macqs'
$ajPath     = Join-Path $cfgDir 'ajustes.txt'
$exPath     = Join-Path $cfgDir 'janelas-excluidas.txt'
$winBackup  = Join-Path $cfgDir 'windows-visual-backup.json'
$wacosDir   = Join-Path $env:APPDATA 'Shell'
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\Macquish'
$scriptDir  = ($env:MQ_DIR).TrimEnd('\')

if (-not $dryRun) {
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
}

# --- 1. Merge ajustes.txt (UTF-8 BOM, LF endings, sorted keys, mutex Local\Macqs_Ajustes_Lock) ---
$settings = [ordered]@{
    # Appearance & Tahoe Liquid Glass
    'liquid_glass'             = '1'
    'golden_gate'              = '0'
    'leopard'                  = '0'
    'liquid_estilo'            = 'nitido'
    'liquid_refracao'          = '0.85'
    'vidro_tinta'              = '0.36'
    'vidro_contorno'           = '135'
    'vidro_real'               = '1'
    'vidro_gpu'                = '1'
    'vidro_economia'           = '1'
    'barra_vidro'              = '1'
    'menu_vidro'               = '1'
    'reduzir_transparencia'    = '0'
    'tema'                     = 'escuro'
    'destaque'                 = 'azul'
    'tingir_janelas'           = '1'
    'idioma'                   = 'en'
    'mesa_icones'              = '0'
    'bloqueio_estilo'          = 'serifa'

    # MacBook display corners
    'cantos_tela'              = '1'
    'cantos_tela_raio'         = '12'

    # Dynamic Island / Notch
    'ilha'                     = '1'
    'ilha_estilo'              = 'notch'
    'ilha_escala'              = '95'
    'ilha_tamanho'             = 'normal'
    'ilha_vidro'               = '1'
    'ilha_contorno'            = '0'
    'ilha_passar'              = '1'
    'ilha_notificacoes'        = '1'
    'ilha_volume'              = '1'
    'ilha_copiado'             = '1'
    'ilha_claude'              = '1'
    'ilha_mascote'             = '1'
    'ilha_mascote_tipo'        = 'feijao'
    'ilha_mascote_cor'         = 'destaque'
    'ilha_mascote_olhos'       = 'redondos'
    'ilha_mascote_acessorio'   = 'broto'

    # Siri (local Codex CLI, no API key required)
    'barra_siri'               = '1'
    'ilha_ia'                  = '1'
    'ilha_ia_voz'              = '1'
    'ilha_ia_motor'            = 'windows'
    'siri_provedor'            = '11'
    'siri_modelo'              = 'gpt-6-luna'
    'siri_sons'                = '1'

    # macOS traffic lights on standard + custom-titlebar apps
    'janelas_mac'              = '1'
    'barra_mac_propria'        = '1'
    'semaforos_direita'        = '0'

    # Dock feel & smart auto-hide
    'tamanho'                  = '51'
    'ampliacao'                = '1'
    'ampliacao_tamanho'        = '74'
    'dock_fisica'              = '1'
    'dock_minimizar_no_icone'  = '1'
    'ocultar'                  = 'inteligente'
    'animar_abertura'          = '1'
    'genio'                    = '1'

    # Menu bar polish & fix empty top strip on maximize
    'barra_seta'               = '1'
    'barra_bateria_estilo'     = 'interno'
    'barra_clima'              = '1'
    'barra_ocultar'            = '0'
    'barra_ocultar_maximizada' = '0'
}

$createdNew = $false
$mutex = New-Object System.Threading.Mutex($false, 'Local\Macqs_Ajustes_Lock', [ref]$createdNew)
$locked = $false
try {
    $locked = $mutex.WaitOne(2000)
    if (-not $locked) { throw 'Could not acquire Local\Macqs_Ajustes_Lock' }

    $map = New-Object 'System.Collections.Generic.SortedDictionary[string,string]' ([System.StringComparer]::Ordinal)
    if (Test-Path $ajPath) {
        if (-not $dryRun) {
            Copy-Item -Path $ajPath -Destination "$ajPath.$tag.bak" -Force
        }
        $raw = [System.IO.File]::ReadAllText($ajPath, (New-Object System.Text.UTF8Encoding($false)))
        if ($raw.Length -gt 0 -and [int]$raw[0] -eq 0xFEFF) { $raw = $raw.Substring(1) }
        foreach ($line in ($raw -split "`r?`n")) {
            if ($line -eq '' -or $line.StartsWith('#')) { continue }
            $idx = $line.IndexOf('=')
            if ($idx -le 0) { continue }
            $map[$line.Substring(0, $idx)] = $line.Substring($idx + 1)
        }
    }

    foreach ($k in $settings.Keys) {
        $map[$k] = $settings[$k]
    }

    if (-not $dryRun) {
        $sb = New-Object System.Text.StringBuilder
        foreach ($kv in $map.GetEnumerator()) {
            [void]$sb.Append($kv.Key).Append('=').Append($kv.Value).Append("`n")
        }
        $tmp = "$ajPath.tmp"
        [System.IO.File]::WriteAllText($tmp, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
        Move-Item -Path $tmp -Destination $ajPath -Force
    }
    Write-Host "[OK] Merged $($settings.Count) keys into $ajPath ($($map.Count) total keys)." -ForegroundColor Green
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}

# --- 2. Copy optional clima.txt / siri-instrucoes.txt from WacOS if missing ---
foreach ($extra in @('clima.txt', 'siri-instrucoes.txt')) {
    $src = Join-Path $wacosDir $extra
    $dst = Join-Path $cfgDir $extra
    if ((Test-Path $src) -and -not (Test-Path $dst)) {
        if (-not $dryRun) { Copy-Item -Path $src -Destination $dst -Force }
        Write-Host "[OK] Copied $extra to $cfgDir." -ForegroundColor Green
    }
}

# --- 3. Merge janelas-excluidas.txt (stop titlebar hook spam on helpers/wallpaper/crash tools) ---
$exclusions = @(
    'litewallpaper.runtime.exe',
    'litewallpaper.exe',
    'werfault.exe',
    'updater.exe',
    'geminiapplauncher.exe',
    'msedgewebview2.exe',
    'runtimebroker.exe',
    'mobsync.exe',
    'mspcmanager.exe'
)
$existingLines = New-Object 'System.Collections.Generic.List[string]'
$seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
if (Test-Path $exPath) {
    if (-not $dryRun) {
        Copy-Item -Path $exPath -Destination "$exPath.$tag.bak" -Force
    }
    foreach ($l in (Get-Content $exPath -Encoding UTF8)) {
        $t = $l.TrimStart([char]0xFEFF).TrimEnd()
        if ($t -ne '') {
            $existingLines.Add($t)
            if (-not $t.StartsWith('#')) { [void]$seen.Add($t) }
        }
    }
} else {
    $existingLines.Add('# One program per line (.exe name or path substring). Never receives Mac title bars.')
}
$addedEx = 0
foreach ($ex in $exclusions) {
    if ($seen.Add($ex)) {
        $existingLines.Add($ex)
        $addedEx++
    }
}
if (-not $dryRun) {
    $exBody = ($existingLines -join "`n") + "`n"
    [System.IO.File]::WriteAllText($exPath, $exBody, (New-Object System.Text.UTF8Encoding($false)))
}
Write-Host "[OK] Updated $exPath (+$addedEx new exclusions)." -ForegroundColor Green

# --- 4. Windows polish (Apple blue #007AFF, snappier menu delay) + 4K Sequoia Forest wallpaper ---
$dwmKey = 'HKCU:\Software\Microsoft\Windows\DWM'
$deskKey = 'HKCU:\Control Panel\Desktop'
$wpCandidates = @(
    (Join-Path $installDir 'icones\bloqueio\sequoia-floresta.jpg'),
    (Join-Path $scriptDir  'icones\bloqueio\sequoia-floresta.jpg')
)
$wpPath = $wpCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $dryRun) {
    if (-not (Test-Path $winBackup)) {
        $dwm = Get-ItemProperty $dwmKey -ErrorAction SilentlyContinue
        $desk = Get-ItemProperty $deskKey -ErrorAction SilentlyContinue
        [ordered]@{
            Wallpaper             = $desk.WallPaper
            WallpaperStyle        = $desk.WallpaperStyle
            MenuShowDelay         = $desk.MenuShowDelay
            DWM_AccentColor       = if ($null -ne $dwm.AccentColor) { '0x{0:X8}' -f ([uint32]$dwm.AccentColor) } else { $null }
            DWM_ColorizationColor = if ($null -ne $dwm.ColorizationColor) { '0x{0:X8}' -f ([uint32]$dwm.ColorizationColor) } else { $null }
        } | ConvertTo-Json | Set-Content -Path $winBackup -Encoding UTF8
    }
    Set-ItemProperty -Path $dwmKey -Name 'AccentColor' -Value ([int]0xFFFF7A00) -Type DWord
    Set-ItemProperty -Path $dwmKey -Name 'ColorizationColor' -Value ([int]0xC4007AFF) -Type DWord
    Set-ItemProperty -Path $deskKey -Name 'MenuShowDelay' -Value '120' -Type String
    Set-ItemProperty -Path $deskKey -Name 'WallpaperStyle' -Value '10' -Type String
    Set-ItemProperty -Path $deskKey -Name 'TileWallpaper' -Value '0' -Type String
}
Write-Host "[OK] Windows accent set to #007AFF and MenuShowDelay=120 ms." -ForegroundColor Green

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class MacqsTweakNative {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, string pvParam, uint fWinIni);
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, ref RECT pvParam, uint fWinIni);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern int GetSystemMetrics(int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindowW(string lpClassName, string lpWindowName);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern uint RegisterWindowMessageW(string lpString);
    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool PostMessageW(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
}
"@

if ($wpPath) {
    if (-not $dryRun) {
        $null = [MacqsTweakNative]::SystemParametersInfoW(0x0014, 0, $wpPath, 0x03)
    }
    Write-Host "[OK] Wallpaper set to $wpPath" -ForegroundColor Green
} else {
    Write-Host "[SKIP] sequoia-floresta.jpg not found." -ForegroundColor Yellow
}

# --- 5. High Performance (Cool) power plan (idempotent, leaves Balanced untouched) ---
$planName = 'High Performance (Cool)'
$subProc  = '54533251-82be-4824-96c1-47b60b740d00'
$subPci   = '501a4d13-42af-4429-9fd1-a8218c268e20'
$listText = (powercfg /list) -join "`n"
$planGuid = $null
foreach ($line in ($listText -split "`r?`n")) {
    if ($line -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}).*\(High Performance \(Cool\)\)') {
        $planGuid = $Matches[1]
        break
    }
}
if (-not $dryRun) {
    if (-not $planGuid) {
        $dupOut = (powercfg /duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c) -join ' '
        if ($dupOut -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
            $planGuid = $Matches[1]
            powercfg /changename $planGuid $planName 'High performance responsiveness with lower idle heat and Efficient boost tuning' | Out-Null
        }
    }
    if ($planGuid) {
        powercfg /setacvalueindex $planGuid $subProc 893dee8e-2bef-41e0-89c6-b55d0929964c 5   | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc 893dee8e-2bef-41e0-89c6-b55d0929964c 5   | Out-Null
        powercfg /setacvalueindex $planGuid $subProc bc5038f7-23e0-4960-96da-33abaf5935ec 100 | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc bc5038f7-23e0-4960-96da-33abaf5935ec 100 | Out-Null
        powercfg /setacvalueindex $planGuid $subProc 94d3a615-a899-4ac5-ae2b-e4d8f634367f 1   | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc 94d3a615-a899-4ac5-ae2b-e4d8f634367f 0   | Out-Null
        powercfg /setacvalueindex $planGuid $subProc be337238-0d82-4146-a960-4f3749d470c7 4   | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc be337238-0d82-4146-a960-4f3749d470c7 3   | Out-Null
        powercfg /setacvalueindex $planGuid $subProc 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 20  | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 45  | Out-Null
        powercfg /setacvalueindex $planGuid $subProc 465e1f50-b610-473a-ab58-00d1077dc418 0   | Out-Null
        powercfg /setdcvalueindex $planGuid $subProc 465e1f50-b610-473a-ab58-00d1077dc418 0   | Out-Null
        powercfg /setacvalueindex $planGuid $subPci  ee12f906-d277-404b-b6da-e5fa1a576df5 0   | Out-Null
        powercfg /setdcvalueindex $planGuid $subPci  ee12f906-d277-404b-b6da-e5fa1a576df5 2   | Out-Null
        powercfg /setactive $planGuid | Out-Null
        Write-Host "[OK] Activated power plan '$planName' ($planGuid)." -ForegroundColor Green
    } else {
        Write-Host "[WARN] Could not create or locate '$planName'." -ForegroundColor Yellow
    }
} else {
    Write-Host "[DRY] Would ensure/activate '$planName' (existing GUID: $planGuid)." -ForegroundColor Yellow
}

# --- 6. Live reload MacqsShell if running + fix stale bottom work area clamp ---
$hwnd = [MacqsTweakNative]::FindWindowW('Macq_Mensagens', $null)
if ($hwnd -ne [IntPtr]::Zero) {
    if (-not $dryRun) {
        $msgEx = [MacqsTweakNative]::RegisterWindowMessageW('ShellJanelasExcluidas')
        $msgAj = [MacqsTweakNative]::RegisterWindowMessageW('ShellAjustesMudaram')
        if ($msgEx -ne 0) { $null = [MacqsTweakNative]::PostMessageW($hwnd, $msgEx, [IntPtr]::Zero, [IntPtr]::Zero) }
        if ($msgAj -ne 0) { $null = [MacqsTweakNative]::PostMessageW($hwnd, $msgAj, [IntPtr]::Zero, [IntPtr]::Zero) }
        Start-Sleep -Milliseconds 1200

        # Reclaim bottom screen height (fixes build-71 stale work-area clamp)
        $null = [MacqsTweakNative]::SetProcessDPIAware()
        $sw = [MacqsTweakNative]::GetSystemMetrics(0)
        $sh = [MacqsTweakNative]::GetSystemMetrics(1)
        $cur = New-Object MacqsTweakNative+RECT
        $null = [MacqsTweakNative]::SystemParametersInfoW(0x0030, 0, [ref]$cur, 0)
        if ($cur.Bottom -lt $sh) {
            $want = New-Object MacqsTweakNative+RECT
            $want.Left = 0
            $want.Top = if ($cur.Top -gt 0 -and $cur.Top -le 64) { $cur.Top } else { 38 }
            $want.Right = $sw
            $want.Bottom = $sh
            $null = [MacqsTweakNative]::SystemParametersInfoW(0x002F, 0, [ref]$want, 0)
            Write-Host "[OK] Expanded working area to 0,$($want.Top)-$sw,$sh (was bottom=$($cur.Bottom))." -ForegroundColor Green
        }
    }
    Write-Host "[OK] Live-reloaded running MacqsShell (hwnd=$hwnd)." -ForegroundColor Green
    Write-Host "     Tip: un-maximize/re-maximize already-open windows, or restart Macquish once if ocultar=inteligente didn't release Dock space." -ForegroundColor Gray
} else {
    Write-Host "[INFO] MacqsShell is not currently running (settings are saved for its next launch)." -ForegroundColor Cyan
    Write-Host "       Note: After starting Macquish, you can double-click this script once more to fix any stale bottom work-area gap." -ForegroundColor Gray
}

Write-Host ""
Write-Host "Done! Backups were saved with .bak next to modified files in $cfgDir." -ForegroundColor Green
