# Get-OZOEndSubString

Module: [OZOStrings](../README.md)

Gets the last characters of a string.

## Syntax

### Default (Default)

```Syntax
Get-OZOEndSubString
    [-String] <String>
    [-Length] <Int32>
    [<CommonParameters>]
```

## Description

The `Get-OZOEndSubString` function returns the last `Length` characters of a string. If `Length` is greater than the length of the string, the function returns the original string.

## Examples

### Example 1: Get the last characters of a string

```powershell
Get-OZOEndSubString -String "The quick brown fox jumps over the lazy dog." -Length 8
```

```Output
azy dog.
```

This command returns the last 8 characters of the string.

### Example 2: Process several strings from the pipeline

```powershell
"report-2026.csv","summary-2025.csv" | Get-OZOEndSubString -Length 8
```

```Output
2026.csv
2025.csv
```

This command returns the last 8 characters of each piped string.

## Parameters

### -Length

Specifies the number of characters to return, from 0 up. A negative `Length` is rejected when the parameters are bound.

#### Parameter properties

| | |
|---|---|
| Type: | Int32 |
| Default value: | None |
| Supports wildcards: | False |
| DontShow: | False |

#### Parameter sets

(All)

| | |
|---|---|
| Position: | 1 |
| Mandatory: | True |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -String

Specifies the string to process. You can pipe strings to this function.

#### Parameter properties

| | |
|---|---|
| Type: | String |
| Default value: | None |
| Supports wildcards: | False |
| DontShow: | False |

#### Parameter sets

(All)

| | |
|---|---|
| Position: | 0 |
| Mandatory: | True |
| Value from pipeline: | True |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### CommonParameters

This function supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_commonparameters).

## Inputs

### System.String

You can pipe strings to this function.

## Outputs

### System.String

This function returns one string for each input string.

## Notes

- Before version 1.4.0, a negative `Length` failed with a .NET error instead of a parameter validation error.
- Before version 1.3.0, the function failed when `Length` was greater than the length of the string, and processed only the last string piped to it.

## Related Links

- [OZOStrings module](../README.md)
