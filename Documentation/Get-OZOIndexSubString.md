# Get-OZOIndexSubString

Module: [OZOStrings](../README.md)

Gets the characters of a string from a starting position.

## Syntax

### Default (Default)

```Syntax
Get-OZOIndexSubString
    [-String] <String>
    [-Index] <Int32>
    [-Length] <Int32>
    [<CommonParameters>]
```

## Description

The `Get-OZOIndexSubString` function returns up to `Length` characters of a string, starting with the character at position `Index`. Positions start at 1, and an `Index` of 0 means the same as 1. If fewer than `Length` characters remain from `Index` to the end of the string, the function returns the rest of the string. A `Length` of 0 returns an empty string. If `Index` is greater than the length of the string, the function returns no output.

## Examples

### Example 1: Get characters from the middle of a string

```powershell
Get-OZOIndexSubString -String "The quick brown fox jumps over the lazy dog." -Index 8 -Length 4
```

```Output
ck b
```

This command returns 4 characters, starting with the eighth character of the string.

### Example 2: Process several strings from the pipeline

```powershell
"INV-2026-0042","INV-2025-0117" | Get-OZOIndexSubString -Index 5 -Length 4
```

```Output
2026
2025
```

This command returns 4 characters from each piped string, starting with the fifth.

### Example 3: Start at the last character

```powershell
Get-OZOIndexSubString -String "Hello" -Index 5 -Length 3
```

```Output
o
```

This command starts at the last character, so only one character remains, and returns it.

## Parameters

### -Index

Specifies the position of the first character to return, where the first character of the string is at position 1. An `Index` of 0 means the same as 1. A negative `Index` is rejected when the parameters are bound.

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
| Position: | 2 |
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

This function returns one string for each input string whose length is at least `Index`, and no output for a shorter string.

## Notes

- Before version 1.4.0, when `Index` equalled the length of the string, the function returned the last character whatever `Length` was (so `-Length 0` returned one character), and a negative `Index` or `Length` failed with a .NET error.

## Related Links

- [OZOStrings module](../README.md)
