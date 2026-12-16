{ --------------------------------------------------------------------------
  Gurux Ltd

  Copyright (c) Gurux Ltd.

  This file is part of Gurux Device Framework.

  Commit: $Format:%H$
  Date:   $Format:%cI$

  This software is available under either of the following licenses:

  1. GNU General Public License, version 2 only (GPL-2.0-only).
     See the LICENSE file included with this distribution.

  2. A commercial license granted by Gurux Ltd under a separate written
     agreement. Use under this option requires a valid commercial license
     and is governed by the terms of that agreement.

  If you have not obtained a commercial license from Gurux Ltd,
  use of this software is governed by GPL-2.0-only.

  Commercial licensing: https://www.gurux.fi/

  SPDX-License-Identifier: GPL-2.0-only OR LicenseRef-Gurux-Commercial
  -------------------------------------------------------------------------- }

unit Gurux.DLMS.SerialnumberCounter;

interface
uses SysUtils, TypInfo, Rtti, Variants, Generics.Collections,
  Math,
  Gurux.DLMS.Compatibility;

type
   TSerialnumberCounter = class
    // Get values to count together.
    class function GetValues(expressions: String): TArray<String>;

    class function GetValue(value: String; sn: Integer): Integer;
    // Count serial number using formula.
    class function Count(sn: Integer; formula: String): Integer;

    // Produce formatted string by the given math expression.
    class function FormatString(expression: String): String;

   end;

implementation

class function TSerialnumberCounter.GetValues(expressions: String): TArray<String>;
var
  values: TList<String>;
  last, index: Integer;
  ch: Char;
begin
  last := 0;
  index := 0;
  values := TList<string>.Create();
  try
    for ch in expressions do
    begin
      case ch
        of '%', '+', '-', '*', '/':
        begin
          values.Add(expressions.Substring(last, index - last));
          values.Add(ch);
          last := index + 1;
        end;
      end;
      index := index + 1;
    end;
    if index <> last Then
      values.Add(expressions.Substring(last, index - last));

    Result := values.ToArray();
  finally
    FreeAndNil(values);
  end;
end;

class function TSerialnumberCounter.GetValue(value: String; sn: Integer): Integer;
begin
  if value = 'sn' Then
    Result := sn
  else
    Result := StrToInt(value);
end;

class function TSerialnumberCounter.Count(sn: Integer; formula: String): Integer;
var
  values: TArray<String>;
  index: Integer;
  ch: Char;
begin
  values := GetValues(FormatString(formula));
  if Length(values) Mod 2 = 0 Then
    raise EArgumentException.Create('Invalid serial number formula.');

  Result := GetValue(values[0], sn);
  index := 1;
  while index < Length(values) do
  begin
    ch := values[index].ToCharArray()[0];
    case ch of
      '%': Result := Result Mod GetValue(values[index + 1], sn);
      '+': Result := Result + GetValue(values[index + 1], sn);
      '-': Result := Result - GetValue(values[index + 1], sn);
      '*': Result := Result * GetValue(values[index + 1], sn);
      '/': Result := Floor(Result / GetValue(values[index + 1], sn));
      else
        raise EArgumentException.Create('Invalid serial number formula.');
    end;
    index := index + 2;
  end;
end;

class function TSerialnumberCounter.FormatString(expression: String): String;
var
  sb: TStringBuilder;
  ch: Char;
begin
  if expression = '' Then
    raise EArgumentException.Create('Expression is null or empty.');

  sb := TStringBuilder.Create();
  try
    for ch in expression do
    begin
      if (ch = '(') or (ch = ')') Then
        raise EArgumentException.Create('Invalid serial number formula.');

      if ch <> ' ' Then
        sb.Append(LowerCase(ch));
    end;
    Result := sb.ToString();
  finally
    FreeAndNil(sb);
  end;

end;

end.
