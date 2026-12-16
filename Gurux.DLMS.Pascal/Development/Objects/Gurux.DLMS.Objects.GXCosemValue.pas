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

/// Native COSEM values and schema-directed AXDR serialization.
unit Gurux.DLMS.Objects.GXCosemValue;

interface

uses SysUtils, Rtti, GXByteBuffer, Gurux.DLMS.DataType,
  Gurux.DLMS.Compatibility;

type
  /// Explicit tag for a CHOICE value whose type cannot be inferred from TValue.
  /// Managed values are reference counted; object values remain caller owned.
  TGXCosemTypedValue = record
    /// AXDR tag, including array versus structure and unsigned versus enum.
    DataType: TDataType;
    /// Native scalar or zero-based TArray<TValue> for a container.
    Value: TValue;
  end;

  /// Encodes nested values without conflating the existing TGXArray and
  /// TGXStructure aliases. Stateless; callers synchronize shared mutable values.
  TGXCosemValue = class
  private
    class function SchemaEnd(const Schema: string; Position: Integer): Integer; static;
    class function Process(Buffer: TGXByteBuffer; const Schema: string;
      var Position: Integer; const Value: TValue; Defaults: Boolean): TValue; static;
    class procedure WriteDynamic(Buffer: TGXByteBuffer; const Value: TValue;
      Depth: Integer); static;
    class function ReadValue(Buffer: TGXByteBuffer; Depth: Integer): TValue; static;
  public
    /// Wraps a CHOICE with its explicit AXDR tag. Does not take object ownership.
    class function Typed(DataType: TDataType; const Value: TValue): TValue; static;
    /// Infers a scalar tag; use Typed for enums and dynamic nested containers.
    class function DataTypeOf(const Value: TValue): TDataType; static;
    /// Returns zero/empty defaults, including correctly sized structures.
    /// Schema grammar: numeric AXDR tag, a(element), s(field,...), or * (CHOICE).
    class function DefaultValue(const Schema: string): TValue; static;
    /// Validates shape and scalar ranges and returns native values with fixed
    /// width types. Container arrays are copied. Raises EArgumentException or
    /// ERangeError on invalid input; does not change the supplied value.
    class function Normalize(const Schema: string; const Value: TValue): TValue; static;
    /// Returns caller-owned AXDR bytes, including the outer tag. Containers use
    /// zero-based TArray<TValue>; date/time leaves also accept fixed-size bytes.
    /// Numeric multibyte values use network byte order through TGXCommon.
    class function Encode(const Schema: string; const Value: TValue): TBytes; static;
    /// Decodes one complete AXDR value, retaining tags in Typed wrappers.
    /// Rejects truncated input, trailing bytes and nesting deeper than 32.
    /// Date/time values remain fixed-size bytes, so no owned objects are created.
    class function Decode(const Bytes: TBytes): TValue; static;
    /// Removes Typed wrappers recursively for existing SetValue implementations.
    /// Returns copied container arrays; does not allocate or own object leaves.
    class function Native(const Value: TValue): TValue; static;
    /// Compares scalar keys, including octet strings by content.
    class function SameKey(const Left, Right: TValue): Boolean; static;
    /// Returns rows whose first field matches Key; copies the outer array.
    class function SelectRows(const Rows: TArray<TValue>; const Key: TValue): TArray<TValue>; static;
    /// Removes matching rows. With Append, replaces them with Row at the end.
    /// Row and Rows are native structures; managed arrays remain reference counted.
    class procedure UpdateRows(var Rows: TArray<TValue>; const Key, Row: TValue;
      Append: Boolean); static;
  end;

implementation

uses GXCommon, GXDataInfo;

resourcestring
  SCosemInvalidSchema = 'Invalid COSEM value schema.';
  SCosemInvalidStructure = 'Invalid COSEM structure or array.';
  SCosemValueOutOfRange = 'COSEM value is outside the permitted range.';
  SCosemInvalidDateTime = 'Invalid COSEM date or time length.';
  SCosemExplicitTypeRequired = 'An explicit COSEM type is required for this value.';

class function TGXCosemValue.Typed(DataType: TDataType; const Value: TValue): TValue;
var
  Item: TGXCosemTypedValue;
begin
  Item.DataType := DataType;
  Item.Value := Value;
  Result := TValue.From<TGXCosemTypedValue>(Item);
end;

class function TGXCosemValue.SameKey(const Left, Right: TValue): Boolean;
var
  A, B: TBytes;
  Index: Integer;
