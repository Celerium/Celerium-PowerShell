---
external help file: Celerium-help.xml
Module Name: Celerium
online version: https://github.com/Celerium/Celerium-PowerShell
schema: 2.0.0
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium-PowerShell/refs/heads/main/.github/images/PoSHGallery_PowerShell.png" alt="Celerium" width="200"></a>
  <br>
  Celerium
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium-PowerShell/refs/heads/main/.github/images/Celerium_PoSHGitHub_PowerShell.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium-PowerShell/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium-PowerShell/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## About The Project

[Celerium](https://www.powershellgallery.com/packages/Celerium) PowerShell - A collection of modules, functions, scripts, and more to help automate, audit, and manage your IT environment.

The Celerium module installs & imports every PowerShell wrapper that is listed in the `RequiredModules` of its manifest. After `Import-Module -Name Celerium` every function of every wrapper is available.

| Module | Description | PowerShell Gallery | Documentation |
| ---------------------- | ------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| Celerium.AutoTask | PowerShell wrapper for the [Autotask API](https://autotask.net/help/developerhelp/Content/APIs/REST/REST_API_Home.htm) | [![PoshGallery_Version][PoshGallery_Version-shield-AutoTask]][PoshGallery_Version-url-AutoTask] | [GitHub Pages](https://celerium.github.io/Celerium.AutoTask/) |
| Celerium.Auvik | PowerShell wrapper for the [Auvik API](https://auvikapi.us1.my.auvik.com/docs) | [![PoshGallery_Version][PoshGallery_Version-shield-Auvik]][PoshGallery_Version-url-Auvik] | [GitHub Pages](https://celerium.github.io/Celerium.Auvik/) |
| Celerium.DarkWebID | PowerShell wrapper for the [Dark Web ID REST API](https://github.com/Celerium/Celerium.DarkWebID) | [![PoshGallery_Version][PoshGallery_Version-shield-DarkWebID]][PoshGallery_Version-url-DarkWebID] | [GitHub Pages](https://celerium.github.io/Celerium.DarkWebID/) |
| Celerium.DattoBCDR | PowerShell wrapper for the [DattoBCDR API](https://celerium.github.io/Celerium.DattoBCDR/) | [![PoshGallery_Version][PoshGallery_Version-shield-DattoBCDR]][PoshGallery_Version-url-DattoBCDR] | [GitHub Pages](https://celerium.github.io/Celerium.DattoBCDR/) |
| Celerium.DattoEDR | PowerShell wrapper for the [Datto EDR API](https://github.com/Celerium/Celerium.DattoEDR/blob/main/docs/DattoEDR-1.0.0.json) | [![PoshGallery_Version][PoshGallery_Version-shield-DattoEDR]][PoshGallery_Version-url-DattoEDR] | [GitHub Pages](https://celerium.github.io/Celerium.DattoEDR/) |
| Celerium.DattoRMM | PowerShell wrapper for the [DattoRMM API](https://rmm.datto.com/help/en/Content/2SETUP/APIv2.htm) | [![PoshGallery_Version][PoshGallery_Version-shield-DattoRMM]][PoshGallery_Version-url-DattoRMM] | [GitHub Pages](https://celerium.github.io/Celerium.DattoRMM/) |
| Celerium.Duo | PowerShell wrapper for the [Duo Admin API](https://duo.com/docs/adminapi) | [![PoshGallery_Version][PoshGallery_Version-shield-Duo]][PoshGallery_Version-url-Duo] | [GitHub Pages](https://celerium.github.io/Celerium.Duo/) |
| Celerium.GitHub | PowerShell wrapper for the [GitHub API](https://docs.github.com/en/rest) | [![PoshGallery_Version][PoshGallery_Version-shield-GitHub]][PoshGallery_Version-url-GitHub] | [GitHub Pages](https://celerium.github.io/Celerium.GitHub/) |
| Celerium.Inky | PowerShell wrapper for the [Inky API](https://docs.inkyphishfence.com/api) | [![PoshGallery_Version][PoshGallery_Version-shield-Inky]][PoshGallery_Version-url-Inky] | [GitHub Pages](https://celerium.github.io/Celerium.Inky/) |
| Celerium.ITGlue | PowerShell wrapper for the [ITGlue API](https://api.itglue.com/developer) | [![PoshGallery_Version][PoshGallery_Version-shield-ITGlue]][PoshGallery_Version-url-ITGlue] | [GitHub Pages](https://celerium.github.io/Celerium.ITGlue/) |
| Celerium.KQM | PowerShell wrapper for the [Kaseya Quote Manager (KQM) API](https://api.kaseyaquotemanager.com/docs/index.html) | [![PoshGallery_Version][PoshGallery_Version-shield-KQM]][PoshGallery_Version-url-KQM] | [GitHub Pages](https://celerium.github.io/Celerium.KQM/) |
| Celerium.MyITProcess | PowerShell wrapper for the [MyITProcess API](https://reporting.live.myitprocess.com/index.html) | [![PoshGallery_Version][PoshGallery_Version-shield-MyITProcess]][PoshGallery_Version-url-MyITProcess] | [GitHub Pages](https://celerium.github.io/Celerium.MyITProcess/) |
| Celerium.RocketCyber | PowerShell wrapper for the [RocketCyber API](https://api-doc.rocketcyber.com/#intro) | [![PoshGallery_Version][PoshGallery_Version-shield-RocketCyber]][PoshGallery_Version-url-RocketCyber] | [GitHub Pages](https://celerium.github.io/Celerium.RocketCyber/) |
| Celerium.SentinelOne | PowerShell wrapper for the [SentinelOne API](https://github.com/Celerium/Celerium.SentinelOne) | [![PoshGallery_Version][PoshGallery_Version-shield-SentinelOne]][PoshGallery_Version-url-SentinelOne] | [GitHub Pages](https://celerium.github.io/Celerium.SentinelOne/) |
| Celerium.Shodan | PowerShell wrapper for the [Shodan REST API & InternetDB API](https://www.shodan.io/) | [![PoshGallery_Version][PoshGallery_Version-shield-Shodan]][PoshGallery_Version-url-Shodan] | [GitHub Pages](https://celerium.github.io/Celerium.Shodan/) |
| Celerium.vPenTest | PowerShell wrapper for the [vPenTest API](https://app.vpentest.io/api/v3/docs) | [![PoshGallery_Version][PoshGallery_Version-shield-vPenTest]][PoshGallery_Version-url-vPenTest] | [GitHub Pages](https://celerium.github.io/Celerium.vPenTest/) |

- :book: **Celerium** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium-PowerShell/)
- :information_source: The wrappers are listed in the `RequiredModules` of the module manifest, so installing Celerium from the PowerShell Gallery installs them too.

- All commands, parameters, & variables use PascalCase
- Every function (public & private) is exposed when the module is imported and has a short alias, `cl` for the commands of this module (`Get-clCommand`)
- Write functions (`New-`, `Set-`, & `Remove-`) support `-WhatIf` & `-Confirm`

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium) with the following command:

```posh
Install-Module -Name Celerium
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/ci.yml).
- :information_source: The published module is also downloaded & imported every week on all of them by the [Gallery check workflow](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/gallery-check.yml), which also verifies that the `RequiredModules` are the latest versions in the PowerShell Gallery.
- :information_source: If PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium* from the build folder, together with the wrapper modules, into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

- :warning: Windows PowerShell 5.1 only allows 4096 functions & aliases per session by default and the wrapper modules expose more than that together. Raise the limits before importing, PowerShell 7+ has no limit & does not need this. Add the two lines to your profile to make it permanent.

```posh
# Windows PowerShell 5.1 only
$MaximumFunctionCount = 32768
$MaximumAliasCount    = 32768

Import-Module -Name Celerium

# Every wrapper is loaded
Get-Module -Name Celerium*
```

- A full list of the commands of every wrapper can be retrieved by running `Get-CeleriumCommand`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-CeleriumCommand -Full
Get-Help Get-ITGlueOrganization -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

Each wrapper stores its own settings, follow the setup of the wrapper that you want to use.

- [Celerium.AutoTask](https://github.com/Celerium/Celerium.AutoTask#initial-setup)
- [Celerium.Auvik](https://github.com/Celerium/Celerium.Auvik#initial-setup)
- [Celerium.DarkWebID](https://github.com/Celerium/Celerium.DarkWebID#initial-setup)
- [Celerium.DattoBCDR](https://github.com/Celerium/Celerium.DattoBCDR#initial-setup)
- [Celerium.DattoEDR](https://github.com/Celerium/Celerium.DattoEDR#initial-setup)
- [Celerium.DattoRMM](https://github.com/Celerium/Celerium.DattoRMM#initial-setup)
- [Celerium.Duo](https://github.com/Celerium/Celerium.Duo#initial-setup)
- [Celerium.GitHub](https://github.com/Celerium/Celerium.GitHub#initial-setup)
- [Celerium.Inky](https://github.com/Celerium/Celerium.Inky#initial-setup)
- [Celerium.ITGlue](https://github.com/Celerium/Celerium.ITGlue#initial-setup)
- [Celerium.KQM](https://github.com/Celerium/Celerium.KQM#initial-setup)
- [Celerium.MyITProcess](https://github.com/Celerium/Celerium.MyITProcess#initial-setup)
- [Celerium.RocketCyber](https://github.com/Celerium/Celerium.RocketCyber#initial-setup)
- [Celerium.SentinelOne](https://github.com/Celerium/Celerium.SentinelOne#initial-setup)
- [Celerium.Shodan](https://github.com/Celerium/Celerium.Shodan#initial-setup)
- [Celerium.vPenTest](https://github.com/Celerium/Celerium.vPenTest#initial-setup)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

```posh
# List every command of every wrapper
Get-CeleriumCommand

# Only the commands of one wrapper, that match a name, or that use a verb
Get-CeleriumCommand -Api ITGlue -Name *Organization*
Get-CeleriumCommand -Verb New, Set, Remove

# Show the modules that are installed with Celerium & the versions that are loaded
Get-CeleriumDependency
```

### Supported functions

|Category     |Function                  |Description                                                                     |
|-------------|--------------------------|--------------------------------------------------------------------------------|
|Commands     |Get-CeleriumCommand       |Lists the commands of the wrapper modules                                       |
|Dependencies |Get-CeleriumDependency    |Lists the wrapper modules that are required by Celerium & their loaded versions |

The commands of the wrappers are documented by their own projects, see the table above.

### Automatic updates

The [Update required modules](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/update-required-modules.yml) workflow checks the PowerShell Gallery every 6 hours. When a new version of any required module is released the workflow

1. Raises the minimum version in the `RequiredModules` of the module manifest & the patch version of Celerium
2. Builds & tests the module
3. Commits the change to the *main* branch
4. Publishes the new version of Celerium to the PowerShell Gallery

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium-PowerShell/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium-PowerShell/tree/main/.github/workflows).

|Folder    |Description                                                                                 |
|----------|--------------------------------------------------------------------------------------------|
|Celerium  |The module, every private & public function is exposed when the module is imported         |
|build     |The scripts to install the prerequisites, build, test, document, & publish the module        |
|docs      |The GitHub pages documentation that is generated by the scripts in the build folder          |
|tests     |The Pester tests                                                                             |

|Script                          |Description                                                                                                                         |
|--------------------------------|------------------------------------------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1       |Installs (or updates to) the latest stable ModuleBuilder, Pester, platyPS, & PSScriptAnalyzer, then runs Install-RequiredModules.ps1 |
|Install-RequiredModules.ps1     |Installs the `RequiredModules` of the manifest from the PowerShell Gallery, a local folder, or GitHub                                 |
|Invoke-ModuleBuild.ps1          |Builds the module into `build/Celerium/<version>`                                                                                   |
|Invoke-PesterTests.ps1          |Runs the Pester tests against the source or built module                                                                            |
|Invoke-HelpContent.ps1          |Regenerates the GitHub pages documentation in `docs`                                                                                |
|Invoke-RequiredModulesUpdate.ps1|Raises the `RequiredModules` versions to the latest versions in the PowerShell Gallery                                              |
|Publish-CeleriumModule.ps1      |Publishes the built module to the PowerShell Gallery                                                                                |

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-ModuleBuild.ps1 -Version 1.9.0
./build/Invoke-PesterTests.ps1 -Version 1.9.0 -BuildTarget built
```

| Workflow                                                                                                                               | Description                                                                                         |
|----------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|
| [ci.yml](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/ci.yml)                                           | Builds & tests on Windows PowerShell 5.1, & PowerShell 7+ on Windows, Linux, & macOS                |
| [powershell.yml](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/powershell.yml)                           | PSScriptAnalyzer security scan                                                                      |
| [docs.yml](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/docs.yml)                                       | Regenerates the GitHub pages documentation                                                          |
| [release.yml](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/release.yml)                                 | Builds, tests, creates a GitHub release, & publishes to the PowerShell Gallery for a `v1.9.0` tag   |
| [update-required-modules.yml](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/workflows/update-required-modules.yml) | Updates the module when a required module has a new version                                         |

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium-PowerShell/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium-PowerShell/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium-PowerShell/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium-PowerShell/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/Celerium/Celerium-PowerShell/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium-PowerShell/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/Celerium/Celerium-PowerShell?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium-PowerShell/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium

[PoshGallery_Version-shield-AutoTask]:        https://img.shields.io/powershellgallery/v/Celerium.AutoTask?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-AutoTask]:           https://www.powershellgallery.com/packages/Celerium.AutoTask
[PoshGallery_Version-shield-Auvik]:           https://img.shields.io/powershellgallery/v/Celerium.Auvik?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-Auvik]:              https://www.powershellgallery.com/packages/Celerium.Auvik
[PoshGallery_Version-shield-DarkWebID]:       https://img.shields.io/powershellgallery/v/Celerium.DarkWebID?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-DarkWebID]:          https://www.powershellgallery.com/packages/Celerium.DarkWebID
[PoshGallery_Version-shield-DattoBCDR]:       https://img.shields.io/powershellgallery/v/Celerium.DattoBCDR?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-DattoBCDR]:          https://www.powershellgallery.com/packages/Celerium.DattoBCDR
[PoshGallery_Version-shield-DattoEDR]:        https://img.shields.io/powershellgallery/v/Celerium.DattoEDR?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-DattoEDR]:           https://www.powershellgallery.com/packages/Celerium.DattoEDR
[PoshGallery_Version-shield-DattoRMM]:        https://img.shields.io/powershellgallery/v/Celerium.DattoRMM?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-DattoRMM]:           https://www.powershellgallery.com/packages/Celerium.DattoRMM
[PoshGallery_Version-shield-Duo]:             https://img.shields.io/powershellgallery/v/Celerium.Duo?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-Duo]:                https://www.powershellgallery.com/packages/Celerium.Duo
[PoshGallery_Version-shield-GitHub]:          https://img.shields.io/powershellgallery/v/Celerium.GitHub?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-GitHub]:             https://www.powershellgallery.com/packages/Celerium.GitHub
[PoshGallery_Version-shield-Inky]:            https://img.shields.io/powershellgallery/v/Celerium.Inky?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-Inky]:               https://www.powershellgallery.com/packages/Celerium.Inky
[PoshGallery_Version-shield-ITGlue]:          https://img.shields.io/powershellgallery/v/Celerium.ITGlue?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-ITGlue]:             https://www.powershellgallery.com/packages/Celerium.ITGlue
[PoshGallery_Version-shield-KQM]:             https://img.shields.io/powershellgallery/v/Celerium.KQM?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-KQM]:                https://www.powershellgallery.com/packages/Celerium.KQM
[PoshGallery_Version-shield-MyITProcess]:     https://img.shields.io/powershellgallery/v/Celerium.MyITProcess?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-MyITProcess]:        https://www.powershellgallery.com/packages/Celerium.MyITProcess
[PoshGallery_Version-shield-RocketCyber]:     https://img.shields.io/powershellgallery/v/Celerium.RocketCyber?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-RocketCyber]:        https://www.powershellgallery.com/packages/Celerium.RocketCyber
[PoshGallery_Version-shield-SentinelOne]:     https://img.shields.io/powershellgallery/v/Celerium.SentinelOne?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-SentinelOne]:        https://www.powershellgallery.com/packages/Celerium.SentinelOne
[PoshGallery_Version-shield-Shodan]:          https://img.shields.io/powershellgallery/v/Celerium.Shodan?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-Shodan]:             https://www.powershellgallery.com/packages/Celerium.Shodan
[PoshGallery_Version-shield-vPenTest]:        https://img.shields.io/powershellgallery/v/Celerium.vPenTest?include_prereleases&style=for-the-badge
[PoshGallery_Version-url-vPenTest]:           https://www.powershellgallery.com/packages/Celerium.vPenTest

[contributors-shield]:              https://img.shields.io/github/contributors/Celerium/Celerium-PowerShell?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium-PowerShell/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/Celerium/Celerium-PowerShell?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium-PowerShell/network/members

[stars-shield]:                     https://img.shields.io/github/stars/Celerium/Celerium-PowerShell?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium-PowerShell/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium-PowerShell?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium-PowerShell/issues
