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

/// COSEM interface class 66: MeasurementDataMonitoring.
unit Gurux.DLMS.Objects.GXDLMSMeasurementDataMonitoring;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// MeasurementDataMonitoring attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSMeasurementDataMonitoring = class(TGXDLMSObject)
  private
    FWaveformDataType: TDataType;
    FWaveformData: TArray<TValue>;
    FTriggerTime: UInt64;
    FTriggerSource: TArray<TValue>;
    FStatus: Byte;
    FSamplingRate: UInt32;
    FNumberOfSamplesBeforeTrigger: UInt32;
    FNumberOfSamplesAfterTrigger: UInt32;
    FScalerUnit: TArray<TValue>;
    function EncodeWaveform: TBytes;
    procedure SetWaveform(const Value: TValue);
    function ValueSchema(Index: Integer): string;
  protected
    /// Server acquisition hook; the default refuses capture without hardware.
    function ResetCapture: Boolean; virtual;
    /// Server acquisition hook; override to capture physical samples.
    function TriggerCapture: Boolean; virtual;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// Homogeneous numeric compact-array element type; defaults to Int16.
    property WaveformDataType: TDataType read FWaveformDataType write FWaveformDataType;
    /// COSEM attribute 2: WaveformData. Wire type CompactArray.
    property WaveformData: TArray<TValue> read FWaveformData write FWaveformData;
    /// COSEM attribute 3: TriggerTime. Wire type UInt64.
    property TriggerTime: UInt64 read FTriggerTime write FTriggerTime;
    /// COSEM attribute 4: TriggerSource. Zero-based native fields; AXDR schema s(22,18). Managed arrays; no object ownership.
    property TriggerSource: TArray<TValue> read FTriggerSource write FTriggerSource;
    /// COSEM attribute 5: Status. Wire type Enum.
    property Status: Byte read FStatus write FStatus;
    /// COSEM attribute 6: SamplingRate. Wire type UInt32.
    property SamplingRate: UInt32 read FSamplingRate write FSamplingRate;
    /// COSEM attribute 7: NumberOfSamplesBeforeTrigger. Wire type UInt32.
    property NumberOfSamplesBeforeTrigger: UInt32 read FNumberOfSamplesBeforeTrigger write FNumberOfSamplesBeforeTrigger;
    /// COSEM attribute 8: NumberOfSamplesAfterTrigger. Wire type UInt32.
    property NumberOfSamplesAfterTrigger: UInt32 read FNumberOfSamplesAfterTrigger write FNumberOfSamplesAfterTrigger;
    /// COSEM attribute 9: ScalerUnit. Zero-based native fields; AXDR schema s(15,22). Managed arrays; no object ownership.
    property ScalerUnit: TArray<TValue> read FScalerUnit write FScalerUnit;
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
    /// Builds COSEM action 2 (Trigger); caller transmits returned frames.
    function Trigger(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode, GXByteBuffer;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSMeasurementDataMonitoring.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSMeasurementDataMonitoring.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMeasurementDataMonitoring.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otMeasurementDataMonitoring, ln, sn);
  Version := 0;

  FWaveformData := nil;
  FWaveformDataType := TDataType.dtInt16;
  FTriggerSource := TGXCosemValue.DefaultValue('s(22,18)').AsType<TGXValueArray>();
  FScalerUnit := TGXCosemValue.DefaultValue('s(15,22)').AsType<TGXValueArray>();
end;

function TGXDLMSMeasurementDataMonitoring.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '19';
    3: Result := '21';
    4: Result := 's(22,18)';
    5: Result := '22';
    6: Result := '6';
    7: Result := '6';
    8: Result := '6';
    9: Result := 's(15,22)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMeasurementDataMonitoring.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSMeasurementDataMonitoring.GetMethodCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSMeasurementDataMonitoring.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtCompactArray;
    3: Result := TDataType.dtUInt64;
    4: Result := TDataType.dtStructure;
    5: Result := TDataType.dtEnum;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    8: Result := TDataType.dtUInt32;
    9: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMeasurementDataMonitoring.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSMeasurementDataMonitoring.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FWaveformData);
    3: Result[2] := FTriggerTime;
    4: Result[3] := TValue.From<TGXValueArray>(FTriggerSource);
    5: Result[4] := FStatus;
    6: Result[5] := FSamplingRate;
    7: Result[6] := FNumberOfSamplesBeforeTrigger;
    8: Result[7] := FNumberOfSamplesAfterTrigger;
    9: Result[8] := TValue.From<TGXValueArray>(FScalerUnit);
    end;
  end;
