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

/// COSEM interface class 50: SFSKPhyMacSetUp.
unit Gurux.DLMS.Objects.GXDLMSSFSKPhyMacSetUp;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// SFSKPhyMacSetUp attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSSFSKPhyMacSetUp = class(TGXDLMSObject)
  private
    FInitiatorElectricalPhase: Byte;
    FDeltaElectricalPhase: Byte;
    FMaxReceivingGain: Byte;
    FMaxTransmittingGain: Byte;
    FSearchInitiatorThreshold: Byte;
    FFrequencies: TArray<TValue>;
    FMacAddress: Word;
    FMacGroupAddresses: TArray<TValue>;
    FRepeater: Byte;
    FRepeaterStatus: Boolean;
    FMinDeltaCredit: Byte;
    FInitiatorMacAddress: Word;
    FSynchronizationLocked: Boolean;
    FTransmissionSpeed: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: InitiatorElectricalPhase. Wire type Enum.
    property InitiatorElectricalPhase: Byte read FInitiatorElectricalPhase write FInitiatorElectricalPhase;
    /// COSEM attribute 3: DeltaElectricalPhase. Wire type Enum.
    property DeltaElectricalPhase: Byte read FDeltaElectricalPhase write FDeltaElectricalPhase;
    /// COSEM attribute 4: MaxReceivingGain. Wire type UInt8.
    property MaxReceivingGain: Byte read FMaxReceivingGain write FMaxReceivingGain;
    /// COSEM attribute 5: MaxTransmittingGain. Wire type UInt8.
    property MaxTransmittingGain: Byte read FMaxTransmittingGain write FMaxTransmittingGain;
    /// COSEM attribute 6: SearchInitiatorThreshold. Wire type UInt8.
    property SearchInitiatorThreshold: Byte read FSearchInitiatorThreshold write FSearchInitiatorThreshold;
    /// COSEM attribute 7: Frequencies. Zero-based native fields; AXDR schema s(6,6). Managed arrays; no object ownership.
    property Frequencies: TArray<TValue> read FFrequencies write FFrequencies;
    /// COSEM attribute 8: MacAddress. Wire type UInt16.
    property MacAddress: Word read FMacAddress write FMacAddress;
    /// COSEM attribute 9: MacGroupAddresses. Zero-based native fields; AXDR schema a(18). Managed arrays; no object ownership.
    property MacGroupAddresses: TArray<TValue> read FMacGroupAddresses write FMacGroupAddresses;
    /// COSEM attribute 10: Repeater. Wire type Enum.
    property Repeater: Byte read FRepeater write FRepeater;
    /// COSEM attribute 11: RepeaterStatus. Wire type Boolean.
    property RepeaterStatus: Boolean read FRepeaterStatus write FRepeaterStatus;
    /// COSEM attribute 12: MinDeltaCredit. Wire type UInt8.
    property MinDeltaCredit: Byte read FMinDeltaCredit write FMinDeltaCredit;
    /// COSEM attribute 13: InitiatorMacAddress. Wire type UInt16.
    property InitiatorMacAddress: Word read FInitiatorMacAddress write FInitiatorMacAddress;
    /// COSEM attribute 14: SynchronizationLocked. Wire type Boolean.
    property SynchronizationLocked: Boolean read FSynchronizationLocked write FSynchronizationLocked;
    /// COSEM attribute 15: TransmissionSpeed. Wire type Enum.
    property TransmissionSpeed: Byte read FTransmissionSpeed write FTransmissionSpeed;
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
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSSFSKPhyMacSetUp.Create;
begin
  Create('0.0.26.0.0.255', 0);
end;

constructor TGXDLMSSFSKPhyMacSetUp.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSSFSKPhyMacSetUp.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otSFSKPhyMacSetUp, ln, sn);
  Version := 0;

  FFrequencies := TGXCosemValue.DefaultValue('s(6,6)').AsType<TGXValueArray>();
  FMacGroupAddresses := TGXCosemValue.DefaultValue('a(18)').AsType<TGXValueArray>();
end;

function TGXDLMSSFSKPhyMacSetUp.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '22';
    4: Result := '17';
    5: Result := '17';
    6: Result := '17';
    7: Result := 's(6,6)';
    8: Result := '18';
    9: Result := 'a(18)';
    10: Result := '22';
    11: Result := '3';
    12: Result := '17';
    13: Result := '18';
    14: Result := '3';
    15: Result := '22';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSFSKPhyMacSetUp.GetAttributeCount: Integer;
begin
  Result := 15;
end;

function TGXDLMSSFSKPhyMacSetUp.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSSFSKPhyMacSetUp.GetDataType(Index: Integer): TDataType;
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
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt8;
    7: Result := TDataType.dtStructure;
    8: Result := TDataType.dtUInt16;
    9: Result := TDataType.dtArray;
    10: Result := TDataType.dtEnum;
    11: Result := TDataType.dtBoolean;
    12: Result := TDataType.dtUInt8;
    13: Result := TDataType.dtUInt16;
    14: Result := TDataType.dtBoolean;
    15: Result := TDataType.dtEnum;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSFSKPhyMacSetUp.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSSFSKPhyMacSetUp.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FInitiatorElectricalPhase;
    3: Result[2] := FDeltaElectricalPhase;
    4: Result[3] := FMaxReceivingGain;
    5: Result[4] := FMaxTransmittingGain;
    6: Result[5] := FSearchInitiatorThreshold;
    7: Result[6] := TValue.From<TGXValueArray>(FFrequencies);
    8: Result[7] := FMacAddress;
    9: Result[8] := TValue.From<TGXValueArray>(FMacGroupAddresses);
    10: Result[9] := FRepeater;
    11: Result[10] := FRepeaterStatus;
    12: Result[11] := FMinDeltaCredit;
    13: Result[12] := FInitiatorMacAddress;
    14: Result[13] := FSynchronizationLocked;
    15: Result[14] := FTransmissionSpeed;
    end;
  end;
end;

function TGXDLMSSFSKPhyMacSetUp.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FInitiatorElectricalPhase;
    3: Result := FDeltaElectricalPhase;
    4: Result := FMaxReceivingGain;
    5: Result := FMaxTransmittingGain;
    6: Result := FSearchInitiatorThreshold;
    7: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(7), TValue.From<TGXValueArray>(FFrequencies)));
    end;
    8: Result := FMacAddress;
    9: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(9), TValue.From<TGXValueArray>(FMacGroupAddresses)));
    end;
    10: Result := FRepeater;
    11: Result := FRepeaterStatus;
    12: Result := FMinDeltaCredit;
    13: Result := FInitiatorMacAddress;
    14: Result := FSynchronizationLocked;
    15: Result := FTransmissionSpeed;
  end;
end;

procedure TGXDLMSSFSKPhyMacSetUp.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FInitiatorElectricalPhase := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FDeltaElectricalPhase := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FMaxReceivingGain := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FMaxTransmittingGain := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FSearchInitiatorThreshold := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FFrequencies := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<TGXValueArray>();
    8: FMacAddress := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Word>();
    9: FMacGroupAddresses := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TGXValueArray>();
    10: FRepeater := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FRepeaterStatus := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<Boolean>();
    12: FMinDeltaCredit := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Byte>();
    13: FInitiatorMacAddress := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Word>();
    14: FSynchronizationLocked := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Boolean>();
    15: FTransmissionSpeed := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSSFSKPhyMacSetUp.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
