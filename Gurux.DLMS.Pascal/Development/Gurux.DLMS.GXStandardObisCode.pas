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

unit Gurux.DLMS.GXStandardObisCode;

interface
uses SysUtils;

type
  TGXStandardObisCode = class
  var
  FOBIS : TArray<string>;
  FDescription : String;
  FInterfaces : String;
  FDataType : String;
  FUIDataType : String;
  public
    constructor Create; overload;
    constructor Create(obis: TArray<string>; desc: string; interfaces: string;
      dataType: string); overload;
    property OBIS: TArray<string> read FOBIS write FOBIS;
    property Description: string read FDescription write FDescription;
    property Interfaces: string read FInterfaces write FInterfaces;
    property DataType: string read FDataType write FDataType;
    property UIDataType: string read FUIDataType write FUIDataType;
    function ToString: string; override;
  end;

implementation

{$AUTOBOX ON}
{$HINTS OFF}
{$WARNINGS OFF}

constructor TGXStandardObisCode.Create;
begin
  inherited Create;
end;

constructor TGXStandardObisCode.Create(obis: TArray<string>; desc: string; interfaces: string;
  dataType: string);
begin
  inherited Create;
  SetLength(FOBIS, 6);
  if (obis <> nil) then
    FOBIS := Copy(obis, Low(obis), Length(obis));
  Self.Description := desc;
  Self.Interfaces := interfaces;
  Self.DataType := dataType;
end;

function TGXStandardObisCode.ToString: string;
var
pos : Integer;
begin
  Result := '';
  for pos := Low(FOBIS) to Length(FOBIS) do
  begin
    Result := Result + FOBIS[pos];
    if pos <> Low(FOBIS) then
     Result := Result + '.';
  end;
  Result := Result + Self.Description;
  //Result := ((Join('.', Self.OBIS) + ' ') + Self.Description);
end;

end.
