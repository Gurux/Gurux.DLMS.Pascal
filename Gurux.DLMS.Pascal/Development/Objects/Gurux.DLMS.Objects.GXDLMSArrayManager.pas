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

/// COSEM interface class 123: ArrayManager.
unit Gurux.DLMS.Objects.GXDLMSArrayManager;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// ArrayManager attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSArrayManager = class(TGXDLMSObject)
  private
    FElements: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: Elements. Zero-based native fields; AXDR schema a(s(17,s(18,9,15))). Managed arrays; no object ownership.
    property Elements: TArray<TValue> read FElements write FElements;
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

uses Gurux.DLMS.ErrorCode, GXByteBuffer,
  Gurux.DLMS.Objects.GXDLMSProfileGeneric;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSArrayManager.Create;
begin
  Create('0.0.18.0.0.255', 0);
end;

constructor TGXDLMSArrayManager.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSArrayManager.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otArrayManager, ln, sn);
  Version := 0;

  FElements := TGXCosemValue.DefaultValue('a(s(17,s(18,9,15)))').AsType<TGXValueArray>();
end;

function TGXDLMSArrayManager.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 'a(s(17,s(18,9,15)))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSArrayManager.GetAttributeCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSArrayManager.GetMethodCount: Integer;
begin
  Result := 5;
end;

function TGXDLMSArrayManager.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSArrayManager.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSArrayManager.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FElements);
    end;
  end;
end;

function TGXDLMSArrayManager.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FElements)));
    end;
  end;
end;

procedure TGXDLMSArrayManager.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FElements := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSArrayManager.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSArrayManager.Invoke(e: TValueEventArgs): TBytes;
var
  Args, Range, Fields, Reference, Rows, Items: TArray<TValue>;
  Target: TGXDLMSObject;
  Arg: TValueEventArgs;
  Encoded, Key: TValue;
  Tagged: TGXCosemTypedValue;
  Id, AttributeIndex, Index, First, Last, Count: Integer;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Settings = nil then
    begin
      e.Error := TErrorCode.ecUnavailableObject;
      Exit;
    end;
    if e.Index = 1 then
      Key := TGXCosemValue.Normalize('17', e.Parameters)
    else
    begin
      if e.Index in [2, 5] then
        Args := TGXCosemValue.Normalize('s(17,s(18,18))', e.Parameters).AsType<TGXValueArray>()
      else
        Args := TGXCosemValue.Normalize('s(17,s(18,*))', e.Parameters).AsType<TGXValueArray>();
      Key := Args[0];
      Range := Args[1].AsType<TGXValueArray>();
    end;
    Id := Key.AsType<Byte>();
    Target := nil;
    AttributeIndex := 0;
    for Index := 0 to Length(FElements) - 1 do
    begin
      Fields := FElements[Index].AsType<TGXValueArray>();
      if Fields[0].AsType<Byte>() = Id then
      begin
        Reference := Fields[1].AsType<TGXValueArray>();
        Target := e.Settings.Objects.FindByLN(TObjectType(Reference[0].AsType<Word>()),
          TGXCommon.ToLogicalName(Reference[1]));
        AttributeIndex := Reference[2].AsType<ShortInt>();
        Break;
      end;
    end;
    if (Target = nil) or (Target = Self) or (AttributeIndex < 1) then
    begin
      e.Error := TErrorCode.ecReadWriteDenied;
      Exit;
    end;
    if (e.Index = 1) and (Target is TGXDLMSProfileGeneric) and (AttributeIndex = 2) then
    begin
      e.ByteArray := True;
      Result := TGXCosemValue.Encode('6', TValue.From<UInt32>(TGXDLMSProfileGeneric(Target).EntriesInUse));
      Exit;
    end;
    if (AttributeIndex > Target.GetAttributeCount) or
      (Target.GetDataType(AttributeIndex) <> TDataType.dtArray) then
    begin
      e.Error := TErrorCode.ecReadWriteDenied;
      Exit;
    end;
    Arg := TValueEventArgs.Create(e.Settings, Target, AttributeIndex, 0, TValue.Empty);
    try
      Encoded := Target.GetValue(Arg);
      if Arg.Error <> TErrorCode.ecOk then
      begin
        e.Error := Arg.Error;
        Exit;
      end;
      if (Encoded.IsType<TBytes>()) then
      begin
        Tagged := TGXCosemValue.Decode(Encoded.AsType<TBytes>()).AsType<TGXCosemTypedValue>();
        if Tagged.DataType <> TDataType.dtArray then
          raise EArgumentException.Create(SInvalidAttributeIndex);
        Rows := Tagged.Value.AsType<TGXValueArray>();
      end
      else
        Rows := Encoded.AsType<TGXValueArray>();
      Count := Length(Rows);
      e.ByteArray := True;
      if e.Index = 1 then
      begin
        if Count <= High(Byte) then
          Result := TGXCosemValue.Encode('17', Count)
        else if Count <= High(Word) then
          Result := TGXCosemValue.Encode('18', Count)
        else
          Result := TGXCosemValue.Encode('6', Count);
        Exit;
      end;
      First := Range[0].AsType<Word>();
      if e.Index in [2, 5] then
      begin
        Last := Range[1].AsType<Word>();
        if (First < 1) or (First > Last) or (First > Count) then
        begin
          e.Error := TErrorCode.ecReadWriteDenied;
          Exit;
        end;
        if Last > Count then Last := Count;
        if e.Index = 2 then
        begin
          Items := Copy(Rows, First - 1, Last - First + 1);
          Result := TGXCosemValue.Encode('a(*)', TValue.From<TGXValueArray>(Items));
          Exit;
        end;
        SetLength(Items, Count - (Last - First + 1));
        for Index := 0 to First - 2 do Items[Index] := Rows[Index];
        for Index := Last to Count - 1 do Items[Index - (Last - First + 1)] := Rows[Index];
      end
      else if e.Index = 3 then
      begin
        if First > Count then First := Count;
        SetLength(Items, Count + 1);
        for Index := 0 to First - 1 do Items[Index] := Rows[Index];
        Items[First] := Range[1];
        for Index := First to Count - 1 do Items[Index + 1] := Rows[Index];
      end
      else
      begin
        if (First < 1) or (First > Count) then
        begin
          e.Error := TErrorCode.ecReadWriteDenied;
          Exit;
        end;
        Items := Copy(Rows);
        Items[First - 1] := Range[1];
      end;
      Arg.Value := TGXCosemValue.Native(TValue.From<TGXValueArray>(Items));
      Target.SetValue(Arg);
      e.Error := Arg.Error;
    finally
      Arg.Free;
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
