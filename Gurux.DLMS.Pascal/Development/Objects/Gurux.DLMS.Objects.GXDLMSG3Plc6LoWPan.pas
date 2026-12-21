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

/// COSEM interface class 92: G3Plc6LoWPan.
unit Gurux.DLMS.Objects.GXDLMSG3Plc6LoWPan;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// G3Plc6LoWPan attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSG3Plc6LoWPan = class(TGXDLMSObject)
  private
    FDelayLowLqi: Word;
    FDelayHighLqi: Word;
    FRreqJitterLowLqi: Byte;
    FRreqJitterHighLqi: Byte;
    FTrickleDataEnabled: Boolean;
    FTrickleLqiThresholdLow: Byte;
    FTrickleStep: Byte;
    FTrickleImin: Word;
    FTrickleMaxKi: Byte;
    FTrickleAdaptiveImin: Boolean;
    FTrickleAdaptiveKi: Boolean;
    FClusterTrickleEnabled: Boolean;
    FClusterMinLqi: Byte;
    FClusterTrickleK: Byte;
    FClusterRreqRouteCostDeviation: Byte;
    FClusterTrickleI: Word;
    FTrickleLqiThresholdHigh: Byte;
  public
    /// COSEM attribute 24, version 4 and later.
    property DelayLowLqi: Word read FDelayLowLqi write FDelayLowLqi;
    /// COSEM attribute 25, version 4 and later.
    property DelayHighLqi: Word read FDelayHighLqi write FDelayHighLqi;
    /// COSEM attribute 26, version 4 and later.
    property RreqJitterLowLqi: Byte read FRreqJitterLowLqi write FRreqJitterLowLqi;
    /// COSEM attribute 27, version 4 and later.
    property RreqJitterHighLqi: Byte read FRreqJitterHighLqi write FRreqJitterHighLqi;
    /// COSEM attribute 28, version 4 and later.
    property TrickleDataEnabled: Boolean read FTrickleDataEnabled write FTrickleDataEnabled;
    /// COSEM attribute 29, version 4 and later.
    property TrickleLqiThresholdLow: Byte read FTrickleLqiThresholdLow write FTrickleLqiThresholdLow;
    /// COSEM attribute 30, version 4 and later.
    property TrickleStep: Byte read FTrickleStep write FTrickleStep;
    /// COSEM attribute 31, version 4 and later.
    property TrickleImin: Word read FTrickleImin write FTrickleImin;
    /// COSEM attribute 32, version 4 and later.
    property TrickleMaxKi: Byte read FTrickleMaxKi write FTrickleMaxKi;
    /// COSEM attribute 33, version 4 and later.
    property TrickleAdaptiveImin: Boolean read FTrickleAdaptiveImin write FTrickleAdaptiveImin;
    /// COSEM attribute 34, version 4 and later.
    property TrickleAdaptiveKi: Boolean read FTrickleAdaptiveKi write FTrickleAdaptiveKi;
    /// COSEM attribute 35, version 4 and later.
    property ClusterTrickleEnabled: Boolean read FClusterTrickleEnabled write FClusterTrickleEnabled;
    /// COSEM attribute 36, version 4 and later.
    property ClusterMinLqi: Byte read FClusterMinLqi write FClusterMinLqi;
    /// COSEM attribute 37, version 4 and later.
    property ClusterTrickleK: Byte read FClusterTrickleK write FClusterTrickleK;
    /// COSEM attribute 38, version 4 and later.
    property ClusterRreqRouteCostDeviation: Byte read FClusterRreqRouteCostDeviation write FClusterRreqRouteCostDeviation;
    /// COSEM attribute 39, version 4 and later.
    property ClusterTrickleI: Word read FClusterTrickleI write FClusterTrickleI;
    /// COSEM attribute 40, version 4 and later.
    property TrickleLqiThresholdHigh: Byte read FTrickleLqiThresholdHigh write FTrickleLqiThresholdHigh;
  public
  private
    FMaxHops: Byte;
    FWeakLqiValue: Byte;
    FSecurityLevel: Byte;
    FPrefixTable: TArray<TValue>;
    FRoutingConfiguration: TArray<TValue>;
    FBroadcastLogTableEntryTtl: Word;
    FRoutingTable: TArray<TValue>;
    FContextInformationTable: TArray<TValue>;
    FBlacklistTable: TArray<TValue>;
    FBroadcastLogTable: TArray<TValue>;
    FGroupTable: TArray<TValue>;
    FMaxJoinWaitTime: Word;
    FPathDiscoveryTime: Byte;
    FActiveKeyIndex: Byte;
    FMetricType: Byte;
    FCoordShortAddress: Word;
    FDisableDefaultRouting: Boolean;
    FDeviceType: Byte;
    FDefaultCoordRouteEnabled: Boolean;
    FDestinationAddress: TArray<TValue>;
    FLowLQI: Byte;
    FHighLQI: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: MaxHops. Wire type UInt8.
    property MaxHops: Byte read FMaxHops write FMaxHops;
    /// COSEM attribute 3: WeakLqiValue. Wire type UInt8.
    property WeakLqiValue: Byte read FWeakLqiValue write FWeakLqiValue;
    /// COSEM attribute 4: SecurityLevel. Wire type UInt8.
    property SecurityLevel: Byte read FSecurityLevel write FSecurityLevel;
    /// COSEM attribute 5: PrefixTable. Zero-based native fields; AXDR schema a(17). Managed arrays; no object ownership.
    property PrefixTable: TArray<TValue> read FPrefixTable write FPrefixTable;
    /// COSEM attribute 6: RoutingConfiguration. Zero-based native fields; AXDR schema a(s(17,18,17,17,17,17,17,17,17,17,18,3,3,17)). Managed arrays; no object ownership.
    property RoutingConfiguration: TArray<TValue> read FRoutingConfiguration write FRoutingConfiguration;
    /// COSEM attribute 7: BroadcastLogTableEntryTtl. Wire type UInt16.
    property BroadcastLogTableEntryTtl: Word read FBroadcastLogTableEntryTtl write FBroadcastLogTableEntryTtl;
    /// COSEM attribute 8: RoutingTable. Zero-based native fields; AXDR schema a(s(18,18,18,17,17,18)). Managed arrays; no object ownership.
    property RoutingTable: TArray<TValue> read FRoutingTable write FRoutingTable;
    /// COSEM attribute 9: ContextInformationTable. Zero-based native fields; AXDR schema a(s(4,17,9,3,18)). Managed arrays; no object ownership.
    property ContextInformationTable: TArray<TValue> read FContextInformationTable write FContextInformationTable;
    /// COSEM attribute 10: BlacklistTable. Zero-based native fields; AXDR schema a(s(18,18)). Managed arrays; no object ownership.
    property BlacklistTable: TArray<TValue> read FBlacklistTable write FBlacklistTable;
    /// COSEM attribute 11: BroadcastLogTable. Zero-based native fields; AXDR schema a(s(18,17,18)). Managed arrays; no object ownership.
    property BroadcastLogTable: TArray<TValue> read FBroadcastLogTable write FBroadcastLogTable;
    /// COSEM attribute 12: GroupTable. Zero-based native fields; AXDR schema a(18). Managed arrays; no object ownership.
    property GroupTable: TArray<TValue> read FGroupTable write FGroupTable;
    /// COSEM attribute 13: MaxJoinWaitTime. Wire type UInt16.
    property MaxJoinWaitTime: Word read FMaxJoinWaitTime write FMaxJoinWaitTime;
    /// COSEM attribute 14: PathDiscoveryTime. Wire type UInt8.
    property PathDiscoveryTime: Byte read FPathDiscoveryTime write FPathDiscoveryTime;
    /// COSEM attribute 15: ActiveKeyIndex. Wire type UInt8.
    property ActiveKeyIndex: Byte read FActiveKeyIndex write FActiveKeyIndex;
    /// COSEM attribute 16: MetricType. Wire type UInt8.
    property MetricType: Byte read FMetricType write FMetricType;
    /// COSEM attribute 17: CoordShortAddress. Wire type UInt16.
    property CoordShortAddress: Word read FCoordShortAddress write FCoordShortAddress;
    /// COSEM attribute 18: DisableDefaultRouting. Wire type Boolean.
    property DisableDefaultRouting: Boolean read FDisableDefaultRouting write FDisableDefaultRouting;
    /// COSEM attribute 19: DeviceType. Wire type Enum.
    property DeviceType: Byte read FDeviceType write FDeviceType;
    /// COSEM attribute 20: DefaultCoordRouteEnabled. Wire type Boolean.
    property DefaultCoordRouteEnabled: Boolean read FDefaultCoordRouteEnabled write FDefaultCoordRouteEnabled;
    /// COSEM attribute 21: DestinationAddress. Zero-based native fields; AXDR schema a(18). Managed arrays; no object ownership.
    property DestinationAddress: TArray<TValue> read FDestinationAddress write FDestinationAddress;
    /// COSEM attribute 22: LowLQI. Wire type UInt8.
    property LowLQI: Byte read FLowLQI write FLowLQI;
    /// COSEM attribute 23: HighLQI. Wire type UInt8.
    property HighLQI: Byte read FHighLQI write FHighLQI;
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

