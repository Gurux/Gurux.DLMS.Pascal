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

/// COSEM interface class 132: IsoIec14908Status.
unit Gurux.DLMS.Objects.GXDLMSIsoIec14908Status;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// IsoIec14908Status attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSIsoIec14908Status = class(TGXDLMSObject)
  private
    FResetDefaults: TArray<UInt32>;
    FTransmissionErrors: Word;
    FTransmitTxFailure: Word;
    FTransmitTxRetries: Word;
    FReceiveTxFull: Word;
    FLostMessages: Word;
    FMissedMessages: Word;
    FLayer2Received: Word;
    FLayer3Received: Word;
    FMessagesReceived: UInt32;
    FMessagesValidated: UInt32;
    function ValueSchema(Index: Integer): string;
  public
    /// Per-instance values restored by action 1; field order matches counter attributes.
    property ResetDefaults: TArray<UInt32> read FResetDefaults write FResetDefaults;
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: TransmissionErrors. Wire type UInt16.
    property TransmissionErrors: Word read FTransmissionErrors write FTransmissionErrors;
    /// COSEM attribute 3: TransmitTxFailure. Wire type UInt16.
    property TransmitTxFailure: Word read FTransmitTxFailure write FTransmitTxFailure;
    /// COSEM attribute 4: TransmitTxRetries. Wire type UInt16.
    property TransmitTxRetries: Word read FTransmitTxRetries write FTransmitTxRetries;
    /// COSEM attribute 5: ReceiveTxFull. Wire type UInt16.
    property ReceiveTxFull: Word read FReceiveTxFull write FReceiveTxFull;
    /// COSEM attribute 6: LostMessages. Wire type UInt16.
    property LostMessages: Word read FLostMessages write FLostMessages;
    /// COSEM attribute 7: MissedMessages. Wire type UInt16.
    property MissedMessages: Word read FMissedMessages write FMissedMessages;
    /// COSEM attribute 8: Layer2Received. Wire type UInt16.
    property Layer2Received: Word read FLayer2Received write FLayer2Received;
    /// COSEM attribute 9: Layer3Received. Wire type UInt16.
    property Layer3Received: Word read FLayer3Received write FLayer3Received;
    /// COSEM attribute 10: MessagesReceived. Wire type UInt32.
    property MessagesReceived: UInt32 read FMessagesReceived write FMessagesReceived;
    /// COSEM attribute 11: MessagesValidated. Wire type UInt32.
    property MessagesValidated: UInt32 read FMessagesValidated write FMessagesValidated;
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

constructor TGXDLMSIsoIec14908Status.Create;
begin
  Create('0.0.32.2.0.255', 0);
end;

constructor TGXDLMSIsoIec14908Status.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSIsoIec14908Status.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otIsoIec14908Status, ln, sn);
  Version := 1;
  SetLength(FResetDefaults, 10);
  FTransmissionErrors := 0;
  FTransmitTxFailure := 0;
  FTransmitTxRetries := 0;
  FReceiveTxFull := 0;
  FLostMessages := 0;
  FMissedMessages := 0;
  FLayer2Received := 0;
  FLayer3Received := 0;
  FMessagesReceived := 0;
  FMessagesValidated := 0;

end;

function TGXDLMSIsoIec14908Status.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '18';
    3: Result := '18';
    4: Result := '18';
    5: Result := '18';
    6: Result := '18';
    7: Result := '18';
    8: Result := '18';
    9: Result := '18';
    10: Result := '6';
    11: Result := '6';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIsoIec14908Status.GetAttributeCount: Integer;
begin
  Result := 11;
end;

function TGXDLMSIsoIec14908Status.GetMethodCount: Integer;
begin
  if Version <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  Result := 1;
end;

function TGXDLMSIsoIec14908Status.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt16;
    3: Result := TDataType.dtUInt16;
    4: Result := TDataType.dtUInt16;
    5: Result := TDataType.dtUInt16;
    6: Result := TDataType.dtUInt16;
    7: Result := TDataType.dtUInt16;
    8: Result := TDataType.dtUInt16;
    9: Result := TDataType.dtUInt16;
    10: Result := TDataType.dtUInt32;
    11: Result := TDataType.dtUInt32;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIsoIec14908Status.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSIsoIec14908Status.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FTransmissionErrors;
    3: Result[2] := FTransmitTxFailure;
    4: Result[3] := FTransmitTxRetries;
    5: Result[4] := FReceiveTxFull;
    6: Result[5] := FLostMessages;
    7: Result[6] := FMissedMessages;
    8: Result[7] := FLayer2Received;
    9: Result[8] := FLayer3Received;
    10: Result[9] := FMessagesReceived;
    11: Result[10] := FMessagesValidated;
    end;
  end;
end;

function TGXDLMSIsoIec14908Status.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FTransmissionErrors;
    3: Result := FTransmitTxFailure;
    4: Result := FTransmitTxRetries;
    5: Result := FReceiveTxFull;
    6: Result := FLostMessages;
    7: Result := FMissedMessages;
    8: Result := FLayer2Received;
    9: Result := FLayer3Received;
    10: Result := FMessagesReceived;
    11: Result := FMessagesValidated;
  end;
end;

procedure TGXDLMSIsoIec14908Status.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FTransmissionErrors := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Word>();
    3: FTransmitTxFailure := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Word>();
    4: FTransmitTxRetries := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Word>();
    5: FReceiveTxFull := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Word>();
    6: FLostMessages := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Word>();
    7: FMissedMessages := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Word>();
    8: FLayer2Received := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Word>();
    9: FLayer3Received := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Word>();
    10: FMessagesReceived := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<UInt32>();
    11: FMessagesValidated := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<UInt32>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSIsoIec14908Status.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSIsoIec14908Status.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSIsoIec14908Status.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Parameters.IsEmpty or (e.Parameters.AsInt64 <> 0) or
      (Length(FResetDefaults) <> 10) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[0] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[1] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[2] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[3] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[4] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[5] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[6] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    if FResetDefaults[7] > High(Word) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    FTransmissionErrors := Word(FResetDefaults[0]);
    FTransmitTxFailure := Word(FResetDefaults[1]);
    FTransmitTxRetries := Word(FResetDefaults[2]);
    FReceiveTxFull := Word(FResetDefaults[3]);
    FLostMessages := Word(FResetDefaults[4]);
    FMissedMessages := Word(FResetDefaults[5]);
    FLayer2Received := Word(FResetDefaults[6]);
    FLayer3Received := Word(FResetDefaults[7]);
    FMessagesReceived := UInt32(FResetDefaults[8]);
    FMessagesValidated := UInt32(FResetDefaults[9]);
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