begin
  if (Left.IsType<TBytes>()) and (Right.IsType<TBytes>()) then
  begin
    A := Left.AsType<TBytes>();
    B := Right.AsType<TBytes>();
    Result := Length(A) = Length(B);
    if Result then
    begin
      for Index := 0 to Length(A) - 1 do
      begin
        if A[Index] <> B[Index] then
        begin
          Result := False;
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    Result := Left.AsInt64 = Right.AsInt64;
  end;
end;

class function TGXCosemValue.SelectRows(const Rows: TArray<TValue>;
  const Key: TValue): TArray<TValue>;
var
  Index, Count: Integer;
  Fields: TArray<TValue>;
begin
  SetLength(Result, Length(Rows));
  Count := 0;
  for Index := 0 to Length(Rows) - 1 do
  begin
    Fields := Rows[Index].AsType<TGXValueArray>();
    if (Length(Fields) > 0) and SameKey(Fields[0], Key) then
    begin
      Result[Count] := Rows[Index];
      Inc(Count);
    end;
  end;
  SetLength(Result, Count);
end;

class procedure TGXCosemValue.UpdateRows(var Rows: TArray<TValue>;
  const Key, Row: TValue; Append: Boolean);
var
  Index, Count: Integer;
  Fields, Items: TArray<TValue>;
begin
  SetLength(Items, Length(Rows) + Ord(Append));
  Count := 0;
  for Index := 0 to Length(Rows) - 1 do
  begin
    Fields := Rows[Index].AsType<TGXValueArray>();
    if (Length(Fields) = 0) or not SameKey(Fields[0], Key) then
    begin
      Items[Count] := Rows[Index];
      Inc(Count);
    end;
  end;
  if Append then
  begin
    Items[Count] := Row;
    Inc(Count);
  end;
  SetLength(Items, Count);
  Rows := Items;
end;

class function TGXCosemValue.DataTypeOf(const Value: TValue): TDataType;
begin
  if (Value.IsType<TGXCosemTypedValue>()) then
  begin
    Result := Value.AsType<TGXCosemTypedValue>().DataType;
  end
  else if Value.IsEmpty then
  begin
    Result := TDataType.dtNone;
  end
  else
  begin
    Result := TGXCommon.GetDLMSDataType(Value);
  end;
end;

class function TGXCosemValue.SchemaEnd(const Schema: string; Position: Integer): Integer;
var
  Depth: Integer;
begin
  Depth := 0;
  while Position <= Length(Schema) do
  begin
    case Schema[Position] of
      '(': Inc(Depth);
      ')':
        begin
          if Depth = 0 then
          begin
            Break;
          end;
          Dec(Depth);
        end;
      ',':
        begin
          if Depth = 0 then
          begin
            Break;
          end;
        end;
    end;
    Inc(Position);
  end;
  Result := Position;
end;

class procedure TGXCosemValue.WriteDynamic(Buffer: TGXByteBuffer;
  const Value: TValue; Depth: Integer);
var
  Item: TGXCosemTypedValue;
  Index: Integer;
begin
  if Depth > 32 then
  begin
    raise EArgumentException.Create(SCosemInvalidStructure);
  end;
  if (Value.IsType<TGXCosemTypedValue>()) then
  begin
    Item := Value.AsType<TGXCosemTypedValue>();
    if Item.DataType in [TDataType.dtArray, TDataType.dtStructure] then
    begin
      if not Item.Value.IsArray then
      begin
        raise EArgumentException.Create(SCosemInvalidStructure);
      end;
      Buffer.SetUInt8(Integer(Item.DataType));
      TGXCommon.SetObjectCount(Item.Value.GetArrayLength, Buffer);
      for Index := 0 to Item.Value.GetArrayLength - 1 do
      begin
        WriteDynamic(Buffer, Item.Value.GetArrayElement(Index).AsType<TValue>(), Depth + 1);
      end;
    end
    else
    begin
      Buffer.SetArray(Encode(IntToStr(Integer(Item.DataType)), Item.Value));
    end;
  end
  else if Value.IsArray and not (Value.IsType<TBytes>()) then
  begin
    // Both legacy array aliases have identical RTTI. A CHOICE must be tagged.
    raise EArgumentException.Create(SCosemExplicitTypeRequired);
  end
  else
  begin
    Buffer.SetArray(Encode(IntToStr(Integer(DataTypeOf(Value))), Value));
  end;
end;

class function TGXCosemValue.Process(Buffer: TGXByteBuffer; const Schema: string;
  var Position: Integer; const Value: TValue; Defaults: Boolean): TValue;
