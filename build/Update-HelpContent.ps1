function Update-HelpContent {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-HelpContent.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2022-11-26
        EMAIL:   celerium@celerium.org
        Updated: 2026-11-15

    TODO:
    Find a better way to make\update the main module file, as of 2022-11 this script double generates markdown files
    When run with PowerShell 7, examples with comma separated values turn into line breaks
    See about cross platform cab file generation

.SYNOPSIS
    Updates or creates markdown help files

.DESCRIPTION
    The Update-HelpContent script updates or creates markdown help files which are
    used by both Github pages and as external help.

    The markdown documents created contain metadata that GitHub pages directly use
    to build its entire documentation structure\site.

    The category of a function is the name of the folder (below Public or Private)
    that the function is stored in and the functions of a category are grouped by verb.

    This also generates external XML\cab help files.
        - 2022-11: More research is needed to fully implement external help

.PARAMETER ModuleName
    The name of the module to generate help documents for

    Example: Celerium

.PARAMETER HelpDocsPath
    Location to store the markdown help docs

    All markdown help docs should be located outside the module folder.
    Reference:
        Yes - "Celerium\docs"
        NO  - "Celerium\Celerium\docs"

    Example: "C:\Celerium\Projects\Celerium\docs"

.PARAMETER GitHubPageUri
    Base url of the modules github pages

    Example: "https://celerium.github.io/Celerium-PowerShell"

.PARAMETER ShowHelpDocs
    Opens the directory with the HelpDocs when completed

.EXAMPLE
    .\Update-HelpContent.ps1
        -ModuleName Celerium
        -HelpDocsPath "C:\Celerium\Projects\Celerium\docs"
        -GitHubPageUri "https://celerium.github.io/Celerium-PowerShell"

    Updates markdown docs and external help files

    No progress information is sent to the console while the script is running.

.EXAMPLE
    .\Update-HelpContent.ps1
        -ModuleName Celerium
        -HelpDocsPath "C:\Celerium\Projects\Celerium\docs"
        -GitHubPageUri "https://celerium.github.io/Celerium-PowerShell"
        -Verbose

    Updates markdown docs and external help files

    Progress information is sent to the console while the script is running.

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Region  [ Parameters ]

[CmdletBinding()]
param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName,

        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$HelpDocsPath,

        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$GitHubPageUri,

        [Parameter(Mandatory=$false)]
        [switch]$ShowHelpDocs
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm) - [ $($PSCmdlet.ParameterSetName) ]"
Write-Verbose ''

Write-Verbose " - (1/4) - $(Get-Date -Format MM-dd-HH:mm) - Configuring prerequisites"

#Region     [ Prerequisites ]

$StartDate = Get-Date