constructor TGXDLMSG3Plc6LoWPan.Create;
begin
  Create('0.0.29.2.0.255', 0);
end;

constructor TGXDLMSG3Plc6LoWPan.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSG3Plc6LoWPan.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otG3Plc6LoWPan, ln, sn);
  FRreqJitterLowLqi := 52;
  FRreqJitterHighLqi := 120;
  FTrickleLqiThresholdLow := 80;
  FTrickleStep := 1;
  FTrickleImin := 1200;
  FTrickleMaxKi := 3;
  FTrickleAdaptiveImin := True;
  FClusterMinLqi := 90;
  FClusterTrickleK := 3;
  FClusterRreqRouteCostDeviation := 4;
  FTrickleLqiThresholdHigh := 90;
  Version := 3;
  FMaxHops := 8;
  FWeakLqiValue := 52;
  FSecurityLevel := 5;
  FBroadcastLogTableEntryTtl := 2;
  FMaxJoinWaitTime := 20;
  FPathDiscoveryTime := 40;
  FActiveKeyIndex := 0;
  FMetricType := $F;
  FCoordShortAddress := 0;
  FDisableDefaultRouting := false;
  FDeviceType := 2;
  FPrefixTable := TGXCosemValue.DefaultValue('a(17)').AsType<TGXValueArray>();
  FRoutingConfiguration := TGXCosemValue.DefaultValue('a(s(17,18,17,17,17,17,17,17,17,17,18,3,3,17))').AsType<TGXValueArray>();
  FRoutingTable := TGXCosemValue.DefaultValue('a(s(18,18,18,17,17,18))').AsType<TGXValueArray>();
  FContextInformationTable := TGXCosemValue.DefaultValue('a(s(4,17,9,3,18))').AsType<TGXValueArray>();
  FBlacklistTable := TGXCosemValue.DefaultValue('a(s(18,18))').AsType<TGXValueArray>();
  FBroadcastLogTable := TGXCosemValue.DefaultValue('a(s(18,17,18))').AsType<TGXValueArray>();
  FGroupTable := TGXCosemValue.DefaultValue('a(18)').AsType<TGXValueArray>();
  FDestinationAddress := TGXCosemValue.DefaultValue('a(18)').AsType<TGXValueArray>();
