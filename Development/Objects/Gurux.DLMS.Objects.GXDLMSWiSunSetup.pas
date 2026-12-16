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

/// COSEM interface class 95: WiSunSetup.
unit Gurux.DLMS.Objects.GXDLMSWiSunSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// WiSunSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSWiSunSetup = class(TGXDLMSObject)
  private
    FNetworkName: TBytes;
    FRoutingMethod: Byte;
    FPanId: Word;
    FDiscoveryMinimumInterval: Byte;
    FDiscoveryMaximumInterval: Byte;
    FDataMessageMinimumInterval: Byte;
    FDataMessageMaximumInterval: Byte;
    FDefaultDioIntervalMinimum: Byte;
    FDefaultDioIntervalDoublings: Byte;
    FChannelPlan: TArray<TValue>;
    FChannelFunction: Byte;
    FExcludedChannels: TValue;
    FJoinState: Byte;
    FRegulatoryChannelExclusions: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: NetworkName. Wire type OctetString.
    property NetworkName: TBytes read FNetworkName write FNetworkName;
    /// COSEM attribute 3: RoutingMethod. Wire type Enum.
    property RoutingMethod: Byte read FRoutingMethod write FRoutingMethod;
    /// COSEM attribute 4: PanId. Wire type UInt16.
    property PanId: Word read FPanId write FPanId;
    /// COSEM attribute 5: DiscoveryMinimumInterval. Wire type UInt8.
    property DiscoveryMinimumInterval: Byte read FDiscoveryMinimumInterval write FDiscoveryMinimumInterval;
    /// COSEM attribute 6: DiscoveryMaximumInterval. Wire type UInt8.
    property DiscoveryMaximumInterval: Byte read FDiscoveryMaximumInterval write FDiscoveryMaximumInterval;
    /// COSEM attribute 7: DataMessageMinimumInterval. Wire type UInt8.
    property DataMessageMinimumInterval: Byte read FDataMessageMinimumInterval write FDataMessageMinimumInterval;
    /// COSEM attribute 8: DataMessageMaximumInterval. Wire type UInt8.
    property DataMessageMaximumInterval: Byte read FDataMessageMaximumInterval write FDataMessageMaximumInterval;
    /// COSEM attribute 9: DefaultDioIntervalMinimum. Wire type UInt8.
    property DefaultDioIntervalMinimum: Byte read FDefaultDioIntervalMinimum write FDefaultDioIntervalMinimum;
    /// COSEM attribute 10: DefaultDioIntervalDoublings. Wire type UInt8.
    property DefaultDioIntervalDoublings: Byte read FDefaultDioIntervalDoublings write FDefaultDioIntervalDoublings;
    /// COSEM attribute 11: ChannelPlan. Zero-based native fields; AXDR schema s(17,17). Managed arrays; no object ownership.
    property ChannelPlan: TArray<TValue> read FChannelPlan write FChannelPlan;
    /// COSEM attribute 12: ChannelFunction. Wire type Enum.
    property ChannelFunction: Byte read FChannelFunction write FChannelFunction;
    /// COSEM attribute 13: ExcludedChannels. Wire type None.
    property ExcludedChannels: TValue read FExcludedChannels write FExcludedChannels;
    /// COSEM attribute 14: JoinState. Wire type Enum.
    property JoinState: Byte read FJoinState write FJoinState;
    /// COSEM attribute 15: RegulatoryChannelExclusions. Zero-based native fields; AXDR schema s(18,4). Managed arrays; no object ownership.
    property RegulatoryChannelExclusions: TArray<TValue> read FRegulatoryChannelExclusions write FRegulatoryChannelExclusions;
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
    /// Builds COSEM action 1 (ResetJoinState); caller transmits returned frames.
    function ResetJoinState(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSWiSunSetup.Create;
begin
  Create('0.0.34.0.0.255', 0);
end;

constructor TGXDLMSWiSunSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSWiSunSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otWiSunSetup, ln, sn);
  Version := 0;
  FDataMessageMinimumInterval := 10;
  FDataMessageMaximumInterval := 3;
  FRoutingMethod := 1;
  FRoutingMethod := 1;
  FDataMessageMinimumInterval := 10;
  FDataMessageMaximumInterval := 3;
  FChannelPlan := TGXCosemValue.DefaultValue('s(17,17)').AsType<TGXValueArray>();
  FRegulatoryChannelExclusions := TGXCosemValue.DefaultValue('s(18,4)').AsType<TGXValueArray>();
