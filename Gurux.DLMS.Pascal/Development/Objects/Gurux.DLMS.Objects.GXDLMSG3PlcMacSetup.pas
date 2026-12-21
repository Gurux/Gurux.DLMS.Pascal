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

/// COSEM interface class 91: G3PlcMacSetup.
unit Gurux.DLMS.Objects.GXDLMSG3PlcMacSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// G3PlcMacSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSG3PlcMacSetup = class(TGXDLMSObject)
  private
    FMacPosRecentEntryThreshold: Byte;
    FMacPosRecentEntries: Word;
    FMacPreambleLength: Byte;
  public
    /// COSEM attribute 27, version 4 and later.
    property MacPosRecentEntryThreshold: Byte read FMacPosRecentEntryThreshold write FMacPosRecentEntryThreshold;
    /// COSEM attribute 28, version 4 and later.
    property MacPosRecentEntries: Word read FMacPosRecentEntries write FMacPosRecentEntries;
    /// COSEM attribute 29, version 4 and later.
    property MacPreambleLength: Byte read FMacPreambleLength write FMacPreambleLength;
  public
  private
    FShortAddress: Word;
    FRcCoord: Word;
    FPANId: Word;
    FKeyTable: TArray<TValue>;
    FFrameCounter: UInt32;
    FToneMask: string;
    FTmrTtl: Byte;
    FMaxFrameRetries: Byte;
    FNeighbourTableEntryTtl: Byte;
    FNeighbourTable: TArray<TValue>;
    FHighPriorityWindowSize: Byte;
    FCscmFairnessLimit: Byte;
    FBeaconRandomizationWindowLength: Byte;
    FA: Byte;
    FK: Byte;
    FMinCwAttempts: Byte;
    FCenelecLegacyMode: Byte;
    FFccLegacyMode: Byte;
    FMaxBe: Byte;
    FMaxCsmaBackoffs: Byte;
    FMinBe: Byte;
    FMacBroadcastMaxCwEnabled: Boolean;
    FMacTransmitAtten: Byte;
    FMacPosTable: TArray<TValue>;
    FMacDuplicateDetectionTtl: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ShortAddress. Wire type UInt16.
    property ShortAddress: Word read FShortAddress write FShortAddress;
    /// COSEM attribute 3: RcCoord. Wire type UInt16.
    property RcCoord: Word read FRcCoord write FRcCoord;
    /// COSEM attribute 4: PANId. Wire type UInt16.
    property PANId: Word read FPANId write FPANId;
    /// COSEM attribute 5: KeyTable. Zero-based native fields; AXDR schema a(s(17,9)). Managed arrays; no object ownership.
    property KeyTable: TArray<TValue> read FKeyTable write FKeyTable;
    /// COSEM attribute 6: FrameCounter. Wire type UInt32.
    property FrameCounter: UInt32 read FFrameCounter write FFrameCounter;
    /// COSEM attribute 7: ToneMask. Wire type BitString.
    property ToneMask: string read FToneMask write FToneMask;
    /// COSEM attribute 8: TmrTtl. Wire type UInt8.
    property TmrTtl: Byte read FTmrTtl write FTmrTtl;
    /// COSEM attribute 9: MaxFrameRetries. Wire type UInt8.
    property MaxFrameRetries: Byte read FMaxFrameRetries write FMaxFrameRetries;
    /// COSEM attribute 10: NeighbourTableEntryTtl. Wire type UInt8.
    property NeighbourTableEntryTtl: Byte read FNeighbourTableEntryTtl write FNeighbourTableEntryTtl;
    /// COSEM attribute 11: NeighbourTable. Zero-based native fields; AXDR schema a(s(18,3,4,22,15,22,4,17,15,17,17)). Managed arrays; no object ownership.
    property NeighbourTable: TArray<TValue> read FNeighbourTable write FNeighbourTable;
    /// COSEM attribute 12: HighPriorityWindowSize. Wire type UInt8.
    property HighPriorityWindowSize: Byte read FHighPriorityWindowSize write FHighPriorityWindowSize;
    /// COSEM attribute 13: CscmFairnessLimit. Wire type UInt8.
    property CscmFairnessLimit: Byte read FCscmFairnessLimit write FCscmFairnessLimit;
    /// COSEM attribute 14: BeaconRandomizationWindowLength. Wire type UInt8.
    property BeaconRandomizationWindowLength: Byte read FBeaconRandomizationWindowLength write FBeaconRandomizationWindowLength;
    /// COSEM attribute 15: A. Wire type UInt8.
    property A: Byte read FA write FA;
    /// COSEM attribute 16: K. Wire type UInt8.
    property K: Byte read FK write FK;
    /// COSEM attribute 17: MinCwAttempts. Wire type UInt8.
    property MinCwAttempts: Byte read FMinCwAttempts write FMinCwAttempts;
    /// COSEM attribute 18: CenelecLegacyMode. Wire type UInt8.
    property CenelecLegacyMode: Byte read FCenelecLegacyMode write FCenelecLegacyMode;
    /// COSEM attribute 19: FccLegacyMode. Wire type UInt8.
    property FccLegacyMode: Byte read FFccLegacyMode write FFccLegacyMode;
    /// COSEM attribute 20: MaxBe. Wire type UInt8.
    property MaxBe: Byte read FMaxBe write FMaxBe;
    /// COSEM attribute 21: MaxCsmaBackoffs. Wire type UInt8.
    property MaxCsmaBackoffs: Byte read FMaxCsmaBackoffs write FMaxCsmaBackoffs;
    /// COSEM attribute 22: MinBe. Wire type UInt8.
    property MinBe: Byte read FMinBe write FMinBe;
    /// COSEM attribute 23: MacBroadcastMaxCwEnabled. Wire type Boolean.
    property MacBroadcastMaxCwEnabled: Boolean read FMacBroadcastMaxCwEnabled write FMacBroadcastMaxCwEnabled;
    /// COSEM attribute 24: MacTransmitAtten. Wire type UInt8.
    property MacTransmitAtten: Byte read FMacTransmitAtten write FMacTransmitAtten;
    /// COSEM attribute 25: MacPosTable. Zero-based native fields; AXDR schema a(s(18,17,17)). Managed arrays; no object ownership.
    property MacPosTable: TArray<TValue> read FMacPosTable write FMacPosTable;
    /// COSEM attribute 26: MacDuplicateDetectionTtl. Wire type UInt8.
    property MacDuplicateDetectionTtl: Byte read FMacDuplicateDetectionTtl write FMacDuplicateDetectionTtl;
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