var
  Start, ChildStart, ChildEnd, Index, Count, Expected, Tag, Size: Integer;
  Container: Char;
  Items: TArray<TValue>;
  Item: TValue;
  Bytes: TBytes;
  Number: Int64;
  Bits64: UInt64;
  Text: string;
  Tagged: TGXCosemTypedValue;
begin
  if Position > Length(Schema) then
  begin
    raise EArgumentException.Create(SCosemInvalidSchema);
  end;
  Container := Schema[Position];
  if (Container <> '*') and (Value.IsType<TGXCosemTypedValue>()) then
  begin
    Tagged := Value.AsType<TGXCosemTypedValue>();
    Result := Process(Buffer, Schema, Position, Tagged.Value, Defaults);
    Exit;
  end;
  if Container = '*' then
  begin
    Inc(Position);
    Result := Value;
    if Buffer <> nil then
    begin
      WriteDynamic(Buffer, Value, 0);
    end;
    Exit;
  end;
  if (Container = 'a') or (Container = 's') then
  begin
    Inc(Position);
    if (Position > Length(Schema)) or (Schema[Position] <> '(') then
    begin
      raise EArgumentException.Create(SCosemInvalidSchema);
    end;
    Inc(Position);
    ChildStart := Position;
    ChildEnd := SchemaEnd(Schema, ChildStart);
    if Container = 'a' then
    begin
      Expected := -1;
      if (ChildEnd > Length(Schema)) or (Schema[ChildEnd] <> ')') then
      begin
        raise EArgumentException.Create(SCosemInvalidSchema);
      end;
    end
    else
    begin
      Expected := 1;
      while (ChildEnd <= Length(Schema)) and (Schema[ChildEnd] = ',') do
      begin
        Inc(Expected);
        ChildEnd := SchemaEnd(Schema, ChildEnd + 1);
      end;
      if (ChildEnd > Length(Schema)) or (Schema[ChildEnd] <> ')') then
      begin
        raise EArgumentException.Create(SCosemInvalidSchema);
      end;
    end;
    Count := 0;
    if Defaults then
    begin
      if Expected > 0 then
      begin
        Count := Expected;
      end;
    end
    else if not Value.IsEmpty then
    begin
      if not Value.IsArray then
      begin
        raise EArgumentException.Create(SCosemInvalidStructure);
      end;
      Count := Value.GetArrayLength;
    end;
    if not Defaults and (Expected >= 0) and (Count <> Expected) then
    begin
      raise EArgumentException.Create(SCosemInvalidStructure);
    end;
    if Buffer = nil then
      SetLength(Items, Count);
    if Buffer <> nil then
    begin
      if Container = 'a' then
      begin
        Buffer.SetUInt8(Integer(TDataType.dtArray));
      end
      else
      begin
        Buffer.SetUInt8(Integer(TDataType.dtStructure));
      end;
      TGXCommon.SetObjectCount(Count, Buffer);
    end;
    for Index := 0 to Count - 1 do
    begin
      if Defaults then
      begin
        Item := TValue.Empty;
      end
      else
      begin
        Item := Value.GetArrayElement(Index).AsType<TValue>();
      end;
      if Container = 'a' then
      begin
        Position := ChildStart;
      end;
      if Buffer = nil then
        Items[Index] := Process(nil, Schema, Position, Item, Defaults)
      else
        Process(Buffer, Schema, Position, Item, Defaults);
      if (Container = 's') and (Index + 1 < Count) then
      begin
        Inc(Position);
      end;
    end;
    Position := ChildEnd + 1;
    if Buffer = nil then
      Result := TValue.From<TGXValueArray>(Items)
    else
      Result := Value;
    Exit;
  end;
  Start := Position;
  while (Position <= Length(Schema)) and CharInSet(Schema[Position], ['0'..'9']) do
  begin
    Inc(Position);
  end;
  if Start = Position then
  begin
    raise EArgumentException.Create(SCosemInvalidSchema);
  end;
  Tag := StrToInt(Copy(Schema, Start, Position - Start));
  Result := Value;
  if Tag in [5, 6, 13, 15, 16, 17, 18, 20, 22] then
  begin
    Number := 0;
    if not Defaults then
    begin
      Number := Value.AsInt64;
    end;
    case Tag of
      6: if (Number < 0) or (Number > Int64(High(UInt32))) then
        raise ERangeError.Create(SCosemValueOutOfRange);
      13, 15: if (Number < Low(ShortInt)) or (Number > High(ShortInt)) then
        raise ERangeError.Create(SCosemValueOutOfRange);
      16: if (Number < Low(SmallInt)) or (Number > High(SmallInt)) then
        raise ERangeError.Create(SCosemValueOutOfRange);
      17, 22: if (Number < 0) or (Number > High(Byte)) then
        raise ERangeError.Create(SCosemValueOutOfRange);
      18: if (Number < 0) or (Number > High(Word)) then
        raise ERangeError.Create(SCosemValueOutOfRange);
      5: if (Number < Low(Int32)) or (Number > High(Int32)) then
        raise ERangeError.Create(SCosemValueOutOfRange);
    end;
    case Tag of
      5: Result := TValue.From<Int32>(Int32(Number));
      6: Result := TValue.From<UInt32>(UInt32(Number));
      13, 15: Result := TValue.From<ShortInt>(ShortInt(Number));
      16: Result := TValue.From<SmallInt>(SmallInt(Number));
      17, 22: Result := TValue.From<Byte>(Byte(Number));
      18: Result := TValue.From<Word>(Word(Number));
      20: Result := TValue.From<Int64>(Number);
    end;
  end
  else if Tag = 21 then
  begin
    if Defaults then
    begin
      Result := TValue.From<UInt64>(0);
    end
    else
    begin
      if not (Value.IsType<UInt64>()) and (Value.AsInt64 < 0) then
      begin
        raise ERangeError.Create(SCosemValueOutOfRange);
      end;
      Result := TValue.From<UInt64>(Value.AsType<UInt64>());
    end;
  end
  else if Defaults then
  begin
    case Tag of
      0: Result := TValue.Empty;
      3: Result := False;
      4, 10, 12: Result := '';
      9: Result := TValue.From<TBytes>(nil);
      23: Result := TValue.From<Single>(0);
      24: Result := TValue.From<Double>(0);
      25, 26, 27:
        begin
          Size := 12;
          if Tag = 26 then Size := 5;
          if Tag = 27 then Size := 4;
          SetLength(Bytes, Size);
          FillChar(Bytes[0], Size, $FF);
          Result := TValue.From<TBytes>(Bytes);
        end;
      else raise EArgumentException.Create(SCosemInvalidSchema);
    end;
  end;
  if not Defaults then
  begin
    case Tag of
      3: Result := TValue.From<Boolean>(Value.AsType<Boolean>());
      4:
        begin
          Text := Value.AsString;
          for Index := 1 to Length(Text) do
            if not CharInSet(Text[Index], ['0', '1']) then
              raise EArgumentException.Create(SCosemValueOutOfRange);
          Result := Text;
        end;
      9: if Value.IsEmpty then
        Result := TValue.From<TBytes>(nil)
      else if (Value.IsType<TBytes>()) then
        Result := TValue.From<TBytes>(Copy(Value.AsType<TBytes>()));
      10, 12: Result := TValue.From<UnicodeString>(Value.AsType<UnicodeString>());
      23: Result := TValue.From<Single>(Value.AsType<Single>());
      24: Result := TValue.From<Double>(Value.AsType<Double>());
    end;
  end;
  if (Tag in [25, 26, 27]) and (Result.IsType<TBytes>()) then
  begin
    Bytes := Result.AsType<TBytes>();
    Size := 12;
    if Tag = 26 then Size := 5;
    if Tag = 27 then Size := 4;
    if Length(Bytes) <> Size then
      raise EArgumentException.Create(SCosemInvalidDateTime);
  end;
  if Buffer <> nil then
  begin
    if (Tag in [25, 26, 27]) and (Result.IsType<TBytes>()) then
    begin
      Bytes := Result.AsType<TBytes>();
      Size := 12;
      if Tag = 26 then Size := 5;
      if Tag = 27 then Size := 4;
      if Length(Bytes) <> Size then
      begin
        raise EArgumentException.Create(SCosemInvalidDateTime);
      end;
      Buffer.SetUInt8(Tag);
      Buffer.SetArray(Bytes);
    end
    else if Tag in [5, 15, 16, 20, 23, 24] then
    begin
      Buffer.SetUInt8(Tag);
      case Tag of
        15: Buffer.SetUInt8(Result.AsInt64 and $FF);
        16: Buffer.SetUInt16(Result.AsInt64 and $FFFF);
        5: Buffer.SetUInt32(UInt32(Result.AsInt64 and $FFFFFFFF));
        20:
          begin
            Number := Result.AsInt64;
            Move(Number, Bits64, SizeOf(Bits64));
            Buffer.SetUInt64(Bits64);
          end;
        23: Buffer.SetFloat(Result.AsType<Single>());
        24: Buffer.SetDouble(Result.AsType<Double>());
      end;
    end
    else
    begin
      TGXCommon.SetData(Buffer, TDataType(Tag), Result);
    end;
  end;
