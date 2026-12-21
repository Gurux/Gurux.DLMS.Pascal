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

unit Gurux.DLMS.Objects.GXDLMSMBusClient;

interface

uses GXCommon, Gurux.DLMS.IGXDLMSClient,
SysUtils,
Rtti,
Generics.Collections,
Gurux.DLMS.ObjectType,
Gurux.DLMS.DataType,
Gurux.DLMS.ErrorCode,
Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Objects.Enums.MBusEncryptionKeyStatus,
GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TMBusClientValues = TArray<TValue>;
TGXDLMSMBusClient = class(TGXDLMSObject)
  private
    FConfigurationExtension: Byte;
    FInvocationStatus: TArray<TValue>;
  public
    /// COSEM attribute 15, version 2 and later.
    property ConfigurationExtension: Byte read FConfigurationExtension write FConfigurationExtension;
    /// COSEM attribute 16, version 2 and later.
    property InvocationStatus: TArray<TValue> read FInvocationStatus write FInvocationStatus;
  public
  private
  FMBusPortReference: string;
  FCaptureDefinition : TList<TPair<string, string>>;
  FCapturePeriod, FIdentificationNumber : UInt32;
  FPrimaryAddress, FDataHeaderVersion, FDeviceType, FAccessNumber,
  FStatus, FAlarm : Integer;
  FManufacturerID: UInt16;
  FConfiguration: UInt16;
  FEncryptionKeyStatus: TMBusEncryptionKeyStatus;

  public
  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  // Provides reference to an �M-Bus master port setup� object, used to configure
  // an M-Bus port, each interface allowing to exchange data with one or more
  // M-Bus slave devices
  property MBusPortReference: string read FMBusPortReference write FMBusPortReference;

  property CaptureDefinition: TList<TPair<string, string>> read FCaptureDefinition;

  property CapturePeriod: UInt32 read FCapturePeriod write FCapturePeriod;

  property PrimaryAddress: Integer read FPrimaryAddress write FPrimaryAddress;

  property IdentificationNumber: UInt32 read FIdentificationNumber write FIdentificationNumber;

  property ManufacturerID: UInt16 read FManufacturerID write FManufacturerID;

  // Carries the Version element of the data header as specified in
  // EN 13757-3 sub-clause 5.6.
  property DataHeaderVersion: Integer read FDataHeaderVersion write FDataHeaderVersion;

  property DeviceType: Integer read FDeviceType write FDeviceType;

  property AccessNumber: Integer read FAccessNumber write FAccessNumber;

  property Status: Integer read FStatus write FStatus;

  property Alarm: Integer read FAlarm write FAlarm;
  property Configuration: UInt16 read FConfiguration write FConfiguration;
  property EncryptionKeyStatus: TMBusEncryptionKeyStatus read FEncryptionKeyStatus write FEncryptionKeyStatus;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function TransferSecurityInformation(Client: IGXDLMSClient; const Command: TBytes): TArray<TBytes>;
  function InvocationsReset(Client: IGXDLMSClient; Selection: ShortInt): TArray<TBytes>;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
end;

implementation

type
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXMBusClientCollection1 = TList<TPair<string, string>>;


constructor TGXDLMSMBusClient.Create;
begin
  inherited Create(TObjectType.otMBusClient);
  FCaptureDefinition := TGXMBusClientCollection1.Create();
end;

constructor TGXDLMSMBusClient.Create(ln: string);
begin
  inherited Create(TObjectType.otMBusClient, ln, 0);
  FCaptureDefinition := TGXMBusClientCollection1.Create();
end;

constructor TGXDLMSMBusClient.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otMBusClient, ln, 0);
  FCaptureDefinition := TGXMBusClientCollection1.Create();
end;

destructor TGXDLMSMBusClient.Destroy;
begin
  inherited;
  FreeAndNil(FCaptureDefinition);
end;

