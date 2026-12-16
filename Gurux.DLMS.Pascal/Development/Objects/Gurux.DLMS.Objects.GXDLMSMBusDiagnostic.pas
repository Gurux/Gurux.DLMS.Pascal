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

/// COSEM interface class 77: MBusDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSMBusDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// MBusDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSMBusDiagnostic = class(TGXDLMSObject)
  private
    FReceivedSignalStrength: Byte;
    FChannelId: Byte;
    FLinkStatus: Byte;
    FBroadcastFrames: TArray<TValue>;
    FTransmissions: UInt32;
    FReceivedFrames: UInt32;
    FFailedReceivedFrames: UInt32;
    FCaptureTime: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ReceivedSignalStrength. Wire type UInt8.
    property ReceivedSignalStrength: Byte read FReceivedSignalStrength write FReceivedSignalStrength;
    /// COSEM attribute 3: ChannelId. Wire type UInt8.
    property ChannelId: Byte read FChannelId write FChannelId;
    /// COSEM attribute 4: LinkStatus. Wire type Enum.
    property LinkStatus: Byte read FLinkStatus write FLinkStatus;
    /// COSEM attribute 5: BroadcastFrames. Zero-based native fields; AXDR schema a(s(17,6,25)). Managed arrays; no object ownership.
    property BroadcastFrames: TArray<TValue> read FBroadcastFrames write FBroadcastFrames;
    /// COSEM attribute 6: Transmissions. Wire type UInt32.
    property Transmissions: UInt32 read FTransmissions write FTransmissions;
    /// COSEM attribute 7: ReceivedFrames. Wire type UInt32.
    property ReceivedFrames: UInt32 read FReceivedFrames write FReceivedFrames;
    /// COSEM attribute 8: FailedReceivedFrames. Wire type UInt32.
    property FailedReceivedFrames: UInt32 read FFailedReceivedFrames write FFailedReceivedFrames;
    /// COSEM attribute 9: CaptureTime. Zero-based native fields; AXDR schema s(17,25). Managed arrays; no object ownership.
    property CaptureTime: TArray<TValue> read FCaptureTime write FCaptureTime;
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

constructor TGXDLMSMBusDiagnostic.Create;
begin
  Create('0.0.24.9.0.255', 0);
end;

constructor TGXDLMSMBusDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMBusDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otMBusDiagnostic, ln, sn);
  Version := 0;

  FBroadcastFrames := TGXCosemValue.DefaultValue('a(s(17,6,25))').AsType<TGXValueArray>();
  FCaptureTime := TGXCosemValue.DefaultValue('s(17,25)').AsType<TGXValueArray>();
end;

function TGXDLMSMBusDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '17';
    3: Result := '17';
    4: Result := '22';
    5: Result := 'a(s(17,6,25))';
    6: Result := '6';
    7: Result := '6';
    8: Result := '6';
    9: Result := 's(17,25)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMBusDiagnostic.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSMBusDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSMBusDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt8;
    3: Result := TDataType.dtUInt8;
    4: Result := TDataType.dtEnum;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    8: Result := TDataType.dtUInt32;
    9: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMBusDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSMBusDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FReceivedSignalStrength;
    3: Result[2] := FChannelId;
    4: Result[3] := FLinkStatus;
    5: Result[4] := TValue.From<TGXValueArray>(FBroadcastFrames);
    6: Result[5] := FTransmissions;
    7: Result[6] := FReceivedFrames;
    8: Result[7] := FFailedReceivedFrames;
    9: Result[8] := TValue.From<TGXValueArray>(FCaptureTime);
    end;
  end;
end;

function TGXDLMSMBusDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FReceivedSignalStrength;
    3: Result := FChannelId;
    4: Result := FLinkStatus;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FBroadcastFrames)));
    end;
    6: Result := FTransmissions;
    7: Result := FReceivedFrames;
    8: Result := FFailedReceivedFrames;
    9: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(9), TValue.From<TGXValueArray>(FCaptureTime)));
    end;
  end;
end;

procedure TGXDLMSMBusDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FReceivedSignalStrength := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FChannelId := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FLinkStatus := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FBroadcastFrames := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FTransmissions := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FReceivedFrames := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    8: FFailedReceivedFrames := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<UInt32>();
    9: FCaptureTime := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSMBusDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSMBusDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSMBusDiagnostic.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    FReceivedSignalStrength := 0;
    FTransmissions := 0;
    FReceivedFrames := 0;
    FFailedReceivedFrames := 0;
    FCaptureTime := TGXCosemValue.DefaultValue('s(17,25)').AsType<TGXValueArray>();
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
