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

unit Gurux.DLMS.GXDate;

interface
uses Gurux.DLMS.GXDateTime;

type
  TGXDate = class(TGXDateTime)
    constructor Create(year: Integer; month: Integer; day: Integer; dow: Integer = $FF); overload;
    constructor Create(value: TGXDateTime); overload;
    constructor Create(AValue: TDateTime = -1); overload;
    function ToString: string; override;
  end;

implementation

uses Gurux.DLMS.Compatibility, SysUtils, Gurux.DLMS.DateTimeSkips;

constructor TGXDate.Create(year: Integer; month: Integer; day: Integer; dow: Integer);
begin
  inherited Create(year, month, day, $FF, $FF, $FF, $FF, dow);
end;

constructor TGXDate.Create(value: TGXDateTime);
var
  Y, M, D : Word;
begin
  DecodeDate(value.Time, Y, M, D);
  inherited Create(Y, M, D, $FF, $FF, $FF, $FF, $FF);
  Skip.Add(value.Skip);
  if value.DateSelector in [$DA, $DB, $DD] then DateSelector := value.DateSelector;
  Extra := value.Extra;
end;

constructor TGXDate.Create(AValue: TDateTime = -1);
begin
  inherited Create(AValue);
  Skip.Add(TDateTimeSkips.dkHour);
  Skip.Add(TDateTimeSkips.dkMinute);
  Skip.Add(TDateTimeSkips.dkSecond);
  Skip.Add(TDateTimeSkips.dkMs);
end;

function TGXDate.ToString: string;
begin
  Result := FormatDateTime('yy"-"mm"-"dd', Self.Time, TFormatSettings.Invariant)
end;

end.
