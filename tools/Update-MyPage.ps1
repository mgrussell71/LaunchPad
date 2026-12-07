<#
.SYNOPSIS
    Puts the repo's LaunchPad code into your own page locally, keeping your settings.

.DESCRIPTION
    Same thing the in-page "Update now" button does, but straight from this folder - handy for
    trying a change before you push it. Takes all code from LaunchPad.html and keeps ONLY the
    settings block (links, notes, events, pages...) from -Target. A dated backup of -Target is
    written next to it first.

    Close or reload the page afterwards (F5).

.EXAMPLE
    .\tools\Update-MyPage.ps1 -Target "$env:OneDrive\Persona Data\HomePage.html" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Target,
    [string]$Source = (Join-Path $PSScriptRoot '..\LaunchPad.html')
)
$ErrorActionPreference = 'Stop'
$open  = '<script type="application/json" id="hp-config">'
$close = '</script>'
$utf8  = New-Object System.Text.UTF8Encoding($false)

function Split-Page([string]$Text, [string]$Name) {
    $i = $Text.IndexOf($open)
    if ($i -lt 0) { throw "$Name has no hp-config settings block." }
    $start = $i + $open.Length
    $end = $Text.IndexOf($close, $start)
    if ($end -lt 0) { throw "$Name settings block is not closed." }
    [pscustomobject]@{ Before = $Text.Substring(0, $start); Config = $Text.Substring($start, $end - $start); After = $Text.Substring($end) }
}

$srcPath = (Resolve-Path $Source).Path
$tgtPath = (Resolve-Path $Target).Path
$srcText = [IO.File]::ReadAllText($srcPath, $utf8)
$tgtText = [IO.File]::ReadAllText($tgtPath, $utf8)
$src = Split-Page $srcText 'LaunchPad.html'
$tgt = Split-Page $tgtText 'Target'
$null = $tgt.Config | ConvertFrom-Json   # stop if your settings can't be read

$new = $src.Before + $tgt.Config + $src.After
# keep your page's own <title>
if ($tgtText -match '<title>([^<]*)</title>') { $t = $Matches[1]; $new = $new -replace '<title>[^<]*</title>', "<title>$t</title>" }

$backup = Join-Path (Split-Path $tgtPath) ("{0}-backup-{1}.html" -f [IO.Path]::GetFileNameWithoutExtension($tgtPath), (Get-Date -Format 'yyyy-MM-dd-HHmm'))
if ($PSCmdlet.ShouldProcess($tgtPath, "Replace code from $srcPath (backup: $backup)")) {
    [IO.File]::WriteAllText($backup, $tgtText, $utf8)
    [IO.File]::WriteAllText($tgtPath, $new, $utf8)
    Write-Host "Updated $tgtPath (backup saved as $backup). Press F5 in any open copy." -ForegroundColor Green
}
