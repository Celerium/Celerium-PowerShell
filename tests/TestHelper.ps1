# Shared helpers for the Celerium Pester tests
# This file is dot-sourced by each test file & is not a test file itself

function Get-TestRootPath {
    # The tests folder lives directly under the repository root
    return (Split-Path -Path $PSScriptRoot -Parent)
}

function Get-TestModulePath {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $RootPath = Get-TestRootPath

    switch ($BuildTarget) {
        'built'     { return Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
        'notBuilt'  { return Join-Path -Path $RootPath -ChildPath $ModuleName }
    }
}

function Get-TestRequiredModuleName {
    # The names of the modules that are listed in the RequiredModules of the source manifest
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName
    )

    $Manifest = Import-PowerShellDataFile -Path (Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1")

    return @($Manifest.RequiredModules | ForEach-Object { if ($_ -is [hashtable]) { $_.ModuleName } else { [string]$_ } })
}

function Import-TestModule {
    # Imports the module that is being tested, the RequiredModules are imported by the module manifest
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    Remove-TestModule -ModuleName $ModuleName

    Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop *> $null
}

function Remove-TestModule {
    # Removes the module & the RequiredModules that were imported by it
    param ([string]$ModuleName)

    $RequiredNames = @(Get-TestRequiredModuleName -ModuleName $ModuleName)

    foreach ($Name in (@($ModuleName) + $RequiredNames)) {
        if (Get-Module -Name $Name) { Remove-Module -Name $Name -Force }
    }
}

function Test-IsWindowsPlatform {
    return ($PSEdition -eq 'Desktop' -or $IsWindows)
}
