<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-CeleriumCommand.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Get-CeleriumCommand function

.DESCRIPTION
    Pester tests for the Get-CeleriumCommand function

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
    Invoke-Pester -Path .\Get-CeleriumCommand.Tests.ps1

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

        $WrapperNames      = @(Get-TestRequiredModuleName -ModuleName $ModuleName)
        $AllFunctions      = @($WrapperNames | ForEach-Object { (Get-Module -Name $_).ExportedFunctions.Keys })
        $ITGlueFunctions   = @((Get-Module -Name 'Celerium.ITGlue').ExportedFunctions.Keys)

    }

    AfterAll{
        Remove-TestModule -ModuleName $ModuleName
    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ Get-CeleriumCommand ] results" {

        It "Returns every function of every wrapper module" {
            $Commands = @(Get-CeleriumCommand)

            $Commands.Count | Should -Be $AllFunctions.Count
            foreach ($Function in $AllFunctions) { $Commands.Name | Should -Contain $Function }
        }

        It "Returns the expected properties" {
            $Command = Get-CeleriumCommand -Name 'Get-ITGlueOrganization'

            $Command.Name           | Should -Be 'Get-ITGlueOrganization'
            $Command.Verb           | Should -Be 'Get'
            $Command.Noun           | Should -Be 'ITGlueOrganization'
            $Command.Api            | Should -Be 'ITGlue'
            $Command.Alias          | Should -BeNullOrEmpty
            $Command.ModuleName     | Should -Be 'Celerium.ITGlue'
            $Command.ModuleVersion  | Should -BeOfType [version]
        }

        It "The [ Get-clCommand ] alias returns the same commands" {
            @(Get-clCommand).Count | Should -Be @(Get-CeleriumCommand).Count
        }

    }

    Context "[ Get-CeleriumCommand ] filters" {

        It "Filters by [ -Api ITGlue ]" {
            $Commands = @(Get-CeleriumCommand -Api ITGlue)

            $Commands.Count | Should -Be $ITGlueFunctions.Count
            ($Commands.Api | Select-Object -Unique) | Should -Be 'ITGlue'
        }

        It "Filters by [ -Name ] with wildcards" {
            $Commands = @(Get-CeleriumCommand -Name '*Organization*')

            $Commands.Count | Should -BeGreaterThan 0
            foreach ($Name in $Commands.Name) { $Name | Should -BeLike '*Organization*' }
        }

        It "Filters by [ -Verb ]" {
            $Commands = @(Get-CeleriumCommand -Verb New)

            $Commands.Count | Should -BeGreaterThan 0
            ($Commands.Verb | Select-Object -Unique) | Should -Be 'New'
        }

        It "Returns nothing when no command matches" {
            @(Get-CeleriumCommand -Name 'DoesNotExist*').Count | Should -Be 0
        }

        It "Rejects an invalid [ -Api ] value" {
            { Get-CeleriumCommand -Api 'SOAP' } | Should -Throw
        }

    }

    Context "[ Get-CeleriumCommand ] module that is not loaded" {

        AfterAll {
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
        }

        It "Warns & skips a wrapper module that is not loaded" {
            Remove-Module -Name 'Celerium.ITGlue' -Force

            $Commands = @(Get-CeleriumCommand -WarningVariable CommandWarning -WarningAction SilentlyContinue)

            $Commands.Count | Should -Be ($AllFunctions.Count - $ITGlueFunctions.Count)
            "$CommandWarning" | Should -BeLike '*Celerium.ITGlue*not loaded*'
        }

    }

}