end;

function TGXDLMSG3Plc6LoWPan.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '17';
    3: Result := '17';
    4: Result := '17';
    5: Result := 'a(17)';
    6: Result := 'a(s(17,18,17,17,17,17,17,17,17,17,18,3,3,17))';
    7: Result := '18';
    8: Result := 'a(s(18,18,18,17,17,18))';
    9: Result := 'a(s(4,17,9,3,18))';
    10: Result := 'a(s(18,18))';
    11: Result := 'a(s(18,17,18))';
    12: Result := 'a(18)';
    13: Result := '18';
    14: Result := '17';
    15: Result := '17';
    16: Result := '17';
    17: Result := '18';
    18: Result := '3';
    19: Result := '22';
    20: Result := '3';
    21: Result := 'a(18)';
    22: Result := '17';
    23: Result := '17';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3Plc6LoWPan.GetAttributeCount: Integer;
begin
  if Version >= 4 then begin Result := 40; Exit; end;
  if Version <= 0 then
  begin
    Result := 16;
    Exit;
  end;
  if Version <= 1 then
  begin
    Result := 19;
    Exit;
  end;
  if Version <= 2 then
  begin
    Result := 21;
    Exit;
  end;
  Result := 23;
end;

function TGXDLMSG3Plc6LoWPan.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSG3Plc6LoWPan.GetDataType(Index: Integer): TDataType;
begin
  if Version >= 4 then
    case index of
      24: begin Result := TDataType.dtUInt16; Exit; end;
      25: begin Result := TDataType.dtUInt16; Exit; end;
      26: begin Result := TDataType.dtUInt8; Exit; end;
      27: begin Result := TDataType.dtUInt8; Exit; end;
      28: begin Result := TDataType.dtBoolean; Exit; end;
      29: begin Result := TDataType.dtUInt8; Exit; end;
      30: begin Result := TDataType.dtUInt8; Exit; end;
      31: begin Result := TDataType.dtUInt16; Exit; end;
      32: begin Result := TDataType.dtUInt8; Exit; end;
      33: begin Result := TDataType.dtBoolean; Exit; end;
      34: begin Result := TDataType.dtBoolean; Exit; end;
      35: begin Result := TDataType.dtBoolean; Exit; end;
      36: begin Result := TDataType.dtUInt8; Exit; end;
      37: begin Result := TDataType.dtUInt8; Exit; end;
      38: begin Result := TDataType.dtUInt8; Exit; end;
      39: begin Result := TDataType.dtUInt16; Exit; end;
      40: begin Result := TDataType.dtUInt8; Exit; end;
    end;
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt8;
    3: Result := TDataType.dtUInt8;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtArray;
    7: Result := TDataType.dtUInt16;
    8: Result := TDataType.dtArray;
    9: Result := TDataType.dtArray;
    10: Result := TDataType.dtArray;
    11: Result := TDataType.dtArray;
    12: Result := TDataType.dtArray;
    13: Result := TDataType.dtUInt16;
    14: Result := TDataType.dtUInt8;
    15: Result := TDataType.dtUInt8;
    16: Result := TDataType.dtUInt8;
    17: Result := TDataType.dtUInt16;
    18: Result := TDataType.dtBoolean;
    19: Result := TDataType.dtEnum;
    20: Result := TDataType.dtBoolean;
    21: Result := TDataType.dtArray;
    22: Result := TDataType.dtUInt8;
    23: Result := TDataType.dtUInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3Plc6LoWPan.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSG3Plc6LoWPan.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FMaxHops;
    3: Result[2] := FWeakLqiValue;
    4: Result[3] := FSecurityLevel;
    5: Result[4] := TValue.From<TGXValueArray>(FPrefixTable);
    6: Result[5] := TValue.From<TGXValueArray>(FRoutingConfiguration);
    7: Result[6] := FBroadcastLogTableEntryTtl;
    8: Result[7] := TValue.From<TGXValueArray>(FRoutingTable);
    9: Result[8] := TValue.From<TGXValueArray>(FContextInformationTable);
    10: Result[9] := TValue.From<TGXValueArray>(FBlacklistTable);
    11: Result[10] := TValue.From<TGXValueArray>(FBroadcastLogTable);
    12: Result[11] := TValue.From<TGXValueArray>(FGroupTable);
    13: Result[12] := FMaxJoinWaitTime;
    14: Result[13] := FPathDiscoveryTime;
    15: Result[14] := FActiveKeyIndex;
    16: Result[15] := FMetricType;
    17: Result[16] := FCoordShortAddress;
    18: Result[17] := FDisableDefaultRouting;
    19: Result[18] := FDeviceType;
    20: Result[19] := FDefaultCoordRouteEnabled;
    21: Result[20] := TValue.From<TGXValueArray>(FDestinationAddress);
    22: Result[21] := FLowLQI;
    23: Result[22] := FHighLQI;
    end;
  end;
  if Version >= 4 then
  begin
    SetLength(Result, 40);
    Result[23] := FDelayLowLqi;
    Result[24] := FDelayHighLqi;
    Result[25] := FRreqJitterLowLqi;
    Result[26] := FRreqJitterHighLqi;
    Result[27] := FTrickleDataEnabled;
    Result[28] := FTrickleLqiThresholdLow;
    Result[29] := FTrickleStep;
    Result[30] := FTrickleImin;
    Result[31] := FTrickleMaxKi;
    Result[32] := FTrickleAdaptiveImin;
    Result[33] := FTrickleAdaptiveKi;
    Result[34] := FClusterTrickleEnabled;
    Result[35] := FClusterMinLqi;
    Result[36] := FClusterTrickleK;
    Result[37] := FClusterRreqRouteCostDeviation;
    Result[38] := FClusterTrickleI;
    Result[39] := FTrickleLqiThresholdHigh;
  end;
