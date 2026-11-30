---
external help file: Celerium-help.xml
grand_parent: Dependencies
Module Name: Celerium
online version: https://celerium.github.io/Celerium-PowerShell/site/Dependencies/Get-CeleriumDependency.html
parent: Get
schema: 2.0.0
title: Get-CeleriumDependency
---

# Get-CeleriumDependency

## SYNOPSIS
Gets the PowerShell wrapper modules that Celerium depends on

## SYNTAX

```powershell
Get-CeleriumDependency [[-ModuleName] <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
The Get-CeleriumDependency cmdlet reads the RequiredModules of the imported
Celerium module manifest and returns the minimum required version
together with the version that is currently loaded for each module

The API name is the part of the module name that follows Celerium.,
such as ITGlue for Celerium.ITGlue

## EXAMPLES

### EXAMPLE 1
```powershell
Get-CeleriumDependency
```

<<<<<<< HEAD
Returns the Celerium.Auvik, Celerium.DattoBCDR, Celerium.DattoRMM, Celerium.ITGlue, &
Celerium.RocketCyber modules
=======
Returns every module that is listed in the RequiredModules of the manifest,
such as Celerium.Auvik, Celerium.DattoRMM, & Celerium.ITGlue
>>>>>>> 2ddf64ea94a332de53a252eb8ebd156e30ca095c

### EXAMPLE 2
```powershell
Get-CeleriumDependency | Where-Object { -not $_.IsLoaded }
```

Returns the required modules that are not loaded

## PARAMETERS

### -ModuleName
The name of the imported module to read the RequiredModules from

Default value: Celerium

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: Celerium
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

[https://celerium.github.io/Celerium-PowerShell/site/Dependencies/Get-CeleriumDependency.html](https://celerium.github.io/Celerium-PowerShell/site/Dependencies/Get-CeleriumDependency.html)

