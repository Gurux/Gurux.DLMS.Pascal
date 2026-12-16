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

/// COSEM interface class 161: G3PlcHybridRfMacSetup.
unit Gurux.DLMS.Objects.GXDLMSG3PlcHybridRfMacSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// G3PlcHybridRfMacSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSG3PlcHybridRfMacSetup = class(TGXDLMSObject)
  private
    FMacMaxBeRf: Byte;
    FMacMaxCsmaBackoffsRf: Byte;
    FMacMaxFrameRetriesRf: Byte;
    FMacMinBeRf: Byte;
    FMacFrameCounterRf: UInt32;
    FMacDuplicateDetectionTtlRf: Byte;
    FMacPosTableRf: TArray<TValue>;
    FMacOperatingModeRf: Byte;
    FMacChannelNumberRf: Word;
    FMacDutyCycleUsageRf: Byte;
    FMacDutyCyclePeriodRf: Word;
    FMacDutyCycleLimitRf: Word;
    FMacDutyCycleThresholdRf: Byte;
    FMacDisablePhyRf: Boolean;
    FMacFrequencyBandRf: Byte;
    FMacTransmitAttenRf: Byte;
    FMacAdaptivePowerStepRf: Byte;
    FMacAdaptivePowerHighBoundRf: Byte;
    FMacAdaptivePowerLowBoundRf: Byte;
    FMacPosRecentEntriesRf: Word;
    FMacHoppingEnabledRf: Boolean;
    FMacBroadcastIntervalDurationRf: Word;
    FMacBroadcastSlotDurationRf: Byte;
    FMacUnicastSlotDurationRf: Byte;
    FMacExtendedBitmapRf: string;
    FMacBeaconRandomizationWindowLengthRf: Word;
    FMacAdditionalChannelScanTimeRf: Byte;
    FMacMaxCcaAttemptsRetriesRf: Byte;
    FMacMinInterTxIntervalRf: Word;
    FMacInitialRetryTimeRf: Word;
    FMacMaximumRetryTimeRf: Word;
    FMacMaxClockDriftRf: Byte;
    FMacFhUnicastScheduleAddressRf: Word;
    FMacFhUnicastSlotNumberRf: Word;
    FMacFhUnicastOffsetRf: Byte;
    FMacMinGuardTimeRf: Byte;
    FMacMaxBcastResyncWaitUnitRf: Byte;
    function DecodeTtl(const Bits: string): Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: MacMaxBeRf. Wire type UInt8.
    property MacMaxBeRf: Byte read FMacMaxBeRf write FMacMaxBeRf;
    /// COSEM attribute 3: MacMaxCsmaBackoffsRf. Wire type UInt8.
    property MacMaxCsmaBackoffsRf: Byte read FMacMaxCsmaBackoffsRf write FMacMaxCsmaBackoffsRf;
    /// COSEM attribute 4: MacMaxFrameRetriesRf. Wire type UInt8.
    property MacMaxFrameRetriesRf: Byte read FMacMaxFrameRetriesRf write FMacMaxFrameRetriesRf;
    /// COSEM attribute 5: MacMinBeRf. Wire type UInt8.
    property MacMinBeRf: Byte read FMacMinBeRf write FMacMinBeRf;
    /// COSEM attribute 6: MacFrameCounterRf. Wire type UInt32.
    property MacFrameCounterRf: UInt32 read FMacFrameCounterRf write FMacFrameCounterRf;
    /// COSEM attribute 7: MacDuplicateDetectionTtlRf. Wire type UInt8.
    property MacDuplicateDetectionTtlRf: Byte read FMacDuplicateDetectionTtlRf write FMacDuplicateDetectionTtlRf;
    /// COSEM attribute 8: MacPosTableRf. Zero-based native fields; AXDR schema a(s(18,17,17,17,17,17,17,18,17,17,17,17)). Managed arrays; no object ownership.
    property MacPosTableRf: TArray<TValue> read FMacPosTableRf write FMacPosTableRf;
    /// COSEM attribute 9: MacOperatingModeRf. Wire type UInt8.
    property MacOperatingModeRf: Byte read FMacOperatingModeRf write FMacOperatingModeRf;
    /// COSEM attribute 10: MacChannelNumberRf. Wire type UInt16.
    property MacChannelNumberRf: Word read FMacChannelNumberRf write FMacChannelNumberRf;
    /// COSEM attribute 11: MacDutyCycleUsageRf. Wire type UInt8.
    property MacDutyCycleUsageRf: Byte read FMacDutyCycleUsageRf write FMacDutyCycleUsageRf;
    /// COSEM attribute 12: MacDutyCyclePeriodRf. Wire type UInt16.
    property MacDutyCyclePeriodRf: Word read FMacDutyCyclePeriodRf write FMacDutyCyclePeriodRf;
    /// COSEM attribute 13: MacDutyCycleLimitRf. Wire type UInt16.
    property MacDutyCycleLimitRf: Word read FMacDutyCycleLimitRf write FMacDutyCycleLimitRf;
    /// COSEM attribute 14: MacDutyCycleThresholdRf. Wire type UInt8.
    property MacDutyCycleThresholdRf: Byte read FMacDutyCycleThresholdRf write FMacDutyCycleThresholdRf;
    /// COSEM attribute 15: MacDisablePhyRf. Wire type Boolean.
    property MacDisablePhyRf: Boolean read FMacDisablePhyRf write FMacDisablePhyRf;
    /// COSEM attribute 16: MacFrequencyBandRf. Wire type Enum.
    property MacFrequencyBandRf: Byte read FMacFrequencyBandRf write FMacFrequencyBandRf;
    /// COSEM attribute 17: MacTransmitAttenRf. Wire type UInt8.
    property MacTransmitAttenRf: Byte read FMacTransmitAttenRf write FMacTransmitAttenRf;
    /// COSEM attribute 18: MacAdaptivePowerStepRf. Wire type UInt8.
    property MacAdaptivePowerStepRf: Byte read FMacAdaptivePowerStepRf write FMacAdaptivePowerStepRf;
    /// COSEM attribute 19: MacAdaptivePowerHighBoundRf. Wire type UInt8.
    property MacAdaptivePowerHighBoundRf: Byte read FMacAdaptivePowerHighBoundRf write FMacAdaptivePowerHighBoundRf;
    /// COSEM attribute 20: MacAdaptivePowerLowBoundRf. Wire type UInt8.
    property MacAdaptivePowerLowBoundRf: Byte read FMacAdaptivePowerLowBoundRf write FMacAdaptivePowerLowBoundRf;
    /// COSEM attribute 21: MacPosRecentEntriesRf. Wire type UInt16.
    property MacPosRecentEntriesRf: Word read FMacPosRecentEntriesRf write FMacPosRecentEntriesRf;
    /// COSEM attribute 22: MacHoppingEnabledRf. Wire type Boolean.
    property MacHoppingEnabledRf: Boolean read FMacHoppingEnabledRf write FMacHoppingEnabledRf;
    /// COSEM attribute 23: MacBroadcastIntervalDurationRf. Wire type UInt16.
    property MacBroadcastIntervalDurationRf: Word read FMacBroadcastIntervalDurationRf write FMacBroadcastIntervalDurationRf;
    /// COSEM attribute 24: MacBroadcastSlotDurationRf. Wire type UInt8.
    property MacBroadcastSlotDurationRf: Byte read FMacBroadcastSlotDurationRf write FMacBroadcastSlotDurationRf;
    /// COSEM attribute 25: MacUnicastSlotDurationRf. Wire type UInt8.
    property MacUnicastSlotDurationRf: Byte read FMacUnicastSlotDurationRf write FMacUnicastSlotDurationRf;
    /// COSEM attribute 26: MacExtendedBitmapRf. Wire type BitString.
    property MacExtendedBitmapRf: string read FMacExtendedBitmapRf write FMacExtendedBitmapRf;
    /// COSEM attribute 27: MacBeaconRandomizationWindowLengthRf. Wire type UInt16.
    property MacBeaconRandomizationWindowLengthRf: Word read FMacBeaconRandomizationWindowLengthRf write FMacBeaconRandomizationWindowLengthRf;
    /// COSEM attribute 28: MacAdditionalChannelScanTimeRf. Wire type UInt8.
    property MacAdditionalChannelScanTimeRf: Byte read FMacAdditionalChannelScanTimeRf write FMacAdditionalChannelScanTimeRf;
    /// COSEM attribute 29: MacMaxCcaAttemptsRetriesRf. Wire type UInt8.
    property MacMaxCcaAttemptsRetriesRf: Byte read FMacMaxCcaAttemptsRetriesRf write FMacMaxCcaAttemptsRetriesRf;
    /// COSEM attribute 30: MacMinInterTxIntervalRf. Wire type UInt16.
    property MacMinInterTxIntervalRf: Word read FMacMinInterTxIntervalRf write FMacMinInterTxIntervalRf;
    /// COSEM attribute 31: MacInitialRetryTimeRf. Wire type UInt16.
    property MacInitialRetryTimeRf: Word read FMacInitialRetryTimeRf write FMacInitialRetryTimeRf;
    /// COSEM attribute 32: MacMaximumRetryTimeRf. Wire type UInt16.
    property MacMaximumRetryTimeRf: Word read FMacMaximumRetryTimeRf write FMacMaximumRetryTimeRf;
    /// COSEM attribute 33: MacMaxClockDriftRf. Wire type UInt8.
    property MacMaxClockDriftRf: Byte read FMacMaxClockDriftRf write FMacMaxClockDriftRf;
    /// COSEM attribute 34: MacFhUnicastScheduleAddressRf. Wire type UInt16.
    property MacFhUnicastScheduleAddressRf: Word read FMacFhUnicastScheduleAddressRf write FMacFhUnicastScheduleAddressRf;
    /// COSEM attribute 35: MacFhUnicastSlotNumberRf. Wire type UInt16.
    property MacFhUnicastSlotNumberRf: Word read FMacFhUnicastSlotNumberRf write FMacFhUnicastSlotNumberRf;
    /// COSEM attribute 36: MacFhUnicastOffsetRf. Wire type UInt8.
    property MacFhUnicastOffsetRf: Byte read FMacFhUnicastOffsetRf write FMacFhUnicastOffsetRf;
    /// COSEM attribute 37: MacMinGuardTimeRf. Wire type UInt8.
    property MacMinGuardTimeRf: Byte read FMacMinGuardTimeRf write FMacMinGuardTimeRf;
    /// COSEM attribute 38: MacMaxBcastResyncWaitUnitRf. Wire type UInt8.
    property MacMaxBcastResyncWaitUnitRf: Byte read FMacMaxBcastResyncWaitUnitRf write FMacMaxBcastResyncWaitUnitRf;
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

