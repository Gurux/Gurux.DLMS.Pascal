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

/// COSEM interface class 133: IsoIec14908Diagnostic.
unit Gurux.DLMS.Objects.GXDLMSIsoIec14908Diagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// IsoIec14908Diagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSIsoIec14908Diagnostic = class(TGXDLMSObject)
  private
    FResetDefaults: TArray<UInt32>;
    FPlcSignalQualityStatus: Byte;
    FComModuleState: Byte;
    FReceivedMessageStatus: Byte;
    FNoReceiveBuffer: Word;
    FTransmitNoData: Word;
    FBacklogOverflows: Word;
    FLateAck: Word;
    FFrequencyInvalid: Word;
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
    /// COSEM attribute 2: PlcSignalQualityStatus. Wire type Enum.
    property PlcSignalQualityStatus: Byte read FPlcSignalQualityStatus write FPlcSignalQualityStatus;
    /// COSEM attribute 3: ComModuleState. Wire type Enum.
    property ComModuleState: Byte read FComModuleState write FComModuleState;
    /// COSEM attribute 4: ReceivedMessageStatus. Wire type UInt8.
    property ReceivedMessageStatus: Byte read FReceivedMessageStatus write FReceivedMessageStatus;
    /// COSEM attribute 5: NoReceiveBuffer. Wire type UInt16.
    property NoReceiveBuffer: Word read FNoReceiveBuffer write FNoReceiveBuffer;
    /// COSEM attribute 6: TransmitNoData. Wire type UInt16.
    property TransmitNoData: Word read FTransmitNoData write FTransmitNoData;
    /// COSEM attribute 7: BacklogOverflows. Wire type UInt16.
    property BacklogOverflows: Word read FBacklogOverflows write FBacklogOverflows;
    /// COSEM attribute 8: LateAck. Wire type UInt16.
    property LateAck: Word read FLateAck write FLateAck;
    /// COSEM attribute 9: FrequencyInvalid. Wire type UInt16.
    property FrequencyInvalid: Word read FFrequencyInvalid write FFrequencyInvalid;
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

constructor TGXDLMSIsoIec14908Diagnostic.Create;
begin
  Create('0.0.32.3.0.255', 0);
end;

constructor TGXDLMSIsoIec14908Diagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSIsoIec14908Diagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otIsoIec14908Diagnostic, ln, sn);
  Version := 1;
  SetLength(FResetDefaults, 5);
  FNoReceiveBuffer := 0;
  FTransmitNoData := 0;
  FBacklogOverflows := 0;
  FLateAck := 0;
  FFrequencyInvalid := 0;

end;

function TGXDLMSIsoIec14908Diagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '22';
    4: Result := '17';
    5: Result := '18';
    6: Result := '18';
    7: Result := '18';
    8: Result := '18';
    9: Result := '18';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIsoIec14908Diagnostic.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSIsoIec14908Diagnostic.GetMethodCount: Integer;
begin
  if Version <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  Result := 1;
end;

function TGXDLMSIsoIec14908Diagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtEnum;
    3: Result := TDataType.dtEnum;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtUInt16;
    6: Result := TDataType.dtUInt16;
    7: Result := TDataType.dtUInt16;
    8: Result := TDataType.dtUInt16;
    9: Result := TDataType.dtUInt16;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIsoIec14908Diagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSIsoIec14908Diagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FPlcSignalQualityStatus;
    3: Result[2] := FComModuleState;
    4: Result[3] := FReceivedMessageStatus;
    5: Result[4] := FNoReceiveBuffer;
    6: Result[5] := FTransmitNoData;
    7: Result[6] := FBacklogOverflows;
    8: Result[7] := FLateAck;
    9: Result[8] := FFrequencyInvalid;
    end;
  end;
end;

function TGXDLMSIsoIec14908Diagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FPlcSignalQualityStatus;
    3: Result := FComModuleState;
    4: Result := FReceivedMessageStatus;
    5: Result := FNoReceiveBuffer;
    6: Result := FTransmitNoData;
    7: Result := FBacklogOverflows;
    8: Result := FLateAck;
    9: Result := FFrequencyInvalid;
  end;
end;

procedure TGXDLMSIsoIec14908Diagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FPlcSignalQualityStatus := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FComModuleState := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FReceivedMessageStatus := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FNoReceiveBuffer := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Word>();
    6: FTransmitNoData := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Word>();
    7: FBacklogOverflows := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Word>();
    8: FLateAck := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Word>();
    9: FFrequencyInvalid := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Word>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSIsoIec14908Diagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSIsoIec14908Diagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSIsoIec14908Diagnostic.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Parameters.IsEmpty or (e.Parameters.AsInt64 <> 0) or
      (Length(FResetDefaults) <> 5) then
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
    FNoReceiveBuffer := Word(FResetDefaults[0]);
    FTransmitNoData := Word(FResetDefaults[1]);
    FBacklogOverflows := Word(FResetDefaults[2]);
    FLateAck := Word(FResetDefaults[3]);
    FFrequencyInvalid := Word(FResetDefaults[4]);
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
