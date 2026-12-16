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

/// COSEM interface class 101: ZigBeeSasStartup.
unit Gurux.DLMS.Objects.GXDLMSZigBeeSasStartup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// ZigBeeSasStartup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSZigBeeSasStartup = class(TGXDLMSObject)
  private
    FShortAddress: Word;
    FExtendedPanId: TBytes;
    FPanId: Word;
    FChannelMask: UInt32;
    FProtocolVersion: Byte;
    FStackProfile: Byte;
    FStartUpControl: Byte;
    FTrustCenterAddress: TBytes;
    FLinkKey: TBytes;
    FNetworkKey: TBytes;
    FUseInsecureJoin: Boolean;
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
    /// COSEM attribute 3: ExtendedPanId. Wire type OctetString.
    property ExtendedPanId: TBytes read FExtendedPanId write FExtendedPanId;
    /// COSEM attribute 4: PanId. Wire type UInt16.
    property PanId: Word read FPanId write FPanId;
    /// COSEM attribute 5: ChannelMask. Wire type UInt32.
    property ChannelMask: UInt32 read FChannelMask write FChannelMask;
    /// COSEM attribute 6: ProtocolVersion. Wire type UInt8.
    property ProtocolVersion: Byte read FProtocolVersion write FProtocolVersion;
    /// COSEM attribute 7: StackProfile. Wire type Enum.
    property StackProfile: Byte read FStackProfile write FStackProfile;
    /// COSEM attribute 8: StartUpControl. Wire type UInt8.
    property StartUpControl: Byte read FStartUpControl write FStartUpControl;
    /// COSEM attribute 9: TrustCenterAddress. Wire type OctetString.
    property TrustCenterAddress: TBytes read FTrustCenterAddress write FTrustCenterAddress;
    /// COSEM attribute 10: LinkKey. Wire type OctetString.
    property LinkKey: TBytes read FLinkKey write FLinkKey;
    /// COSEM attribute 11: NetworkKey. Wire type OctetString.
    property NetworkKey: TBytes read FNetworkKey write FNetworkKey;
    /// COSEM attribute 12: UseInsecureJoin. Wire type Boolean.
    property UseInsecureJoin: Boolean read FUseInsecureJoin write FUseInsecureJoin;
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

constructor TGXDLMSZigBeeSasStartup.Create;
begin
  Create('0.0.30.0.0.255', 0);
end;

constructor TGXDLMSZigBeeSasStartup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSZigBeeSasStartup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otZigBeeSasStartup, ln, sn);
  Version := 0;
  FShortAddress := 65535;
  FPanId := 65535;
  FChannelMask := 0;
  FProtocolVersion := 2;
  FStackProfile := 2;
  FStartUpControl := 2;
  FUseInsecureJoin := false;

end;

function TGXDLMSZigBeeSasStartup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '18';
    3: Result := '9';
    4: Result := '18';
    5: Result := '6';
    6: Result := '17';
    7: Result := '22';
    8: Result := '17';
    9: Result := '9';
    10: Result := '9';
    11: Result := '9';
    12: Result := '3';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSZigBeeSasStartup.GetAttributeCount: Integer;
begin
  Result := 12;
end;

function TGXDLMSZigBeeSasStartup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSZigBeeSasStartup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt16;
    3: Result := TDataType.dtOctetString;
    4: Result := TDataType.dtUInt16;
    5: Result := TDataType.dtUInt32;
    6: Result := TDataType.dtUInt8;
    7: Result := TDataType.dtEnum;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtOctetString;
    10: Result := TDataType.dtOctetString;
    11: Result := TDataType.dtOctetString;
    12: Result := TDataType.dtBoolean;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSZigBeeSasStartup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSZigBeeSasStartup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FShortAddress;
    3: Result[2] := TValue.From<TBytes>(FExtendedPanId);
    4: Result[3] := FPanId;
    5: Result[4] := FChannelMask;
    6: Result[5] := FProtocolVersion;
    7: Result[6] := FStackProfile;
    8: Result[7] := FStartUpControl;
    9: Result[8] := TValue.From<TBytes>(FTrustCenterAddress);
    10: Result[9] := TValue.From<TBytes>(FLinkKey);
    11: Result[10] := TValue.From<TBytes>(FNetworkKey);
    12: Result[11] := FUseInsecureJoin;
    end;
  end;
end;

function TGXDLMSZigBeeSasStartup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FShortAddress;
    3: Result := TValue.From<TBytes>(FExtendedPanId);
    4: Result := FPanId;
    5: Result := FChannelMask;
    6: Result := FProtocolVersion;
    7: Result := FStackProfile;
    8: Result := FStartUpControl;
    9: Result := TValue.From<TBytes>(FTrustCenterAddress);
    10: Result := TValue.From<TBytes>(FLinkKey);
    11: Result := TValue.From<TBytes>(FNetworkKey);
    12: Result := FUseInsecureJoin;
  end;
end;

procedure TGXDLMSZigBeeSasStartup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FShortAddress := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Word>();
    3: FExtendedPanId := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TBytes>();
    4: FPanId := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Word>();
    5: FChannelMask := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt32>();
    6: FProtocolVersion := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FStackProfile := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Byte>();
    8: FStartUpControl := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FTrustCenterAddress := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TBytes>();
    10: FLinkKey := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<TBytes>();
    11: FNetworkKey := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TBytes>();
    12: FUseInsecureJoin := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<Boolean>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSZigBeeSasStartup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
