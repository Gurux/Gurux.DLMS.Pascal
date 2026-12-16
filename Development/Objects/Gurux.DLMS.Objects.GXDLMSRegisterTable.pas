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

/// COSEM interface class 61: RegisterTable.
unit Gurux.DLMS.Objects.GXDLMSRegisterTable;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject, Gurux.DLMS.ErrorCode,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// RegisterTable attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSRegisterTable = class(TGXDLMSObject)
  private
    FTableCellValues: TArray<TValue>;
    FTableCellDefinition: TArray<TValue>;
    FScalerUnit: TArray<TValue>;
    procedure ValidateDefinition(const Fields: TArray<TValue>);
    function ValueSchema(Index: Integer): string;
  protected
    /// Reads a cell using Settings and Target without taking ownership.
    /// Returns a tagged snapshot; Error receives the access result.
    /// Override to integrate server read callbacks. No transport I/O is performed.
    function ReadCell(Settings: TGXDLMSSettings; Target: TGXDLMSObject;
      Index: Integer; var Error: TErrorCode): TValue; virtual;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: TableCellValues. Zero-based native fields; AXDR schema a(*). Managed arrays; no object ownership.
    property TableCellValues: TArray<TValue> read FTableCellValues write FTableCellValues;
    /// COSEM attribute 3: TableCellDefinition. Zero-based native fields; AXDR schema s(18,9,a(17),15). Managed arrays; no object ownership.
    property TableCellDefinition: TArray<TValue> read FTableCellDefinition write FTableCellDefinition;
    /// COSEM attribute 4: ScalerUnit. Zero-based native fields; AXDR schema s(15,22). Managed arrays; no object ownership.
    property ScalerUnit: TArray<TValue> read FScalerUnit write FScalerUnit;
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
    /// Builds COSEM action 2 (Capture); caller transmits returned frames.
    function Capture(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.AccessMode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSRegisterTable.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSRegisterTable.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSRegisterTable.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otRegisterTable, ln, sn);
  Version := 0;

  FTableCellValues := TGXCosemValue.DefaultValue('a(*)').AsType<TGXValueArray>();
  FTableCellDefinition := TArray<TValue>.Create(TValue.From<Word>(3),
    TValue.From<TBytes>(TBytes.Create(0, 0, 0, 0, 255, 255)),
    TValue.From<TGXValueArray>(nil), TValue.From<ShortInt>(2));
  FScalerUnit := TGXCosemValue.DefaultValue('s(15,22)').AsType<TGXValueArray>();
end;

procedure TGXDLMSRegisterTable.ValidateDefinition(const Fields: TArray<TValue>);
var
  Name: TBytes;
begin
  if Length(Fields) <> 4 then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Name := Fields[1].AsType<TBytes>();
  if (Length(Name) <> 6) or (Name[4] <> 255) or
    (Fields[0].AsType<Word>() = 0) or (Fields[3].AsType<ShortInt>() < 0) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
end;

function TGXDLMSRegisterTable.ReadCell(Settings: TGXDLMSSettings;
  Target: TGXDLMSObject; Index: Integer; var Error: TErrorCode): TValue;
var
  Arg: TValueEventArgs;
  Value: TValue;
  DataType: TDataType;
begin
  Result := TValue.Empty;
  if (Index < 1) or (Index > Target.GetAttributeCount) or
    not (Target.GetAccess(Index) in [TAccessMode.Read, TAccessMode.ReadWrite,
      TAccessMode.AuthenticatedRead, TAccessMode.AuthenticatedReadWrite]) then
  begin
    Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  Arg := TValueEventArgs.Create(Settings, Target, Index, 0, TValue.Empty);
  try
    Value := Target.GetValue(Arg);
    Error := Arg.Error;
    if Error <> TErrorCode.ecOk then Exit;
    DataType := Target.GetDataType(Index);
    if (Value.IsType<TBytes>()) and (Arg.ByteArray or
      (DataType in [TDataType.dtArray, TDataType.dtStructure, TDataType.dtCompactArray])) then
      Result := TGXCosemValue.Decode(Value.AsType<TBytes>())
    else
      Result := TGXCosemValue.Decode(TGXCosemValue.Encode(IntToStr(Integer(DataType)), Value));
  finally
    Arg.Free;
  end;
end;

function TGXDLMSRegisterTable.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 'a(*)';
    3: Result := 's(18,9,a(17),15)';
    4: Result := 's(15,22)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSRegisterTable.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSRegisterTable.GetMethodCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSRegisterTable.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    3: Result := TDataType.dtStructure;
    4: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSRegisterTable.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSRegisterTable.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FTableCellValues);
    3: Result[2] := TValue.From<TGXValueArray>(FTableCellDefinition);
    4: Result[3] := TValue.From<TGXValueArray>(FScalerUnit);
    end;
  end;
end;

function TGXDLMSRegisterTable.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FTableCellValues)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FTableCellDefinition)));
    end;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FScalerUnit)));
    end;
  end;
end;

procedure TGXDLMSRegisterTable.SetValue(e: TValueEventArgs);
var
  Definition: TArray<TValue>;
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FTableCellValues := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: begin
      Definition := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
      ValidateDefinition(Definition);
      FTableCellDefinition := Definition;
    end;
    4: FScalerUnit := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSRegisterTable.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSRegisterTable.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSRegisterTable.Capture(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 2, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSRegisterTable.Invoke(e: TValueEventArgs): TBytes;
var
  Values, Groups, Attributes: TArray<TValue>;
  Name: TBytes;
  ClassId: TObjectType;
  ReadError: TErrorCode;
  Index, Pos, AttributeIndex: Integer;
  Target: TGXDLMSObject;
begin
  Result := nil;
  if e.Index = 1 then
  begin
    FTableCellValues := nil;
    Exit;
  end;
  if e.Index <> 2 then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  if e.Settings = nil then
  begin
    e.Error := TErrorCode.ecUnavailableObject;
    Exit;
  end;
  try
    ValidateDefinition(FTableCellDefinition);
    ClassId := TObjectType(FTableCellDefinition[0].AsType<Word>());
    Name := Copy(FTableCellDefinition[1].AsType<TBytes>());
    Groups := FTableCellDefinition[2].AsType<TGXValueArray>();
    AttributeIndex := FTableCellDefinition[3].AsType<ShortInt>();
    SetLength(Values, Length(Groups));
    for Index := 0 to Length(Groups) - 1 do
    begin
      Name[4] := Groups[Index].AsType<Byte>();
      Target := e.Settings.Objects.FindByLN(ClassId, TGXCommon.ToLogicalName(TValue.From<TBytes>(Name)));
      if (Target = nil) or (Target = Self) then
      begin
        e.Error := TErrorCode.ecUndefinedObject;
        Exit;
      end;
      if AttributeIndex = 0 then
      begin
        SetLength(Attributes, Target.GetAttributeCount);
        for Pos := 1 to Target.GetAttributeCount do
        begin
          Attributes[Pos - 1] := ReadCell(e.Settings, Target, Pos, ReadError);
          e.Error := ReadError;
          if e.Error <> TErrorCode.ecOk then Exit;
        end;
        Values[Index] := TGXCosemValue.Typed(TDataType.dtStructure,
          TValue.From<TGXValueArray>(Attributes));
      end
      else
      begin
        Values[Index] := ReadCell(e.Settings, Target, AttributeIndex, ReadError);
        e.Error := ReadError;
          if e.Error <> TErrorCode.ecOk then Exit;
      end;
    end;
    FTableCellValues := Values;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
