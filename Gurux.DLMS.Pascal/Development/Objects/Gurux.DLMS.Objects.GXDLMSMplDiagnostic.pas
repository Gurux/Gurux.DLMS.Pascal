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

/// COSEM interface class 98: MplDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSMplDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// MplDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSMplDiagnostic = class(TGXDLMSObject)
  private
    FProactiveForwarding: Boolean;
    FZ: Byte;
    FTimeUnit: Byte;
    FSeedEntryLifetime: Word;
    FDataMessageK: Byte;
    FDataMessageMinimumInterval: Word;
    FDataMessageMaximumInterval: Byte;
    FDataMessageTimerExpirations: Word;
    FControlMessageK: Byte;
    FControlMessageMinimumInterval: Word;
    FControlMessageMaximumInterval: Byte;
    FControlMessageTimerExpirations: Word;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ProactiveForwarding. Wire type Boolean.
    property ProactiveForwarding: Boolean read FProactiveForwarding write FProactiveForwarding;
    /// COSEM attribute 3: Z. Wire type UInt8.
    property Z: Byte read FZ write FZ;
    /// COSEM attribute 4: TimeUnit. Wire type UInt8.
    property TimeUnit: Byte read FTimeUnit write FTimeUnit;
    /// COSEM attribute 5: SeedEntryLifetime. Wire type UInt16.
    property SeedEntryLifetime: Word read FSeedEntryLifetime write FSeedEntryLifetime;
    /// COSEM attribute 6: DataMessageK. Wire type UInt8.
    property DataMessageK: Byte read FDataMessageK write FDataMessageK;
    /// COSEM attribute 7: DataMessageMinimumInterval. Wire type UInt16.
    property DataMessageMinimumInterval: Word read FDataMessageMinimumInterval write FDataMessageMinimumInterval;
    /// COSEM attribute 8: DataMessageMaximumInterval. Wire type UInt8.
    property DataMessageMaximumInterval: Byte read FDataMessageMaximumInterval write FDataMessageMaximumInterval;
    /// COSEM attribute 9: DataMessageTimerExpirations. Wire type UInt16.
    property DataMessageTimerExpirations: Word read FDataMessageTimerExpirations write FDataMessageTimerExpirations;
    /// COSEM attribute 10: ControlMessageK. Wire type UInt8.
    property ControlMessageK: Byte read FControlMessageK write FControlMessageK;
    /// COSEM attribute 11: ControlMessageMinimumInterval. Wire type UInt16.
    property ControlMessageMinimumInterval: Word read FControlMessageMinimumInterval write FControlMessageMinimumInterval;
    /// COSEM attribute 12: ControlMessageMaximumInterval. Wire type UInt8.
    property ControlMessageMaximumInterval: Byte read FControlMessageMaximumInterval write FControlMessageMaximumInterval;
    /// COSEM attribute 13: ControlMessageTimerExpirations. Wire type UInt16.
    property ControlMessageTimerExpirations: Word read FControlMessageTimerExpirations write FControlMessageTimerExpirations;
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

constructor TGXDLMSMplDiagnostic.Create;
begin
  Create('0.0.34.3.0.255', 0);
end;

constructor TGXDLMSMplDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMplDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otMplDiagnostic, ln, sn);
  Version := 0;


end;

function TGXDLMSMplDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '3';
    3: Result := '17';
    4: Result := '17';
    5: Result := '18';
    6: Result := '17';
    7: Result := '18';
    8: Result := '17';
    9: Result := '18';
    10: Result := '17';
    11: Result := '18';
    12: Result := '17';
    13: Result := '18';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMplDiagnostic.GetAttributeCount: Integer;
begin
  Result := 13;
end;

function TGXDLMSMplDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSMplDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtBoolean;
    3: Result := TDataType.dtUInt8;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtUInt16;
    6: Result := TDataType.dtUInt8;
    7: Result := TDataType.dtUInt16;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt16;
    10: Result := TDataType.dtUInt8;
    11: Result := TDataType.dtUInt16;
    12: Result := TDataType.dtUInt8;
    13: Result := TDataType.dtUInt16;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMplDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSMplDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FProactiveForwarding;
    3: Result[2] := FZ;
    4: Result[3] := FTimeUnit;
    5: Result[4] := FSeedEntryLifetime;
    6: Result[5] := FDataMessageK;
    7: Result[6] := FDataMessageMinimumInterval;
    8: Result[7] := FDataMessageMaximumInterval;
    9: Result[8] := FDataMessageTimerExpirations;
    10: Result[9] := FControlMessageK;
    11: Result[10] := FControlMessageMinimumInterval;
    12: Result[11] := FControlMessageMaximumInterval;
    13: Result[12] := FControlMessageTimerExpirations;
    end;
  end;
end;

function TGXDLMSMplDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FProactiveForwarding;
    3: Result := FZ;
    4: Result := FTimeUnit;
    5: Result := FSeedEntryLifetime;
    6: Result := FDataMessageK;
    7: Result := FDataMessageMinimumInterval;
    8: Result := FDataMessageMaximumInterval;
    9: Result := FDataMessageTimerExpirations;
    10: Result := FControlMessageK;
    11: Result := FControlMessageMinimumInterval;
    12: Result := FControlMessageMaximumInterval;
    13: Result := FControlMessageTimerExpirations;
  end;
end;

procedure TGXDLMSMplDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FProactiveForwarding := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Boolean>();
    3: FZ := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FTimeUnit := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FSeedEntryLifetime := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Word>();
    6: FDataMessageK := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FDataMessageMinimumInterval := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Word>();
    8: FDataMessageMaximumInterval := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FDataMessageTimerExpirations := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Word>();
    10: FControlMessageK := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FControlMessageMinimumInterval := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<Word>();
    12: FControlMessageMaximumInterval := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Byte>();
    13: FControlMessageTimerExpirations := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Word>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSMplDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSMplDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSMplDiagnostic.Invoke(e: TValueEventArgs): TBytes;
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
    FProactiveForwarding := False;
    FZ := 0;
    FTimeUnit := 0;
    FSeedEntryLifetime := 0;
    FDataMessageK := 0;
    FDataMessageMinimumInterval := 0;
    FDataMessageMaximumInterval := 0;
    FDataMessageTimerExpirations := 0;
    FControlMessageK := 0;
    FControlMessageMinimumInterval := 0;
    FControlMessageMaximumInterval := 0;
    FControlMessageTimerExpirations := 0;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