end;

class function TGXCosemValue.DefaultValue(const Schema: string): TValue;
var
  Position: Integer;
begin
  Position := 1;
  Result := Process(nil, Schema, Position, TValue.Empty, True);
  if Position <= Length(Schema) then
    raise EArgumentException.Create(SCosemInvalidSchema);
end;

class function TGXCosemValue.Normalize(const Schema: string; const Value: TValue): TValue;
var
  Position: Integer;
begin
  Position := 1;
  Result := Process(nil, Schema, Position, Value, False);
  if Position <= Length(Schema) then
    raise EArgumentException.Create(SCosemInvalidSchema);
end;

class function TGXCosemValue.Encode(const Schema: string; const Value: TValue): TBytes;
var
  Position: Integer;
  Buffer: TGXByteBuffer;
begin
  Buffer := TGXByteBuffer.Create;
  try
    Position := 1;
    Process(Buffer, Schema, Position, Value, False);
    if Position <= Length(Schema) then
      raise EArgumentException.Create(SCosemInvalidSchema);
    Result := Buffer.ToArray;
  finally
    Buffer.Free;
  end;
end;

class function TGXCosemValue.ReadValue(Buffer: TGXByteBuffer; Depth: Integer): TValue;
var
  Tag: TDataType;
  Index, Count: Integer;
  Items: TArray<TValue>;
  Bytes: TBytes;
  Native: TValue;
  Info: TGXDataInfo;
