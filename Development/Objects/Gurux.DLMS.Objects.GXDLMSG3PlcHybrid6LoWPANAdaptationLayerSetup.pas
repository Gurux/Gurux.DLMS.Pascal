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

/// COSEM interface class 162: G3PlcHybrid6LoWPANAdaptationLayerSetup.
unit Gurux.DLMS.Objects.GXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// G3PlcHybrid6LoWPANAdaptationLayerSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup = class(TGXDLMSObject)
  private
    FAdpRoutingTable: TArray<TValue>;
    FAdpBlacklistTable: TArray<TValue>;
    FAdpLowLqiValueRf: Byte;
    FAdpHighLqiValueRf: Byte;
    FAdpRoutingConfigurationRf: TArray<TValue>;
    FAdpUseBackupMedia: Boolean;
    FAdpWeakLqiValueRf: Byte;
    FAdpTrickleLqiThresholdLowRf: Byte;
    FAdpDelayLowLqiRf: Word;
    FAdpDelayHighLqiRf: Word;
    FAdpRreqJitterLowLqiRf: Byte;
    FAdpRreqJitterHighLqiRf: Byte;
    FAdpClusterTrickleIRf: Word;
    FAdpClusterTrickleKRf: Byte;
    FAdpClusterMinLqiRf: Byte;
    FAdpLastGasp: Boolean;
    FAdpProbingInterval: Byte;
    FAdpTrickleLqiThresholdHighRf: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: AdpRoutingTable. Zero-based native fields; AXDR schema a(s(18,18,18,17,17,18,22,3)). Managed arrays; no object ownership.
    property AdpRoutingTable: TArray<TValue> read FAdpRoutingTable write FAdpRoutingTable;
    /// COSEM attribute 3: AdpBlacklistTable. Zero-based native fields; AXDR schema a(s(18,18,22)). Managed arrays; no object ownership.
    property AdpBlacklistTable: TArray<TValue> read FAdpBlacklistTable write FAdpBlacklistTable;
    /// COSEM attribute 4: AdpLowLqiValueRf. Wire type UInt8.
    property AdpLowLqiValueRf: Byte read FAdpLowLqiValueRf write FAdpLowLqiValueRf;
    /// COSEM attribute 5: AdpHighLqiValueRf. Wire type UInt8.
    property AdpHighLqiValueRf: Byte read FAdpHighLqiValueRf write FAdpHighLqiValueRf;
    /// COSEM attribute 6: AdpRoutingConfigurationRf. Zero-based native fields; AXDR schema a(s(17,17,17,17)). Managed arrays; no object ownership.
    property AdpRoutingConfigurationRf: TArray<TValue> read FAdpRoutingConfigurationRf write FAdpRoutingConfigurationRf;
    /// COSEM attribute 7: AdpUseBackupMedia. Wire type Boolean.
    property AdpUseBackupMedia: Boolean read FAdpUseBackupMedia write FAdpUseBackupMedia;
    /// COSEM attribute 8: AdpWeakLqiValueRf. Wire type UInt8.
    property AdpWeakLqiValueRf: Byte read FAdpWeakLqiValueRf write FAdpWeakLqiValueRf;
    /// COSEM attribute 9: AdpTrickleLqiThresholdLowRf. Wire type UInt8.
    property AdpTrickleLqiThresholdLowRf: Byte read FAdpTrickleLqiThresholdLowRf write FAdpTrickleLqiThresholdLowRf;
    /// COSEM attribute 10: AdpDelayLowLqiRf. Wire type UInt16.
    property AdpDelayLowLqiRf: Word read FAdpDelayLowLqiRf write FAdpDelayLowLqiRf;
    /// COSEM attribute 11: AdpDelayHighLqiRf. Wire type UInt16.
    property AdpDelayHighLqiRf: Word read FAdpDelayHighLqiRf write FAdpDelayHighLqiRf;
    /// COSEM attribute 12: AdpRreqJitterLowLqiRf. Wire type UInt8.
    property AdpRreqJitterLowLqiRf: Byte read FAdpRreqJitterLowLqiRf write FAdpRreqJitterLowLqiRf;
    /// COSEM attribute 13: AdpRreqJitterHighLqiRf. Wire type UInt8.
    property AdpRreqJitterHighLqiRf: Byte read FAdpRreqJitterHighLqiRf write FAdpRreqJitterHighLqiRf;
    /// COSEM attribute 14: AdpClusterTrickleIRf. Wire type UInt16.
    property AdpClusterTrickleIRf: Word read FAdpClusterTrickleIRf write FAdpClusterTrickleIRf;
    /// COSEM attribute 15: AdpClusterTrickleKRf. Wire type UInt8.
    property AdpClusterTrickleKRf: Byte read FAdpClusterTrickleKRf write FAdpClusterTrickleKRf;
    /// COSEM attribute 16: AdpClusterMinLqiRf. Wire type UInt8.
    property AdpClusterMinLqiRf: Byte read FAdpClusterMinLqiRf write FAdpClusterMinLqiRf;
    /// COSEM attribute 17: AdpLastGasp. Wire type Boolean.
    property AdpLastGasp: Boolean read FAdpLastGasp write FAdpLastGasp;
    /// COSEM attribute 18: AdpProbingInterval. Wire type UInt8.
    property AdpProbingInterval: Byte read FAdpProbingInterval write FAdpProbingInterval;
    /// COSEM attribute 19: AdpTrickleLqiThresholdHighRf. Wire type UInt8.
    property AdpTrickleLqiThresholdHighRf: Byte read FAdpTrickleLqiThresholdHighRf write FAdpTrickleLqiThresholdHighRf;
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