end;

function TGXDLMSG3Plc6LoWPan.GetValue(e: TValueEventArgs): TValue;
begin
  if Version >= 4 then
    case e.Index of
      24: begin Result := FDelayLowLqi; Exit; end;
      25: begin Result := FDelayHighLqi; Exit; end;
      26: begin Result := FRreqJitterLowLqi; Exit; end;
      27: begin Result := FRreqJitterHighLqi; Exit; end;
      28: begin Result := FTrickleDataEnabled; Exit; end;
      29: begin Result := FTrickleLqiThresholdLow; Exit; end;
      30: begin Result := FTrickleStep; Exit; end;
      31: begin Result := FTrickleImin; Exit; end;
      32: begin Result := FTrickleMaxKi; Exit; end;
      33: begin Result := FTrickleAdaptiveImin; Exit; end;
      34: begin Result := FTrickleAdaptiveKi; Exit; end;
      35: begin Result := FClusterTrickleEnabled; Exit; end;
      36: begin Result := FClusterMinLqi; Exit; end;
      37: begin Result := FClusterTrickleK; Exit; end;
      38: begin Result := FClusterRreqRouteCostDeviation; Exit; end;
      39: begin Result := FClusterTrickleI; Exit; end;
      40: begin Result := FTrickleLqiThresholdHigh; Exit; end;
    end;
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
    2: Result := FMaxHops;
    3: Result := FWeakLqiValue;
    4: Result := FSecurityLevel;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FPrefixTable)));
    end;
    6: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(6), TValue.From<TGXValueArray>(FRoutingConfiguration)));
    end;
    7: Result := FBroadcastLogTableEntryTtl;
    8: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(8), TValue.From<TGXValueArray>(FRoutingTable)));
    end;
    9: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(9), TValue.From<TGXValueArray>(FContextInformationTable)));
    end;
    10: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(10), TValue.From<TGXValueArray>(FBlacklistTable)));
    end;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FBroadcastLogTable)));
    end;
    12: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(12), TValue.From<TGXValueArray>(FGroupTable)));
    end;
    13: Result := FMaxJoinWaitTime;
    14: Result := FPathDiscoveryTime;
    15: Result := FActiveKeyIndex;
    16: Result := FMetricType;
    17: Result := FCoordShortAddress;
    18: Result := FDisableDefaultRouting;
    19: Result := FDeviceType;
    20: Result := FDefaultCoordRouteEnabled;
    21: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(21), TValue.From<TGXValueArray>(FDestinationAddress)));
    end;
    22: Result := FLowLQI;
    23: Result := FHighLQI;
  end;
