# Get-OZOReverseString

Module: [OZOStrings](../README.md)

Reverses a string.

## Syntax

### Default (Default)

```Syntax
Get-OZOReverseString
    [-String] <String>
    [<CommonParameters>]
```

## Description

The `Get-OZOReverseString` function returns the characters of a string in reverse order. It reverses text elements rather than single UTF-16 code units, so a character made of a surrogate pair (such as an emoji) or a base character with combining marks (such as `e` with a combining acute accent) stays intact.

## Examples

### Example 1: Reverse a string

```powershell
Get-OZOReverseString -String "Hello, world"
```

```Output
dlrow ,olleH
```

This command returns the characters of the string in reverse order.

### Example 2: Process several strings from the pipeline

```powershell
"abc","def" | Get-OZOReverseString
```

```Output
cba
fed
```

This command reverses each piped string.

## Parameters

### -String

Specifies the string to reverse. You can pipe strings to this function.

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

- Windows PowerShell 5.1 uses the .NET Framework's older text-element rules, so emoji sequences joined with a zero-width joiner, flags and skin-tone modifiers can still be split there. PowerShell 7 keeps them together.
- Before version 1.4.0, the function reversed UTF-16 code units, which split emoji and separated combining accents from their letters.
- Before version 1.3.0, the function processed only the last string piped to it.

## Related Links

- [OZOStrings module](../README.md)