uses Gurux.DLMS.ErrorCode, Gurux.DLMS.GXBitString;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSG3PlcHybridRfMacSetup.Create;
begin
  Create('0.0.29.4.0.255', 0);
end;

constructor TGXDLMSG3PlcHybridRfMacSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSG3PlcHybridRfMacSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otG3PlcHybridRfMacSetup, ln, sn);
  Version := 1;
  FMacExtendedBitmapRf := StringOfChar('1', 129);
  FMacMaxBeRf := 8;
  FMacMaxCsmaBackoffsRf := 4;
  FMacMaxFrameRetriesRf := 3;
  FMacMinBeRf := 3;
  FMacFrameCounterRf := 0;
  FMacDuplicateDetectionTtlRf := 3;
  FMacOperatingModeRf := 1;
  FMacChannelNumberRf := 29;
  FMacDutyCycleUsageRf := 0;
  FMacDutyCyclePeriodRf := 3600;
  FMacDutyCycleLimitRf := 90;
  FMacDutyCycleThresholdRf := 90;
  FMacFrequencyBandRf := 4;
  FMacTransmitAttenRf := 0;
  FMacAdaptivePowerStepRf := 3;
  FMacAdaptivePowerHighBoundRf := 104;
  FMacAdaptivePowerLowBoundRf := 0;
  FMacBroadcastIntervalDurationRf := 400;
  FMacBroadcastSlotDurationRf := 100;
  FMacUnicastSlotDurationRf := 100;
  FMacBeaconRandomizationWindowLengthRf := 12000;
  FMacAdditionalChannelScanTimeRf := 50;
  FMacMaxCcaAttemptsRetriesRf := 15;
  FMacMinInterTxIntervalRf := 0;
  FMacInitialRetryTimeRf := 50;
  FMacMaximumRetryTimeRf := 1000;
  FMacMaxClockDriftRf := 20;
  FMacFhUnicastScheduleAddressRf := 65535;
  FMacMinGuardTimeRf := 2;
  FMacMaxBcastResyncWaitUnitRf := 5;
  FMacPosTableRf := TGXCosemValue.DefaultValue('a(s(18,17,17,17,17,17,17,18,17,17,17,17))').AsType<TGXValueArray>();