function TGXDLMSMBusClient.GetValues() : TArray<TValue>;
begin
  if FVersion = 0 Then
    Result := TArray<TValue>.Create(FLogicalName, FMBusPortReference,
              FCaptureDefinition, FCapturePeriod,
              FPrimaryAddress, FIdentificationNumber, FManufacturerID,
              FDataHeaderVersion, DeviceType, AccessNumber,
              FStatus, FAlarm)
  Else
    Result := TArray<TValue>.Create(FLogicalName, FMBusPortReference,
            FCaptureDefinition, FCapturePeriod,
            FPrimaryAddress, FIdentificationNumber, FManufacturerID,
            FDataHeaderVersion, DeviceType, AccessNumber,
            FStatus, FAlarm, FConfiguration, TValue.From<TMBusEncryptionKeyStatus>(FEncryptionKeyStatus));
  if Version >= 2 then
  begin
    SetLength(Result, 16);
    Result[14] := FConfigurationExtension;
    Result[15] := TValue.From<TMBusClientValues>(FInvocationStatus);
  end;
end;

function TGXDLMSMBusClient.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //MBusPortReference
    if All or CanRead(2) Then
      items.Add(2);
    //CaptureDefinition
    if All or CanRead(3) Then
      items.Add(3);
    //CapturePeriod
    if All or CanRead(4) Then
      items.Add(4);
    //PrimaryAddress
    if All or CanRead(5) Then
      items.Add(5);
    //IdentificationNumber
    if All or CanRead(6) Then
      items.Add(6);
    //ManufacturerID
    if All or CanRead(7) Then
      items.Add(7);
    //Version
    if All or CanRead(8) Then
      items.Add(8);
    //DeviceType
    if All or CanRead(9) Then
      items.Add(9);
    //AccessNumber
    if All or CanRead(10) Then
      items.Add(10);
    //Status
    if All or CanRead(11) Then
      items.Add(11);
    //Alarm
    if All or CanRead(12) Then
      items.Add(12);
    if FVersion > 0 Then
    begin
      //Configuration
      if all or CanRead(13) Then
        items.Add(13);

      //EncryptionKeyStatus
      if all or CanRead(14) Then
        items.Add(14);
    end;
    if Version >= 2 then
    begin
      if All or CanRead(15) then items.Add(15);
      if All or CanRead(16) then items.Add(16);
    end;
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSMBusClient.GetAttributeCount: Integer;
begin
  if Version >= 2 then begin Result := 16; Exit; end;
  if FVersion = 0 Then
    Result := 12
  else
    Result := 14;
end;

function TGXDLMSMBusClient.TransferSecurityInformation(Client: IGXDLMSClient; const Command: TBytes): TArray<TBytes>;
begin
  if Version < 2 then raise EArgumentException.Create('Invalid M-Bus version.');
  Result := Client.Method(Self, 9, TValue.From<TBytes>(Command), TDataType.dtOctetString);
end;

function TGXDLMSMBusClient.InvocationsReset(Client: IGXDLMSClient; Selection: ShortInt): TArray<TBytes>;
begin
  if (Version < 2) or (Selection < 0) or (Selection > 3) then
    raise EArgumentException.Create('Invalid M-Bus version or selection.');
  Result := Client.Method(Self, 10, TValue.From<ShortInt>(Selection), TDataType.dtInt8);
end;

function TGXDLMSMBusClient.GetMethodCount: Integer;
begin
  if Version >= 2 then begin Result := 10; Exit; end;
  Result := 8;
end;

function TGXDLMSMBusClient.GetDataType(index: Integer): TDataType;
begin
  if Version >= 2 then
    case index of
      15: begin Result := TDataType.dtUInt8; Exit; end;
      16: begin Result := TDataType.dtArray; Exit; end;
    end;
  case index of
  1:Result := TDataType.dtOctetString;
  2: Result := TDataType.dtOctetString;
  3: Result := TDataType.dtArray;
  4: Result := TDataType.dtUInt32;
  5: Result := TDataType.dtUInt8;
  6: Result := TDataType.dtUInt32;
  7: Result := TDataType.dtUInt16;
  8: Result := TDataType.dtUInt8;
  9: Result := TDataType.dtUInt8;
  10: Result := TDataType.dtUInt8;
  11: Result := TDataType.dtUInt8;
  12: Result := TDataType.dtUInt8;
  13: Result := TDataType.dtUInt16;
  14: Result := TDataType.dtEnum;
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

function TGXDLMSMBusClient.GetValue(e: TValueEventArgs): TValue;
var
  buff: TGXByteBuffer;
  it : TPair<string, string>;
