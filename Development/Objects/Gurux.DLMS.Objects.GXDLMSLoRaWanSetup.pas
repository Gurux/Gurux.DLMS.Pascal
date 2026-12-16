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

/// COSEM interface class 128: LoRaWanSetup.
unit Gurux.DLMS.Objects.GXDLMSLoRaWanSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// LoRaWanSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSLoRaWanSetup = class(TGXDLMSObject)
  private
    FClass: Byte;
    FState: Byte;
    FMaximumTransmitEirpSetting: ShortInt;
    FAdaptiveDataRateMode: Boolean;
    FRegionalParameters: Byte;
    FDeviceOperation: TArray<TValue>;
    FModemVersions: TArray<TValue>;
    FDeviceAddress: UInt32;
    FJoinStrategy: Byte;
    FMulticastParameters: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: Class. Wire type Enum.
    property &Class: Byte read FClass write FClass;
    /// COSEM attribute 3: State. Wire type Enum.
    property State: Byte read FState write FState;
    /// COSEM attribute 4: MaximumTransmitEirpSetting. Wire type Int8.
    property MaximumTransmitEirpSetting: ShortInt read FMaximumTransmitEirpSetting write FMaximumTransmitEirpSetting;
    /// COSEM attribute 5: AdaptiveDataRateMode. Wire type Boolean.
    property AdaptiveDataRateMode: Boolean read FAdaptiveDataRateMode write FAdaptiveDataRateMode;
    /// COSEM attribute 6: RegionalParameters. Wire type Enum.
    property RegionalParameters: Byte read FRegionalParameters write FRegionalParameters;
    /// COSEM attribute 7: DeviceOperation. Zero-based native fields; AXDR schema s(18,18,18). Managed arrays; no object ownership.
    property DeviceOperation: TArray<TValue> read FDeviceOperation write FDeviceOperation;
    /// COSEM attribute 8: ModemVersions. Zero-based native fields; AXDR schema s(*,*,*,*). Managed arrays; no object ownership.
    property ModemVersions: TArray<TValue> read FModemVersions write FModemVersions;
    /// COSEM attribute 9: DeviceAddress. Wire type UInt32.
    property DeviceAddress: UInt32 read FDeviceAddress write FDeviceAddress;
    /// COSEM attribute 10: JoinStrategy. Wire type Enum.
    property JoinStrategy: Byte read FJoinStrategy write FJoinStrategy;
    /// COSEM attribute 11: MulticastParameters. Zero-based native fields; AXDR schema a(s(6,9,6,6,25,18,22,17,6)). Managed arrays; no object ownership.
    property MulticastParameters: TArray<TValue> read FMulticastParameters write FMulticastParameters;
    /// Returns native attribute values for the selected class version.
    function GetValues: TArray<TValue>; override;
    /// Returns readable attribute indices; All includes previously read values.
    function GetAttributeIndexToRead(All: Boolean): TArray<Integer>; override;
    /// Returns the attribute count for Version.
    function GetAttributeCount: Integer; override;
    /// Returns the action count for Version.
    function GetMethodCount: Integer; override;
    /// Returns the AXDR type; rejects indices unavailable in Version.
    function GetDataType(Index: Integer): TDataType; override;
    /// Reads e.Index. Complex results include the AXDR tag and set e.ByteArray.
    /// Invalid indices set e.Error to ReadWriteDenied.
    function GetValue(e: TValueEventArgs): TValue; override;
    /// Applies decoded e.Value after validating ranges and container shape.
    /// Invalid input sets e.Error to UnmatchedType; the old attribute is retained.
    procedure SetValue(e: TValueEventArgs); override;
    /// Encodes an action request with the existing client. The caller sends
    /// the returned frames. Parameters uses native scalars or pre-encoded AXDR
    /// for complex ParameterType values. Does not perform I/O or own Client.
    function Request(Client: IGXDLMSClient; MethodIndex: Integer;
      const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
    /// Builds COSEM action 1 (DisconnectFromNetwork); caller transmits returned frames.
    function DisconnectFromNetwork(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSLoRaWanSetup.Create;
begin
  Create('0.0.25.14.0.255', 0);
end;

constructor TGXDLMSLoRaWanSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSLoRaWanSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otLoRaWanSetup, ln, sn);
  Version := 0;

  FDeviceOperation := TGXCosemValue.DefaultValue('s(18,18,18)').AsType<TGXValueArray>();
  FModemVersions := TGXCosemValue.DefaultValue('s(*,*,*,*)').AsType<TGXValueArray>();
  FMulticastParameters := TGXCosemValue.DefaultValue('a(s(6,9,6,6,25,18,22,17,6))').AsType<TGXValueArray>();
end;

function TGXDLMSLoRaWanSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '22';
    4: Result := '15';
    5: Result := '3';
    6: Result := '22';
    7: Result := 's(18,18,18)';
    8: Result := 's(*,*,*,*)';
    9: Result := '6';
    10: Result := '22';
    11: Result := 'a(s(6,9,6,6,25,18,22,17,6))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLoRaWanSetup.GetAttributeCount: Integer;
begin
  Result := 11;
end;

function TGXDLMSLoRaWanSetup.GetMethodCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSLoRaWanSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtEnum;
    3: Result := TDataType.dtEnum;
    4: Result := TDataType.dtInt8;
    5: Result := TDataType.dtBoolean;
    6: Result := TDataType.dtEnum;
    7: Result := TDataType.dtStructure;
    8: Result := TDataType.dtStructure;
    9: Result := TDataType.dtUInt32;
    10: Result := TDataType.dtEnum;
    11: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLoRaWanSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  Index, Count: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Count := 0;
  for Index := 1 to GetAttributeCount do
  begin
    if (All or ((Index = 1) and (LogicalName = '')) or
      ((Index > 1) and CanRead(Index))) then
    begin
      Result[Count] := Index;
      Inc(Count);
    end;
  end;
  SetLength(Result, Count);
end;

function TGXDLMSLoRaWanSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FClass;
    3: Result[2] := FState;
    4: Result[3] := FMaximumTransmitEirpSetting;
    5: Result[4] := FAdaptiveDataRateMode;
    6: Result[5] := FRegionalParameters;
    7: Result[6] := TValue.From<TGXValueArray>(FDeviceOperation);
    8: Result[7] := TValue.From<TGXValueArray>(FModemVersions);
    9: Result[8] := FDeviceAddress;
    10: Result[9] := FJoinStrategy;
    11: Result[10] := TValue.From<TGXValueArray>(FMulticastParameters);
    end;
  end;
end;

function TGXDLMSLoRaWanSetup.GetValue(e: TValueEventArgs): TValue;
begin
  Result := TValue.Empty;
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  case e.Index of
    1: if FLogicalName = '' then
      Result := TValue.From<TBytes>(TBytes.Create(0, 0, 0, 0, 0, 0))
    else
      Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
    2: Result := FClass;
    3: Result := FState;
    4: Result := FMaximumTransmitEirpSetting;
    5: Result := FAdaptiveDataRateMode;
    6: Result := FRegionalParameters;
    7: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(7), TValue.From<TGXValueArray>(FDeviceOperation)));
    end;
    8: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(8), TValue.From<TGXValueArray>(FModemVersions)));
    end;
    9: Result := FDeviceAddress;
    10: Result := FJoinStrategy;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FMulticastParameters)));
    end;
  end;
end;

procedure TGXDLMSLoRaWanSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FClass := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FState := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FMaximumTransmitEirpSetting := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<ShortInt>();
    5: FAdaptiveDataRateMode := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Boolean>();
    6: FRegionalParameters := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FDeviceOperation := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<TGXValueArray>();
    8: FModemVersions := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<TGXValueArray>();
    9: FDeviceAddress := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<UInt32>();
    10: FJoinStrategy := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FMulticastParameters := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSLoRaWanSetup.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSLoRaWanSetup.DisconnectFromNetwork(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSLoRaWanSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
