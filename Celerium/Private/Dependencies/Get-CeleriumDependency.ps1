function Get-CeleriumDependency {
<#
    .SYNOPSIS
        Gets the PowerShell wrapper modules that Celerium depends on

    .DESCRIPTION
        The Get-CeleriumDependency cmdlet reads the RequiredModules of the imported
        Celerium module manifest and returns the minimum required version
        together with the version that is currently loaded for each module

        The API name is the part of the module name that follows Celerium.,
        such as ITGlue for Celerium.ITGlue

    .PARAMETER ModuleName
        The name of the imported module to read the RequiredModules from

        Default value: Celerium

    .EXAMPLE
        Get-CeleriumDependency

        Returns every module that is listed in the RequiredModules of the manifest,
        such as Celerium.Auvik, Celerium.DattoRMM, & Celerium.ITGlue

    .EXAMPLE
        Get-CeleriumDependency | Where-Object { -not $_.IsLoaded }

        Returns the required modules that are not loaded

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium-PowerShell/site/Dependencies/Get-CeleriumDependency.html
#>

    [CmdletBinding()]
    [Alias('Get-clDependency')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium'
    )

    begin {}

    process {

        try {

            $Module = Get-Module -Name $ModuleName | Select-Object -First 1
            if (-not $Module) { throw "The [ $ModuleName ] module is not imported" }

            $ManifestPath   = Join-Path -Path $Module.ModuleBase -ChildPath "$($Module.Name).psd1"
            $Manifest       = Import-PowerShellDataFile -Path $ManifestPath

            foreach ($Required in @($Manifest.RequiredModules)) {

                # A required module is either a module name or a module specification
                $RequiredName       = if ($Required -is [hashtable]) { $Required.ModuleName } else { [string]$Required }
                $RequiredVersion    = if ($Required -is [hashtable]) { $Required.ModuleVersion } else { $null }
                $RequiredGuid       = if ($Required -is [hashtable]) { $Required.Guid } else { $null }

                $Loaded = Get-Module -Name $RequiredName | Sort-Object -Property Version -Descending | Select-Object -First 1

                [PSCustomObject]@{
                    Name                    = $RequiredName
                    Api                     = $RequiredName -replace '^Celerium\.', ''
                    RequiredVersion         = $RequiredVersion
                    Guid                    = $RequiredGuid
                    Version                 = if ($Loaded) { $Loaded.Version } else { $null }
                    IsLoaded                = [bool]$Loaded
                    ExportedFunctionCount   = if ($Loaded) { $Loaded.ExportedFunctions.Count } else { 0 }
                }

            }

        }
        catch {
            Write-Error $_
        }

    }

    end {}

}
