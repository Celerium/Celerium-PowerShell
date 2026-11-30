<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Test-GalleryInstall.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-29
        EMAIL:   celerium@celerium.org
        Updated: 2026-11-29

    TODO:

.SYNOPSIS
    Tests that the published Celerium module & its RequiredModules can be downloaded & imported

.DESCRIPTION
    The Test-GalleryInstall script downloads the latest published version of the module
    & every module listed in its RequiredModules from the PowerShell Gallery into
    isolated temporary folders, then imports them in a fresh PowerShell process that can
    only see those folders.

    The following checks are run
        - Latest   : The module is published to the PowerShell Gallery
        - Download : The module & all of its dependencies can be downloaded
        - Import   : The module imports, every RequiredModules entry is loaded from the
                     downloaded folder, & no two wrappers export the same command
        - Pinned   : Every RequiredModules entry of the published manifest is the latest
                     version available in the PowerShell Gallery
        - Wrapper  : Each required module can also be downloaded & imported on its own

    Nothing is installed into the user or system module folders.

    The script works on Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS.
    The script exits with 1 when any check fails.

    When the script runs in GitHub Actions the results are added to the job summary.

.PARAMETER ModuleName
    The name of the module to test

    Default value: Celerium

.PARAMETER Repository
    The name of the PowerShell repository to download the modules from

    Default value: PSGallery

.PARAMETER ResultPath
    The path of the JSON file that the results are written to

    Default value: build\<ModuleName>_GalleryInstall_Results.json

.EXAMPLE
    .\Test-GalleryInstall.ps1

    Downloads & imports the published Celerium module & every required module

.EXAMPLE
    .\Test-GalleryInstall.ps1 -ModuleName Celerium -ResultPath .\results.json -Verbose

    Writes the results to a custom path & shows progress information

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$Repository = 'PSGallery',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ResultPath = (Join-Path -Path $PSScriptRoot -ChildPath "$($ModuleName)_GalleryInstall_Results.json")
)

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

#Region     [ Functions ]

function Add-CheckResult {
    param (
        [string]$Check,
        [string]$Target,
        [bool]$Passed,
        [string]$Detail
    )

    $Status = if ($Passed) { 'Passed' } else { 'Failed' }
    Write-Verbose " -       - $Status : $Check : $Target : $Detail"

    $script:Results.Add([PSCustomObject]@{ Check = $Check; Target = $Target; Status = $Status; Detail = $Detail })
}

function Save-GalleryModule {
    # Downloads a module & its dependencies into a new folder, returns the folder
    param (
        [string]$Name,
        [string]$Label
    )

    $Path = Join-Path -Path $script:ModulesRoot -ChildPath $Label
    New-Item -Path $Path -ItemType Directory -Force | Out-Null

    Save-Module -Name $Name -Path $Path -Repository $Repository -Force -ErrorAction Stop

    return $Path
}

function Test-IsolatedImport {
    # Imports a module in a new PowerShell process that can only see the downloaded modules
    param (
        [string]$Name,
        [string]$ModulesPath
    )

    $PowerShellExe = [Diagnostics.Process]::GetCurrentProcess().MainModule.FileName

    Push-Location -Path $script:RunPath
    try {
        $Output = & $PowerShellExe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:ChildScript -Name $Name -ModulesPath $ModulesPath 2>&1
    }
    finally {
        Pop-Location
    }

    $Line = @($Output | ForEach-Object { "$_" } | Where-Object { $_ -like 'RESULT:*' }) | Select-Object -Last 1
    if (-not $Line) { throw "The import of [ $Name ] did not return a result: $(($Output | Out-String).Trim())" }

    return ($Line.Substring(7) | ConvertFrom-Json)
}

#EndRegion  [ Functions ]

#Region     [ Prerequisites ]

$Results = New-Object System.Collections.Generic.List[object]

try {

    if ($PSEdition -eq 'Desktop') {

        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

        $PackageProvider = Get-PackageProvider -ListAvailable | Where-Object { $_.Name -eq 'NuGet' -and $_.Version -ge [version]'2.8.5.201' }
        if ($null -eq $PackageProvider) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force > $null
        }

    }

    if ((Get-PSRepository -Name $Repository -ErrorAction Stop).InstallationPolicy -ne 'Trusted') {
        Set-PSRepository -Name $Repository -InstallationPolicy Trusted
    }

    $WorkPath       = Join-Path -Path ([IO.Path]::GetTempPath()) -ChildPath "celerium-gallery-$([guid]::NewGuid().ToString('N'))"
    $ModulesRoot    = Join-Path -Path $WorkPath -ChildPath 'modules'
    $RunPath        = Join-Path -Path $WorkPath -ChildPath 'run'
    $ChildScript    = Join-Path -Path $WorkPath -ChildPath 'Import-Module.ps1'

    New-Item -Path $ModulesRoot, $RunPath -ItemType Directory -Force | Out-Null

    # The script that imports a module in an isolated process, it is kept outside the downloaded modules
    Set-Content -Path $ChildScript -Encoding UTF8 -Value @'
param ([string]$Name, [string]$ModulesPath)