constructor TGXDLMSG3PlcMacSetup.Create;
begin
  Create('0.0.29.1.0.255', 0);
end;

constructor TGXDLMSG3PlcMacSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSG3PlcMacSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otG3PlcMacSetup, ln, sn);
  FMacPosRecentEntryThreshold := 120;
  FMacPosRecentEntries := 1;
  FMacPreambleLength := 8;
  Version := 3;
  FShortAddress := $FFFF;
  FRcCoord := $FFFF;
  FPANId := $FFFF;
  FFrameCounter := 0;
  FTmrTtl := 2;
  FMaxFrameRetries := 5;
  FNeighbourTableEntryTtl := 255;
  FHighPriorityWindowSize := 7;
  FCscmFairnessLimit := 25;
  FBeaconRandomizationWindowLength := 12;
  FA := 8;
  FK := 5;
  FMinCwAttempts := 10;
  FCenelecLegacyMode := 1;
  FFccLegacyMode := 1;
  FMaxBe := 8;
  FMaxCsmaBackoffs := 50;
  FMinBe := 3;
  FKeyTable := TGXCosemValue.DefaultValue('a(s(17,9))').AsType<TGXValueArray>();
  FNeighbourTable := TGXCosemValue.DefaultValue('a(s(18,3,4,22,15,22,4,17,15,17,17))').AsType<TGXValueArray>();
  FMacPosTable := TGXCosemValue.DefaultValue('a(s(18,17,17))').AsType<TGXValueArray>();
end;

