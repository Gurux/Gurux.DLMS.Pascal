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

/// COSEM interface class 124: CommunicationPortProtection.
unit Gurux.DLMS.Objects.GXDLMSCommunicationPortProtection;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// CommunicationPortProtection attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSCommunicationPortProtection = class(TGXDLMSObject)
  private
    FProtectionMode: Byte;
    FAllowedFailedAttempts: Word;
    FInitialLockoutTime: UInt32;
    FSteepnessFactor: Byte;
    FMaxLockoutTime: UInt32;
    FPort: TBytes;
    FProtectionStatus: Byte;
    FFailedAttempts: UInt32;
    FCumulativeFailedAttempts: UInt32;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ProtectionMode. Wire type Enum.
    property ProtectionMode: Byte read FProtectionMode write FProtectionMode;
    /// COSEM attribute 3: AllowedFailedAttempts. Wire type UInt16.
    property AllowedFailedAttempts: Word read FAllowedFailedAttempts write FAllowedFailedAttempts;
    /// COSEM attribute 4: InitialLockoutTime. Wire type UInt32.
    property InitialLockoutTime: UInt32 read FInitialLockoutTime write FInitialLockoutTime;
    /// COSEM attribute 5: SteepnessFactor. Wire type UInt8.
    property SteepnessFactor: Byte read FSteepnessFactor write FSteepnessFactor;
    /// COSEM attribute 6: MaxLockoutTime. Wire type UInt32.
    property MaxLockoutTime: UInt32 read FMaxLockoutTime write FMaxLockoutTime;
    /// COSEM attribute 7: Port. Wire type OctetString.
    property Port: TBytes read FPort write FPort;
    /// COSEM attribute 8: ProtectionStatus. Wire type Enum.
    property ProtectionStatus: Byte read FProtectionStatus write FProtectionStatus;
    /// COSEM attribute 9: FailedAttempts. Wire type UInt32.
    property FailedAttempts: UInt32 read FFailedAttempts write FFailedAttempts;
    /// COSEM attribute 10: CumulativeFailedAttempts. Wire type UInt32.
    property CumulativeFailedAttempts: UInt32 read FCumulativeFailedAttempts write FCumulativeFailedAttempts;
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

constructor TGXDLMSCommunicationPortProtection.Create;
begin
  Create('0.0.44.2.0.255', 0);
end;

constructor TGXDLMSCommunicationPortProtection.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSCommunicationPortProtection.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otCommunicationPortProtection, ln, sn);
  Version := 0;
  FSteepnessFactor := 1;
  FProtectionMode := 1;

end;

function TGXDLMSCommunicationPortProtection.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '18';
    4: Result := '6';
    5: Result := '17';
    6: Result := '6';
    7: Result := '9';
    8: Result := '22';
    9: Result := '6';
    10: Result := '6';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSCommunicationPortProtection.GetAttributeCount: Integer;
begin
  Result := 10;
end;

function TGXDLMSCommunicationPortProtection.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSCommunicationPortProtection.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtEnum;
    3: Result := TDataType.dtUInt16;
    4: Result := TDataType.dtUInt32;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtOctetString;
    8: Result := TDataType.dtEnum;
    9: Result := TDataType.dtUInt32;
    10: Result := TDataType.dtUInt32;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSCommunicationPortProtection.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSCommunicationPortProtection.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FProtectionMode;
    3: Result[2] := FAllowedFailedAttempts;
    4: Result[3] := FInitialLockoutTime;
    5: Result[4] := FSteepnessFactor;
    6: Result[5] := FMaxLockoutTime;
    7: Result[6] := TValue.From<TBytes>(FPort);
    8: Result[7] := FProtectionStatus;
    9: Result[8] := FFailedAttempts;
    10: Result[9] := FCumulativeFailedAttempts;
    end;
  end;
end;

function TGXDLMSCommunicationPortProtection.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FProtectionMode;
    3: Result := FAllowedFailedAttempts;
    4: Result := FInitialLockoutTime;
    5: Result := FSteepnessFactor;
    6: Result := FMaxLockoutTime;
    7: Result := TValue.From<TBytes>(FPort);
    8: Result := FProtectionStatus;
    9: Result := FFailedAttempts;
    10: Result := FCumulativeFailedAttempts;
  end;
end;

procedure TGXDLMSCommunicationPortProtection.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FProtectionMode := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FAllowedFailedAttempts := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Word>();
    4: FInitialLockoutTime := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<UInt32>();
    5: FSteepnessFactor := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FMaxLockoutTime := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FPort := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<TBytes>();
    8: FProtectionStatus := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FFailedAttempts := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<UInt32>();
    10: FCumulativeFailedAttempts := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<UInt32>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSCommunicationPortProtection.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSCommunicationPortProtection.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSCommunicationPortProtection.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    FFailedAttempts := 0;
    if FProtectionMode = 1 then
    begin
      FProtectionStatus := 0;
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
