<#
.SYNOPSIS
    Links Windows Neovim and Vim configuration paths to this Dotfiles repository.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = $PSScriptRoot

function Ensure-Junction {
    param(
        [Parameter(Mandatory = $true)]
        [string]$LinkPath,
        [Parameter(Mandatory = $true)]
        [string]$TargetPath
    )

    if (-not (Test-Path -LiteralPath $TargetPath)) {
        throw "Target path does not exist: $TargetPath"
    }

    $resolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path
    $parentDir = Split-Path -Path $LinkPath -Parent
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    if (Test-Path -LiteralPath $LinkPath) {
        $existing = Get-Item -LiteralPath $LinkPath -Force
        $currentTarget = $null
        if ($existing.LinkType -eq 'Junction' -and $existing.Target) {
            $currentTarget = ($existing.Target | Select-Object -First 1)
        }

        if ($currentTarget -and ($currentTarget.TrimEnd('\') -ieq $resolvedTarget.TrimEnd('\'))) {
            Write-Host "Already linked: $LinkPath -> $resolvedTarget"
            return
        }

        if ($existing.LinkType -eq 'Junction') {
            $existing.Delete()
        } else {
            $backupPath = "$LinkPath.bak"
            if (Test-Path -LiteralPath $backupPath) {
                $stamp = Get-Date -Format 'yyyyMMddHHmmss'
                $backupPath = "$LinkPath.bak.$stamp"
            }
            Write-Host "Backing up existing path: $LinkPath -> $backupPath"
            Move-Item -LiteralPath $LinkPath -Destination $backupPath
        }
    }

    New-Item -ItemType Junction -Path $LinkPath -Target $resolvedTarget | Out-Null
    Write-Host "Linked: $LinkPath -> $resolvedTarget"
}

function Ensure-VimrcShim {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ShimPath,
        [Parameter(Mandatory = $true)]
        [string]$VimrcTarget
    )

    if (-not (Test-Path -LiteralPath $VimrcTarget)) {
        throw "Target vimrc does not exist: $VimrcTarget"
    }

    $vimSourcePath = $VimrcTarget -replace '\\', '/'
    $homePrefix = ($HOME -replace '\\', '/').TrimEnd('/') + '/'
    $tildeSourcePath = $null
    if ($vimSourcePath.StartsWith($homePrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        $tildeSourcePath = '~/' + $vimSourcePath.Substring($homePrefix.Length)
    }
    $expectedLine = if ($tildeSourcePath) { "source $tildeSourcePath" } else { "source $vimSourcePath" }
    $acceptedLines = @("source $vimSourcePath")
    if ($tildeSourcePath) { $acceptedLines += "source $tildeSourcePath" }

    if (Test-Path -LiteralPath $ShimPath) {
        $existingItem = Get-Item -LiteralPath $ShimPath -Force
        $existingContent = (Get-Content -LiteralPath $ShimPath -Raw -ErrorAction SilentlyContinue)
        if ($existingItem.LinkType) {
            Write-Host "Vimrc already linked: $ShimPath"
            return
        }
        if ($existingContent -and ($acceptedLines -contains $existingContent.Trim())) {
            Write-Host "Vimrc shim already up to date: $ShimPath"
            return
        }
        $backupPath = "$ShimPath.bak"
        if (Test-Path -LiteralPath $backupPath) {
            $stamp = Get-Date -Format 'yyyyMMddHHmmss'
            $backupPath = "$ShimPath.bak.$stamp"
        }
        Write-Host "Backing up existing _vimrc: $ShimPath -> $backupPath"
        Move-Item -LiteralPath $ShimPath -Destination $backupPath
    }

    [System.IO.File]::WriteAllText($ShimPath, "$expectedLine`r`n", (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Wrote _vimrc shim: $ShimPath -> $vimSourcePath"
}

Ensure-Junction -LinkPath (Join-Path $env:LOCALAPPDATA 'nvim') -Target (Join-Path $RepoRoot '.config\nvim')
Ensure-Junction -LinkPath (Join-Path $HOME 'vimfiles') -Target (Join-Path $RepoRoot '.vim')
Ensure-VimrcShim -ShimPath (Join-Path $HOME '_vimrc') -VimrcTarget (Join-Path $RepoRoot '.vimrc')

Write-Host ''
Write-Host 'Next steps:'
Write-Host '  - Neovim / Neovide: open nvim or neovide; lazy.nvim and Mason will install plugins and LSPs automatically.'
Write-Host '  - Vim: if Vundle is not yet installed, run:'
Write-Host '      git clone https://github.com/VundleVim/Vundle.vim.git "$HOME\vimfiles\bundle\Vundle.vim"'
Write-Host '    then launch Vim and run :PluginInstall'