begin
  if Version >= 2 then
    case e.Index of
      15: begin Result := FConfigurationExtension; Exit; end;
      16: begin Result := TValue.From<TMBusClientValues>(FInvocationStatus); Exit; end;
    end;
  case e.Index of
  1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  2: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(MBusPortReference));
  3:
  begin
    buff := TGXByteBuffer.Create();
    try
      buff.SetUInt8(Integer(TDataType.dtArray));
      TGXCommon.SetObjectCount(FCaptureDefinition.Count, buff);
      for it in FCaptureDefinition do
      begin
        buff.SetUInt8(Integer(TDataType.dtStructure));
        buff.SetUInt8(2);
        TGXCommon.SetData(buff, TDataType.dtOctetString, TValue.From<TBytes>(TGXByteBuffer.HexToBytes(it.Key)));
        TGXCommon.SetData(buff, TDataType.dtOctetString, TValue.From<TBytes>(TGXByteBuffer.HexToBytes(it.Value)));
      end;
      Result := TValue.From<TBytes>(buff.ToArray());
    finally
      freeAndNil(buff);
    end;
  end;
  4: Result := FCapturePeriod;
  5: Result := FPrimaryAddress;
  6: Result := FIdentificationNumber;
  7: Result := FManufacturerID;
  8: Result := FDataHeaderVersion;
  9: Result := FDeviceType;
  10: Result := FAccessNumber;
  11: Result := FStatus;
  12: Result := FAlarm;
  13: Result := FConfiguration;
  14: Result := Integer(FEncryptionKeyStatus);
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

procedure TGXDLMSMBusClient.SetValue(e: TValueEventArgs);
var
  it : TValue;
  tmp: TArray<TValue>;
begin
  if Version >= 2 then
    case e.Index of
      15: begin FConfigurationExtension := e.Value.AsInteger; Exit; end;
      16: begin FInvocationStatus := e.Value.AsType<TMBusClientValues>(); Exit; end;
    end;
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FMBusPortReference := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 3 Then
  begin
    FCaptureDefinition.Clear();
    if not (e.Value.IsType<TGXValueArray>()) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    for it in e.Value.AsType<TGXValueArray>() do
    begin
      if not (it.IsType<TGXValueArray>()) then
      begin
        FCaptureDefinition.Clear();
        e.Error := TErrorCode.ecUnmatchedType;
        Exit;
      end;
      tmp := it.AsType<TGXValueArray>();
      if (Length(tmp) <> 2) or not (tmp[0].IsType<TBytes>()) or not (tmp[1].IsType<TBytes>()) then
      begin
        FCaptureDefinition.Clear();
        e.Error := TErrorCode.ecUnmatchedType;
        Exit;
      end;
      FCaptureDefinition.Add(TPair<string, string>.Create(
        TGXByteBuffer.ToHexString(tmp[0].AsType<TBytes>()),
        TGXByteBuffer.ToHexString(tmp[1].AsType<TBytes>())));
    end;
  end
  else if e.Index = 4 Then
  begin
    FCapturePeriod := e.Value.AsInteger;
  end
  else if e.Index = 5 Then
  begin
    FPrimaryAddress := e.Value.AsInteger;
  end
  else if e.Index = 6 Then
  begin
    FIdentificationNumber := e.Value.AsInteger;
  end
  else if e.Index = 7 Then
  begin
    FManufacturerID := e.Value.AsInteger;
  end
  else if e.Index = 8 Then
  begin
    FDataHeaderVersion := e.Value.AsInteger;
  end
  else if e.Index = 9 Then
  begin
    FDeviceType := e.Value.AsInteger;
  end
  else if e.Index = 10 Then
  begin
    FAccessNumber := e.Value.AsInteger;
  end
  else if e.Index = 11 Then
  begin
    FStatus := e.Value.AsInteger;
  end
  else if e.Index = 12 Then
  begin
    FAlarm := e.Value.AsInteger;
  end
  else if e.Index = 13 Then
  begin
    FConfiguration := e.Value.AsInteger;
  end
  else if e.Index = 14 Then
  begin
    FEncryptionKeyStatus := TMBusEncryptionKeyStatus(e.Value.AsInteger);
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSMBusClient.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
