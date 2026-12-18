# ConvertTo-OZOExcelLiteral

Module: [OZOStrings](../README.md)

Converts text that starts with a formula or white space character to a value that `Export-Excel` writes as plain text.

## Syntax

### Default (Default)

```Syntax
ConvertTo-OZOExcelLiteral
    [-Value] <Object>
    [<CommonParameters>]
```

## Description

The `ConvertTo-OZOExcelLiteral` function guards against formula injection (CWE-1236) when you write text from an untrusted source, such as Active Directory attributes or file names, to an Excel workbook with the `Export-Excel` command of the ImportExcel module. Formula injection is when text that starts with a character such as `=` is run as a spreadsheet formula when the workbook is opened.

A string that starts with an equals sign (`=`), a plus sign (`+`), a minus sign (`-`), an at sign (`@`), a tab, a line feed, a vertical tab, a form feed, a carriage return or a space is returned wrapped in a `System.Text.StringBuilder`. `Export-Excel` writes a `StringBuilder` as the text of its `ToString()` method, so the cell shows exactly the original text and is never run as a formula or converted to a number.

The white space characters are guarded because `Export-Excel` skips them when it reads text as a number, so text such as a line feed followed by `5` would otherwise become the number 5. Other Unicode spaces, such as a no-break space, aren't skipped, so they aren't guarded.

Every other value is returned unchanged: a string that starts with any other character, an empty string, `$null`, and any value that isn't a string, such as a number, a date, a Boolean or a single character. An array passed to `-Value` is returned as one object without being enumerated.

The function doesn't put an apostrophe in front of the text, because an apostrophe shows in an .xlsx cell. `Export-Excel` also turns text that looks like a web address into a hyperlink; use its `NoHyperLinkConversion` parameter with the value `*` (ImportExcel 7.8.5 and later) to prevent that.

## Examples

### Example 1: Convert a formula to plain text

```powershell
ConvertTo-OZOExcelLiteral -Value "=HYPERLINK(""http://example.com"",""Click"")"
```

This command returns the text wrapped in a `StringBuilder`, so `Export-Excel` writes it as plain text instead of a formula.

### Example 2: Write Active Directory descriptions to a workbook safely

```powershell
Get-ADUser -Filter * -Properties Description | Select-Object -Property Name,@{Name="Description";Expression={ConvertTo-OZOExcelLiteral -Value $_.Description}} | Export-Excel -Path "$env:TEMP\Users.xlsx" -NoHyperLinkConversion "*"
```

This command writes each user's name and description to a workbook. Descriptions that start with a formula or white space character are written as plain text, and no text is turned into a hyperlink.

### Example 3: Process several values from the pipeline

```powershell
"=1+1","Plain text",42 | ConvertTo-OZOExcelLiteral | ForEach-Object { "{0}: {1}" -f $_.GetType().FullName,$_ }
```

```Output
System.Text.StringBuilder: =1+1
System.String: Plain text
System.Int32: 42
```

This command pipes three values to the function and shows the type and text of each result. Only `=1+1` is wrapped in a `StringBuilder`; the string and the number are returned unchanged.

## Parameters

### -Value

Specifies the value to convert. You can pipe values to this function.

#### Parameter properties

| | |
|---|---|
| Type: | Object |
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

### System.Object

You can pipe any value to this function.

## Outputs

### System.Text.StringBuilder

This function returns a `StringBuilder` for each string that starts with a formula or white space character.

### System.Object

This function returns each other value unchanged.

## Notes

- The formula characters checked are those listed by the [OWASP guidance on CSV injection](https://owasp.org/www-community/attacks/CSV_Injection).
- The white space characters checked are the ones .NET skips at the start of a number in every culture (tab, line feed, vertical tab, form feed, carriage return and space), which `Export-Excel` in ImportExcel 7.8.10 was seen to convert to numbers. A string that holds only a number, such as `5`, is returned unchanged, so `Export-Excel` still writes it as a number.
- A string that starts with a minus or plus sign and holds a number, such as `-5`, is also written as text rather than as a number.
- The PowerShell console shows a `StringBuilder` as a blank line. Call its `ToString()` method, or use it in a string, to see the text.
- The guard protects the workbook as written. If someone edits the cell in Excel and presses Enter, or saves the workbook as CSV, Excel reads the text again and may treat it as a formula.
- The function is new in version 1.5.0.

## Related Links

- [ImportExcel module in the PowerShell Gallery](https://www.powershellgallery.com/packages/ImportExcel)
- [CWE-1236: Improper Neutralization of Formula Elements in a CSV File](https://cwe.mitre.org/data/definitions/1236.html)
- [OZOStrings module](../README.md)