#trim trailing slashes from urls
$HelpDocsPath   = $HelpDocsPath.TrimEnd('/', '\')
$GitHubPageUri  = $GitHubPageUri.TrimEnd('/', '\')

$ModulePage         = Join-Path -Path $HelpDocsPath -ChildPath "$ModuleName.md"
$TempFolder         = Join-Path -Path $HelpDocsPath -ChildPath "temp"
$SiteStructureFolder= Join-Path -Path $HelpDocsPath -ChildPath "site"
$ExternalHelp       = Join-Path -Path $HelpDocsPath -ChildPath "en-US"
$ExternalHelpCab    = Join-Path -Path $HelpDocsPath -ChildPath "cab"

$DocFolders = $HelpDocsPath,$TempFolder,$SiteStructureFolder,$ExternalHelp,$ExternalHelpCab

Try{

    if (Get-Module -Name platyPS -ListAvailable -Verbose:$false) {
        Import-Module -Name platyPS -Verbose:$false
    }
    else{
        throw "The platyPS module was not found"
    }

    $RootPath = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

        if (Test-Path -Path $ModulePsd1 ) {
            if ($PSEdition -eq 'Desktop') { $global:MaximumFunctionCount = 32768; $global:MaximumAliasCount = 32768 }
            Import-Module -Name $ModulePsd1 -Force -Verbose:$false
            $Commands = Get-Command -Module $ModuleName -ErrorAction Stop | Where-Object {$_.CommandType -eq 'Function'} | Sort-Object Name
        }
        else{
            throw "The [ $ModuleName ] module was not found"
        }

    ForEach ($Folder in $DocFolders) {

        if ( ($Folder -ne $HelpDocsPath) -and (Test-Path -Path $Folder -PathType Container) ) {
            Remove-Item -Path $Folder -Force -Recurse
            New-Item -Path $Folder -ItemType Directory > $null
        }
        else{
            if ( (Test-Path -Path $Folder -PathType Container) -eq $false ) {
                New-Item -Path $Folder -ItemType Directory > $null
            }
        }

    }

    # The category of a function is the folder it is stored in
    $SourceFiles = @(Get-ChildItem -Path (Join-Path -Path $ModulePath -ChildPath 'Public'), (Join-Path -Path $ModulePath -ChildPath 'Private') -Filter '*.ps1' -Recurse)

}
Catch{
    Write-Error $_
    exit 1
}

#EndRegion     [ Prerequisites ]

Write-Verbose " - (2/4) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating module document"

#Region     [ Base module help ]

New-MarkdownHelp -Module $ModuleName -WithModulePage -ModulePagePath $ModulePage -OutputFolder $TempFolder -Force > $null

    # platyPS is not able to parse the markdown of functions with a very large number of parameters
    try { Update-MarkdownHelpModule -Path $TempFolder -RefreshModulePage -ModulePagePath $ModulePage > $null }
    catch { Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ Update-MarkdownHelpModule ] failed, the module page that was generated by New-MarkdownHelp is used - $($_.Exception.Message.Split("`n")[0])" }

    Remove-Item -Path $TempFolder -Recurse -Force > $null

Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Updating module metadata"

#will change when external help is figured out
$DownloadLink = "$GitHubPageUri/docs/cab"

    #Add GitHub pages parent
    $Content = Get-Content -Path $ModulePage
    $NewContent = $Content -replace "Module Name", "parent: Home `nModule Name"
    $NewContent | Set-Content -Path $ModulePage

    #Adjust module download links
    $Content = Get-Content -Path $ModulePage
    $NewContent = $Content -replace "(?<=Download Help Link:).*", " $DownloadLink"
    $NewContent | Set-Content -Path $ModulePage

    #Adjust module description
    #Read the wrapper names from the manifest so the description never goes stale, entries are either a name or a hashtable with ModuleName
    $RequiredNames  = @( (Import-PowerShellDataFile -Path $ModulePsd1).RequiredModules | ForEach-Object { if ($_ -is [hashtable]) { $_.ModuleName } else { $_ } } )
    $RequiredList   = if ($RequiredNames.Count -gt 1) { ($RequiredNames[0..($RequiredNames.Count - 2)] -join ', ') + ', & ' + $RequiredNames[-1] } else { $RequiredNames -join '' }

    $ModuleDescription = "This PowerShell module installs & imports every PowerShell wrapper that is listed in its RequiredModules ($RequiredList) so that every function of every wrapper is available after a single import. The functions below are the commands of the Celerium module itself, the commands of the wrappers are documented by their own projects."

    $Content = Get-Content -Path $ModulePage -Raw
    [regex]$UpdateDescription = "{{ Fill in the Description }}"
    $NewContent = $UpdateDescription.replace($Content, "$ModuleDescription", 1)
    $NewContent | Set-Content -Path $ModulePage -NoNewline

    #Sync the GitHub pages home page with the README
    $ReadmePath = Join-Path -Path $RootPath -ChildPath 'README.md'
    if (Test-Path -Path $ReadmePath -PathType Leaf) {

        $HomeFrontMatter = @"
---
external help file: $ModuleName-help.xml
Module Name: $ModuleName
online version: https://github.com/Celerium/Celerium-PowerShell
schema: 2.0.0
title: Home
has_children: true
layout: default
nav_order: 1
---


"@
        # Written without a BOM so that Jekyll can read the front matter
        [System.IO.File]::WriteAllText( (Join-Path -Path $HelpDocsPath -ChildPath 'index.md'), ($HomeFrontMatter + [System.IO.File]::ReadAllText($ReadmePath)), [System.Text.UTF8Encoding]::new($false) )

    }

#EndRegion  [ Base module help ]

Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating [ $( ($Commands | Measure-Object).count) ] help documents"

#Region     [ Organize Markdown ]

$CategoryVerbs = @{}

ForEach ( $Cmdlet in $Commands ) {

    #Helps avoid files in use by another process error
    Start-Sleep -Milliseconds 50

    $SourceFile = $SourceFiles | Where-Object { $_.BaseName -eq $Cmdlet.Name } | Select-Object -First 1

    $Category = if ($SourceFile) { $SourceFile.Directory.Name } else { '_Unique' }
    $Verb     = $Cmdlet.Name.Split('-')[0]

    if ($null -eq $SourceFile) {
        Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - Unique command found, the source file of [ $($Cmdlet.Name) ] was not found"
    }

    $CategoryPath = Join-Path -Path $SiteStructureFolder -ChildPath $Category
        if ( (Test-Path -Path $CategoryPath -PathType Container) -eq $false ) {
            New-Item -Path $CategoryPath -ItemType Directory > $null
        }

    if (-not $CategoryVerbs.ContainsKey($Category)) { $CategoryVerbs[$Category] = [System.Collections.Generic.HashSet[string]]::new() }
    [void]$CategoryVerbs[$Category].Add($Verb)

    $OnlineVersion = "$GitHubPageUri/site/$Category/$($Cmdlet.Name).html"
    $NewMetadata = @{
        'title' = $($Cmdlet.Name)
        'parent' = $Verb
        'grand_parent' = $Category
    }
    New-MarkdownHelp -Command $Cmdlet -Metadata $NewMetadata -OnlineVersionUrl $OnlineVersion -OutputFolder $CategoryPath -Force > $null

    #Adjust module uri links
    $Content = Get-Content -Path $ModulePage
    $NewContent = $Content -replace [regex]::Escape($Cmdlet.Name + '.md'),"site/$Category/$($Cmdlet.Name + '.md')"
    $NewContent | Set-Content -Path $ModulePage

    #Adjust module powershell code fence
    $Content = Get-Content -Path $( Join-Path -Path $CategoryPath -ChildPath "$($Cmdlet.Name + '.md')" ) -Raw
    $NewContent = $Content -replace '(?m)(?<fence>^```)(?=\r?\n\w+)', "`${fence}powershell"
    $NewContent | Set-Content -Path $( Join-Path -Path $CategoryPath -ChildPath "$($Cmdlet.Name + '.md')" ) -NoNewline

}

#Region     [ Template Code ]

# Only the verbs that have functions get a verb page
ForEach ($Category in $CategoryVerbs.Keys) {

    $CategoryPath = Join-Path -Path $SiteStructureFolder -ChildPath $Category

    ForEach ($Verb in $CategoryVerbs[$Category]) {

        $VerbContents = @"
---
title: $Verb
parent: $Category
has_children: true
---
"@
        New-Item -Path (Join-Path -Path $CategoryPath -ChildPath "$Verb.md") -ItemType File -Value $VerbContents -Force > $null

    }

    $CategoryNames    = @($SourceFiles | Where-Object { $_.Directory.Name -eq $Category -and $_.BaseName -in $Commands.Name } | Sort-Object -Property BaseName | ForEach-Object { "- [$($_.BaseName)]($($_.BaseName).html)" })

    $IndexContents = @"
---
title: $Category
has_children: true
---

## $Category - command help & documentation

$($CategoryNames -join "`n")

The commands of the wrapper modules are documented in their own projects

- [Celerium.Auvik](https://celerium.github.io/Celerium.Auvik/)
- [Celerium.DattoBCDR](https://celerium.github.io/Celerium.DattoBCDR/)
- [Celerium.DattoRMM](https://celerium.github.io/Celerium.DattoRMM/)
- [Celerium.ITGlue](https://celerium.github.io/Celerium.ITGlue/)
- [Celerium.RocketCyber](https://celerium.github.io/Celerium.RocketCyber/)

Have a look around and if you would like to contribute please read over the [Contributing guide](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/CONTRIBUTING.md)
"@
    New-Item -Path (Join-Path -Path $CategoryPath -ChildPath 'index.md') -ItemType File -Value $IndexContents -Force > $null

}

#EndRegion  [ Template Code ]

#EndRegion  [ Organize Markdown ]

Write-Verbose " - (4/4) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating external help"

#Region     [ External Help ]

if ($IsWindows -or $PSEdition -eq 'Desktop') {

    $HelpFilePaths = [System.Collections.Generic.List[object]]::new()
    $HelpFiles = (Get-ChildItem -Path $SiteStructureFolder -Filter "*.md" -Recurse | Where-Object { $_.Name -notmatch '^(index|Get|New|Set|Remove|Add|Test|Export|Import|Invoke|ConvertTo|Initialize)\.md$' } | Sort-Object fullName).fullName

        ForEach ($File in $HelpFiles) {

            # platyPS is not able to parse the markdown of functions with a very large number of parameters
            if ((Select-String -Path $File -Pattern '^### -' | Measure-Object).Count -gt 250) {
                Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $(Split-Path -Path $File -Leaf) ] has too many parameters for platyPS, it is not added to the external help"
                continue
            }

            $HelpFilePaths.Add($File) > $null
        }

    New-ExternalHelp -Path $HelpFilePaths -OutputPath $ExternalHelp -Force > $null


    New-ExternalHelpCab -CabFilesFolder $ExternalHelp -LandingPagePath $ModulePage -OutputFolder $ExternalHelpCab -IncrementHelpVersion > $null

}
else{
    Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ New-ExternalHelpCab ] MakeCab.exe requirement is not compatible at this time"
}

#EndRegion  [ External Help ]

if (Get-Module -Name $ModuleName) {
    Remove-Module -Name $ModuleName -Force -Verbose:$false
}

#Open File Explorer to show doc output
if ($ShowHelpDocs) {
    Invoke-Item $HelpDocsPath
}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

}
