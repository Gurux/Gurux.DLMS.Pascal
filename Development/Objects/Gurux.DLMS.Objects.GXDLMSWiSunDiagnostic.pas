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

/// COSEM interface class 96: WiSunDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSWiSunDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// WiSunDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSWiSunDiagnostic = class(TGXDLMSObject)
  private
    FSystemDescription: TBytes;
    FInterfaceNumber: ShortInt;
    FInterfaceTable: TArray<TValue>;
    FNeighbourTableInformation: TArray<TValue>;
    FTransmissionInformation: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: SystemDescription. Wire type OctetString.
    property SystemDescription: TBytes read FSystemDescription write FSystemDescription;
    /// COSEM attribute 3: InterfaceNumber. Wire type Int8.
    property InterfaceNumber: ShortInt read FInterfaceNumber write FInterfaceNumber;
    /// COSEM attribute 4: InterfaceTable. Zero-based native fields; AXDR schema a(s(9,9,6,6,6,6,6,6,6,6,6,6)). Managed arrays; no object ownership.
    property InterfaceTable: TArray<TValue> read FInterfaceTable write FInterfaceTable;
    /// COSEM attribute 5: NeighbourTableInformation. Zero-based native fields; AXDR schema a(s(9,22,17,18,6)). Managed arrays; no object ownership.
    property NeighbourTableInformation: TArray<TValue> read FNeighbourTableInformation write FNeighbourTableInformation;
    /// COSEM attribute 6: TransmissionInformation. Zero-based native fields; AXDR schema a(s(9,6,6,6)). Managed arrays; no object ownership.
    property TransmissionInformation: TArray<TValue> read FTransmissionInformation write FTransmissionInformation;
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

constructor TGXDLMSWiSunDiagnostic.Create;
begin
  Create('0.0.34.1.0.255', 0);
end;

constructor TGXDLMSWiSunDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSWiSunDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otWiSunDiagnostic, ln, sn);
  Version := 0;
  FInterfaceNumber := 1;
  FInterfaceTable := TGXCosemValue.DefaultValue('a(s(9,9,6,6,6,6,6,6,6,6,6,6))').AsType<TGXValueArray>();
  FNeighbourTableInformation := TGXCosemValue.DefaultValue('a(s(9,22,17,18,6))').AsType<TGXValueArray>();
  FTransmissionInformation := TGXCosemValue.DefaultValue('a(s(9,6,6,6))').AsType<TGXValueArray>();
end;

function TGXDLMSWiSunDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := '15';
    4: Result := 'a(s(9,9,6,6,6,6,6,6,6,6,6,6))';
    5: Result := 'a(s(9,22,17,18,6))';
    6: Result := 'a(s(9,6,6,6))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWiSunDiagnostic.GetAttributeCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSWiSunDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSWiSunDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtInt8;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWiSunDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSWiSunDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TBytes>(FSystemDescription);
    3: Result[2] := FInterfaceNumber;
    4: Result[3] := TValue.From<TGXValueArray>(FInterfaceTable);
    5: Result[4] := TValue.From<TGXValueArray>(FNeighbourTableInformation);
    6: Result[5] := TValue.From<TGXValueArray>(FTransmissionInformation);
    end;
  end;
end;

function TGXDLMSWiSunDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(FSystemDescription);
    3: Result := FInterfaceNumber;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FInterfaceTable)));
    end;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FNeighbourTableInformation)));
    end;
    6: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(6), TValue.From<TGXValueArray>(FTransmissionInformation)));
    end;
  end;
end;

procedure TGXDLMSWiSunDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FSystemDescription := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TBytes>();
    3: FInterfaceNumber := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<ShortInt>();
    4: FInterfaceTable := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FNeighbourTableInformation := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FTransmissionInformation := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSWiSunDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSWiSunDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSWiSunDiagnostic.Invoke(e: TValueEventArgs): TBytes;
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
    FSystemDescription := nil;
    FInterfaceNumber := 0;
    FInterfaceTable := nil;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
