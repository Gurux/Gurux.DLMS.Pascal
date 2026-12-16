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

/// COSEM interface class 67: SensorManager.
unit Gurux.DLMS.Objects.GXDLMSSensorManager;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// SensorManager attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSSensorManager = class(TGXDLMSObject)
  private
    FDefaultRawValue: TValue;
    FSerialNumber: TBytes;
    FMetrologicalIdentification: TBytes;
    FOutputType: Byte;
    FAdjustmentMethod: TBytes;
    FSealingMethod: Byte;
    FRawValue: TValue;
    FScalerUnit: TArray<TValue>;
    FStatus: TValue;
    FCaptureTime: TValue;
    FRawValueThresholds: TArray<TValue>;
    FRawValueActions: TArray<TValue>;
    FProcessedValue: TArray<TValue>;
    FProcessedValueThresholds: TArray<TValue>;
    FProcessedValueActions: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Instance-specific raw value restored by action 1; objects remain caller owned.
    property DefaultRawValue: TValue read FDefaultRawValue write FDefaultRawValue;
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: SerialNumber. Wire type OctetString.
    property SerialNumber: TBytes read FSerialNumber write FSerialNumber;
    /// COSEM attribute 3: MetrologicalIdentification. Wire type OctetString.
    property MetrologicalIdentification: TBytes read FMetrologicalIdentification write FMetrologicalIdentification;
    /// COSEM attribute 4: OutputType. Wire type Enum.
    property OutputType: Byte read FOutputType write FOutputType;
    /// COSEM attribute 5: AdjustmentMethod. Wire type OctetString.
    property AdjustmentMethod: TBytes read FAdjustmentMethod write FAdjustmentMethod;
    /// COSEM attribute 6: SealingMethod. Wire type Enum.
    property SealingMethod: Byte read FSealingMethod write FSealingMethod;
    /// COSEM attribute 7: RawValue. Wire type None.
    property RawValue: TValue read FRawValue write FRawValue;
    /// COSEM attribute 8: ScalerUnit. Zero-based native fields; AXDR schema s(15,22). Managed arrays; no object ownership.
    property ScalerUnit: TArray<TValue> read FScalerUnit write FScalerUnit;
    /// COSEM attribute 9: Status. Wire type None.
    property Status: TValue read FStatus write FStatus;
    /// COSEM attribute 10: CaptureTime. Wire type DateTime.
    property CaptureTime: TValue read FCaptureTime write FCaptureTime;
    /// COSEM attribute 11: RawValueThresholds. Zero-based native fields; AXDR schema a(*). Managed arrays; no object ownership.
    property RawValueThresholds: TArray<TValue> read FRawValueThresholds write FRawValueThresholds;
    /// COSEM attribute 12: RawValueActions. Zero-based native fields; AXDR schema a(s(s(9,18),s(9,18))). Managed arrays; no object ownership.
    property RawValueActions: TArray<TValue> read FRawValueActions write FRawValueActions;
    /// COSEM attribute 13: ProcessedValue. Zero-based native fields; AXDR schema s(18,9,15). Managed arrays; no object ownership.
    property ProcessedValue: TArray<TValue> read FProcessedValue write FProcessedValue;
    /// COSEM attribute 14: ProcessedValueThresholds. Zero-based native fields; AXDR schema a(*). Managed arrays; no object ownership.
    property ProcessedValueThresholds: TArray<TValue> read FProcessedValueThresholds write FProcessedValueThresholds;
    /// COSEM attribute 15: ProcessedValueActions. Zero-based native fields; AXDR schema a(s(s(9,18),s(9,18))). Managed arrays; no object ownership.
    property ProcessedValueActions: TArray<TValue> read FProcessedValueActions write FProcessedValueActions;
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

uses Gurux.DLMS.ErrorCode, Gurux.DLMS.GXDateTime;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSSensorManager.Create;
begin
  Create('0.0.0.0.0.0', 0);
end;

constructor TGXDLMSSensorManager.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSSensorManager.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otSensorManager, ln, sn);
  Version := 0;
  FOutputType := 0;
  FSealingMethod := 0;
  FScalerUnit := TGXCosemValue.DefaultValue('s(15,22)').AsType<TGXValueArray>();
  FCaptureTime := TGXCosemValue.DefaultValue('25');
  FRawValueThresholds := TGXCosemValue.DefaultValue('a(*)').AsType<TGXValueArray>();
  FRawValueActions := TGXCosemValue.DefaultValue('a(s(s(9,18),s(9,18)))').AsType<TGXValueArray>();
  FProcessedValue := TGXCosemValue.DefaultValue('s(18,9,15)').AsType<TGXValueArray>();
  FProcessedValueThresholds := TGXCosemValue.DefaultValue('a(*)').AsType<TGXValueArray>();
  FProcessedValueActions := TGXCosemValue.DefaultValue('a(s(s(9,18),s(9,18)))').AsType<TGXValueArray>();
end;