end;

function TGXDLMSG3PlcHybridRfMacSetup.DecodeTtl(const Bits: string): Byte;
var
  Index: Integer;
begin
  if Length(Bits) <> 8 then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := 0;
  for Index := 1 to 8 do
  begin
    if Bits[Index] = '1' then
      Result := Result or (1 shl (Index - 1))
    else if Bits[Index] <> '0' then
      raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcHybridRfMacSetup.ValueSchema(Index: Integer): string;
begin
  if (Version = 0) and (Index = 8) then
  begin
    Result := 'a(s(18,17,17,17,17,17,17))';
    Exit;
  end;
  if (Version = 0) and (Index = 7) then
  begin
    Result := '4';
    Exit;
  end;
  case Index of
    1: Result := '9';
    2: Result := '17';
    3: Result := '17';
    4: Result := '17';
    5: Result := '17';
    6: Result := '6';
    7: Result := '17';
    8: Result := 'a(s(18,17,17,17,17,17,17,18,17,17,17,17))';
    9: Result := '17';
    10: Result := '18';
    11: Result := '17';
    12: Result := '18';
    13: Result := '18';
    14: Result := '17';
    15: Result := '3';
    16: Result := '22';
    17: Result := '17';
    18: Result := '17';
    19: Result := '17';
    20: Result := '17';
    21: Result := '18';
    22: Result := '3';
    23: Result := '18';
    24: Result := '17';
    25: Result := '17';
    26: Result := '4';
    27: Result := '18';
    28: Result := '17';
    29: Result := '17';
    30: Result := '18';
    31: Result := '18';
    32: Result := '18';
    33: Result := '17';
    34: Result := '18';
    35: Result := '18';
    36: Result := '17';
    37: Result := '17';
    38: Result := '17';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcHybridRfMacSetup.GetAttributeCount: Integer;