$ErrorActionPreference = 'Stop'

<<<<<<< HEAD
# Windows PowerShell 5.1 stops at 4096 functions & aliases, the wrapper modules expose more than that together
if ($PSEdition -eq 'Desktop') {
    $global:MaximumFunctionCount    = 32768
    $global:MaximumAliasCount       = 32768
}

=======
>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c
# PowerShell adds the user & shared module folders when it starts, only the downloaded modules & the built-in modules may be visible
$env:PSModulePath = (@($ModulesPath, (Join-Path -Path $PSHOME -ChildPath 'Modules')) -join [IO.Path]::PathSeparator)

$Result = [ordered]@{ Name = $Name; Imported = $false; Error = $null; Loaded = @(); Duplicates = @(); NotLoaded = @(); CommandCount = 0 }

try {

    Import-Module -Name $Name -Force

    $Modules = @(Get-Module -Name 'Celerium*')
    $Result.Imported = $true
    $Result.Loaded = @($Modules | ForEach-Object {
        [ordered]@{
            Name            = $_.Name
            Version         = $_.Version.ToString()
            FromDownload    = $_.ModuleBase.StartsWith($ModulesPath, [StringComparison]::OrdinalIgnoreCase)
            FunctionCount   = $_.ExportedFunctions.Count
        }
    })

    # Commands that are exported by more than one module replace each other
    $Commands = foreach ($Module in $Modules) { foreach ($Command in $Module.ExportedCommands.Keys) { [PSCustomObject]@{ Module = $Module.Name; Command = $Command } } }
    $Result.Duplicates = @($Commands | Group-Object -Property Command | Where-Object { $_.Count -gt 1 } | ForEach-Object { "$($_.Name) ($(($_.Group.Module) -join ', '))" })

    if ($Name -eq 'Celerium' -and (Get-Command -Name Get-CeleriumDependency -ErrorAction SilentlyContinue)) {
        $Result.NotLoaded   = @(Get-CeleriumDependency | Where-Object { -not $_.IsLoaded } | ForEach-Object { $_.Name })
        $Result.CommandCount = @(Get-CeleriumCommand).Count
    }

}
catch {
    $Result.Error = $_.Exception.Message
}

"RESULT:$($Result | ConvertTo-Json -Depth 5 -Compress)"
'@

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Prerequisites ]

#Region     [ Main Code ]