end;

procedure TGXDLMSG3Plc6LoWPan.SetValue(e: TValueEventArgs);
begin
  if Version >= 4 then
    case e.Index of
      24: begin FDelayLowLqi := e.Value.AsInteger; Exit; end;
      25: begin FDelayHighLqi := e.Value.AsInteger; Exit; end;
      26: begin FRreqJitterLowLqi := e.Value.AsInteger; Exit; end;
      27: begin FRreqJitterHighLqi := e.Value.AsInteger; Exit; end;
      28: begin FTrickleDataEnabled := e.Value.AsBoolean; Exit; end;
      29: begin FTrickleLqiThresholdLow := e.Value.AsInteger; Exit; end;
      30: begin FTrickleStep := e.Value.AsInteger; Exit; end;
      31: begin FTrickleImin := e.Value.AsInteger; Exit; end;
      32: begin FTrickleMaxKi := e.Value.AsInteger; Exit; end;
      33: begin FTrickleAdaptiveImin := e.Value.AsBoolean; Exit; end;
      34: begin FTrickleAdaptiveKi := e.Value.AsBoolean; Exit; end;
      35: begin FClusterTrickleEnabled := e.Value.AsBoolean; Exit; end;
      36: begin FClusterMinLqi := e.Value.AsInteger; Exit; end;
      37: begin FClusterTrickleK := e.Value.AsInteger; Exit; end;
      38: begin FClusterRreqRouteCostDeviation := e.Value.AsInteger; Exit; end;
      39: begin FClusterTrickleI := e.Value.AsInteger; Exit; end;
      40: begin FTrickleLqiThresholdHigh := e.Value.AsInteger; Exit; end;
    end;
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FMaxHops := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FWeakLqiValue := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FSecurityLevel := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FPrefixTable := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FRoutingConfiguration := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<TGXValueArray>();
    7: FBroadcastLogTableEntryTtl := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Word>();
    8: FRoutingTable := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<TGXValueArray>();
    9: FContextInformationTable := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TGXValueArray>();
    10: FBlacklistTable := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<TGXValueArray>();
    11: FBroadcastLogTable := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    12: FGroupTable := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<TGXValueArray>();
    13: FMaxJoinWaitTime := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Word>();
    14: FPathDiscoveryTime := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Byte>();
    15: FActiveKeyIndex := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<Byte>();
    16: FMetricType := TGXCosemValue.Normalize(ValueSchema(16), e.Value).AsType<Byte>();
    17: FCoordShortAddress := TGXCosemValue.Normalize(ValueSchema(17), e.Value).AsType<Word>();
    18: FDisableDefaultRouting := TGXCosemValue.Normalize(ValueSchema(18), e.Value).AsType<Boolean>();
    19: FDeviceType := TGXCosemValue.Normalize(ValueSchema(19), e.Value).AsType<Byte>();
    20: FDefaultCoordRouteEnabled := TGXCosemValue.Normalize(ValueSchema(20), e.Value).AsType<Boolean>();
    21: FDestinationAddress := TGXCosemValue.Normalize(ValueSchema(21), e.Value).AsType<TGXValueArray>();
    22: FLowLQI := TGXCosemValue.Normalize(ValueSchema(22), e.Value).AsType<Byte>();
    23: FHighLQI := TGXCosemValue.Normalize(ValueSchema(23), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSG3Plc6LoWPan.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
