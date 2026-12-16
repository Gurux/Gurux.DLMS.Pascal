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

unit Gurux.DLMS.Objects.GXDLMSLlcSscsSetup;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Compatibility;

// Online help:
// https://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSLlcSscsSetup
type
TGXDLMSLlcSscsSetup = class(TGXDLMSObject)
  FServiceNodeAddress: WORD;
  FBaseNodeAddress: WORD;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  //Address assigned to the service node during its registration by the base node.
  property ServiceNodeAddress: WORD read FServiceNodeAddress write FServiceNodeAddress;
  //Base node address to which the service node is registered.
  property BaseNodeAddress: WORD read FBaseNodeAddress write FBaseNodeAddress;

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

constructor TGXDLMSLlcSscsSetup.Create;
begin
  Create('0.0.28.0.0.255', 0);
end;

constructor TGXDLMSLlcSscsSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSLlcSscsSetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otLlcSscsSetup, ln, sn);
end;

function TGXDLMSLlcSscsSetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FServiceNodeAddress, FBaseNodeAddress);
end;

function TGXDLMSLlcSscsSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //ServiceNodeAddress
    if All or CanRead(2) then
      items.Add(2);
    //BaseNodeAddress
    if All or CanRead(3) then
      items.Add(3);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSLlcSscsSetup.GetAttributeCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSLlcSscsSetup.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSLlcSscsSetup.GetDataType(index: Integer): TDataType;
begin
  case index of
  1: Result := TDataType.dtOctetString;
  2: Result := TDataType.dtUInt16;
  3: Result := TDataType.dtUInt16;
  else
    raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

function TGXDLMSLlcSscsSetup.GetValue(e: TValueEventArgs): TValue;
begin
  case e.Index of
  1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  2: Result := FServiceNodeAddress;
  3: Result := FBaseNodeAddress;
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

procedure TGXDLMSLlcSscsSetup.SetValue(e: TValueEventArgs);
begin
  case e.Index of
  1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
  2: FServiceNodeAddress := e.Value.AsInteger;
  3: FBaseNodeAddress := e.Value.AsInteger;
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSLlcSscsSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  // Resets the value to the default value.
  // The default value is an instance specific constant.
  if e.Index = 1 then
  begin
    FServiceNodeAddress := 0;
    FBaseNodeAddress := 0;
  end
  else
    raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
