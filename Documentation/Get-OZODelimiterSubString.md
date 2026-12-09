# Get-OZODelimiterSubString

Module: [OZOStrings](../README.md)

Gets the substrings found between start and end delimiters.

## Syntax

### Default (Default)

```Syntax
Get-OZODelimiterSubString
    [-String] <String>
    [[-Start] <String>]
    [[-End] <String>]
    [<CommonParameters>]
```

## Description

The `Get-OZODelimiterSubString` function returns a list of the substrings found between the `Start` and `End` delimiters. The delimiters can be single characters or longer strings, and can be identical or different.

Delimiters are matched literally and case-sensitively. Characters such as `[`, `]`, `*` and `?`, and letters such as `d` or `x`, have no special meaning, and `-Start "key="` doesn't match `Key=`. Substrings can span line breaks.

The function returns one `List[String]` object for each input string, so use an index such as `[0]` to get a substring. What the list holds depends on which delimiters you give and which are found:

| Delimiters given | Found in the string | The list holds |
|---|---|---|
| `Start` and `End`, different | Both | Each substring between a `Start` and the next `End` |
| `Start` and `End`, different | Both, but every `End` comes before every `Start` (such as `}a{`) | Nothing (the list is empty), because an `End` before a `Start` isn't a pair |
| `Start` and `End`, identical | Two or more times | Each substring between neighbouring delimiters |
| `Start` and `End`, identical | Once | Nothing (the list is empty) |
| `Start` and `End` | Only `Start` | The text after the first `Start` |
| `Start` and `End` | Only `End` | The text before the first `End` |
| `Start` and `End` | Neither | The original string |
| `Start` only | `Start` | The text after the first `Start` |
| `End` only | `End` | The text before the first `End` |
| `Start` only or `End` only | Not found | The original string |
| Neither | Not applicable | The original string |

## Examples

### Example 1: Get the text between braces

```powershell
$subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}"
$subStringsList[0]
```

```Output
226da830-da5c-42af-83fd-37467b753ec6
```

The first command returns the list of substrings between `{` and `}`. The second command shows the first one.

### Example 2: Pass the result to Select-Object

```powershell
Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start "{" -End "}" | Select-Object -First 1
```

```Output
226da830-da5c-42af-83fd-37467b753ec6
```

The function writes the whole list as one object, so `Select-Object -First 1` selects the list rather than its first item. It shows one substring here only because the list holds one. Use an index, as in Example 1, to get a single substring.

### Example 3: Use identical delimiters

```powershell
$subStringsList = Get-OZODelimiterSubString -String "2023-06-20T14:18:09-05:00{226da830-da5c-42af-83fd-37467b753ec6}" -Start ":" -End ":"
$subStringsList[0]
$subStringsList[1]
```

```Output
18
09-05
```

With identical delimiters, the list holds the text between each pair of neighbouring colons.

### Example 4: Use a delimiter longer than one character

```powershell
(Get-OZODelimiterSubString -String "alievertz@onezeroone.dev" -Start "@" -End ".dev")[0]
```

```Output
onezeroone
```

This command returns the text between `@` and `.dev`.

### Example 5: Process several strings from the pipeline

```powershell
"server01.contoso.com","server02.contoso.com" | Get-OZODelimiterSubString -End "." | ForEach-Object { $_[0] }
```

```Output
server01
server02
```

This command returns one list for each piped string, and `ForEach-Object` shows the text before the first full stop in each.

## Parameters

### -End

Specifies the end delimiter. When you use `End` without `Start`, the function returns the text before the first `End`, or the original string if it doesn't contain `End`. When you use `End` with `Start` and the string doesn't contain `End`, the function returns the text after the first `Start`. When you use `End` with `Start` and the string contains `End` but not `Start`, the function returns the text before the first `End`, as it does for `End` alone.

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
| Position: | 2 |
| Mandatory: | False |
| Value from pipeline: | False |
| Value from pipeline by property name: | False |
| Value from remaining arguments: | False |

### -Start

Specifies the start delimiter. When you use `Start` without `End`, the function returns the text after the first `Start`, or the original string if it doesn't contain `Start`. When you use `Start` with `End` and the string doesn't contain `Start`, the function returns the text before `End`.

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
| Mandatory: | False |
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

### System.Collections.Generic.List[String]

This function returns one list of substrings for each input string.

## Notes

- Thanks to [a Stack Overflow question about returning a List[String]](https://stackoverflow.com/questions/67626879/system-collections-generic-liststring-as-return-value) for explaining how to write a function that consistently returns a list.
- Before version 1.4.0, with both delimiters given, the function didn't find a pair whose text held a line break; when only `Start` was found, it stopped at the first line break; and when only `End` was found, it returned the text before the last `End` instead of the first. Each case now returns what the table in the description shows.
- Before version 1.3.0, `Start` and `End` accepted only one character, identical delimiters made the function run forever, and some characters were treated as regular-expression or wildcard characters. A single character still works as a delimiter.

## Related Links

- [OZOStrings module](../README.md)