constructor TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.Create;
begin
  Create('0.0.29.5.0.255', 0);
end;

constructor TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otG3PlcHybrid6LoWPANAdaptationLayerSetup, ln, sn);
  Version := 1;
  FAdpLowLqiValueRf := 75;
  FAdpHighLqiValueRf := 150;
  FAdpUseBackupMedia := true;
  FAdpWeakLqiValueRf := 85;
  FAdpTrickleLqiThresholdLowRf := 85;
  FAdpDelayLowLqiRf := 1500;
  FAdpDelayHighLqiRf := 300;
  FAdpRreqJitterLowLqiRf := 60;
  FAdpRreqJitterHighLqiRf := 180;
  FAdpClusterTrickleKRf := 3;
  FAdpClusterMinLqiRf := 90;
  FAdpProbingInterval := 0;
  FAdpTrickleLqiThresholdHighRf := 95;
  FAdpRoutingTable := TGXCosemValue.DefaultValue('a(s(18,18,18,17,17,18,22,3))').AsType<TGXValueArray>();
  FAdpBlacklistTable := TGXCosemValue.DefaultValue('a(s(18,18,22))').AsType<TGXValueArray>();
  FAdpRoutingConfigurationRf := TGXCosemValue.DefaultValue('a(s(17,17,17,17))').AsType<TGXValueArray>();
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.ValueSchema(Index: Integer): string;
begin
  if (Version = 0) and (Index = 2) then
  begin
    Result := 'a(s(18,18,18,17,17,18,22))';
    Exit;
  end;
  case Index of
    1: Result := '9';
    2: Result := 'a(s(18,18,18,17,17,18,22,3))';
    3: Result := 'a(s(18,18,22))';
    4: Result := '17';
    5: Result := '17';
    6: Result := 'a(s(17,17,17,17))';
    7: Result := '3';
    8: Result := '17';
    9: Result := '17';
    10: Result := '18';
    11: Result := '18';
    12: Result := '17';
    13: Result := '17';
    14: Result := '18';
    15: Result := '17';
    16: Result := '17';
    17: Result := '3';
    18: Result := '17';
    19: Result := '17';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetAttributeCount: Integer;
