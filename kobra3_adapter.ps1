<#
.SYNOPSIS
    G-code adapter for Anycubic Kobra 3 / Kobra 3 v2 (Klipper-based firmware).
    Marlin -> Klipper: M204 -> SET_VELOCITY_LIMIT, M900 -> SET_PRESSURE_ADVANCE.
    Comments out Marlin-only commands unknown to Klipper.
    Exit codes: 10 = fixed, 20 = nothing to change, 30 = error.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,
    [switch]$Backup
)

$ErrorActionPreference = 'Stop'

try {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Host ('File not found: {0}' -f $Path)
        Write-Host 'STATUS:ERROR'
        exit 30
    }
    $Path = (Resolve-Path -LiteralPath $Path).ProviderPath

    $text = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $hadTrailingNewline = $text.EndsWith("`n") -or $text.EndsWith("`r")
    $lines = $text -split "`r`n|`n|`r"
    if ($hadTrailingNewline -and $lines[-1] -eq '') {
        $lines = $lines[0..($lines.Count - 2)]
    }

    $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $out = New-Object System.Collections.Generic.List[string]
    $report = New-Object System.Collections.Generic.List[string]
    $lineNo = 0
    $nAccel = 0; $nPA = 0; $nOff = 0; $nCheck = 0

    $offRegex   = '^(M200|M201|M203|M205|M206|M851|M92|M301|M303|M500|M501|M502|M42|M155)(\s|$)'
    $checkRegex = '^(G29|M420)(\s|$)'

    foreach ($line in $lines) {
        $lineNo++
        $parts   = $line -split ';', 2
        $code    = $parts[0].Trim()
        $comment = if ($parts.Count -gt 1) { ' ;' + $parts[1] } else { '' }

        # M204 -> SET_VELOCITY_LIMIT ACCEL=
        if ($code -imatch '^M204(\s|$)') {
            $p = [regex]::Match($code, '(?i)P(-?\d+(?:\.\d+)?)')
            $s = [regex]::Match($code, '(?i)S(-?\d+(?:\.\d+)?)')
            $t = [regex]::Match($code, '(?i)T(-?\d+(?:\.\d+)?)')
            $val = $null
            if ($p.Success) { $val = $p.Groups[1].Value }
            elseif ($s.Success) { $val = $s.Groups[1].Value }
            elseif ($t.Success) { $val = $t.Groups[1].Value }
            if ($val) {
                $v = [double]::Parse($val, [System.Globalization.NumberStyles]::Float, $inv)
                $n = [math]::Round($v, [System.MidpointRounding]::ToEven).ToString('0', $inv)
                $tmp = 'SET_VELOCITY_LIMIT ACCEL=' + $n + $comment
                $nAccel++
                $report.Add(('[{0,6}] ACCEL: {1}' -f $lineNo, $line))
                $report.Add(('         ->     {0}' -f $tmp))
                $out.Add($tmp)
            } else {
                $report.Add(('[{0,6}] SKIP : no value: {1}' -f $lineNo, $line))
                $out.Add($line)
            }
            continue
        }

        # M900 -> SET_PRESSURE_ADVANCE ADVANCE=
        if ($code -imatch '^M900(\s|$)') {
            $k = [regex]::Match($code, '(?i)K(-?\d*\.?\d+)')
            if ($k.Success) {
                $tmp = 'SET_PRESSURE_ADVANCE ADVANCE=' + $k.Groups[1].Value + $comment
                $nPA++
                $report.Add(('[{0,6}] PA   : {1}' -f $lineNo, $line))
                $report.Add(('         ->     {0}' -f $tmp))
                $out.Add($tmp)
            } else {
                $report.Add(('[{0,6}] SKIP : no value: {1}' -f $lineNo, $line))
                $out.Add($line)
            }
            continue
        }

        # Bed mesh commands -> disabled, needs manual check
        if ($code -imatch $checkRegex) {
            $tmp = '; [Kobra3 adapter CHECK] disabled: ' + $line
            $nCheck++
            $report.Add(('[{0,6}] CHECK: {1}' -f $lineNo, $line))
            $report.Add(('         ->     {0}' -f $tmp))
            $out.Add($tmp)
            continue
        }

        # Other Marlin-only commands -> disabled
        if ($code -imatch $offRegex) {
            $tmp = '; [Kobra3 adapter] disabled: ' + $line
            $nOff++
            $report.Add(('[{0,6}] OFF  : {1}' -f $lineNo, $line))
            $report.Add(('         ->     {0}' -f $tmp))
            $out.Add($tmp)
            continue
        }

        $out.Add($line)
    }

    $changes = $nAccel + $nPA + $nOff + $nCheck

    if ($changes -gt 0) {
        if ($Backup) { Copy-Item -LiteralPath $Path -Destination ($Path + '.bak') -Force }
        $result = [string]::Join($nl, $out)
        if ($hadTrailingNewline) { $result += $nl }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Path, $result, $utf8NoBom)
    }

    Write-Host ''
    Write-Host ('File: {0}' -f $Path)
    Write-Host ('Lines total: {0}' -f $lineNo)
    if ($changes -gt 0) {
        Write-Host '--------------------------------------------------------------'
        foreach ($r in $report) { Write-Host $r }
        Write-Host '--------------------------------------------------------------'
        Write-Host ('DONE: accel = {0}, PA = {1}, disabled = {2}, CHECK = {3}' -f $nAccel, $nPA, $nOff, $nCheck)
        if ($nCheck -gt 0) {
            Write-Host 'WARNING: G29/M420 (bed mesh) disabled. Verify start gcode for Kobra 3!'
        }
        if ($Backup) { Write-Host ('Backup: {0}.bak' -f $Path) }
        Write-Host 'STATUS:FIXED'
        exit 10
    } else {
        Write-Host 'Nothing to change: no Marlin-only commands found.'
        Write-Host 'STATUS:SKIPPED'
        exit 20
    }
}
catch {
    Write-Host ('Error: {0}' -f $_)
    Write-Host 'STATUS:ERROR'
    exit 30
}