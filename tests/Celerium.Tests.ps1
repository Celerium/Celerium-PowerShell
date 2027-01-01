<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Celerium.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Celerium module manifest file

.DESCRIPTION
    Pester tests for the Celerium module manifest file

.PARAMETER ModuleName
    The name of the local module to import

    Default value: Celerium

.PARAMETER Version
    The version of the local module to import

    If the 'buildTarget' is set to 'built' this parameter is also used to find the built module

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\Celerium.Tests.ps1

    Runs the tests against the manifest file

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

#Available in Describe and Context but NOT It
#Can be used in [ It ] with [ -TestCases @{ VariableName = $VariableName } ]
    BeforeDiscovery{
        $PesterTestName = (Get-Item -Path $PSCommandPath).Name

        # Every module that must be listed in the RequiredModules of the manifest
        $ExpectedModules = @(
            @{ Name = 'Celerium.AutoTask';      Guid = 'c12a74ed-2a5a-4ae3-9b41-991f996e15d6' }
            @{ Name = 'Celerium.Auvik';         Guid = 'c12d0f6b-e5fa-476f-b3cc-88bac180a278' }
            @{ Name = 'Celerium.DarkWebID';     Guid = 'c124dc58-4b4a-4777-aaaa-8c4de69c37f6' }
            @{ Name = 'Celerium.DattoBCDR';     Guid = 'c128e2d8-4d4c-48cc-8a9b-12457e57d1dd' }
            @{ Name = 'Celerium.DattoEDR';      Guid = 'c121eb02-9d6a-4410-8fe6-007cb608f5a9' }
            @{ Name = 'Celerium.DattoRMM';      Guid = 'c1238a55-dc4c-4069-93b5-bab2d3690076' }
            @{ Name = 'Celerium.Duo';           Guid = 'c1260018-2f77-4513-8b9a-0b27b23e7667' }
            @{ Name = 'Celerium.GitHub';        Guid = 'c12e820a-225b-482d-962f-bc47f7717f90' }
            @{ Name = 'Celerium.Inky';          Guid = 'c123060b-6714-42f8-ba52-7ca4eb994b2f' }
            @{ Name = 'Celerium.ITGlue';        Guid = 'c12ef5cf-ecf9-4c9f-b9e1-fa2387fdc586' }
            @{ Name = 'Celerium.KQM';           Guid = 'c12789c3-8d8a-4e40-a1f1-7ba1fda4db69' }
            @{ Name = 'Celerium.MyITProcess';   Guid = 'c126d9ca-1e95-4e43-8000-078d76c81f29' }
            @{ Name = 'Celerium.RocketCyber';   Guid = 'c120999c-013c-4aca-8d8b-43bbba7c9a40' }
            @{ Name = 'Celerium.SentinelOne';   Guid = 'c12f2a20-3350-46d5-ae20-68db5d56dcf2' }
            @{ Name = 'Celerium.Shodan';        Guid = 'c122753e-dc28-4a04-8460-a79b8c340ff2' }
            @{ Name = 'Celerium.vPenTest';      Guid = 'c1280c28-87ca-4adc-a136-ed65064e6635' }
        )
    }

