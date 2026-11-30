<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Test-GalleryInstall.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-29
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the weekly gallery check script & workflow

.DESCRIPTION
    Pester tests for build\Test-GalleryInstall.ps1 & the gallery-check GitHub Actions workflow
    which download & import the published Celerium module every week

    The tests only read the files of the repository & never make network requests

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
    Invoke-Pester -Path .\Test-GalleryInstall.Tests.ps1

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

        $RootPath       = Get-TestRootPath
        $ScriptPath     = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Test-GalleryInstall.ps1'
        $WorkflowPath   = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath '.github') -ChildPath 'workflows') -ChildPath 'gallery-check.yml'

        $Tokens = $null
        $Errors = $null
        $Ast    = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath, [ref]$Tokens, [ref]$Errors)

        $Workflow = Get-Content -Path $WorkflowPath -Raw

    }

#EndRegion  [ Prerequisites ]

Describe "Testing the gallery check of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ Test-GalleryInstall.ps1 ] script" {

        It "Has no syntax errors" {
            $Errors | Should -BeNullOrEmpty
        }

        It "Has help with a synopsis, description, & example" {
            $Help = $Ast.GetHelpContent()
            $Help.Synopsis      | Should -Not -BeNullOrEmpty
            $Help.Description   | Should -Not -BeNullOrEmpty
            $Help.Examples      | Should -Not -BeNullOrEmpty
        }

        It "Documents every parameter" {
            $Help = $Ast.GetHelpContent()
            foreach ($Parameter in $Ast.ParamBlock.Parameters) {
                $Help.Parameters.Keys | Should -Contain $Parameter.Name.VariablePath.UserPath.ToUpper()
            }
        }

        It "Defaults to the [ $ModuleName ] module" {
            $Parameter = $Ast.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'ModuleName' }
            $Parameter.DefaultValue.Value | Should -Be $ModuleName
        }

        It "Runs every check against the module & each of its required modules" {
            foreach ($Check in 'Latest', 'Download', 'Import', 'Pinned', 'Wrapper') {
                $Ast.Extent.Text | Should -Match "-Check '$Check'"
            }
        }

        It "Never installs a module into the user or system module folders" {
            $Ast.Extent.Text | Should -Not -Match 'Install-Module'
            $Ast.Extent.Text | Should -Match 'Save-Module'
        }

    }

    Context "[ gallery-check.yml ] workflow" {

        It "Runs on a weekly schedule" {
            # minute hour day-of-month month day-of-week, the day of the week is a single day & the rest of the date is not restricted
            $Workflow | Should -Match "(?m)^\s+- cron: '\d{1,2} \d{1,2} \* \* [0-6]'"
        }

        It "Can be run manually" {
            $Workflow | Should -Match '(?m)^\s+workflow_dispatch:'
        }

        It "Runs the gallery check script" {
            $Workflow | Should -Match 'build/Test-GalleryInstall\.ps1'
        }

        It "Tests <Name>" -ForEach @(
            @{ Name = 'Windows PowerShell 5.1'; Pattern = "os: windows-latest, shell: powershell" }
            @{ Name = 'PowerShell 7+ on Windows'; Pattern = "os: windows-latest, shell: pwsh" }
            @{ Name = 'PowerShell 7+ on Linux'; Pattern = "os: ubuntu-latest,\s+shell: pwsh" }
            @{ Name = 'PowerShell 7+ on macOS'; Pattern = "os: macos-latest,\s+shell: pwsh" }
        ) {
            $Workflow | Should -Match $Pattern
        }

        It "Only has the read permissions that the checks need" {
            $Workflow | Should -Match '(?m)^permissions:\s*\r?\n\s+contents: read'
        }

    }

}
