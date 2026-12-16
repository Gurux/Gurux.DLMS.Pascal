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

/// COSEM interface class 129: LoRaWanDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSLoRaWanDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// LoRaWanDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSLoRaWanDiagnostic = class(TGXDLMSObject)
  private
    FInternalErrorCode: Byte;
    FOutFramesUnconfirmedCounter: UInt32;
    FOutFramesConfirmedCounter: UInt32;
    FInFramesUnconfirmedCounter: UInt32;
    FInFramesConfirmedCounter: UInt32;
    FInMacCommandCounter: UInt32;
    FInMacAnswerErrorCounter: UInt32;
    FInMacIgnoredCounter: UInt32;
    FPacketErrorRate: ShortInt;
    FMeanRssiRx1: ShortInt;
    FMeanSnrRx1: ShortInt;
    FMeanRssiRx2: ShortInt;
    FMeanSnrRx2: ShortInt;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: InternalErrorCode. Wire type Enum.
    property InternalErrorCode: Byte read FInternalErrorCode write FInternalErrorCode;
    /// COSEM attribute 3: OutFramesUnconfirmedCounter. Wire type UInt32.
    property OutFramesUnconfirmedCounter: UInt32 read FOutFramesUnconfirmedCounter write FOutFramesUnconfirmedCounter;
    /// COSEM attribute 4: OutFramesConfirmedCounter. Wire type UInt32.
    property OutFramesConfirmedCounter: UInt32 read FOutFramesConfirmedCounter write FOutFramesConfirmedCounter;
    /// COSEM attribute 5: InFramesUnconfirmedCounter. Wire type UInt32.
    property InFramesUnconfirmedCounter: UInt32 read FInFramesUnconfirmedCounter write FInFramesUnconfirmedCounter;
    /// COSEM attribute 6: InFramesConfirmedCounter. Wire type UInt32.
    property InFramesConfirmedCounter: UInt32 read FInFramesConfirmedCounter write FInFramesConfirmedCounter;
    /// COSEM attribute 7: InMacCommandCounter. Wire type UInt32.
    property InMacCommandCounter: UInt32 read FInMacCommandCounter write FInMacCommandCounter;
    /// COSEM attribute 8: InMacAnswerErrorCounter. Wire type UInt32.
    property InMacAnswerErrorCounter: UInt32 read FInMacAnswerErrorCounter write FInMacAnswerErrorCounter;
    /// COSEM attribute 9: InMacIgnoredCounter. Wire type UInt32.
    property InMacIgnoredCounter: UInt32 read FInMacIgnoredCounter write FInMacIgnoredCounter;
    /// COSEM attribute 10: PacketErrorRate. Wire type Int8.
    property PacketErrorRate: ShortInt read FPacketErrorRate write FPacketErrorRate;
    /// COSEM attribute 11: MeanRssiRx1. Wire type Int8.
    property MeanRssiRx1: ShortInt read FMeanRssiRx1 write FMeanRssiRx1;
    /// COSEM attribute 12: MeanSnrRx1. Wire type Int8.
    property MeanSnrRx1: ShortInt read FMeanSnrRx1 write FMeanSnrRx1;
    /// COSEM attribute 13: MeanRssiRx2. Wire type Int8.
    property MeanRssiRx2: ShortInt read FMeanRssiRx2 write FMeanRssiRx2;
    /// COSEM attribute 14: MeanSnrRx2. Wire type Int8.
    property MeanSnrRx2: ShortInt read FMeanSnrRx2 write FMeanSnrRx2;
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
    /// Builds COSEM action 1 (Reset); caller transmits returned frames.
    function Reset(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSLoRaWanDiagnostic.Create;
begin
  Create('0.0.25.15.0.255', 0);
end;

constructor TGXDLMSLoRaWanDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSLoRaWanDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otLoRaWanDiagnostic, ln, sn);
  Version := 0;


end;

function TGXDLMSLoRaWanDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '6';
    4: Result := '6';
    5: Result := '6';
    6: Result := '6';
    7: Result := '6';
    8: Result := '6';
    9: Result := '6';
    10: Result := '15';
    11: Result := '15';
    12: Result := '15';
    13: Result := '15';
    14: Result := '15';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLoRaWanDiagnostic.GetAttributeCount: Integer;
begin
  Result := 14;
end;

function TGXDLMSLoRaWanDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSLoRaWanDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtEnum;
    3: Result := TDataType.dtUInt32;
    4: Result := TDataType.dtUInt32;
    5: Result := TDataType.dtUInt32;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    8: Result := TDataType.dtUInt32;
    9: Result := TDataType.dtUInt32;
    10: Result := TDataType.dtInt8;
    11: Result := TDataType.dtInt8;
    12: Result := TDataType.dtInt8;
    13: Result := TDataType.dtInt8;
    14: Result := TDataType.dtInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLoRaWanDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSLoRaWanDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FInternalErrorCode;
    3: Result[2] := FOutFramesUnconfirmedCounter;
    4: Result[3] := FOutFramesConfirmedCounter;
    5: Result[4] := FInFramesUnconfirmedCounter;
    6: Result[5] := FInFramesConfirmedCounter;
    7: Result[6] := FInMacCommandCounter;
    8: Result[7] := FInMacAnswerErrorCounter;
    9: Result[8] := FInMacIgnoredCounter;
    10: Result[9] := FPacketErrorRate;
    11: Result[10] := FMeanRssiRx1;
    12: Result[11] := FMeanSnrRx1;
    13: Result[12] := FMeanRssiRx2;
    14: Result[13] := FMeanSnrRx2;
    end;
  end;
end;

function TGXDLMSLoRaWanDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FInternalErrorCode;
    3: Result := FOutFramesUnconfirmedCounter;
    4: Result := FOutFramesConfirmedCounter;
    5: Result := FInFramesUnconfirmedCounter;
    6: Result := FInFramesConfirmedCounter;
    7: Result := FInMacCommandCounter;
    8: Result := FInMacAnswerErrorCounter;
    9: Result := FInMacIgnoredCounter;
    10: Result := FPacketErrorRate;
    11: Result := FMeanRssiRx1;
    12: Result := FMeanSnrRx1;
    13: Result := FMeanRssiRx2;
    14: Result := FMeanSnrRx2;
  end;
end;

procedure TGXDLMSLoRaWanDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FInternalErrorCode := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FOutFramesUnconfirmedCounter := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<UInt32>();
    4: FOutFramesConfirmedCounter := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<UInt32>();
    5: FInFramesUnconfirmedCounter := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt32>();
    6: FInFramesConfirmedCounter := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FInMacCommandCounter := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    8: FInMacAnswerErrorCounter := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<UInt32>();
    9: FInMacIgnoredCounter := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<UInt32>();
    10: FPacketErrorRate := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<ShortInt>();
    11: FMeanRssiRx1 := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<ShortInt>();
    12: FMeanSnrRx1 := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<ShortInt>();
    13: FMeanRssiRx2 := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<ShortInt>();
    14: FMeanSnrRx2 := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<ShortInt>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSLoRaWanDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSLoRaWanDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSLoRaWanDiagnostic.Invoke(e: TValueEventArgs): TBytes;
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
    FOutFramesUnconfirmedCounter := 0;
    FOutFramesConfirmedCounter := 0;
    FInFramesUnconfirmedCounter := 0;
    FInFramesConfirmedCounter := 0;
    FInMacCommandCounter := 0;
    FInMacAnswerErrorCounter := 0;
    FInMacIgnoredCounter := 0;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