#Available inside It but NOT Describe or Context
    BeforeAll {

        $TestsPath = $PSScriptRoot
        while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
        . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

        $RootPath       = Get-TestRootPath
        $ModulePath     = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
        $SourcePath     = Join-Path -Path $RootPath -ChildPath $ModuleName

        $ModulePsd1     = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
        $ModulePsm1     = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1"

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

        $Module         = Get-Module -Name $ModuleName | Select-Object * -ExcludeProperty Definition
        $ModuleFiles    = Get-ChildItem -Path $ModulePath -File -Recurse

        $SourceManifest = Import-PowerShellDataFile -Path (Join-Path -Path $SourcePath -ChildPath "$ModuleName.psd1")

        # Every function in the source folders is expected to be exposed when the module is imported
        $SourceFiles        = @(Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Private'), (Join-Path -Path $SourcePath -ChildPath 'Public') -Filter '*.ps1' -Recurse)
        $SourceFunctions    = foreach ($File in $SourceFiles) {
                                $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
                                $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] } | ForEach-Object { $_.Name }
                            }

    }

    AfterAll{
        Remove-TestModule -ModuleName $ModuleName
    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ $ModuleName.psd1 ] general manifest data" {

        It "Manifest [ RootModule ] has valid data" {
            $Module.RootModule | Should -Be 'Celerium.psm1'
        }

        It "Manifest [ ModuleVersion ] has valid data" {
            $Module.Version | Should -BeGreaterOrEqual $Version
        }

        It "Manifest [ GUID ] has valid data" {
            $Module.GUID | Should -Be 'c1257291-5f3b-4de9-8c97-ece43de6f3ca'
        }

        It "Manifest [ Author ] has valid data" {
            $Module.Author | Should -Be 'David Schulte'
        }

        It "Manifest [ CompanyName ] has valid data" {
            $Module.CompanyName | Should -Be 'Celerium'
        }

        It "Manifest [ Copyright ] has valid data" {
            $Module.Copyright | Should -Be 'https://github.com/Celerium/Celerium-PowerShell/blob/main/LICENSE'
        }

        It "Manifest [ Description ] is not empty" {
            $Module.Description | Should -Not -BeNullOrEmpty
        }

        It "Manifest [ PowerShellVersion ] has valid data" {
            $Module.PowerShellVersion | Should -BeGreaterOrEqual '5.1'
        }

        It "Manifest [ NestedModules ] has valid data" {
            switch ($BuildTarget) {
                'built'     { ($Module.NestedModules.Name | Measure-Object).Count | Should -Be 0 }
                'notBuilt'  { ($Module.NestedModules.Name | Measure-Object).Count | Should -Be $SourceFiles.Count }
            }
        }

        It "Manifest [ FunctionsToExport ] exposes every private & public function" {
            $Module.ExportedFunctions.Count | Should -Be $SourceFunctions.Count
            $Module.ExportedFunctions.Keys | Should -Not -Contain $null
            foreach ($Function in $SourceFunctions) {
                $Module.ExportedFunctions.Keys | Should -Contain $Function
            }
        }

        It "Manifest [ FunctionsToExport ] does not use a wildcard" {
            $Manifest = Import-PowerShellDataFile -Path $ModulePsd1
            $Manifest.FunctionsToExport | Should -Not -Contain '*'
            $Manifest.AliasesToExport | Should -Not -Contain '*'
        }

        It "Manifest [ CmdletsToExport ] is empty" {
            ($Module.ExportedCmdlets).Count |  Should -Be 0
        }

        It "Manifest [ VariablesToExport ] is empty" {
            ($Module.ExportedVariables).Count |  Should -Be 0
        }

        It "Every function has a short [ cl ] alias" {
            $Module.ExportedAliases.Count | Should -Be $SourceFunctions.Count
            foreach ($Alias in $Module.ExportedAliases.Values) {
                $Alias.Name | Should -BeLikeExactly '*-cl*'
                $Alias.ReferencedCommand.Name | Should -BeIn $SourceFunctions
            }
        }

        It "Manifest [ Tags ] has valid data" {
            $Module.PrivateData.PSData.Tags | Should -Contain 'Celerium'
            $Module.PrivateData.PSData.Tags | Should -Contain 'PowerShell'
            ($Module.PrivateData.PSData.Tags).Count | Should -BeGreaterOrEqual 10
        }

        It "Manifest [ LicenseUri ] has valid data" {
            $Module.LicenseUri | Should -Be 'https://github.com/Celerium/Celerium-PowerShell/blob/main/LICENSE'
        }

        It "Manifest [ ProjectUri ] has valid data" {
            $Module.ProjectUri  | Should -Be 'https://github.com/Celerium/Celerium-PowerShell'
        }

        It "Manifest [ IconUri ] has valid data" {
            $Module.IconUri  | Should -Be 'https://raw.githubusercontent.com/Celerium/Celerium-PowerShell/refs/heads/main/.github/images/PoSHGallery_PowerShell.png'
        }

        It "Manifest [ ReleaseNotes ] has valid data" {
            $Module.ReleaseNotes  | Should -Be 'https://github.com/Celerium/Celerium-PowerShell/blob/main/README.md'
        }

        It "Manifest [ HelpInfoUri ] is empty" {
            $Module.HelpInfoUri | Should -BeNullOrEmpty
        }

    }

    Context "[ $ModuleName.psd1 ] required modules" {

        It "Manifest [ RequiredModules ] contains every wrapper module" -TestCases @(@{ Expected = $ExpectedModules }) {
            $RequiredNames = @($Module.RequiredModules.Name)
            foreach ($Name in $Expected.Name) { $RequiredNames | Should -Contain $Name }
            $RequiredNames.Count | Should -Be $Expected.Count
        }

        It "Manifest [ RequiredModules ] entry [ <Name> ] has a version & a GUID" -ForEach $ExpectedModules {
            $Entry = $SourceManifest.RequiredModules | Where-Object { $_.ModuleName -eq $Name }
            [version]$Entry.ModuleVersion | Should -BeGreaterOrEqual ([version]'1.0.0')
            $Entry.Guid | Should -Be $Guid
        }

        It "Required module [ <Name> ] is imported with the module" -ForEach $ExpectedModules {
            Get-Module -Name $Name | Should -Not -BeNullOrEmpty
        }

    }

    Context "[ $ModuleName.psd1 ] module import test" {

        It "Module contains only PowerShell files" {
            $Allowed = @('.ps1', '.psm1', '.psd1')
            ($ModuleFiles | Group-Object Extension).Name | ForEach-Object { $_ | Should -BeIn $Allowed }
        }

        It "Module files exist" {
            $ModulePsd1 | Should -Exist
            $ModulePsm1 | Should -Exist
        }

        It "Should pass Test-ModuleManifest" {
            $ModulePsd1 | Test-ModuleManifest -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleManifest
            [bool]$ErrorModuleManifest | Should -Be $false
        }

        It "Should import successfully" {
            Import-Module $ModulePsd1 -Force -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleImport
            [bool]$ErrorModuleImport | Should -Be $false
        }

    }

}