function TGXDLMSG3PlcMacSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '18';
    3: Result := '18';
    4: Result := '18';
    5: Result := 'a(s(17,9))';
    6: Result := '6';
    7: Result := '4';
    8: Result := '17';
    9: Result := '17';
    10: Result := '17';
    11: Result := 'a(s(18,3,4,22,15,22,4,17,15,17,17))';
    12: Result := '17';
    13: Result := '17';
    14: Result := '17';
    15: Result := '17';
    16: Result := '17';
    17: Result := '17';
    18: Result := '17';
    19: Result := '17';
    20: Result := '17';
    21: Result := '17';
    22: Result := '17';
    23: Result := '3';
    24: Result := '17';
    25: Result := 'a(s(18,17,17))';
    26: Result := '17';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcMacSetup.GetAttributeCount: Integer;
begin
  if Version >= 4 then begin Result := 29; Exit; end;
  if Version <= 1 then
  begin
    Result := 22;
    Exit;
  end;
  if Version <= 2 then
  begin
    Result := 25;
    Exit;
  end;
  Result := 26;
end;

function TGXDLMSG3PlcMacSetup.GetMethodCount: Integer;
begin
  if Version <= 2 then
  begin
    Result := 1;
    Exit;
  end;
  Result := 2;
end;

function TGXDLMSG3PlcMacSetup.GetDataType(Index: Integer): TDataType;
begin
  if Version >= 4 then
    case index of
      27: begin Result := TDataType.dtUInt8; Exit; end;
      28: begin Result := TDataType.dtUInt16; Exit; end;
      29: begin Result := TDataType.dtUInt8; Exit; end;
    end;
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt16;
    3: Result := TDataType.dtUInt16;
    4: Result := TDataType.dtUInt16;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtBitString;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt8;
    11: Result := TDataType.dtArray;
    12: Result := TDataType.dtUInt8;
    13: Result := TDataType.dtUInt8;
    14: Result := TDataType.dtUInt8;
    15: Result := TDataType.dtUInt8;
    16: Result := TDataType.dtUInt8;
    17: Result := TDataType.dtUInt8;
    18: Result := TDataType.dtUInt8;
    19: Result := TDataType.dtUInt8;
    20: Result := TDataType.dtUInt8;
    21: Result := TDataType.dtUInt8;
    22: Result := TDataType.dtUInt8;
    23: Result := TDataType.dtBoolean;
    24: Result := TDataType.dtUInt8;
    25: Result := TDataType.dtArray;
    26: Result := TDataType.dtUInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSG3PlcMacSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSG3PlcMacSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FShortAddress;
    3: Result[2] := FRcCoord;
    4: Result[3] := FPANId;
    5: Result[4] := TValue.From<TGXValueArray>(FKeyTable);
    6: Result[5] := FFrameCounter;
    7: Result[6] := FToneMask;
    8: Result[7] := FTmrTtl;
    9: Result[8] := FMaxFrameRetries;
    10: Result[9] := FNeighbourTableEntryTtl;
    11: Result[10] := TValue.From<TGXValueArray>(FNeighbourTable);
    12: Result[11] := FHighPriorityWindowSize;
    13: Result[12] := FCscmFairnessLimit;
    14: Result[13] := FBeaconRandomizationWindowLength;
    15: Result[14] := FA;
    16: Result[15] := FK;
    17: Result[16] := FMinCwAttempts;
    18: Result[17] := FCenelecLegacyMode;
    19: Result[18] := FFccLegacyMode;
    20: Result[19] := FMaxBe;
    21: Result[20] := FMaxCsmaBackoffs;
    22: Result[21] := FMinBe;
    23: Result[22] := FMacBroadcastMaxCwEnabled;
    24: Result[23] := FMacTransmitAtten;
    25: Result[24] := TValue.From<TGXValueArray>(FMacPosTable);
    26: Result[25] := FMacDuplicateDetectionTtl;
    end;
  end;
  if Version >= 4 then
  begin
    SetLength(Result, 29);
    Result[26] := FMacPosRecentEntryThreshold;
    Result[27] := FMacPosRecentEntries;
    Result[28] := FMacPreambleLength;
  end;
end;

