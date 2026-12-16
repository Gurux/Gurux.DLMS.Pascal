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

unit Gurux.DLMS.GXTime;

interface
uses Gurux.DLMS.GXDateTime;

type
  TGXTime = class(TGXDateTime)
    constructor Create(hour: Integer; minute: Integer; second: Integer; millisecond: Integer); overload;
    constructor Create(value: TGXDateTime); overload;
    constructor Create(AValue: TDateTime = -1); overload;
  end;

implementation

uses Gurux.DLMS.Compatibility, SysUtils, Gurux.DLMS.DateTimeSkips;

constructor TGXTime.Create(hour: Integer; minute: Integer; second: Integer; millisecond: Integer);
begin
  inherited Create($FFFF, $FF, $FF, hour, minute, second, millisecond, $FF);
end;

constructor TGXTime.Create(value: TGXDateTime);
var
  hour, minute, second, millisecond : Word;
begin
  DecodeTime(value.Time, hour, minute, second, millisecond);
  inherited Create($FFFF, $FF, $FF, hour, minute, second, millisecond, $FF);
  Skip.Add(value.Skip);
  Extra := value.Extra;
end;

constructor TGXTime.Create(AValue: TDateTime = -1);
begin
  inherited Create(AValue);
  Skip.Add(TDateTimeSkips.dkYear);
  Skip.Add(TDateTimeSkips.dkMonth);
  Skip.Add(TDateTimeSkips.dkDay);
  Skip.Add(TDateTimeSkips.dkDayOfWeek);
  Skip.Add(TDateTimeSkips.dkDeviation);
end;
end.