function TGXDLMSSensorManager.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := '9';
    4: Result := '22';
    5: Result := '9';
    6: Result := '22';
    7: Result := '*';
    8: Result := 's(15,22)';
    9: Result := '*';
    10: Result := '25';
    11: Result := 'a(*)';
    12: Result := 'a(s(s(9,18),s(9,18)))';
    13: Result := 's(18,9,15)';
    14: Result := 'a(*)';
    15: Result := 'a(s(s(9,18),s(9,18)))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSensorManager.GetAttributeCount: Integer;
begin
  Result := 15;
end;

function TGXDLMSSensorManager.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSSensorManager.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
  if Index = 7 then
  begin
    Result := inherited GetDataType(Index);
    if Result = TDataType.dtNone then
    begin
      Result := TGXCosemValue.DataTypeOf(FRawValue);
    end;
    Exit;
  end;
  if Index = 9 then
  begin
    Result := inherited GetDataType(Index);
    if Result = TDataType.dtNone then
    begin
      Result := TGXCosemValue.DataTypeOf(FStatus);
    end;
    Exit;
  end;
  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtOctetString;
    4: Result := TDataType.dtEnum;
    5: Result := TDataType.dtOctetString;
    6: Result := TDataType.dtEnum;
    7: Result := TDataType.dtNone;
    8: Result := TDataType.dtStructure;
    9: Result := TDataType.dtNone;
    10: Result := TDataType.dtDateTime;
    11: Result := TDataType.dtArray;
    12: Result := TDataType.dtArray;
    13: Result := TDataType.dtStructure;
    14: Result := TDataType.dtArray;
    15: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSensorManager.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSSensorManager.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TBytes>(FSerialNumber);
    3: Result[2] := TValue.From<TBytes>(FMetrologicalIdentification);
    4: Result[3] := FOutputType;
    5: Result[4] := TValue.From<TBytes>(FAdjustmentMethod);
    6: Result[5] := FSealingMethod;
    7: Result[6] := FRawValue;
    8: Result[7] := TValue.From<TGXValueArray>(FScalerUnit);
    9: Result[8] := FStatus;
    10: Result[9] := FCaptureTime;
    11: Result[10] := TValue.From<TGXValueArray>(FRawValueThresholds);
    12: Result[11] := TValue.From<TGXValueArray>(FRawValueActions);
    13: Result[12] := TValue.From<TGXValueArray>(FProcessedValue);
    14: Result[13] := TValue.From<TGXValueArray>(FProcessedValueThresholds);
    15: Result[14] := TValue.From<TGXValueArray>(FProcessedValueActions);
    end;
  end;
end;

function TGXDLMSSensorManager.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(FSerialNumber);
    3: Result := TValue.From<TBytes>(FMetrologicalIdentification);
    4: Result := FOutputType;
    5: Result := TValue.From<TBytes>(FAdjustmentMethod);
    6: Result := FSealingMethod;
    7: if (FRawValue.IsType<TGXCosemTypedValue>()) then
    begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode('*', FRawValue));
    end
    else
      Result := FRawValue;
    8: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(8), TValue.From<TGXValueArray>(FScalerUnit)));
    end;
    9: if (FStatus.IsType<TGXCosemTypedValue>()) then
    begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode('*', FStatus));
    end
    else
      Result := FStatus;
    10: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode('25', FCaptureTime));
    end;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FRawValueThresholds)));
    end;
    12: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(12), TValue.From<TGXValueArray>(FRawValueActions)));
    end;
    13: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(13), TValue.From<TGXValueArray>(FProcessedValue)));
    end;
    14: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(14), TValue.From<TGXValueArray>(FProcessedValueThresholds)));
    end;
    15: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(15), TValue.From<TGXValueArray>(FProcessedValueActions)));
    end;
  end;
end;

procedure TGXDLMSSensorManager.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FSerialNumber := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TBytes>();
    3: FMetrologicalIdentification := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TBytes>();
    4: FOutputType := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FAdjustmentMethod := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TBytes>();
    6: FSealingMethod := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FRawValue := e.Value;
    8: FScalerUnit := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<TGXValueArray>();
    9: FStatus := e.Value;
    10: FCaptureTime := e.Value;
    11: FRawValueThresholds := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    12: FRawValueActions := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<TGXValueArray>();
    13: FProcessedValue := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<TGXValueArray>();
    14: FProcessedValueThresholds := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<TGXValueArray>();
    15: FProcessedValueActions := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSSensorManager.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSSensorManager.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSSensorManager.Invoke(e: TValueEventArgs): TBytes;
var
  Stamp: TGXDateTime;
  Bytes: TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    Stamp := TGXDateTime.Create(Now);
    try
      Bytes := TGXCosemValue.Encode('25', TValue.From<TGXDateTime>(Stamp));
    finally
      Stamp.Free;
    end;
    FCaptureTime := TValue.From<TBytes>(Copy(Bytes, 1, Length(Bytes) - 1));
    FRawValue := FDefaultRawValue;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