begin
  if Version <= 0 then
  begin
    Result := 7;
    Exit;
  end;
  Result := 19;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    3: Result := TDataType.dtArray;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtArray;
    7: Result := TDataType.dtBoolean;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt16;
    11: Result := TDataType.dtUInt16;
    12: Result := TDataType.dtUInt8;
    13: Result := TDataType.dtUInt8;
    14: Result := TDataType.dtUInt16;
    15: Result := TDataType.dtUInt8;
    16: Result := TDataType.dtUInt8;
    17: Result := TDataType.dtBoolean;
    18: Result := TDataType.dtUInt8;
    19: Result := TDataType.dtUInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FAdpRoutingTable);
    3: Result[2] := TValue.From<TGXValueArray>(FAdpBlacklistTable);
    4: Result[3] := FAdpLowLqiValueRf;
    5: Result[4] := FAdpHighLqiValueRf;
    6: Result[5] := TValue.From<TGXValueArray>(FAdpRoutingConfigurationRf);
    7: Result[6] := FAdpUseBackupMedia;
    8: Result[7] := FAdpWeakLqiValueRf;
    9: Result[8] := FAdpTrickleLqiThresholdLowRf;
    10: Result[9] := FAdpDelayLowLqiRf;
    11: Result[10] := FAdpDelayHighLqiRf;
    12: Result[11] := FAdpRreqJitterLowLqiRf;
    13: Result[12] := FAdpRreqJitterHighLqiRf;
    14: Result[13] := FAdpClusterTrickleIRf;
    15: Result[14] := FAdpClusterTrickleKRf;
    16: Result[15] := FAdpClusterMinLqiRf;
    17: Result[16] := FAdpLastGasp;
    18: Result[17] := FAdpProbingInterval;
    19: Result[18] := FAdpTrickleLqiThresholdHighRf;
    end;
  end;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FAdpRoutingTable)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FAdpBlacklistTable)));
    end;
    4: Result := FAdpLowLqiValueRf;
    5: Result := FAdpHighLqiValueRf;
    6: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(6), TValue.From<TGXValueArray>(FAdpRoutingConfigurationRf)));
    end;
    7: Result := FAdpUseBackupMedia;
    8: Result := FAdpWeakLqiValueRf;
    9: Result := FAdpTrickleLqiThresholdLowRf;
    10: Result := FAdpDelayLowLqiRf;
    11: Result := FAdpDelayHighLqiRf;
    12: Result := FAdpRreqJitterLowLqiRf;
    13: Result := FAdpRreqJitterHighLqiRf;
    14: Result := FAdpClusterTrickleIRf;
    15: Result := FAdpClusterTrickleKRf;
    16: Result := FAdpClusterMinLqiRf;
    17: Result := FAdpLastGasp;
    18: Result := FAdpProbingInterval;
    19: Result := FAdpTrickleLqiThresholdHighRf;
  end;
end;

procedure TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FAdpRoutingTable := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FAdpBlacklistTable := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    4: FAdpLowLqiValueRf := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FAdpHighLqiValueRf := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FAdpRoutingConfigurationRf := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<TGXValueArray>();
    7: FAdpUseBackupMedia := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Boolean>();
    8: FAdpWeakLqiValueRf := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FAdpTrickleLqiThresholdLowRf := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FAdpDelayLowLqiRf := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Word>();
    11: FAdpDelayHighLqiRf := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<Word>();
    12: FAdpRreqJitterLowLqiRf := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Byte>();
    13: FAdpRreqJitterHighLqiRf := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Byte>();
    14: FAdpClusterTrickleIRf := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Word>();
    15: FAdpClusterTrickleKRf := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<Byte>();
    16: FAdpClusterMinLqiRf := TGXCosemValue.Normalize(ValueSchema(16), e.Value).AsType<Byte>();
    17: FAdpLastGasp := TGXCosemValue.Normalize(ValueSchema(17), e.Value).AsType<Boolean>();
    18: FAdpProbingInterval := TGXCosemValue.Normalize(ValueSchema(18), e.Value).AsType<Byte>();
    19: FAdpTrickleLqiThresholdHighRf := TGXCosemValue.Normalize(ValueSchema(19), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
