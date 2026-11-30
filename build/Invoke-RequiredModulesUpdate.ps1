<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-RequiredModulesUpdate.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@celerium.org
        Updated: 2026-11-15

    TODO:

.SYNOPSIS
    Updates the RequiredModules of the module manifest to the latest PowerShell Gallery versions

.DESCRIPTION
    The Invoke-RequiredModulesUpdate script checks the PowerShell Gallery for a newer stable
    version of every RequiredModules entry of the Celerium manifest.

    When a newer version exists the Update-RequiredModuleManifest function raises the
    required version & the version of the manifest itself.

    Modules that are not published to the PowerShell Gallery yet are skipped.

    When the script runs in GitHub Actions the following step outputs are written
        updated - true when the manifest was changed
        version - the (new) version of the manifest
        summary - a one line description of the changes

.PARAMETER ModuleName
    The name of the module to update the manifest of

    Default value: Celerium

.PARAMETER BumpType
    Which part of the module version to raise when a required module is updated

    Default value: Patch

    Allowed values:
        'Major', 'Minor', 'Patch'

.EXAMPLE
    .\Invoke-RequiredModulesUpdate.ps1 -WhatIf

    Shows which required modules would be updated without changing the manifest

.EXAMPLE
    .\Invoke-RequiredModulesUpdate.ps1

    Updates the manifest when a required module has a new version in the PowerShell Gallery

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium',

        [Parameter(Mandatory=$false)]
        [ValidateSet('Major', 'Minor', 'Patch')]
        [string]$BumpType = 'Patch'
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

try {

    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $ManifestPath   = Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Update-RequiredModules.ps1')

    $Manifest       = Import-PowerShellDataFile -Path $ManifestPath
    $LatestVersion  = @{}

    foreach ($Required in @($Manifest.RequiredModules | Where-Object { $_ -is [hashtable] })) {

        $Latest = Find-Module -Name $Required.ModuleName -ErrorAction SilentlyContinue

        if ($Latest) {
            Write-Verbose " - $(Get-Date -Format MM-dd-HH:mm) - [ $($Required.ModuleName) ] requires $($Required.ModuleVersion), the latest version is $($Latest.Version)"
            $LatestVersion[$Required.ModuleName] = [string]$Latest.Version
        }
        else { Write-Warning " - $(Get-Date -Format MM-dd-HH:mm) - [ $($Required.ModuleName) ] is not published to the PowerShell Gallery, it is skipped" }

    }

    $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion $LatestVersion -BumpType $BumpType -WhatIf:$WhatIfPreference

    $Summary = if ($Result.Updated) { ($Result.Changes | ForEach-Object { "$($_.Name) $($_.OldVersion) -> $($_.NewVersion)" }) -join ', ' } else { 'All required modules are up to date' }
    Write-Verbose " - $(Get-Date -Format MM-dd-HH:mm) - $Summary"

    if ($env:GITHUB_OUTPUT) {
        Add-Content -Path $env:GITHUB_OUTPUT -Value "updated=$($Result.Updated.ToString().ToLower())"
        Add-Content -Path $env:GITHUB_OUTPUT -Value "version=$($Result.NewVersion)"
        Add-Content -Path $env:GITHUB_OUTPUT -Value "summary=$Summary"
    }

    $Result

}
catch {
    Write-Error $_
    exit 1
}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
