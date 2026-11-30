<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Publish-CeleriumModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@celerium.org
        Updated: 2026-11-15

    TODO:

.SYNOPSIS
    Publishes a PowerShell module to the PowerShell Gallery

.DESCRIPTION
    The Publish-CeleriumModule script publishes a built PowerShell module
    to the PowerShell Gallery

    Before the module is published the script verifies that
        - The built module manifest is valid
        - Every RequiredModules entry is already published to the PowerShell Gallery
        - The version of the module is not already published

.PARAMETER ModuleName
    The name of the module to publish

    Default value: Celerium

.PARAMETER Version
    The build version to publish

.PARAMETER NuGetApiKey
    The PowerShell Gallery NuGetApiKey with permissions to
    publish modules

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -Version 1.0.0 -NuGetApiKey 12345 -WhatIf -Verbose

    Shows what will happen if a module is pushed to the PowerShell Gallery

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -Version 1.0.0 -NuGetApiKey 12345 -Verbose

    Publishes a PowerShell module to the PowerShell Gallery

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess)]
param (
    [Parameter(Mandatory=$false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$NuGetApiKey
)

begin {

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    $ModulePath = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

}

process {

    try {

        $Manifest = Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop

        # The PowerShell Gallery only accepts a module when every required module is published
        $MissingModules = foreach ($Required in $Manifest.RequiredModules) {

            if (-not (Find-Module -Name $Required.Name -MinimumVersion $Required.Version -ErrorAction SilentlyContinue)) {
                "$($Required.Name) | >= $($Required.Version)"
            }

        }

        if ($MissingModules) {

            $Message = "The required modules [ $($MissingModules -join ' ], [ ') ] are not published to the PowerShell Gallery"

            # Publish-Module prompts for a confirmation when a required module is missing, which fails in -WhatIf mode
            if ($WhatIfPreference) { Write-Warning $Message; return }
            else { throw $Message }

        }

        if (Find-Module -Name $ModuleName -RequiredVersion $Version -ErrorAction SilentlyContinue) {
            Write-Warning "[ $ModuleName | $Version ] is already published to the PowerShell Gallery"
            return
        }

        $PublishParams = @{
            Path        = $ModulePath
            NuGetApiKey = $NuGetApiKey
            WhatIf      = $WhatIfPreference
        }

        Publish-Module @PublishParams

    }
    catch {
        Write-Error $_
        exit 1
    }

}

end {}
