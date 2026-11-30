<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Install-RequiredModules.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org
        Updated: 2026-11-15

    TODO:

.SYNOPSIS
    Installs the RequiredModules of the Celerium module manifest.

.DESCRIPTION
    The Install-RequiredModules script reads the RequiredModules of the Celerium
    manifest and installs every module that is missing or older than the minimum version.

    The following sources are tried in order when the Source is Auto
        1. PowerShell Gallery (always the latest stable version)
        2. Local source - a repository folder named after the module next to this repository,
           it is built with the build scripts of that repository
        3. GitHub - the repository is cloned & built with its own build scripts

    The local & GitHub sources are only needed until a module is published to
    the PowerShell Gallery

.PARAMETER ManifestPath
    The path of the module manifest that contains the RequiredModules

    Default value: The Celerium manifest of this repository

.PARAMETER Source
    Where to install the required modules from

    Default value: Auto

    Allowed values:
        'Auto', 'PSGallery', 'Local', 'GitHub'

.PARAMETER LocalSearchPath
    The folder that contains the local repositories of the required modules

    Default value: The parent folder of this repository

.PARAMETER GitHubOwner
    The GitHub account that owns the repositories of the required modules

    Default value: Celerium

.PARAMETER GitHubRef
    The branch or tag that is cloned when a module is installed from GitHub

    Default value: main

.PARAMETER ForceUpdate
    Reinstall the required modules even if a valid version is already installed

.EXAMPLE
    .\Install-RequiredModules.ps1

    Installs every module listed in the RequiredModules of the manifest

.EXAMPLE
    .\Install-RequiredModules.ps1 -Source GitHub -Verbose

    Builds & installs the required modules from their GitHub repositories

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$ManifestPath,

        [Parameter(Mandatory=$false)]
        [ValidateSet('Auto', 'PSGallery', 'Local', 'GitHub')]
        [string]$Source = 'Auto',

        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$LocalSearchPath,

        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$GitHubOwner = 'Celerium',

        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$GitHubRef = 'main',

        [Parameter(Mandatory=$false)]
        [switch]$ForceUpdate
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

#Region     [ Functions ]

function Get-UserModulePath {
    if ($PSEdition -eq 'Desktop') { return Join-Path -Path (Join-Path -Path ([Environment]::GetFolderPath('MyDocuments')) -ChildPath 'WindowsPowerShell') -ChildPath 'Modules' }
    if ($IsWindows)               { return Join-Path -Path (Join-Path -Path ([Environment]::GetFolderPath('MyDocuments')) -ChildPath 'PowerShell') -ChildPath 'Modules' }
    return Join-Path -Path $HOME -ChildPath '.local/share/powershell/Modules'
}

