# Convert-OZOJsonFileToString

Module: [OZOStrings](../README.md)

Converts a JSON file to a compressed JSON string.

## Syntax

### Default (Default)

```Syntax
Convert-OZOJsonFileToString
    [-Path] <String>
    [[-Depth] <Int32>]
    [<CommonParameters>]
```

## Description

The `Convert-OZOJsonFileToString` function reads a JSON file and returns its content as one compressed JSON string, with the white space between elements removed. A top-level array stays an array, even when it has one element or none. Objects nested deeper than the `Depth` parameter allows are converted to their string form.

The file is always read as UTF-8, as the JSON standard ([RFC 8259](https://www.rfc-editor.org/rfc/rfc8259)) requires, in both Windows PowerShell 5.1 and PowerShell 7. A byte order mark, if present, is honoured, so UTF-8 and UTF-16 files with a byte order mark also read correctly. A file that is empty or holds only white space returns no output.

## Examples

### Example 1: Convert a JSON file to a string

```powershell
Convert-OZOJsonFileToString -Path "$env:TEMP\example.json"
```

```Output
[{"Name":"Tom","EmployeeID":10},{"Name":"Jerry","EmployeeID":20}]
```

This command reads the file `example.json` in the temporary folder and returns its content as one compressed JSON string. The output shown is for a file with the content of [example.json](example.json), which [Convert-OZOJsonStringToFile](Convert-OZOJsonStringToFile.md) Example 1 creates.

### Example 2: Keep only the top levels of a nested file

```powershell
Convert-OZOJsonStringToFile -Path "$env:TEMP\nested.json" -JsonString '{"a":{"b":{"c":1}}}'
Convert-OZOJsonFileToString -Path "$env:TEMP\nested.json" -Depth 1
```

```Output
{"a":{"b":"@{c=1}"}}
```

The first command writes a JSON file nested three levels deep. The second command keeps one level of nested objects and converts the deeper object to its string form. PowerShell 7 also shows a warning that the JSON was truncated; Windows PowerShell 5.1 doesn't.

## Parameters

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
| Position: | 1 |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -Path

Specifies the path to the JSON file to convert. The path is used literally, so characters such as `[` and `]` aren't treated as wildcards.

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

### CommonParameters

This function supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_commonparameters).

## Inputs

### None

You can't pipe objects to this function.

## Outputs

### System.String

This function returns the compressed JSON string, or no output for an empty file.

## Notes

- A file saved in an ANSI code page (such as Windows-1252) that contains characters outside ASCII isn't valid UTF-8, so those characters are read as the Unicode replacement character (U+FFFD). Save such files as UTF-8.
- A file holding just the JSON value `null` returns the text `null` in PowerShell 7 and no output in Windows PowerShell 5.1.
- Before version 1.4.0, Windows PowerShell 5.1 read a UTF-8 file without a byte order mark as ANSI, garbling characters outside ASCII, and PowerShell 7 returned the text `null` for an empty file.
- Before version 1.3.0, the function kept only two levels of nested objects and converted deeper ones to their string form; Windows PowerShell 5.1 did this without a warning. Use `Depth` to choose the limit.

## Related Links

- [Convert-OZOJsonStringToFile](Convert-OZOJsonStringToFile.md)
- [ConvertTo-Json](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/convertto-json)
- [OZOStrings module](../README.md)
