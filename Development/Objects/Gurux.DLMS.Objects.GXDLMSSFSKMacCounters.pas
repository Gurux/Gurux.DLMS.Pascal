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

/// COSEM interface class 53: SFSKMacCounters.
unit Gurux.DLMS.Objects.GXDLMSSFSKMacCounters;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// SFSKMacCounters attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSSFSKMacCounters = class(TGXDLMSObject)
  private
    FSynchronizationRegister: TArray<TValue>;
    FDesynchronizationCounters: TArray<TValue>;
    FBroadcastFramesCounter: TArray<TValue>;
    FRepetitionsCounter: UInt32;
    FTransmissionsCounter: UInt32;
    FCrcOkFramesCounter: UInt32;
    FCrcNOkFramesCounter: UInt32;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: SynchronizationRegister. Zero-based native fields; AXDR schema a(s(18,6)). Managed arrays; no object ownership.
    property SynchronizationRegister: TArray<TValue> read FSynchronizationRegister write FSynchronizationRegister;
    /// COSEM attribute 3: DesynchronizationCounters. Zero-based native fields; AXDR schema s(6,6,6,6,6). Managed arrays; no object ownership.
    property DesynchronizationCounters: TArray<TValue> read FDesynchronizationCounters write FDesynchronizationCounters;
    /// COSEM attribute 4: BroadcastFramesCounter. Zero-based native fields; AXDR schema a(s(18,6)). Managed arrays; no object ownership.
    property BroadcastFramesCounter: TArray<TValue> read FBroadcastFramesCounter write FBroadcastFramesCounter;
    /// COSEM attribute 5: RepetitionsCounter. Wire type UInt32.
    property RepetitionsCounter: UInt32 read FRepetitionsCounter write FRepetitionsCounter;
    /// COSEM attribute 6: TransmissionsCounter. Wire type UInt32.
    property TransmissionsCounter: UInt32 read FTransmissionsCounter write FTransmissionsCounter;
    /// COSEM attribute 7: CrcOkFramesCounter. Wire type UInt32.
    property CrcOkFramesCounter: UInt32 read FCrcOkFramesCounter write FCrcOkFramesCounter;
    /// COSEM attribute 8: CrcNOkFramesCounter. Wire type UInt32.
    property CrcNOkFramesCounter: UInt32 read FCrcNOkFramesCounter write FCrcNOkFramesCounter;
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

constructor TGXDLMSSFSKMacCounters.Create;
begin
  Create('0.0.26.3.0.255', 0);
end;

constructor TGXDLMSSFSKMacCounters.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSSFSKMacCounters.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otSFSKMacCounters, ln, sn);
  Version := 0;

  FSynchronizationRegister := TGXCosemValue.DefaultValue('a(s(18,6))').AsType<TGXValueArray>();
  FDesynchronizationCounters := TGXCosemValue.DefaultValue('s(6,6,6,6,6)').AsType<TGXValueArray>();
  FBroadcastFramesCounter := TGXCosemValue.DefaultValue('a(s(18,6))').AsType<TGXValueArray>();
end;

function TGXDLMSSFSKMacCounters.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 'a(s(18,6))';
    3: Result := 's(6,6,6,6,6)';
    4: Result := 'a(s(18,6))';
    5: Result := '6';
    6: Result := '6';
    7: Result := '6';
    8: Result := '6';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSFSKMacCounters.GetAttributeCount: Integer;
begin
  Result := 8;
end;

function TGXDLMSSFSKMacCounters.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSSFSKMacCounters.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    3: Result := TDataType.dtStructure;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtUInt32;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    8: Result := TDataType.dtUInt32;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSFSKMacCounters.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSSFSKMacCounters.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FSynchronizationRegister);
    3: Result[2] := TValue.From<TGXValueArray>(FDesynchronizationCounters);
    4: Result[3] := TValue.From<TGXValueArray>(FBroadcastFramesCounter);
    5: Result[4] := FRepetitionsCounter;
    6: Result[5] := FTransmissionsCounter;
    7: Result[6] := FCrcOkFramesCounter;
    8: Result[7] := FCrcNOkFramesCounter;
    end;
  end;
end;

function TGXDLMSSFSKMacCounters.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FSynchronizationRegister)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FDesynchronizationCounters)));
    end;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FBroadcastFramesCounter)));
    end;
    5: Result := FRepetitionsCounter;
    6: Result := FTransmissionsCounter;
    7: Result := FCrcOkFramesCounter;
    8: Result := FCrcNOkFramesCounter;
  end;
end;

procedure TGXDLMSSFSKMacCounters.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FSynchronizationRegister := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FDesynchronizationCounters := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    4: FBroadcastFramesCounter := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FRepetitionsCounter := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt32>();
    6: FTransmissionsCounter := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FCrcOkFramesCounter := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    8: FCrcNOkFramesCounter := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<UInt32>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSSFSKMacCounters.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSSFSKMacCounters.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
