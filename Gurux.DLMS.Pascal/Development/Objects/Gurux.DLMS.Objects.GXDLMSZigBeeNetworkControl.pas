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

/// COSEM interface class 104: ZigBeeNetworkControl.
unit Gurux.DLMS.Objects.GXDLMSZigBeeNetworkControl;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// ZigBeeNetworkControl attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSZigBeeNetworkControl = class(TGXDLMSObject)
  private
    FEnableDisableJoining: Boolean;
    FJoinTimeout: Word;
    FActiveDevices: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: EnableDisableJoining. Wire type Boolean.
    property EnableDisableJoining: Boolean read FEnableDisableJoining write FEnableDisableJoining;
    /// COSEM attribute 3: JoinTimeout. Wire type UInt16.
    property JoinTimeout: Word read FJoinTimeout write FJoinTimeout;
    /// COSEM attribute 4: ActiveDevices. Zero-based native fields; AXDR schema a(s(9,4,15,15,15,17,17,17,9,17,17,17,17,17)). Managed arrays; no object ownership.
    property ActiveDevices: TArray<TValue> read FActiveDevices write FActiveDevices;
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
    /// Builds COSEM action 3 (UnregisterAllDevices); caller transmits returned frames.
    function UnregisterAllDevices(Client: IGXDLMSClient): TArray<TBytes>;
    /// Builds COSEM action 4 (BackupPan); caller transmits returned frames.
    function BackupPan(Client: IGXDLMSClient): TArray<TBytes>;
    /// Builds COSEM action 8 (UpdateNetworkKey); caller transmits returned frames.
    function UpdateNetworkKey(Client: IGXDLMSClient): TArray<TBytes>;
    /// Builds COSEM action 10 (CreatePan); caller transmits returned frames.
    function CreatePan(Client: IGXDLMSClient): TArray<TBytes>;
    /// Builds COSEM action 11 (RemovePan); caller transmits returned frames.
    function RemovePan(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSZigBeeNetworkControl.Create;
begin
  Create('0.0.30.3.0.255', 0);
end;

constructor TGXDLMSZigBeeNetworkControl.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSZigBeeNetworkControl.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otZigBeeNetworkControl, ln, sn);
  Version := 0;
  FEnableDisableJoining := false;
  FJoinTimeout := 60;
  FActiveDevices := TGXCosemValue.DefaultValue('a(s(9,4,15,15,15,17,17,17,9,17,17,17,17,17))').AsType<TGXValueArray>();
end;

function TGXDLMSZigBeeNetworkControl.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '3';
    3: Result := '18';
    4: Result := 'a(s(9,4,15,15,15,17,17,17,9,17,17,17,17,17))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSZigBeeNetworkControl.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSZigBeeNetworkControl.GetMethodCount: Integer;
begin
  Result := 11;
end;

function TGXDLMSZigBeeNetworkControl.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtBoolean;
    3: Result := TDataType.dtUInt16;
    4: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSZigBeeNetworkControl.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSZigBeeNetworkControl.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FEnableDisableJoining;
    3: Result[2] := FJoinTimeout;
    4: Result[3] := TValue.From<TGXValueArray>(FActiveDevices);
    end;
  end;
end;

function TGXDLMSZigBeeNetworkControl.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FEnableDisableJoining;
    3: Result := FJoinTimeout;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FActiveDevices)));
    end;
  end;
end;

procedure TGXDLMSZigBeeNetworkControl.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FEnableDisableJoining := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Boolean>();
    3: FJoinTimeout := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Word>();
    4: FActiveDevices := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSZigBeeNetworkControl.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSZigBeeNetworkControl.UnregisterAllDevices(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 3, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSZigBeeNetworkControl.BackupPan(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 4, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSZigBeeNetworkControl.UpdateNetworkKey(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 8, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSZigBeeNetworkControl.CreatePan(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 10, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSZigBeeNetworkControl.RemovePan(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 11, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSZigBeeNetworkControl.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
