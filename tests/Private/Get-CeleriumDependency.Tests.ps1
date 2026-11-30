<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-CeleriumDependency.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Get-CeleriumDependency function

.DESCRIPTION
    Pester tests for the Get-CeleriumDependency function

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
    Invoke-Pester -Path .\Get-CeleriumDependency.Tests.ps1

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

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    }

    AfterAll{
        Remove-TestModule -ModuleName $ModuleName
    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ Get-CeleriumDependency ] results" {

        It "Returns every module listed in the manifest [ RequiredModules ]" {
            $Dependencies   = @(Get-CeleriumDependency)
            $Manifest       = Import-PowerShellDataFile -Path (Join-Path -Path (Get-Module -Name $ModuleName).ModuleBase -ChildPath "$ModuleName.psd1")

            $Dependencies.Count | Should -Be @($Manifest.RequiredModules).Count
            foreach ($Required in $Manifest.RequiredModules) { $Dependencies.Name | Should -Contain $Required.ModuleName }
        }

        It "Returns the API name of each module" {
            foreach ($Dependency in (Get-CeleriumDependency)) {
                $Dependency.Api | Should -Be ($Dependency.Name -replace '^Celerium\.', '')
                $Dependency.Api | Should -Not -BeNullOrEmpty
            }
        }

        It "Returns the required version, GUID, & loaded version" {
            foreach ($Dependency in (Get-CeleriumDependency)) {
                [version]$Dependency.RequiredVersion    | Should -BeGreaterOrEqual ([version]'1.0.0')
                $Dependency.Guid                        | Should -Not -BeNullOrEmpty
                $Dependency.IsLoaded                    | Should -Be $true
                $Dependency.Version                     | Should -BeGreaterOrEqual ([version]$Dependency.RequiredVersion)
                $Dependency.ExportedFunctionCount       | Should -BeGreaterThan 0
            }
        }

        It "The [ Get-clDependency ] alias returns the same modules" {
            @(Get-clDependency).Count | Should -Be @(Get-CeleriumDependency).Count
        }

        It "Writes an error when the module is not imported" {
            { Get-CeleriumDependency -ModuleName 'Celerium.DoesNotExist' -ErrorAction Stop } | Should -Throw '*not imported*'
        }

    }

}
