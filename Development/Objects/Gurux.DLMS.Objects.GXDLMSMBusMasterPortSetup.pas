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

unit Gurux.DLMS.Objects.GXDLMSMBusMasterPortSetup;

interface

uses GXCommon,
  SysUtils,
  Rtti,
  Generics.Collections,
  Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType,
  Gurux.DLMS.BaudRate,
  Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Compatibility;

type
TGXDLMSMBusMasterPortSetup = class(TGXDLMSObject)
  FCommSpeed: TBaudRate;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property CommSpeed: TBaudRate read FCommSpeed write FCommSpeed;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
end;

implementation

constructor TGXDLMSMBusMasterPortSetup.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSMBusMasterPortSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMBusMasterPortSetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otMBusMasterPortSetup, ln, 0);
end;

function TGXDLMSMBusMasterPortSetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TBaudRate>(FCommSpeed));
end;

function TGXDLMSMBusMasterPortSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //CommSpeed
    if All or CanRead(2) then
      items.Add(2);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSMBusMasterPortSetup.GetAttributeCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSMBusMasterPortSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSMBusMasterPortSetup.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if (index = 2) then
  begin
    Result := TDataType.dtEnum;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

function TGXDLMSMBusMasterPortSetup.GetValue(e: TValueEventArgs): TValue;
begin
  if (e.Index = 1) then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if (e.Index = 2) then
  begin
    Result := Integer(FCommSpeed);
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSMBusMasterPortSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if (e.Index = 2) then
  begin
    FCommSpeed := TBaudRate(e.Value.AsInteger);
  end
  else
  begin
  raise Exception.Create('SetValue failed. Invalid attribute index.');
  end
end;

function TGXDLMSMBusMasterPortSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