begin
  if (Depth > 32) or (Buffer.Position >= Buffer.Size) then
    raise EArgumentException.Create(SCosemInvalidStructure);
  Tag := TDataType(Buffer.GetUInt8);
  if Tag in [TDataType.dtArray, TDataType.dtStructure] then
  begin
    Count := TGXCommon.GetObjectCount(Buffer);
    // Every child consumes at least a type octet.
    if (Count < 0) or (Count > Buffer.Size - Buffer.Position) then
      raise EArgumentException.Create(SCosemInvalidStructure);
    SetLength(Items, Count);
    for Index := 0 to Count - 1 do
      Items[Index] := ReadValue(Buffer, Depth + 1);
    Native := TValue.From<TGXValueArray>(Items);
  end
  else if Tag in [TDataType.dtDateTime, TDataType.dtDate, TDataType.dtTime] then
  begin
    Count := 12;
    if Tag = TDataType.dtDate then Count := 5;
    if Tag = TDataType.dtTime then Count := 4;
    if Count > Buffer.Size - Buffer.Position then
      raise EArgumentException.Create(SCosemInvalidDateTime);
    SetLength(Bytes, Count);
    for Index := 0 to Count - 1 do
      Bytes[Index] := Buffer.GetUInt8;
    Native := TValue.From<TBytes>(Bytes);
  end
  else
  begin
    Buffer.Position := Buffer.Position - 1;
    Info := TGXDataInfo.Create;
    try
      Native := TGXCommon.GetData(Buffer, Info);
      if not Info.Complete then
        raise EArgumentException.Create(SCosemInvalidStructure);
    finally
      Info.Free;
    end;
  end;
  Result := Typed(Tag, Native);
end;

class function TGXCosemValue.Decode(const Bytes: TBytes): TValue;
var
  Buffer: TGXByteBuffer;
begin
  Buffer := TGXByteBuffer.Create(Bytes);
  try
    Result := ReadValue(Buffer, 0);
    if Buffer.Position <> Buffer.Size then
      raise EArgumentException.Create(SCosemInvalidStructure);
  finally
    Buffer.Free;
  end;
end;

class function TGXCosemValue.Native(const Value: TValue): TValue;
var
  Item: TGXCosemTypedValue;
  Items: TArray<TValue>;
  Index: Integer;
begin
  if (Value.IsType<TGXCosemTypedValue>()) then
  begin
    Item := Value.AsType<TGXCosemTypedValue>();
    Result := Native(Item.Value);
  end
  else if Value.IsArray and not (Value.IsType<TBytes>()) then
  begin
    SetLength(Items, Value.GetArrayLength);
    for Index := 0 to Length(Items) - 1 do
      Items[Index] := Native(Value.GetArrayElement(Index).AsType<TValue>());
    Result := TValue.From<TGXValueArray>(Items);
  end
  else
    Result := Value;
end;

end.