begin
  if Version <= 0 then
  begin
    Result := 15;
    Exit;
  end;
  Result := 38;
end;

function TGXDLMSG3PlcHybridRfMacSetup.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSG3PlcHybridRfMacSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt8;
    3: Result := TDataType.dtUInt8;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt32;
    7: if Version = 0 then Result := TDataType.dtBitString else Result := TDataType.dtUInt8;
    8: Result := TDataType.dtArray;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt16;
    11: Result := TDataType.dtUInt8;
    12: Result := TDataType.dtUInt16;
    13: Result := TDataType.dtUInt16;
    14: Result := TDataType.dtUInt8;
    15: Result := TDataType.dtBoolean;
    16: Result := TDataType.dtEnum;
    17: Result := TDataType.dtUInt8;
    18: Result := TDataType.dtUInt8;
    19: Result := TDataType.dtUInt8;
    20: Result := TDataType.dtUInt8;
    21: Result := TDataType.dtUInt16;
    22: Result := TDataType.dtBoolean;
    23: Result := TDataType.dtUInt16;
    24: Result := TDataType.dtUInt8;
    25: Result := TDataType.dtUInt8;
    26: Result := TDataType.dtBitString;
    27: Result := TDataType.dtUInt16;
    28: Result := TDataType.dtUInt8;
    29: Result := TDataType.dtUInt8;
    30: Result := TDataType.dtUInt16;
    31: Result := TDataType.dtUInt16;
    32: Result := TDataType.dtUInt16;
    33: Result := TDataType.dtUInt8;
    34: Result := TDataType.dtUInt16;
    35: Result := TDataType.dtUInt16;
    36: Result := TDataType.dtUInt8;
    37: Result := TDataType.dtUInt8;
    38: Result := TDataType.dtUInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcHybridRfMacSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSG3PlcHybridRfMacSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FMacMaxBeRf;
    3: Result[2] := FMacMaxCsmaBackoffsRf;
    4: Result[3] := FMacMaxFrameRetriesRf;
    5: Result[4] := FMacMinBeRf;
    6: Result[5] := FMacFrameCounterRf;
    7: Result[6] := FMacDuplicateDetectionTtlRf;
    8: Result[7] := TValue.From<TGXValueArray>(FMacPosTableRf);
    9: Result[8] := FMacOperatingModeRf;
    10: Result[9] := FMacChannelNumberRf;
    11: Result[10] := FMacDutyCycleUsageRf;
    12: Result[11] := FMacDutyCyclePeriodRf;
    13: Result[12] := FMacDutyCycleLimitRf;
    14: Result[13] := FMacDutyCycleThresholdRf;
    15: Result[14] := FMacDisablePhyRf;
    16: Result[15] := FMacFrequencyBandRf;
    17: Result[16] := FMacTransmitAttenRf;
    18: Result[17] := FMacAdaptivePowerStepRf;
    19: Result[18] := FMacAdaptivePowerHighBoundRf;
    20: Result[19] := FMacAdaptivePowerLowBoundRf;
    21: Result[20] := FMacPosRecentEntriesRf;
    22: Result[21] := FMacHoppingEnabledRf;
    23: Result[22] := FMacBroadcastIntervalDurationRf;
    24: Result[23] := FMacBroadcastSlotDurationRf;
    25: Result[24] := FMacUnicastSlotDurationRf;
    26: Result[25] := FMacExtendedBitmapRf;
    27: Result[26] := FMacBeaconRandomizationWindowLengthRf;
    28: Result[27] := FMacAdditionalChannelScanTimeRf;
    29: Result[28] := FMacMaxCcaAttemptsRetriesRf;
    30: Result[29] := FMacMinInterTxIntervalRf;
    31: Result[30] := FMacInitialRetryTimeRf;
    32: Result[31] := FMacMaximumRetryTimeRf;
    33: Result[32] := FMacMaxClockDriftRf;
    34: Result[33] := FMacFhUnicastScheduleAddressRf;
    35: Result[34] := FMacFhUnicastSlotNumberRf;
    36: Result[35] := FMacFhUnicastOffsetRf;
    37: Result[36] := FMacMinGuardTimeRf;
    38: Result[37] := FMacMaxBcastResyncWaitUnitRf;
    end;
  end;
