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

unit Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcApplicationsIdentification;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Compatibility;

type
TGXDLMSPrimeNbOfdmPlcApplicationsIdentification = class(TGXDLMSObject)
  // Textual description of the firmware version running on the device.
  FFirmwareVersion: String;
  // Unique vendor identifier assigned by PRIME Alliance.
  FVendorId: UInt16 ;
  // Vendor assigned unique identifier for specific product.
  FProductId: UInt16;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  // Textual description of the firmware version running on the device.
  property FirmwareVersion: String read FFirmwareVersion write FFirmwareVersion;
  // Unique vendor identifier assigned by PRIME Alliance.
  property VendorId: UInt16 read FVendorId write FVendorId;
  // Vendor assigned unique identifier for specific product.
  property ProductId: UInt16 read FProductId write FProductId;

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

constructor TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.Create;
begin
  Create('0.0.28.7.0.255', 0);
end;

constructor TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otPrimeNbOfdmPlcApplicationsIdentification, ln, sn);
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FirmwareVersion, VendorId, ProductId);
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //FirmwareVersion
    if All or CanRead(2) then
      items.Add(2);
    //VendorId
    if All or CanRead(3) then
      items.Add(3);
    //ProductId
    if All or CanRead(4) then
      items.Add(4);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetDataType(index: Integer): TDataType;
begin
  case index of
  1..2: Result := TDataType.dtOctetString;
  3..4: Result := TDataType.dtUInt16;
  else
    raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.GetValue(e: TValueEventArgs): TValue;
begin
 case e.Index of
  1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  2: Result := TValue.From<TBytes>(TGXCommon.GetBytes(FFirmwareVersion));
  3: Result := FVendorId;
  4: Result := FProductId
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

procedure TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.SetValue(e: TValueEventArgs);
begin
  case e.Index of
  1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
  2: FFirmwareVersion := TEncoding.ASCII.GetString(e.Value.AsType<TBytes>());
  3: FVendorId := e.Value.AsInteger;
  4: FProductId := e.Value.AsInteger;
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