try {

    Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Finding the latest [ $ModuleName ]"

    $Latest = $null
    try {
        $Latest = Find-Module -Name $ModuleName -Repository $Repository -ErrorAction Stop
        Add-CheckResult -Check 'Latest' -Target $ModuleName -Passed $true -Detail "Published version $($Latest.Version)"
    }
    catch { Add-CheckResult -Check 'Latest' -Target $ModuleName -Passed $false -Detail $_.Exception.Message }

    $SavedPath      = $null
    $RequiredNames  = @()

    if ($Latest) {

        Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Downloading [ $ModuleName $($Latest.Version) ] & its dependencies"

        try {
            $SavedPath = Save-GalleryModule -Name $ModuleName -Label $ModuleName

            $Manifest       = Import-PowerShellDataFile -Path (Join-Path -Path $SavedPath -ChildPath "$ModuleName/$($Latest.Version -replace '-.*$')/$ModuleName.psd1")
            $RequiredNames  = @($Manifest.RequiredModules | ForEach-Object { if ($_ -is [hashtable]) { $_.ModuleName } else { [string]$_ } })

            $Missing = @($RequiredNames | Where-Object { -not (Test-Path -Path (Join-Path -Path $SavedPath -ChildPath $_)) })
            if ($Missing) { throw "The following required modules were not downloaded: $($Missing -join ', ')" }

            Add-CheckResult -Check 'Download' -Target $ModuleName -Passed $true -Detail "Downloaded with $($RequiredNames.Count) required modules"
        }
        catch {
            $SavedPath = $null
            Add-CheckResult -Check 'Download' -Target $ModuleName -Passed $false -Detail $_.Exception.Message
        }

    }

    if ($SavedPath) {

        Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Importing [ $ModuleName ]"

        try {
            $Import = Test-IsolatedImport -Name $ModuleName -ModulesPath $SavedPath
            if (-not $Import.Imported) { throw $Import.Error }

            $LoadedNames    = @($Import.Loaded | ForEach-Object { $_.Name })
            $NotLoaded      = @($RequiredNames | Where-Object { $_ -notin $LoadedNames }) + @($Import.NotLoaded)
            $Outside        = @($Import.Loaded | Where-Object { -not $_.FromDownload } | ForEach-Object { $_.Name })
            $Empty          = @($Import.Loaded | Where-Object { $_.Name -ne $ModuleName -and $_.FunctionCount -lt 1 } | ForEach-Object { $_.Name })

            if ($NotLoaded)             { throw "Required modules that are not loaded: $($NotLoaded -join ', ')" }
            if ($Outside)               { throw "Modules that were not loaded from the downloaded folder: $($Outside -join ', ')" }
            if ($Empty)                 { throw "Modules that export no functions: $($Empty -join ', ')" }
            if ($Import.Duplicates)     { throw "Commands exported by more than one module: $($Import.Duplicates -join '; ')" }

            Add-CheckResult -Check 'Import' -Target $ModuleName -Passed $true -Detail "$($Import.Loaded.Count) modules loaded with $(($Import.Loaded | Measure-Object -Property FunctionCount -Sum).Sum) functions"
        }
        catch { Add-CheckResult -Check 'Import' -Target $ModuleName -Passed $false -Detail $_.Exception.Message }

        Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Comparing the RequiredModules to the latest published versions"

        foreach ($Required in @($Manifest.RequiredModules)) {

            $RequiredName       = if ($Required -is [hashtable]) { $Required.ModuleName } else { [string]$Required }
            $RequiredVersion    = if ($Required -is [hashtable]) { $Required.ModuleVersion } else { $null }

            try {
                $RequiredLatest = Find-Module -Name $RequiredName -Repository $Repository -ErrorAction Stop
                $LatestVersion  = [version]($RequiredLatest.Version -replace '-.*$')

                if (-not $RequiredVersion)                              { throw "No version is required, the latest is $LatestVersion" }
                if ([version]$RequiredVersion -lt $LatestVersion)       { throw "Requires $RequiredVersion but $LatestVersion is published" }

                Add-CheckResult -Check 'Pinned' -Target $RequiredName -Passed $true -Detail "Requires the latest version $RequiredVersion"
            }
            catch { Add-CheckResult -Check 'Pinned' -Target $RequiredName -Passed $false -Detail $_.Exception.Message }

        }

    }

    Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Downloading & importing each required module on its own"

    foreach ($RequiredName in $RequiredNames) {

        try {
            $Path   = Save-GalleryModule -Name $RequiredName -Label "wrapper-$RequiredName"
            $Import = Test-IsolatedImport -Name $RequiredName -ModulesPath $Path
            if (-not $Import.Imported) { throw $Import.Error }

            $Module = $Import.Loaded | Where-Object { $_.Name -eq $RequiredName }
            if (-not $Module.FromDownload)      { throw 'The module was not loaded from the downloaded folder' }
            if ($Module.FunctionCount -lt 1)    { throw 'The module exports no functions' }

            Add-CheckResult -Check 'Wrapper' -Target $RequiredName -Passed $true -Detail "Version $($Module.Version) exports $($Module.FunctionCount) functions"
        }
        catch { Add-CheckResult -Check 'Wrapper' -Target $RequiredName -Passed $false -Detail $_.Exception.Message }

    }

}
catch {
    Add-CheckResult -Check 'Script' -Target $ModuleName -Passed $false -Detail $_.Exception.Message
}
finally {
    if ($WorkPath -and (Test-Path -Path $WorkPath)) { Remove-Item -Path $WorkPath -Recurse -Force -ErrorAction SilentlyContinue }
}

#EndRegion  [ Main Code ]

#Region     [ Results ]

$Failed = @($Results | Where-Object { $_.Status -eq 'Failed' })

$Results | Format-Table -AutoSize -Wrap | Out-String -Width 200 | Write-Host

try {
    $ResultFolder = Split-Path -Path $ResultPath -Parent
    if ($ResultFolder -and -not (Test-Path -Path $ResultFolder)) { New-Item -Path $ResultFolder -ItemType Directory -Force | Out-Null }

    [PSCustomObject]@{
        Module          = $ModuleName
        Date            = (Get-Date).ToUniversalTime().ToString('o')
        PSEdition       = $PSEdition
        PSVersion       = $PSVersionTable.PSVersion.ToString()
        Passed          = $Results.Count - $Failed.Count
        Failed          = $Failed.Count
        Results         = $Results
    } | ConvertTo-Json -Depth 5 | Set-Content -Path $ResultPath -Encoding UTF8
}
catch { Write-Warning "The results could not be saved to [ $ResultPath ]: $($_.Exception.Message)" }

if ($env:GITHUB_STEP_SUMMARY) {

    $Summary = New-Object System.Collections.Generic.List[string]
    $Summary.Add("### $ModuleName gallery check - PowerShell $($PSVersionTable.PSVersion) ($PSEdition) on $($env:RUNNER_OS)")
    $Summary.Add('')
    $Summary.Add("**$($Results.Count - $Failed.Count)** passed, **$($Failed.Count)** failed")
    $Summary.Add('')
    $Summary.Add('| Status | Check | Target | Detail |')
    $Summary.Add('|--------|-------|--------|--------|')
    foreach ($Result in $Results) {
        $Icon = if ($Result.Status -eq 'Passed') { ':white_check_mark:' } else { ':x:' }
        $Summary.Add("| $Icon | $($Result.Check) | $($Result.Target) | $(($Result.Detail -replace '\|', '/') -replace '\r?\n', ' ') |")
    }
    Add-Content -Path $env:GITHUB_STEP_SUMMARY -Value $Summary
}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

if ($Failed.Count -gt 0) {
    Write-Error "$($Failed.Count) of $($Results.Count) checks failed"
    exit 1
}

#EndRegion  [ Results ]