end;

function TGXDLMSG3PlcHybridRfMacSetup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FMacMaxBeRf;
    3: Result := FMacMaxCsmaBackoffsRf;
    4: Result := FMacMaxFrameRetriesRf;
    5: Result := FMacMinBeRf;
    6: Result := FMacFrameCounterRf;
    7: if Version = 0 then
      Result := TGXBitString.ToBitString(FMacDuplicateDetectionTtlRf, 8)
    else
      Result := FMacDuplicateDetectionTtlRf;
    8: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(8), TValue.From<TGXValueArray>(FMacPosTableRf)));
    end;
    9: Result := FMacOperatingModeRf;
    10: Result := FMacChannelNumberRf;
    11: Result := FMacDutyCycleUsageRf;
    12: Result := FMacDutyCyclePeriodRf;
    13: Result := FMacDutyCycleLimitRf;
    14: Result := FMacDutyCycleThresholdRf;
    15: Result := FMacDisablePhyRf;
    16: Result := FMacFrequencyBandRf;
    17: Result := FMacTransmitAttenRf;
    18: Result := FMacAdaptivePowerStepRf;
    19: Result := FMacAdaptivePowerHighBoundRf;
    20: Result := FMacAdaptivePowerLowBoundRf;
    21: Result := FMacPosRecentEntriesRf;
    22: Result := FMacHoppingEnabledRf;
    23: Result := FMacBroadcastIntervalDurationRf;
    24: Result := FMacBroadcastSlotDurationRf;
    25: Result := FMacUnicastSlotDurationRf;
    26: Result := FMacExtendedBitmapRf;
    27: Result := FMacBeaconRandomizationWindowLengthRf;
    28: Result := FMacAdditionalChannelScanTimeRf;
    29: Result := FMacMaxCcaAttemptsRetriesRf;
    30: Result := FMacMinInterTxIntervalRf;
    31: Result := FMacInitialRetryTimeRf;
    32: Result := FMacMaximumRetryTimeRf;
    33: Result := FMacMaxClockDriftRf;
    34: Result := FMacFhUnicastScheduleAddressRf;
    35: Result := FMacFhUnicastSlotNumberRf;
    36: Result := FMacFhUnicastOffsetRf;
    37: Result := FMacMinGuardTimeRf;
    38: Result := FMacMaxBcastResyncWaitUnitRf;
  end;
end;

