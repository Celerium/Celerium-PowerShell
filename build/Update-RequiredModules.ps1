function Update-RequiredModuleManifest {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-RequiredModules.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@celerium.org
        Updated: 2026-11-15

    TODO:

.SYNOPSIS
    Updates the RequiredModules versions of a module manifest

.DESCRIPTION
    The Update-RequiredModuleManifest function raises the minimum ModuleVersion of
    every RequiredModules entry that has a newer version in the provided list of
    latest versions. When at least one entry is raised, the ModuleVersion of
    the manifest itself is also raised.

    Only the version text of the manifest is replaced so the comments & the formatting
    of the manifest are kept.

    The function does not make any network requests, Invoke-RequiredModulesUpdate.ps1
    gets the latest versions from the PowerShell Gallery.

.PARAMETER ManifestPath
    The path of the module manifest to update

.PARAMETER LatestVersion
    A hashtable of module names & their latest version

    Example: @{ 'Celerium.ITGlue' = '1.2.0' }

.PARAMETER BumpType
    Which part of the ModuleVersion of the manifest to raise when a required module is updated

    Default value: Patch

    Allowed values:
        'Major', 'Minor', 'Patch'

.EXAMPLE
    Update-RequiredModuleManifest -ManifestPath .\Celerium\Celerium.psd1 -LatestVersion @{ 'Celerium.ITGlue' = '1.2.0' }

    Raises the Celerium.ITGlue requirement to 1.2.0 & the manifest version to the next patch version

.EXAMPLE
    Update-RequiredModuleManifest -ManifestPath .\Celerium\Celerium.psd1 -LatestVersion $Latest -WhatIf

    Shows what would be updated without changing the manifest

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateScript({ Test-Path -Path $_ -PathType Leaf })]
        [string]$ManifestPath,

        [Parameter(Mandatory = $true)]
        [hashtable]$LatestVersion,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Major', 'Minor', 'Patch')]
        [string]$BumpType = 'Patch'
    )

    $ManifestPath   = (Resolve-Path -Path $ManifestPath).Path
    $Text           = [System.IO.File]::ReadAllText($ManifestPath)
    $Manifest       = Import-PowerShellDataFile -Path $ManifestPath

    $Changes = [System.Collections.Generic.List[object]]::new()

    foreach ($Required in @($Manifest.RequiredModules | Where-Object { $_ -is [hashtable] })) {

        $Name   = $Required.ModuleName
        $Latest = $LatestVersion[$Name]

        if (-not $Latest) { continue }

        $LatestParsed   = [version]($Latest -replace '-.*$', '')
        $CurrentParsed  = [version]$Required.ModuleVersion

        if ($LatestParsed -le $CurrentParsed) { continue }

        $Pattern    = "(?<Start>ModuleName\s*=\s*'$([regex]::Escape($Name))'\s*;\s*ModuleVersion\s*=\s*')[^']+(?<End>')"
        $Regex      = [regex]::new($Pattern)

        if ($Regex.Matches($Text).Count -ne 1) { throw "The RequiredModules entry of [ $Name ] was not found in [ $ManifestPath ]" }

        $Text = $Regex.Replace($Text, ('${Start}' + $LatestParsed.ToString() + '${End}'), 1)

        $Changes.Add([PSCustomObject]@{ Name = $Name; OldVersion = $CurrentParsed.ToString(); NewVersion = $LatestParsed.ToString() }) > $null

    }

    $PreviousVersion    = [version]$Manifest.ModuleVersion
    $NewVersion         = $PreviousVersion

    if ($Changes.Count -gt 0) {

        if ($PreviousVersion.Revision -ne -1) { throw "The manifest version [ $PreviousVersion ] must use the Major.Minor.Patch format" }

        $NewVersion = switch ($BumpType) {
            'Major' { [version]::new($PreviousVersion.Major + 1, 0, 0) }
            'Minor' { [version]::new($PreviousVersion.Major, $PreviousVersion.Minor + 1, 0) }
            'Patch' { [version]::new($PreviousVersion.Major, $PreviousVersion.Minor, $PreviousVersion.Build + 1) }
        }

        # The ModuleVersion of the manifest is the only one that starts a line
        $VersionRegex = [regex]::new("(?m)^(?<Start>\s*ModuleVersion\s*=\s*')[^']+(?<End>')")
        if ($VersionRegex.Matches($Text).Count -ne 1) { throw "The ModuleVersion was not found in [ $ManifestPath ]" }

        $Text = $VersionRegex.Replace($Text, ('${Start}' + $NewVersion.ToString() + '${End}'), 1)

        if ($PSCmdlet.ShouldProcess($ManifestPath, "Updating RequiredModules ($(($Changes | ForEach-Object { "$($_.Name) $($_.OldVersion) -> $($_.NewVersion)" }) -join ', ')) & the version $PreviousVersion -> $NewVersion")) {
            [System.IO.File]::WriteAllText($ManifestPath, $Text, [System.Text.UTF8Encoding]::new($false))
        }

    }

    [PSCustomObject]@{
        Updated         = $Changes.Count -gt 0
        PreviousVersion = $PreviousVersion.ToString()
        NewVersion      = $NewVersion.ToString()
        Changes         = $Changes.ToArray()
    }

}
