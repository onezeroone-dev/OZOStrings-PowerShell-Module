# Convert-OZOJsonStringToFile

Module: [OZOStrings](../README.md)

Converts a JSON string to a formatted JSON file.

## Syntax

### Default (Default)

```Syntax
Convert-OZOJsonStringToFile
    [-Path] <String>
    [-JsonString] <String>
    [[-Depth] <Int32>]
    [[-Encoding] <String>]
    [-WhatIf]
    [-Confirm]
    [<CommonParameters>]
```

## Description

The `Convert-OZOJsonStringToFile` function converts a JSON string to formatted (indented) JSON and writes it to a file, replacing any file that already exists at that path. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the `Depth` parameter allows are converted to their string form.

The function supports the `WhatIf` and `Confirm` parameters. With `WhatIf`, it still checks the JSON string (and throws an error if it isn't valid) but writes no file.

## Examples

### Example 1: Write a JSON string to a file

```powershell
Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]'
```

This command writes the two objects in the JSON string to the file `example.json` in the temporary folder, as formatted JSON. The result looks like [example.json](example.json); the indentation differs between Windows PowerShell 5.1 and PowerShell 7.

### Example 2: Choose the file encoding

```powershell
Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '{"Name":"Tom"}' -Encoding UTF8NoBOM
```

This command writes the JSON string to the file `example.json` in the temporary folder, encoded as UTF-8 without a byte order mark in both Windows PowerShell 5.1 and PowerShell 7.

### Example 3: See what would be written

```powershell
Convert-OZOJsonStringToFile -Path "$env:TEMP\example.json" -JsonString '{"Name":"Tom"}' -WhatIf
```

```Output
What if: Performing the operation "Write JSON file" on target "C:\Users\User\AppData\Local\Temp\example.json".
```

This command checks the JSON string and shows which file it would write, without writing it.

## Parameters

### -Confirm

Prompts you for confirmation before writing the file. The function's `ConfirmImpact` is Medium, so it doesn't prompt unless you use `Confirm` or set `$ConfirmPreference` to Medium or Low.

#### Parameter properties

| | |
|---|---|
| Type: | SwitchParameter |
| Default value: | False |
| Supports wildcards: | False |
| DontShow: | False |
| Aliases: | cf |

#### Parameter sets

(All)

| | |
|---|---|
| Position: | Named |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -Depth

Specifies how many levels of nested objects to keep, from 1 to 100. The default is 100.

#### Parameter properties

| | |
|---|---|
| Type: | Int32 |
| Default value: | 100 |
| Supports wildcards: | False |
| DontShow: | False |

#### Parameter sets

(All)

| | |
|---|---|
| Position: | 2 |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -Encoding

Specifies the encoding of the file:

- `UTF8BOM`: UTF-8 with a byte order mark
- `UTF8NoBOM`: UTF-8 without a byte order mark
- `Unicode`: UTF-16 little-endian with a byte order mark

When you omit it, the file is written with the default encoding of `Set-Content`, which is ANSI in Windows PowerShell 5.1 and UTF-8 without a byte order mark in PowerShell 7. Use `Encoding` when the file must be the same in both editions, or holds characters outside ASCII.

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
| Position: | 3 |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -JsonString

Specifies the JSON string to convert.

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
| Position: | 1 |
| Mandatory: | True |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -Path

Specifies the path of the JSON file to write. The folder must already exist; a bare file name is written to the current location. The path is used literally, so characters such as `[` and `]` aren't treated as wildcards.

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
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -WhatIf

Shows what would happen if the function runs. The JSON string is still checked, but no file is written.

#### Parameter properties

| | |
|---|---|
| Type: | SwitchParameter |
| Default value: | False |
| Supports wildcards: | False |
| DontShow: | False |
| Aliases: | wi |

#### Parameter sets

(All)

| | |
|---|---|
| Position: | Named |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### CommonParameters

This function supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_commonparameters).

## Inputs

### None

You can't pipe objects to this function.

## Outputs

### None

This function returns no output.

## Notes

- `Path` comes first by position and `JsonString` second, so `Convert-OZOJsonStringToFile "out.json" '{"a":1}'` works.
- `WhatIf` and `Confirm` are new in version 1.4.0.
- Before version 1.3.0, the function kept only two levels of nested objects and converted deeper ones to their string form. Use `Depth` to choose the limit.

## Related Links

- [Convert-OZOJsonFileToString](Convert-OZOJsonFileToString.md)
- [ConvertTo-Json](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/convertto-json)
- [OZOStrings module](../README.md)
