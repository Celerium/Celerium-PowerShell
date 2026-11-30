<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: RequiredModules.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the modules that are imported by Celerium

.DESCRIPTION
    Pester tests that verify every function of every module listed in
    the RequiredModules of the manifest is exposed when Celerium is imported
    and that the functions follow the naming conventions

        GET     -> Get-<Prefix>*
        POST    -> New-<Prefix>*
        PUT     -> Set-<Prefix>*
        PATCH   -> Set-<Prefix>*
        DELETE  -> Remove-<Prefix>*

    The prefix of a wrapper is the module name without Celerium., such as ITGlue for Celerium.ITGlue

    The commands, parameters, & variables of Celerium itself use PascalCase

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
    Invoke-Pester -Path .\RequiredModules.Tests.ps1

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

        $TestsPath = $PSScriptRoot
        while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
        . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

        $PesterTestName = (Get-Item -Path $PSCommandPath).Name

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

        # Pester only exposes the keys of hashtables as variables in -ForEach tests
        $RequiredModules = @(Get-TestRequiredModuleName -ModuleName $ModuleName | ForEach-Object {
            @{ RequiredName = $_; Prefix = ($_ -replace '^Celerium\.', ''); FunctionCount = (Get-Module -Name $_).ExportedFunctions.Count }
        })

    }

    BeforeAll {

        $TestsPath = $PSScriptRoot
        while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
        . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

        $ApprovedVerbs = (Get-Verb).Verb

<<<<<<< HEAD
=======
        # The verb that each HTTP method must use
        $MethodVerbs = @{ GET = @('Get'); POST = @('New'); PUT = @('Set'); PATCH = @('Set'); DELETE = @('Remove') }

>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c
    }

    AfterAll{
        Remove-TestModule -ModuleName $ModuleName
    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ <RequiredName> ] exposed functions" -ForEach $RequiredModules {

        It "[ $RequiredName ] is imported & exposes functions" {
            Get-Module -Name $RequiredName | Should -Not -BeNullOrEmpty
            $FunctionCount | Should -BeGreaterThan 0
        }

        It "Every function of [ $RequiredName ] is available as a command" {
            $Missing = foreach ($Function in (Get-Module -Name $RequiredName).ExportedFunctions.Keys) {
                if (-not (Get-Command -Name $Function -ErrorAction SilentlyContinue)) { $Function }
            }
            $Missing | Should -BeNullOrEmpty -Because "[ $($Missing -join ', ') ] should be available"
        }

        It "Every function of [ $RequiredName ] uses the [ Verb-<Prefix>Noun ] PascalCase naming & an approved verb" {
            $Invalid = foreach ($Function in (Get-Module -Name $RequiredName).ExportedFunctions.Keys) {
                $Verb = ($Function -split '-')[0]
                if ($Function -cnotmatch "^[A-Z][A-Za-z]+-$Prefix[A-Z][A-Za-z0-9]*$" -or $Verb -notin $ApprovedVerbs) { $Function }
            }
            $Invalid | Should -BeNullOrEmpty -Because "[ $($Invalid -join ', ') ] should be [ Verb-${Prefix}Noun ]"
        }

<<<<<<< HEAD
=======
        It "Every function of [ $RequiredName ] uses the verb of the HTTP method it calls" {
            $Invalid = foreach ($Function in (Get-Module -Name $RequiredName).ExportedFunctions.Values) {

                $Verb   = ($Function.Name -split '-')[0]
                $Notes  = (Get-Help -Name $Function.Name -Full).alertSet.alert.Text -join "`n"

                foreach ($Match in [regex]::Matches($Notes, '(?m)Endpoint\s*:\s*(?<Method>GET|POST|PUT|PATCH|DELETE)\b')) {
                    if ($Verb -notin $MethodVerbs[$Match.Groups['Method'].Value]) { "$($Function.Name) uses $($Match.Groups['Method'].Value)" }
                }

            }
            $Invalid | Should -BeNullOrEmpty -Because "[ $($Invalid -join ', ') ] should use the verb of the HTTP method"
        }

>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c
    }

    Context "[ $ModuleName ] functions" {

        It "Every function uses the [ Verb-Celerium* ] PascalCase naming & an approved verb" {
            $Invalid = foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Keys) {
                $Verb = ($Function -split '-')[0]
                if ($Function -cnotmatch '^[A-Z][A-Za-z]+-Celerium[A-Z][A-Za-z0-9]*$' -or $Verb -notin $ApprovedVerbs) { $Function }
            }
            $Invalid | Should -BeNullOrEmpty -Because "[ $($Invalid -join ', ') ] should be [ Verb-CeleriumNoun ]"
        }

        It "Every function uses PascalCase parameters" {
            $Invalid = foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Values) {
                foreach ($Parameter in $Function.Parameters.Keys) {
                    if ($Parameter -cnotmatch '^[A-Z][A-Za-z0-9]*$') { "$($Function.Name) -$Parameter" }
                }
            }
            $Invalid | Should -BeNullOrEmpty -Because "[ $($Invalid -join ', ') ] should use PascalCase"
        }

        It "Every function uses PascalCase variables" {
            $Invalid = foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Values) {
                $Variables = $Function.ScriptBlock.Ast.FindAll({ param($Ast) $Ast -is [System.Management.Automation.Language.VariableExpressionAst] }, $true)
                foreach ($Variable in $Variables) {
                    $Name = $Variable.VariablePath.UserPath
                    if ($Variable.VariablePath.IsUnqualified -and $Name -cmatch '^[a-z]' -and $Name -notin 'true', 'false', 'null', 'args', 'input', 'this', 'matches', 'error', 'foreach', 'switch') { "$($Function.Name) `$$Name" }
                }
            }
            $Invalid | Should -BeNullOrEmpty -Because "[ $(($Invalid | Select-Object -Unique) -join ', ') ] should use PascalCase"
        }

    }

}