end;

function TGXDLMSMeasurementDataMonitoring.GetValue(e: TValueEventArgs): TValue;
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
    2: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(EncodeWaveform);
    end;
    3: Result := FTriggerTime;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FTriggerSource)));
    end;
    5: Result := FStatus;
    6: Result := FSamplingRate;
    7: Result := FNumberOfSamplesBeforeTrigger;
    8: Result := FNumberOfSamplesAfterTrigger;
    9: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(9), TValue.From<TGXValueArray>(FScalerUnit)));
    end;
  end;
end;

procedure TGXDLMSMeasurementDataMonitoring.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: SetWaveform(e.Value);
    3: FTriggerTime := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<UInt64>();
    4: FTriggerSource := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FStatus := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FSamplingRate := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FNumberOfSamplesBeforeTrigger := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    8: FNumberOfSamplesAfterTrigger := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<UInt32>();
    9: FScalerUnit := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSMeasurementDataMonitoring.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSMeasurementDataMonitoring.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSMeasurementDataMonitoring.Trigger(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 2, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSMeasurementDataMonitoring.ResetCapture: Boolean;
begin
  Result := False;
end;

function TGXDLMSMeasurementDataMonitoring.TriggerCapture: Boolean;
begin
  Result := False;
end;

procedure TGXDLMSMeasurementDataMonitoring.SetWaveform(const Value: TValue);
var
  Items: TArray<TValue>;
  Index: Integer;
  SampleType: TDataType;
begin
  Items := Value.AsType<TGXValueArray>();
  SampleType := FWaveformDataType;
  if Length(Items) <> 0 then
    SampleType := TGXCosemValue.DataTypeOf(Items[0]);
  if not (SampleType in [TDataType.dtInt8, TDataType.dtInt16,
    TDataType.dtInt32, TDataType.dtInt64, TDataType.dtUInt8, TDataType.dtUInt16,
    TDataType.dtUInt32, TDataType.dtUInt64, TDataType.dtFloat32, TDataType.dtFloat64]) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  for Index := 0 to Length(Items) - 1 do
    if TGXCosemValue.DataTypeOf(Items[Index]) <> SampleType then
      raise EArgumentException.Create(SInvalidAttributeIndex);
  FWaveformData := Copy(Items);
  FWaveformDataType := SampleType;
end;

function TGXDLMSMeasurementDataMonitoring.EncodeWaveform: TBytes;
var
  Contents, Data: TGXByteBuffer;
  Bytes: TBytes;
  Index: Integer;
begin
  SetWaveform(TValue.From<TGXValueArray>(FWaveformData));
  Contents := TGXByteBuffer.Create;
  try
    for Index := 0 to Length(FWaveformData) - 1 do
    begin
      Bytes := TGXCosemValue.Encode(IntToStr(Integer(FWaveformDataType)), FWaveformData[Index]);
      Contents.SetArray(Copy(Bytes, 1, Length(Bytes) - 1));
    end;
    Data := TGXByteBuffer.Create;
    try
      Data.SetUInt8(Integer(TDataType.dtCompactArray));
      Data.SetUInt8(Integer(FWaveformDataType));
      TGXCommon.SetObjectCount(Contents.Size, Data);
      Data.SetArray(Contents.ToArray);
      Result := Data.ToArray;
    finally
      Data.Free;
    end;
  finally
    Contents.Free;
  end;
end;

function TGXDLMSMeasurementDataMonitoring.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if e.Index = 1 then
  begin
    if not ResetCapture then
      e.Error := TErrorCode.ecReadWriteDenied;
  end
  else if e.Index = 2 then
  begin
    if (FNumberOfSamplesBeforeTrigger = 0) or (FNumberOfSamplesAfterTrigger = 0) or
      not TriggerCapture then
      e.Error := TErrorCode.ecReadWriteDenied;
  end
  else
    e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
