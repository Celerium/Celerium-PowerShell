function Get-CeleriumCommand {
<#
    .SYNOPSIS
        Gets the commands of the Celerium PowerShell wrapper modules

    .DESCRIPTION
        The Get-CeleriumCommand cmdlet lists the functions that are exposed by the
        modules listed in the RequiredModules of the Celerium manifest
        (Celerium.AutoTask, Celerium.Auvik, Celerium.DarkWebID, Celerium.DattoBCDR,
        Celerium.DattoEDR, Celerium.DattoRMM, Celerium.Duo, Celerium.GitHub, Celerium.Inky,
        Celerium.ITGlue, Celerium.KQM, Celerium.MyITProcess, Celerium.RocketCyber,
        Celerium.SentinelOne, Celerium.Shodan, & Celerium.vPenTest) which are imported with Celerium

        The name of a function is built from the HTTP method of the API call
            GET     -> Get-*
            POST    -> New-*
            PUT     -> Set-*
            PATCH   -> Set-*
            DELETE  -> Remove-*

    .PARAMETER Api
        Defines which API wrapper module to return commands from

        Default value: All

        Allowed values:
        'All' or the name of a wrapper without Celerium., such as 'AutoTask', 'Auvik', 'DattoBCDR',
        'DattoEDR', 'DattoRMM', 'GitHub', 'Inky', 'ITGlue', 'KQM', 'MyITProcess',
        'RocketCyber', 'SentinelOne', or 'vPenTest'

    .PARAMETER Name
        Defines one or more command names to return, wildcards are supported

        Default value: *

    .PARAMETER Verb
        Defines one or more verbs to return commands for, such as Get or New

    .EXAMPLE
        Get-CeleriumCommand

        Returns every command of every wrapper module

    .EXAMPLE
        Get-CeleriumCommand -Api ITGlue -Name *Organization*

        Returns every ITGlue command that has Organization in its name

    .EXAMPLE
        Get-CeleriumCommand -Verb New, Set, Remove

        Returns the commands that write data

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium-PowerShell/site/Commands/Get-CeleriumCommand.html
#>

    [CmdletBinding()]
    [Alias('Get-clCommand')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'The argument completer receives parameters that are not needed')]
    param (
        [Parameter(Mandatory = $false)]
        [ArgumentCompleter({
            param ($CommandName, $ParameterName, $WordToComplete)
            @('All') + @(Get-CeleriumDependency | ForEach-Object { $_.Api }) | Where-Object { $_ -like "$WordToComplete*" }
        })]
        [ValidateScript({
            if ($_ -eq 'All' -or $_ -in @(Get-CeleriumDependency | ForEach-Object { $_.Api })) { return $true }
            throw "[ $_ ] is not a wrapper module of Celerium, use [ All ] or the name of a wrapper without Celerium."
        })]
        [string]$Api = 'All',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Name = '*',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Verb
    )

    begin {}

    process {

        try {

            $Dependencies = @(Get-CeleriumDependency -ErrorAction Stop | Where-Object { $Api -eq 'All' -or $_.Api -eq $Api })

            foreach ($Dependency in $Dependencies) {

                $Module = Get-Module -Name $Dependency.Name | Sort-Object -Property Version -Descending | Select-Object -First 1
                if (-not $Module) {
                    Write-Warning "The [ $($Dependency.Name) ] module is not loaded"
                    continue
                }

                foreach ($Function in ($Module.ExportedFunctions.Values | Sort-Object -Property Name)) {

                    $FunctionVerb, $FunctionNoun = $Function.Name -split '-', 2

                    if (-not ($Name | Where-Object { $Function.Name -like $_ })) { continue }
                    if ($Verb -and $FunctionVerb -notin $Verb) { continue }

                    $Alias = @($Module.ExportedAliases.Values | Where-Object { $_.ResolvedCommandName -eq $Function.Name } | ForEach-Object { $_.Name })

                    [PSCustomObject]@{
                        Name            = $Function.Name
                        Verb            = $FunctionVerb
                        Noun            = $FunctionNoun
                        Api             = $Dependency.Api
                        Alias           = $Alias
                        ModuleName      = $Module.Name
                        ModuleVersion   = $Module.Version
                    }

                }

            }

        }
        catch {
            Write-Error $_
        }

    }

    end {}

}