function Install-BuiltModule {
    # Builds a module with the build scripts of its repository & copies the result to the user module path
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$RepositoryPath
    )

    $SourceManifest = Join-Path -Path (Join-Path -Path $RepositoryPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
    $BuildScript    = Join-Path -Path (Join-Path -Path $RepositoryPath -ChildPath 'build') -ChildPath 'Invoke-ModuleBuild.ps1'

    if (-not (Test-Path -Path $SourceManifest -PathType Leaf)) { throw "The manifest [ $SourceManifest ] was not found" }
    if (-not (Test-Path -Path $BuildScript -PathType Leaf))    { throw "The build script [ $BuildScript ] was not found" }

    $BuildVersion = (Import-PowerShellDataFile -Path $SourceManifest).ModuleVersion

    & $BuildScript -ModuleName $ModuleName -Version $BuildVersion -Verbose:$false
    if ($LASTEXITCODE) { throw "The build of [ $ModuleName ] failed" }

    $BuiltPath = Join-Path -Path (Join-Path -Path (Join-Path -Path $RepositoryPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $BuildVersion
    if (-not (Test-Path -Path $BuiltPath -PathType Container)) { throw "The built module [ $BuiltPath ] was not found" }

    $Destination = Join-Path -Path (Join-Path -Path (Get-UserModulePath) -ChildPath $ModuleName) -ChildPath $BuildVersion
    if (Test-Path -Path $Destination) { Remove-Item -Path $Destination -Recurse -Force }

    New-Item -Path $Destination -ItemType Directory -Force > $null
    Copy-Item -Path (Join-Path -Path $BuiltPath -ChildPath '*') -Destination $Destination -Recurse -Force

    return [version]$BuildVersion
}

function Get-InstalledVersion {
    param ([string]$ModuleName)

    $Installed = Get-Module -Name $ModuleName -ListAvailable | Sort-Object -Property Version -Descending | Select-Object -First 1
    if ($Installed) { return $Installed.Version }
}

#EndRegion  [ Functions ]

#Region     [ Prerequisites ]

$StartDate = Get-Date

# $PSScriptRoot is not available in parameter defaults of Windows PowerShell 5.1
$RootPath = Split-Path -Path $PSScriptRoot -Parent
if (-not $ManifestPath)     { $ManifestPath     = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'Celerium') -ChildPath 'Celerium.psd1' }
if (-not $LocalSearchPath)  { $LocalSearchPath  = Split-Path -Path $RootPath -Parent }

try {

    if (-not (Test-Path -Path $ManifestPath -PathType Leaf)) { throw "The manifest [ $ManifestPath ] was not found" }

    $Manifest = Import-PowerShellDataFile -Path $ManifestPath
    $Required = @($Manifest.RequiredModules | ForEach-Object {
                    if ($_ -is [hashtable]) { $_ } else { @{ ModuleName = [string]$_; ModuleVersion = '0.0.0' } }
                })

    if ($Required.Count -eq 0) { Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $ManifestPath ] does not have any RequiredModules" }

    # The user module path must be searched for modules that are installed without PowerShellGet
    $UserModulePath = Get-UserModulePath
    $PathSeparator  = [System.IO.Path]::PathSeparator
    if (($env:PSModulePath -split [regex]::Escape($PathSeparator)) -notcontains $UserModulePath) {
        $env:PSModulePath = $UserModulePath + $PathSeparator + $env:PSModulePath
    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Prerequisites ]

#Region     [ Main Code ]

$Results = [System.Collections.Generic.List[object]]::new()

foreach ($Module in $Required) {

    $ModuleName     = $Module.ModuleName
    $MinimumVersion = [version]($Module.ModuleVersion -replace '-.*$', '')
    $Installed      = Get-InstalledVersion -ModuleName $ModuleName
    $Installation   = $null

    Write-Verbose " - $(Get-Date -Format MM-dd-HH:mm) - Checking [ $ModuleName | >= $MinimumVersion ]"

    try {

        # 1. PowerShell Gallery
        if ($Source -in 'Auto', 'PSGallery') {

            $Latest = Find-Module -Name $ModuleName -ErrorAction SilentlyContinue

            if ($Latest -and [version]($Latest.Version -replace '-.*$', '') -ge $MinimumVersion) {

                $LatestVersion = [version]($Latest.Version -replace '-.*$', '')

                if ($null -eq $Installed -or $Installed -lt $LatestVersion -or $ForceUpdate) {

                    if ($PSCmdlet.ShouldProcess($ModuleName, "Installing $LatestVersion from the PowerShell Gallery")) {
                        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Installing [ $ModuleName | $LatestVersion ] from the PowerShell Gallery"
                        Install-Module -Name $ModuleName -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck -ErrorAction Stop
                    }

                }
                else { Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Already installed [ $ModuleName | $Installed ]" }

                $Installation = 'PSGallery'

            }
            elseif ($Source -eq 'PSGallery') { throw "[ $ModuleName ] version $MinimumVersion or newer was not found in the PowerShell Gallery" }

        }

        # Nothing else is needed when a valid version is installed
        if (-not $Installation -and $Installed -and $Installed -ge $MinimumVersion -and -not $ForceUpdate) {
            Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Already installed [ $ModuleName | $Installed ]"
            $Installation = 'Installed'
        }

        # 2. Local repository
        if (-not $Installation -and $Source -in 'Auto', 'Local') {

            $LocalRepository = Join-Path -Path $LocalSearchPath -ChildPath $ModuleName

            if (Test-Path -Path $LocalRepository -PathType Container) {

                if ($PSCmdlet.ShouldProcess($ModuleName, "Building & installing from $LocalRepository")) {

                    # Only the module & the build scripts are copied so that the local repository is never changed by the build
                    $BuildPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "$ModuleName-$([guid]::NewGuid().ToString('N'))"

                    try {

                        New-Item -Path (Join-Path -Path $BuildPath -ChildPath 'build') -ItemType Directory -Force > $null
                        Copy-Item -Path (Join-Path -Path $LocalRepository -ChildPath $ModuleName) -Destination $BuildPath -Recurse -Force
                        Copy-Item -Path (Join-Path -Path (Join-Path -Path $LocalRepository -ChildPath 'build') -ChildPath '*.ps1') -Destination (Join-Path -Path $BuildPath -ChildPath 'build') -Force

                        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Building & installing [ $ModuleName ] from [ $LocalRepository ]"
                        Install-BuiltModule -ModuleName $ModuleName -RepositoryPath $BuildPath > $null

                    }
                    finally {
                        if (Test-Path -Path $BuildPath) { Remove-Item -Path $BuildPath -Recurse -Force -ErrorAction SilentlyContinue }
                    }

                }

                $Installation = 'Local'

            }
            elseif ($Source -eq 'Local') { throw "The local repository [ $LocalRepository ] was not found" }

        }

        # 3. GitHub
        if (-not $Installation -and $Source -in 'Auto', 'GitHub') {

            if (-not (Get-Command -Name git -ErrorAction SilentlyContinue)) { throw 'git is required to install a module from GitHub' }

            $CloneUri   = "https://github.com/$GitHubOwner/$ModuleName.git"
            $ClonePath  = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "$ModuleName-$([guid]::NewGuid().ToString('N'))"

            if ($PSCmdlet.ShouldProcess($ModuleName, "Building & installing from $CloneUri")) {

                try {

                    Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Cloning [ $CloneUri ] [ $GitHubRef ]"
                    & git clone --quiet --depth 1 --branch $GitHubRef $CloneUri $ClonePath 2>&1 | ForEach-Object { Write-Verbose "$_" }
                    if ($LASTEXITCODE) { throw "[ $ModuleName ] could not be cloned from [ $CloneUri ], it might not be published yet" }

                    Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Building & installing [ $ModuleName ] from GitHub"
                    Install-BuiltModule -ModuleName $ModuleName -RepositoryPath $ClonePath > $null

                }
                finally {
                    if (Test-Path -Path $ClonePath) { Remove-Item -Path $ClonePath -Recurse -Force -ErrorAction SilentlyContinue }
                }

            }

            $Installation = 'GitHub'

        }

        if (-not $Installation) { throw "[ $ModuleName ] could not be installed" }

        $Results.Add([PSCustomObject]@{ Name = $ModuleName; MinimumVersion = $MinimumVersion; Source = $Installation }) > $null

    }
    catch {
        Write-Error " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $ModuleName ] $($_.Exception.Message)"
        exit 1
    }

}

# Confirm that every required module can be found
if (-not $WhatIfPreference) {

    foreach ($Module in $Required) {

        $Installed = Get-InstalledVersion -ModuleName $Module.ModuleName

        if ($null -eq $Installed -or $Installed -lt [version]($Module.ModuleVersion -replace '-.*$', '')) {
            Write-Error " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $($Module.ModuleName) | >= $($Module.ModuleVersion) ] is not available after the installation"
            exit 1
        }

        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Available [ $($Module.ModuleName) | $Installed ]"

    }

}

#EndRegion  [ Main Code ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

exit 0