function TGXDLMSG3PlcMacSetup.GetValue(e: TValueEventArgs): TValue;
begin
  if Version >= 4 then
    case e.Index of
      27: begin Result := FMacPosRecentEntryThreshold; Exit; end;
      28: begin Result := FMacPosRecentEntries; Exit; end;
      29: begin Result := FMacPreambleLength; Exit; end;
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
    2: Result := FShortAddress;
    3: Result := FRcCoord;
    4: Result := FPANId;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FKeyTable)));
    end;
    6: Result := FFrameCounter;
    7: Result := FToneMask;
    8: Result := FTmrTtl;
    9: Result := FMaxFrameRetries;
    10: Result := FNeighbourTableEntryTtl;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FNeighbourTable)));
    end;
    12: Result := FHighPriorityWindowSize;
    13: Result := FCscmFairnessLimit;
    14: Result := FBeaconRandomizationWindowLength;
    15: Result := FA;
    16: Result := FK;
    17: Result := FMinCwAttempts;
    18: Result := FCenelecLegacyMode;
    19: Result := FFccLegacyMode;
    20: Result := FMaxBe;
    21: Result := FMaxCsmaBackoffs;
    22: Result := FMinBe;
    23: Result := FMacBroadcastMaxCwEnabled;
    24: Result := FMacTransmitAtten;
    25: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(25), TValue.From<TGXValueArray>(FMacPosTable)));
    end;
    26: Result := FMacDuplicateDetectionTtl;
  end;
end;

procedure TGXDLMSG3PlcMacSetup.SetValue(e: TValueEventArgs);
begin
  if Version >= 4 then
    case e.Index of
      27: begin FMacPosRecentEntryThreshold := e.Value.AsInteger; Exit; end;
      28: begin FMacPosRecentEntries := e.Value.AsInteger; Exit; end;
      29: begin FMacPreambleLength := e.Value.AsInteger; Exit; end;
    end;
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FShortAddress := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Word>();
    3: FRcCoord := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Word>();
    4: FPANId := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Word>();
    5: FKeyTable := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FFrameCounter := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FToneMask := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<string>();
    8: FTmrTtl := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FMaxFrameRetries := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FNeighbourTableEntryTtl := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FNeighbourTable := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    12: FHighPriorityWindowSize := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Byte>();
    13: FCscmFairnessLimit := TGXCosemValue.Normalize(ValueSchema(13), e.Value).AsType<Byte>();
    14: FBeaconRandomizationWindowLength := TGXCosemValue.Normalize(ValueSchema(14), e.Value).AsType<Byte>();
    15: FA := TGXCosemValue.Normalize(ValueSchema(15), e.Value).AsType<Byte>();
    16: FK := TGXCosemValue.Normalize(ValueSchema(16), e.Value).AsType<Byte>();
    17: FMinCwAttempts := TGXCosemValue.Normalize(ValueSchema(17), e.Value).AsType<Byte>();
    18: FCenelecLegacyMode := TGXCosemValue.Normalize(ValueSchema(18), e.Value).AsType<Byte>();
    19: FFccLegacyMode := TGXCosemValue.Normalize(ValueSchema(19), e.Value).AsType<Byte>();
    20: FMaxBe := TGXCosemValue.Normalize(ValueSchema(20), e.Value).AsType<Byte>();
    21: FMaxCsmaBackoffs := TGXCosemValue.Normalize(ValueSchema(21), e.Value).AsType<Byte>();
    22: FMinBe := TGXCosemValue.Normalize(ValueSchema(22), e.Value).AsType<Byte>();
    23: FMacBroadcastMaxCwEnabled := TGXCosemValue.Normalize(ValueSchema(23), e.Value).AsType<Boolean>();
    24: FMacTransmitAtten := TGXCosemValue.Normalize(ValueSchema(24), e.Value).AsType<Byte>();
    25: FMacPosTable := TGXCosemValue.Normalize(ValueSchema(25), e.Value).AsType<TGXValueArray>();
    26: FMacDuplicateDetectionTtl := TGXCosemValue.Normalize(ValueSchema(26), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSG3PlcMacSetup.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSG3PlcMacSetup.Invoke(e: TValueEventArgs): TBytes;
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
    if e.Index = 1 then
    begin
      Index := 11;
      Rows := TGXCosemValue.SelectRows(FNeighbourTable, Key);
    end
    else
    begin
      Index := 25;
      Rows := TGXCosemValue.SelectRows(FMacPosTable, Key);
    end;
    e.ByteArray := True;
    Result := TGXCosemValue.Encode(ValueSchema(Index), TValue.From<TGXValueArray>(Rows));
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
