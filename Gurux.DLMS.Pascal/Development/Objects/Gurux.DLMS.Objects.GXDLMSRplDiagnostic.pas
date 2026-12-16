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

/// COSEM interface class 97: RplDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSRplDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// RplDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSRplDiagnostic = class(TGXDLMSObject)
  private
    FRplInstanceId: Byte;
    FDodagVersionNumber: Byte;
    FDodagRank: SmallInt;
    FGrounded: Boolean;
    FModeOfOperation: Byte;
    FDodagPreference: Byte;
    FDodagDestinationAdvertisementTriggerSequenceNumber: Byte;
    FDodagId: TBytes;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: RplInstanceId. Wire type UInt8.
    property RplInstanceId: Byte read FRplInstanceId write FRplInstanceId;
    /// COSEM attribute 3: DodagVersionNumber. Wire type UInt8.
    property DodagVersionNumber: Byte read FDodagVersionNumber write FDodagVersionNumber;
    /// COSEM attribute 4: DodagRank. Wire type Int16.
    property DodagRank: SmallInt read FDodagRank write FDodagRank;
    /// COSEM attribute 5: Grounded. Wire type Boolean.
    property Grounded: Boolean read FGrounded write FGrounded;
    /// COSEM attribute 6: ModeOfOperation. Wire type Enum.
    property ModeOfOperation: Byte read FModeOfOperation write FModeOfOperation;
    /// COSEM attribute 7: DodagPreference. Wire type UInt8.
    property DodagPreference: Byte read FDodagPreference write FDodagPreference;
    /// COSEM attribute 8: DodagDestinationAdvertisementTriggerSequenceNumber. Wire type UInt8.
    property DodagDestinationAdvertisementTriggerSequenceNumber: Byte read FDodagDestinationAdvertisementTriggerSequenceNumber write FDodagDestinationAdvertisementTriggerSequenceNumber;
    /// COSEM attribute 9: DodagId. Wire type OctetString.
    property DodagId: TBytes read FDodagId write FDodagId;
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

constructor TGXDLMSRplDiagnostic.Create;
begin
  Create('0.0.34.2.0.255', 0);
end;

constructor TGXDLMSRplDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSRplDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otRplDiagnostic, ln, sn);
  Version := 0;
  FRplInstanceId := 191;

end;

function TGXDLMSRplDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '17';
    3: Result := '17';
    4: Result := '16';
    5: Result := '3';
    6: Result := '22';
    7: Result := '17';
    8: Result := '17';
    9: Result := '9';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSRplDiagnostic.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSRplDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSRplDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt8;
    3: Result := TDataType.dtUInt8;
    4: Result := TDataType.dtInt16;
    5: Result := TDataType.dtBoolean;
    6: Result := TDataType.dtEnum;
    7: Result := TDataType.dtUInt8;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtOctetString;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSRplDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSRplDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FRplInstanceId;
    3: Result[2] := FDodagVersionNumber;
    4: Result[3] := FDodagRank;
    5: Result[4] := FGrounded;
    6: Result[5] := FModeOfOperation;
    7: Result[6] := FDodagPreference;
    8: Result[7] := FDodagDestinationAdvertisementTriggerSequenceNumber;
    9: Result[8] := TValue.From<TBytes>(FDodagId);
    end;
  end;
end;

function TGXDLMSRplDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FRplInstanceId;
    3: Result := FDodagVersionNumber;
    4: Result := FDodagRank;
    5: Result := FGrounded;
    6: Result := FModeOfOperation;
    7: Result := FDodagPreference;
    8: Result := FDodagDestinationAdvertisementTriggerSequenceNumber;
    9: Result := TValue.From<TBytes>(FDodagId);
  end;
end;

procedure TGXDLMSRplDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FRplInstanceId := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FDodagVersionNumber := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FDodagRank := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<SmallInt>();
    5: FGrounded := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Boolean>();
    6: FModeOfOperation := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    7: FDodagPreference := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Byte>();
    8: FDodagDestinationAdvertisementTriggerSequenceNumber := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FDodagId := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<TBytes>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSRplDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSRplDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSRplDiagnostic.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Parameters.IsEmpty or (e.Parameters.AsInt64 <> 0) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    FRplInstanceId := 191;
    FDodagVersionNumber := 0;
    FDodagRank := 0;
    FGrounded := False;
    FModeOfOperation := 0;
    FDodagPreference := 0;
    FDodagDestinationAdvertisementTriggerSequenceNumber := 0;
    FDodagId := nil;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