procedure TGXDLMSG3PlcHybridRfMacSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FMacMaxBeRf := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FMacMaxCsmaBackoffsRf := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FMacMaxFrameRetriesRf := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FMacMinBeRf := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FMacFrameCounterRf := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: if Version = 0 then
      FMacDuplicateDetectionTtlRf := DecodeTtl(e.Value.AsString)
    else
      FMacDuplicateDetectionTtlRf := TGXCosemValue.Normalize('17', e.Value).AsType<Byte>();
    8: FMacPosTableRf := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<TGXValueArray>();
    9: FMacOperatingModeRf := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FMacChannelNumberRf := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Word>();
    11: FMacDutyCycleUsageRf := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<Byte>();
    12: FMacDutyCyclePeriodRf := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Word>();
    13: FMacDutyCycleLimitRf := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Word>();
    14: FMacDutyCycleThresholdRf := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Byte>();
    15: FMacDisablePhyRf := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<Boolean>();
    16: FMacFrequencyBandRf := TGXCosemValue.Normalize(ValueSchema(16), e.Value).AsType<Byte>();
    17: FMacTransmitAttenRf := TGXCosemValue.Normalize(ValueSchema(17), e.Value).AsType<Byte>();
    18: FMacAdaptivePowerStepRf := TGXCosemValue.Normalize(ValueSchema(18), e.Value).AsType<Byte>();
    19: FMacAdaptivePowerHighBoundRf := TGXCosemValue.Normalize(ValueSchema(19), e.Value).AsType<Byte>();
    20: FMacAdaptivePowerLowBoundRf := TGXCosemValue.Normalize(ValueSchema(20), e.Value).AsType<Byte>();
    21: FMacPosRecentEntriesRf := TGXCosemValue.Normalize(ValueSchema(21), e.Value).AsType<Word>();
    22: FMacHoppingEnabledRf := TGXCosemValue.Normalize(ValueSchema(22), e.Value).AsType<Boolean>();
    23: FMacBroadcastIntervalDurationRf := TGXCosemValue.Normalize(ValueSchema(23), e.Value).AsType<Word>();
    24: FMacBroadcastSlotDurationRf := TGXCosemValue.Normalize(ValueSchema(24), e.Value).AsType<Byte>();
    25: FMacUnicastSlotDurationRf := TGXCosemValue.Normalize(ValueSchema(25), e.Value).AsType<Byte>();
    26: FMacExtendedBitmapRf := TGXCosemValue.Normalize(ValueSchema(26), e.Value).AsType<string>();
    27: FMacBeaconRandomizationWindowLengthRf := TGXCosemValue.Normalize(ValueSchema(27), e.Value).AsType<Word>();
    28: FMacAdditionalChannelScanTimeRf := TGXCosemValue.Normalize(ValueSchema(28), e.Value).AsType<Byte>();
    29: FMacMaxCcaAttemptsRetriesRf := TGXCosemValue.Normalize(ValueSchema(29), e.Value).AsType<Byte>();
    30: FMacMinInterTxIntervalRf := TGXCosemValue.Normalize(ValueSchema(30), e.Value).AsType<Word>();
    31: FMacInitialRetryTimeRf := TGXCosemValue.Normalize(ValueSchema(31), e.Value).AsType<Word>();
    32: FMacMaximumRetryTimeRf := TGXCosemValue.Normalize(ValueSchema(32), e.Value).AsType<Word>();
    33: FMacMaxClockDriftRf := TGXCosemValue.Normalize(ValueSchema(33), e.Value).AsType<Byte>();
    34: FMacFhUnicastScheduleAddressRf := TGXCosemValue.Normalize(ValueSchema(34), e.Value).AsType<Word>();
    35: FMacFhUnicastSlotNumberRf := TGXCosemValue.Normalize(ValueSchema(35), e.Value).AsType<Word>();
    36: FMacFhUnicastOffsetRf := TGXCosemValue.Normalize(ValueSchema(36), e.Value).AsType<Byte>();
    37: FMacMinGuardTimeRf := TGXCosemValue.Normalize(ValueSchema(37), e.Value).AsType<Byte>();
    38: FMacMaxBcastResyncWaitUnitRf := TGXCosemValue.Normalize(ValueSchema(38), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSG3PlcHybridRfMacSetup.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSG3PlcHybridRfMacSetup.Invoke(e: TValueEventArgs): TBytes;
var
  Key: TValue;
  Rows: TArray<TValue>;
  Index: Integer;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    Key := TGXCosemValue.Normalize('18', e.Parameters);
    Index := 8;
    Rows := TGXCosemValue.SelectRows(FMacPosTableRf, Key);
    e.ByteArray := True;
    Result := TGXCosemValue.Encode(ValueSchema(Index), TValue.From<TGXValueArray>(Rows));
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
