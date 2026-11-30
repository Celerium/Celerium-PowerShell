---
external help file: Celerium-help.xml
grand_parent: Commands
Module Name: Celerium
online version: https://celerium.github.io/Celerium-PowerShell/site/Commands/Get-CeleriumCommand.html
parent: Get
schema: 2.0.0
title: Get-CeleriumCommand
---

# Get-CeleriumCommand

## SYNOPSIS
Gets the commands of the Celerium PowerShell wrapper modules

## SYNTAX

```powershell
Get-CeleriumCommand [[-Api] <String>] [[-Name] <String[]>] [[-Verb] <String[]>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
The Get-CeleriumCommand cmdlet lists the functions that are exposed by the
modules listed in the RequiredModules of the Celerium manifest
<<<<<<< HEAD
(Celerium.Auvik, Celerium.DattoBCDR, Celerium.DattoRMM, Celerium.ITGlue,
& Celerium.RocketCyber) which are imported with Celerium
=======
(Celerium.AutoTask, Celerium.Auvik, Celerium.DattoBCDR, Celerium.DattoEDR,
Celerium.DattoRMM, Celerium.GitHub, Celerium.Inky, Celerium.ITGlue, Celerium.KQM,
Celerium.MyITProcess, Celerium.RocketCyber, Celerium.SentinelOne, & Celerium.vPenTest) which are imported with Celerium
>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c

The name of a function is built from the HTTP method of the API call
    GET     -\> Get-*
    POST    -\> New-*
    PUT     -\> Set-*
    PATCH   -\> Set-*
    DELETE  -\> Remove-*

## EXAMPLES

### EXAMPLE 1
```powershell
Get-CeleriumCommand
```

Returns every command of every wrapper module

### EXAMPLE 2
```powershell
Get-CeleriumCommand -Api ITGlue -Name *Organization*
```

Returns every ITGlue command that has Organization in its name

### EXAMPLE 3
```powershell
Get-CeleriumCommand -Verb New, Set, Remove
```

Returns the commands that write data

## PARAMETERS

### -Api
Defines which API wrapper module to return commands from

Default value: All

Allowed values:
<<<<<<< HEAD
'All' or the name of a wrapper without Celerium., such as 'Auvik', 'DattoBCDR',
'DattoRMM', 'ITGlue', or 'RocketCyber'
=======
'All' or the name of a wrapper without Celerium., such as 'AutoTask', 'Auvik', 'DattoBCDR',
'DattoEDR', 'DattoRMM', 'GitHub', 'Inky', 'ITGlue', 'KQM', 'MyITProcess',
'RocketCyber', 'SentinelOne', or 'vPenTest'
>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: All
Accept pipeline input: False
Accept wildcard characters: False
```

### -Name
Defines one or more command names to return, wildcards are supported

Default value: *

```yaml
Type: String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: *
Accept pipeline input: False
Accept wildcard characters: False
```

### -Verb
Defines one or more verbs to return commands for, such as Get or New

```yaml
Type: String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProgressAction
{{ Fill ProgressAction Description }}

```yaml
Type: ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES
N/A

## RELATED LINKS

[https://celerium.github.io/Celerium-PowerShell/site/Commands/Get-CeleriumCommand.html](https://celerium.github.io/Celerium-PowerShell/site/Commands/Get-CeleriumCommand.html)

