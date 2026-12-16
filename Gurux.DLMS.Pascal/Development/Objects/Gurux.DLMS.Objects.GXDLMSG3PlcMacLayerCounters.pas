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

/// COSEM interface class 90: G3PlcMacLayerCounters.
unit Gurux.DLMS.Objects.GXDLMSG3PlcMacLayerCounters;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// G3PlcMacLayerCounters attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSG3PlcMacLayerCounters = class(TGXDLMSObject)
  private
    FTxDataPacketCount: UInt32;
    FRxDataPacketCount: UInt32;
    FTxCmdPacketCount: UInt32;
    FRxCmdPacketCount: UInt32;
    FCSMAFailCount: UInt32;
    FCSMANoAckCount: UInt32;
    FBadCrcCount: UInt32;
    FTxDataBroadcastCount: UInt32;
    FRxDataBroadcastCount: UInt32;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: TxDataPacketCount. Wire type UInt32.
    property TxDataPacketCount: UInt32 read FTxDataPacketCount write FTxDataPacketCount;
    /// COSEM attribute 3: RxDataPacketCount. Wire type UInt32.
    property RxDataPacketCount: UInt32 read FRxDataPacketCount write FRxDataPacketCount;
    /// COSEM attribute 4: TxCmdPacketCount. Wire type UInt32.
    property TxCmdPacketCount: UInt32 read FTxCmdPacketCount write FTxCmdPacketCount;
    /// COSEM attribute 5: RxCmdPacketCount. Wire type UInt32.
    property RxCmdPacketCount: UInt32 read FRxCmdPacketCount write FRxCmdPacketCount;
    /// COSEM attribute 6: CSMAFailCount. Wire type UInt32.
    property CSMAFailCount: UInt32 read FCSMAFailCount write FCSMAFailCount;
    /// COSEM attribute 7: CSMANoAckCount. Wire type UInt32.
    property CSMANoAckCount: UInt32 read FCSMANoAckCount write FCSMANoAckCount;
    /// COSEM attribute 8: BadCrcCount. Wire type UInt32.
    property BadCrcCount: UInt32 read FBadCrcCount write FBadCrcCount;
    /// COSEM attribute 9: TxDataBroadcastCount. Wire type UInt32.
    property TxDataBroadcastCount: UInt32 read FTxDataBroadcastCount write FTxDataBroadcastCount;
    /// COSEM attribute 10: RxDataBroadcastCount. Wire type UInt32.
    property RxDataBroadcastCount: UInt32 read FRxDataBroadcastCount write FRxDataBroadcastCount;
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
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSG3PlcMacLayerCounters.Create;
begin
  Create('0.0.29.0.0.255', 0);
end;

constructor TGXDLMSG3PlcMacLayerCounters.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSG3PlcMacLayerCounters.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otG3PlcMacLayerCounters, ln, sn);
  Version := 1;


end;

function TGXDLMSG3PlcMacLayerCounters.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '6';
    3: Result := '6';
    4: Result := '6';
    5: Result := '6';
    6: Result := '6';
    7: Result := '6';
    8: Result := '6';
    9: Result := '6';
    10: Result := '6';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcMacLayerCounters.GetAttributeCount: Integer;
begin
  Result := 10;
end;

function TGXDLMSG3PlcMacLayerCounters.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSG3PlcMacLayerCounters.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt32;
    3: Result := TDataType.dtUInt32;
    4: Result := TDataType.dtUInt32;
    5: Result := TDataType.dtUInt32;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    8: Result := TDataType.dtUInt32;
    9: Result := TDataType.dtUInt32;
    10: Result := TDataType.dtUInt32;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcMacLayerCounters.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSG3PlcMacLayerCounters.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FTxDataPacketCount;
    3: Result[2] := FRxDataPacketCount;
    4: Result[3] := FTxCmdPacketCount;
    5: Result[4] := FRxCmdPacketCount;
    6: Result[5] := FCSMAFailCount;
    7: Result[6] := FCSMANoAckCount;
    8: Result[7] := FBadCrcCount;
    9: Result[8] := FTxDataBroadcastCount;
    10: Result[9] := FRxDataBroadcastCount;
    end;
  end;
end;

function TGXDLMSG3PlcMacLayerCounters.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FTxDataPacketCount;
    3: Result := FRxDataPacketCount;
    4: Result := FTxCmdPacketCount;
    5: Result := FRxCmdPacketCount;
    6: Result := FCSMAFailCount;
    7: Result := FCSMANoAckCount;
    8: Result := FBadCrcCount;
    9: Result := FTxDataBroadcastCount;
    10: Result := FRxDataBroadcastCount;
  end;
end;

procedure TGXDLMSG3PlcMacLayerCounters.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FTxDataPacketCount := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<UInt32>();
    3: FRxDataPacketCount := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<UInt32>();
    4: FTxCmdPacketCount := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<UInt32>();
    5: FRxCmdPacketCount := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt32>();
    6: FCSMAFailCount := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FCSMANoAckCount := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    8: FBadCrcCount := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<UInt32>();
    9: FTxDataBroadcastCount := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<UInt32>();
    10: FRxDataBroadcastCount := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<UInt32>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSG3PlcMacLayerCounters.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSG3PlcMacLayerCounters.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    FTxDataPacketCount := 0;
    FRxDataPacketCount := 0;
    FTxCmdPacketCount := 0;
    FRxCmdPacketCount := 0;
    FCSMAFailCount := 0;
    FCSMANoAckCount := 0;
    FBadCrcCount := 0;
    FTxDataBroadcastCount := 0;
    FRxDataBroadcastCount := 0;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