end;

function TGXDLMSWiSunSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := '22';
    4: Result := '18';
    5: Result := '17';
    6: Result := '17';
    7: Result := '17';
    8: Result := '17';
    9: Result := '17';
    10: Result := '17';
    11: Result := 's(17,17)';
    12: Result := '22';
    13: Result := '*';
    14: Result := '22';
    15: Result := 's(18,4)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWiSunSetup.GetAttributeCount: Integer;
begin
  Result := 15;
end;

function TGXDLMSWiSunSetup.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSWiSunSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
  if Index = 13 then
  begin
    Result := inherited GetDataType(Index);
    if Result = TDataType.dtNone then
    begin
      Result := TGXCosemValue.DataTypeOf(FExcludedChannels);
    end;
    Exit;
  end;
  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtEnum;
    4: Result := TDataType.dtUInt16;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt8;
    7: Result := TDataType.dtUInt8;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt8;
    11: Result := TDataType.dtStructure;
    12: Result := TDataType.dtEnum;
    13: Result := TDataType.dtNone;
    14: Result := TDataType.dtEnum;
    15: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWiSunSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSWiSunSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TBytes>(FNetworkName);
    3: Result[2] := FRoutingMethod;
    4: Result[3] := FPanId;
    5: Result[4] := FDiscoveryMinimumInterval;
    6: Result[5] := FDiscoveryMaximumInterval;
    7: Result[6] := FDataMessageMinimumInterval;
    8: Result[7] := FDataMessageMaximumInterval;
    9: Result[8] := FDefaultDioIntervalMinimum;
    10: Result[9] := FDefaultDioIntervalDoublings;
    11: Result[10] := TValue.From<TGXValueArray>(FChannelPlan);
    12: Result[11] := FChannelFunction;
    13: Result[12] := FExcludedChannels;
    14: Result[13] := FJoinState;
    15: Result[14] := TValue.From<TGXValueArray>(FRegulatoryChannelExclusions);
    end;
  end;
end;

function TGXDLMSWiSunSetup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(FNetworkName);
    3: Result := FRoutingMethod;
    4: Result := FPanId;
    5: Result := FDiscoveryMinimumInterval;
    6: Result := FDiscoveryMaximumInterval;
    7: Result := FDataMessageMinimumInterval;
    8: Result := FDataMessageMaximumInterval;
    9: Result := FDefaultDioIntervalMinimum;
    10: Result := FDefaultDioIntervalDoublings;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FChannelPlan)));
    end;
    12: Result := FChannelFunction;
    13: if (FExcludedChannels.IsType<TGXCosemTypedValue>()) then
    begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode('*', FExcludedChannels));
    end
    else
      Result := FExcludedChannels;
    14: Result := FJoinState;
    15: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(15), TValue.From<TGXValueArray>(FRegulatoryChannelExclusions)));
    end;
  end;
end;

procedure TGXDLMSWiSunSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FNetworkName := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TBytes>();
    3: FRoutingMethod := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FPanId := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Word>();
    5: FDiscoveryMinimumInterval := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FDiscoveryMaximumInterval := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FDataMessageMinimumInterval := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Byte>();
    8: FDataMessageMaximumInterval := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FDefaultDioIntervalMinimum := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FDefaultDioIntervalDoublings := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FChannelPlan := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    12: FChannelFunction := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Byte>();
    13: if e.Value.IsEmpty then
      FExcludedChannels := TValue.Empty
    else if e.Value.IsArray then
      FExcludedChannels := TGXCosemValue.Typed(TDataType.dtStructure,
        TGXCosemValue.Normalize('s(15,a(s(18,18)))', e.Value))
    else
      FExcludedChannels := TGXCosemValue.Typed(TDataType.dtBitString, e.Value);
    14: FJoinState := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Byte>();
    15: FRegulatoryChannelExclusions := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSWiSunSetup.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSWiSunSetup.ResetJoinState(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSWiSunSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Parameters.IsEmpty or (e.Parameters.AsInt64 <> 0) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    FJoinState := 0;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
