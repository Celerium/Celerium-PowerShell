<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-RequiredModuleManifest.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Update-RequiredModuleManifest function of the build scripts

.DESCRIPTION
    Pester tests for the Update-RequiredModuleManifest function which raises the RequiredModules
    versions of the manifest when a new version is released to the PowerShell Gallery

    The tests only use a temporary copy of the manifest & never make network requests

.PARAMETER ModuleName
    The name of the local module to import

    Default value: Celerium

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\Update-RequiredModuleManifest.Tests.ps1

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
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

#Region     [ Parameters ]

#Available in Discovery & Run
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

    BeforeDiscovery{
        $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    }

    BeforeAll {

        $TestsPath = $PSScriptRoot
        while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
        . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

        $RootPath = Get-TestRootPath
        . (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Update-RequiredModules.ps1')

        $SourceManifestPath = Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"

    }

#EndRegion  [ Prerequisites ]

Describe "Testing the build scripts of [ $ModuleName ] with [ $PesterTestName ]" {

    BeforeEach {
        $ManifestPath = Join-Path -Path $TestDrive -ChildPath "$ModuleName.psd1"
        Copy-Item -Path $SourceManifestPath -Destination $ManifestPath -Force

        $Original = Import-PowerShellDataFile -Path $ManifestPath
        $OriginalVersion = [version]$Original.ModuleVersion
    }

    Context "[ Update-RequiredModuleManifest ] with new versions" {

        It "Raises the required version & the patch version of the manifest" {
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7' }
            $Updated = Import-PowerShellDataFile -Path $ManifestPath

            $Result.Updated                 | Should -Be $true
            $Result.Changes.Count           | Should -Be 1
            $Result.Changes[0].Name         | Should -Be 'Celerium.Auvik'
            $Result.Changes[0].NewVersion   | Should -Be '9.8.7'
            $Result.NewVersion              | Should -Be ([version]::new($OriginalVersion.Major, $OriginalVersion.Minor, $OriginalVersion.Build + 1)).ToString()

            ($Updated.RequiredModules | Where-Object { $_.ModuleName -eq 'Celerium.Auvik' }).ModuleVersion | Should -Be '9.8.7'
            $Updated.ModuleVersion | Should -Be $Result.NewVersion
        }

        It "Only changes the module that has a new version" {
            Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7' } > $null
            $Updated = Import-PowerShellDataFile -Path $ManifestPath

            $Before = $Original.RequiredModules | Where-Object { $_.ModuleName -eq 'Celerium.ITGlue' }
            $After  = $Updated.RequiredModules  | Where-Object { $_.ModuleName -eq 'Celerium.ITGlue' }
            $After.ModuleVersion | Should -Be $Before.ModuleVersion
            $After.Guid          | Should -Be $Before.Guid
        }

        It "Updates every module that has a new version with a single version bump" {
            $Latest = @{ 'Celerium.Auvik' = '9.9.0'; 'Celerium.ITGlue' = '9.1.0' }
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion $Latest

            $Result.Changes.Count | Should -Be 2
            $Result.NewVersion    | Should -Be ([version]::new($OriginalVersion.Major, $OriginalVersion.Minor, $OriginalVersion.Build + 1)).ToString()
        }

        It "Raises the [ <BumpType> ] version of the manifest" -ForEach @(
            @{ BumpType = 'Minor'; Expected = { [version]::new($OriginalVersion.Major, $OriginalVersion.Minor + 1, 0) } }
            @{ BumpType = 'Major'; Expected = { [version]::new($OriginalVersion.Major + 1, 0, 0) } }
        ) {
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7' } -BumpType $BumpType
            $Result.NewVersion | Should -Be (& $Expected).ToString()
        }

        It "Keeps the comments & the formatting of the manifest" {
            $Before = [System.IO.File]::ReadAllLines($ManifestPath).Count
            Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7' } > $null

            [System.IO.File]::ReadAllLines($ManifestPath).Count | Should -Be $Before
            [System.IO.File]::ReadAllText($ManifestPath) | Should -BeLike "*# Modules that must be imported into the global environment prior to importing this module*"
        }

        It "Does not change the manifest with [ -WhatIf ]" {
            $Before = [System.IO.File]::ReadAllText($ManifestPath)
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7' } -WhatIf

            $Result.Updated | Should -Be $true
            [System.IO.File]::ReadAllText($ManifestPath) | Should -Be $Before
        }

        It "Ignores the prerelease label of a version" {
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Auvik' = '9.8.7-beta1' }
            $Result.Changes[0].NewVersion | Should -Be '9.8.7'
        }

    }

    Context "[ Update-RequiredModuleManifest ] without new versions" {

        It "Does not change the manifest when the versions are the same or older" {
            $Before = [System.IO.File]::ReadAllText($ManifestPath)
            $Same   = @{ 'Celerium.Auvik' = ($Original.RequiredModules | Where-Object { $_.ModuleName -eq 'Celerium.Auvik' }).ModuleVersion; 'Celerium.ITGlue' = '0.0.1' }
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion $Same

            $Result.Updated         | Should -Be $false
            $Result.Changes.Count   | Should -Be 0
            $Result.NewVersion      | Should -Be $OriginalVersion.ToString()
            [System.IO.File]::ReadAllText($ManifestPath) | Should -Be $Before
        }

        It "Ignores modules that are not in the manifest or not published" {
            $Result = Update-RequiredModuleManifest -ManifestPath $ManifestPath -LatestVersion @{ 'Celerium.Other' = '9.9.9' }
            $Result.Updated | Should -Be $false
        }

        It "Throws when the manifest does not exist" {
            { Update-RequiredModuleManifest -ManifestPath (Join-Path -Path $TestDrive -ChildPath 'Missing.psd1') -LatestVersion @{} } | Should -Throw
        }

    }

}
