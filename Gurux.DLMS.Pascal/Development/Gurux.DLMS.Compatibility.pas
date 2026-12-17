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

/// Delphi/FPC value compatibility with ownership of managed record fields.
unit Gurux.DLMS.Compatibility;

interface

uses SysUtils, TypInfo, Rtti;

{$IFDEF FPC}
type
  /// Millisecond precision for server scheduling on Free Pascal.
  TTimeSpan = record
  private
    FMilliseconds: Int64;
  public
    class function FromMilliseconds(Value: Int64): TTimeSpan; static;
    class function Zero: TTimeSpan; static;
    property TotalMilliseconds: Int64 read FMilliseconds;
  end;

  /// Owns the typed storage of a managed record or fixed array. Reference counted.
  IGXValueStorage = interface
    ['{7A70F5B1-5724-4B79-9870-CB463B9DDA26}']
    /// Returns storage owned by this interface until its last reference is released.
    function GetBuffer: Pointer;
  end;

  /// Delphi-compatible value container. The FPC RTL handles scalar conversions;
  /// extra ownership keeps managed fields in boxed records and arrays alive.
  /// Copies share storage. Objects stored as class references remain caller owned.
  TValue = record
  private
    FNative: Rtti.TValue;
    FStorage: IGXValueStorage;
    function GetTypeInfo: PTypeInfo;
    function GetKind: TTypeKind;
    function GetIsEmpty: Boolean;
    function GetDataSize: SizeInt;
  public
    /// Returns an empty value with no allocated storage.
    class function Empty: TValue; static;
    /// Copies the value at Buffer using its RTTI. Buffer can be nil for nil values.
    class procedure Make(Buffer: Pointer; ATypeInfo: PTypeInfo; out Value: TValue); static;
    /// Boxes T while retaining all managed fields; does not take class ownership.
    class function From<T>(constref Value: T): TValue; static;
    /// Boxes an ordinal with the requested RTTI.
    class function FromOrdinal(ATypeInfo: PTypeInfo; Value: Int64): TValue; static;
    /// Performs a checked conversion, raising EInvalidCast or ERangeError.
    function Cast(ATypeInfo: PTypeInfo): TValue;
    /// Returns T with checked conversions and correct managed-field ownership.
    function AsType<T>: T;
    /// Tests exact RTTI identity.
    function IsType(ATypeInfo: PTypeInfo): Boolean; overload;
    /// Tests exact RTTI identity of T.
    function IsType<T>: Boolean; overload;
    /// Native value operation delegated to the FPC RTL.
    function IsArray: Boolean;
    /// Native value operation delegated to the FPC RTL.
    function IsObject: Boolean;
    /// Native value operation delegated to the FPC RTL.
    function IsOrdinal: Boolean;
    /// Native value operation delegated to the FPC RTL.
    function AsString: string;
    /// Native value operation delegated to the FPC RTL.
    function AsUnicodeString: UnicodeString;
    /// Native value operation delegated to the FPC RTL.
    function AsAnsiString: AnsiString;
    /// Native value operation delegated to the FPC RTL.
    function AsExtended: Extended;
    /// Native value operation delegated to the FPC RTL.
    function AsBoolean: Boolean;
    /// Native value operation delegated to the FPC RTL.
    function AsCurrency: Currency;
    /// Native value operation delegated to the FPC RTL.
    function AsInteger: Integer;
    /// Native value operation delegated to the FPC RTL.
    function AsInt64: Int64;
    /// Native value operation delegated to the FPC RTL.
    function AsUInt64: UInt64;
    /// Native value operation delegated to the FPC RTL.
    function AsObject: TObject;
    /// Native value operation delegated to the FPC RTL.
    function AsClass: TClass;
    /// Native value operation delegated to the FPC RTL.
    function AsInterface: IInterface;
    /// Native value operation delegated to the FPC RTL.
    function ToString: string;
    /// Native value operation delegated to the FPC RTL.
    function GetArrayLength: SizeInt;
    /// Native value operation delegated to the FPC RTL.
    function GetReferenceToRawData: Pointer;
    /// Returns a copied boxed array element, retaining its managed fields.
    function GetArrayElement(Index: SizeInt): TValue;
    /// Assigns a native or boxed element after checking the index and type.
    procedure SetArrayElement(Index: SizeInt; const Value: TValue);
    /// Copies raw bytes and increments managed references in destination storage.
    procedure ExtractRawData(Buffer: Pointer);
    /// Describes the stored value without transferring its ownership.
    property TypeInfo: PTypeInfo read GetTypeInfo;
    /// Describes the stored native kind.
    property Kind: TTypeKind read GetKind;
    /// True when no type has been assigned.
    property IsEmpty: Boolean read GetIsEmpty;
    /// Size in bytes of the native representation.
    property DataSize: SizeInt read GetDataSize;
    /// Boxes a string value using its exact native type.
    class operator Implicit(const Value: string): TValue;
    /// Boxes a Byte value using its exact native type.
    class operator Implicit(const Value: Byte): TValue;
    /// Boxes a Word value using its exact native type.
    class operator Implicit(const Value: Word): TValue;
    /// Boxes a ShortInt value using its exact native type.
    class operator Implicit(const Value: ShortInt): TValue;
    /// Boxes a SmallInt value using its exact native type.
    class operator Implicit(const Value: SmallInt): TValue;
    /// Boxes a Int32 value using its exact native type.
    class operator Implicit(const Value: Int32): TValue;
    /// Boxes a UInt32 value using its exact native type.
    class operator Implicit(const Value: UInt32): TValue;
    /// Boxes a Int64 value using its exact native type.
    class operator Implicit(const Value: Int64): TValue;
    /// Boxes a UInt64 value using its exact native type.
    class operator Implicit(const Value: UInt64): TValue;
    /// Boxes a Single value using its exact native type.
    class operator Implicit(const Value: Single): TValue;
    /// Boxes a Double value using its exact native type.
    class operator Implicit(const Value: Double): TValue;
{$IFDEF FPC_HAS_TYPE_EXTENDED}
    /// Boxes an Extended value when it is distinct from Double on this target.
    class operator Implicit(const Value: Extended): TValue;
{$ENDIF}
    /// Boxes a Currency value using its exact native type.
    class operator Implicit(const Value: Currency): TValue;
    /// Boxes a Boolean value using its exact native type.
    class operator Implicit(const Value: Boolean): TValue;
    /// Boxes a TObject value using its exact native type.
    class operator Implicit(const Value: TObject): TValue;
    /// Boxes a TClass value using its exact native type.
    class operator Implicit(const Value: TClass): TValue;
    /// Boxes a IInterface value using its exact native type.
    class operator Implicit(const Value: IInterface): TValue;
  end;

  /// Indy-compatible octet-array alias for builds without Indy.
  TIdBytes = TBytes;
  /// Eight word slots containing 16 network-order IPv6 octets in memory.
  TIdIPv6Address = array[0..7] of Word;

  /// Locale-format snapshots for the Delphi constructor API.
  TGXFormatSettingsHelper = record helper for TFormatSettings
    /// Returns a copy of the active locale settings.
    class function Create: TFormatSettings; static;
    /// Returns stable date/time and decimal separators.
    class function Invariant: TFormatSettings; static;
  end;
{$ENDIF}

type
  /// Native COSEM field array; alias avoids nested generic method syntax in FPC.
  TGXValueArray = TArray<TValue>;
  /// Character-array alias for explicit generic value construction.
  TGXCharArray = TArray<Char>;


implementation

{$IFDEF FPC}
resourcestring
  SIncompatibleValue = 'Incompatible COSEM value type.';
  SValueRange = 'COSEM numeric conversion is outside the permitted range.';

class function TTimeSpan.FromMilliseconds(Value: Int64): TTimeSpan;
begin
  Result.FMilliseconds := Value;
end;

class function TTimeSpan.Zero: TTimeSpan;
begin
  Result.FMilliseconds := 0;
end;

// FPC RTL entry points use RTTI to copy/finalize managed records safely.
procedure GXInitialize(Buffer, Info: Pointer); external name 'FPC_INITIALIZE';
procedure GXFinalize(Buffer, Info: Pointer); external name 'FPC_FINALIZE';
procedure GXAddRef(Buffer, Info: Pointer); external name 'FPC_ADDREF';
function GXCopy(Source, Dest, Info: Pointer): SizeInt; external name 'FPC_COPY';


type
  TGXValueStorage = class(TInterfacedObject, IGXValueStorage)
  private
    FBuffer: Pointer;
    FInfo: PTypeInfo;
  public
    constructor Create(Source: Pointer; Info: PTypeInfo; Size: SizeInt);
    destructor Destroy; override;
    function GetBuffer: Pointer;
  end;

constructor TGXValueStorage.Create(Source: Pointer; Info: PTypeInfo; Size: SizeInt);
begin
  inherited Create;
  FInfo := Info;
  FBuffer := AllocMem(Size);
  GXInitialize(FBuffer, FInfo);
  if Source <> nil then GXCopy(Source, FBuffer, FInfo);
end;

destructor TGXValueStorage.Destroy;
begin
  if FBuffer <> nil then
  begin
    GXFinalize(FBuffer, FInfo);
    FreeMem(FBuffer);
  end;
  inherited Destroy;
end;

function TGXValueStorage.GetBuffer: Pointer;
begin
  Result := FBuffer;
end;

class function TValue.Empty: TValue;
begin
  Result.FNative := Rtti.TValue.Empty;
  Result.FStorage := nil;
end;

class procedure TValue.Make(Buffer: Pointer; ATypeInfo: PTypeInfo; out Value: TValue);
var
  Size: SizeInt;
begin
  Value := Empty;
  if ATypeInfo = nil then Exit;
  if ATypeInfo^.Kind in [tkRecord, tkObject, tkArray] then
  begin
    if ATypeInfo^.Kind = tkArray then Size := GetTypeData(ATypeInfo)^.ArrayData.Size
    else Size := GetTypeData(ATypeInfo)^.RecSize;
    Value.FStorage := TGXValueStorage.Create(Buffer, ATypeInfo, Size);
    Buffer := Value.FStorage.GetBuffer;
  end;
  Rtti.TValue.Make(Buffer, ATypeInfo, Value.FNative);
end;

class function TValue.From<T>(constref Value: T): TValue;
begin
  Make(@Value, System.TypeInfo(T), Result);
end;

class function TValue.FromOrdinal(ATypeInfo: PTypeInfo; Value: Int64): TValue;
begin
  Result.FNative := Rtti.TValue.FromOrdinal(ATypeInfo, Value);
  Result.FStorage := nil;
end;

function TValue.GetTypeInfo: PTypeInfo;
begin Result := FNative.TypeInfo; end;
function TValue.GetKind: TTypeKind;
begin Result := FNative.Kind; end;
function TValue.GetIsEmpty: Boolean;
begin Result := FNative.IsEmpty; end;
function TValue.GetDataSize: SizeInt;
begin Result := FNative.DataSize; end;

function TValue.IsType(ATypeInfo: PTypeInfo): Boolean;
begin Result := FNative.IsType(ATypeInfo); end;
function TValue.IsType<T>: Boolean;
begin Result := IsType(System.TypeInfo(T)); end;

function TValue.IsArray: Boolean;
begin Result := FNative.IsArray; end;
function TValue.IsObject: Boolean;
begin Result := FNative.IsObject; end;
function TValue.IsOrdinal: Boolean;
begin Result := FNative.IsOrdinal; end;
function TValue.AsString: string;
begin Result := FNative.AsString; end;
function TValue.AsUnicodeString: UnicodeString;
begin Result := FNative.AsUnicodeString; end;
function TValue.AsAnsiString: AnsiString;
begin Result := FNative.AsAnsiString; end;
function TValue.AsExtended: Extended;
begin Result := FNative.AsExtended; end;
function TValue.AsBoolean: Boolean;
begin Result := FNative.AsBoolean; end;
function TValue.AsCurrency: Currency;
begin Result := FNative.AsCurrency; end;
function TValue.AsInteger: Integer;
begin Result := FNative.AsInteger; end;
function TValue.AsInt64: Int64;
begin Result := FNative.AsInt64; end;
function TValue.AsUInt64: UInt64;
begin Result := FNative.AsUInt64; end;
function TValue.AsObject: TObject;
begin Result := FNative.AsObject; end;
function TValue.AsClass: TClass;
begin Result := FNative.AsClass; end;
function TValue.AsInterface: IInterface;
begin Result := FNative.AsInterface; end;
function TValue.ToString: string;
begin Result := FNative.ToString; end;
function TValue.GetArrayLength: SizeInt;
begin Result := FNative.GetArrayLength; end;
function TValue.GetReferenceToRawData: Pointer;
begin Result := FNative.GetReferenceToRawData; end;

function TValue.GetArrayElement(Index: SizeInt): TValue;
var
  Element: Rtti.TValue;
begin
  if (Index < 0) or (Index >= GetArrayLength) then raise ERangeError.Create(SValueRange);
  Element := FNative.GetArrayElement(Index);
  Make(Element.GetReferenceToRawData, Element.TypeInfo, Result);
end;

procedure TValue.SetArrayElement(Index: SizeInt; const Value: TValue);
var
  Native: Rtti.TValue;
  ElementType: PTypeInfo;
begin
  if (Index < 0) or (Index >= GetArrayLength) then raise ERangeError.Create(SValueRange);
  if Kind = tkDynArray then
    ElementType := GetTypeData(TypeInfo)^.elType2
  else
    ElementType := GetTypeData(TypeInfo)^.ArrayData.ElType;
  if ElementType = System.TypeInfo(TValue) then
    Rtti.TValue.Make(@Value, System.TypeInfo(TValue), Native)
  else
    Native := Value.FNative;
  FNative.SetArrayElement(Index, Native);
end;

procedure TValue.ExtractRawData(Buffer: Pointer);
begin
  FNative.ExtractRawData(Buffer);
  if Kind in [tkRecord, tkObject, tkArray] then
    GXAddRef(Buffer, TypeInfo);
end;

class operator TValue.Implicit(const Value: string): TValue;
begin
  Make(@Value, System.TypeInfo(string), Result);
end;
class operator TValue.Implicit(const Value: Byte): TValue;
begin
  Make(@Value, System.TypeInfo(Byte), Result);
end;
class operator TValue.Implicit(const Value: Word): TValue;
begin
  Make(@Value, System.TypeInfo(Word), Result);
end;
class operator TValue.Implicit(const Value: ShortInt): TValue;
begin
  Make(@Value, System.TypeInfo(ShortInt), Result);
end;
class operator TValue.Implicit(const Value: SmallInt): TValue;
begin
  Make(@Value, System.TypeInfo(SmallInt), Result);
end;
class operator TValue.Implicit(const Value: Int32): TValue;
begin
  Make(@Value, System.TypeInfo(Int32), Result);
end;
class operator TValue.Implicit(const Value: UInt32): TValue;
begin
  Make(@Value, System.TypeInfo(UInt32), Result);
end;
class operator TValue.Implicit(const Value: Int64): TValue;
begin
  Make(@Value, System.TypeInfo(Int64), Result);
end;
class operator TValue.Implicit(const Value: UInt64): TValue;
begin
  Make(@Value, System.TypeInfo(UInt64), Result);
end;
class operator TValue.Implicit(const Value: Single): TValue;
begin
  Make(@Value, System.TypeInfo(Single), Result);
end;
class operator TValue.Implicit(const Value: Double): TValue;
begin
  Make(@Value, System.TypeInfo(Double), Result);
end;
{$IFDEF FPC_HAS_TYPE_EXTENDED}
class operator TValue.Implicit(const Value: Extended): TValue;
begin
  Make(@Value, System.TypeInfo(Extended), Result);
end;
{$ENDIF}
class operator TValue.Implicit(const Value: Currency): TValue;
begin
  Make(@Value, System.TypeInfo(Currency), Result);
end;
class operator TValue.Implicit(const Value: Boolean): TValue;
begin
  Make(@Value, System.TypeInfo(Boolean), Result);
end;
class operator TValue.Implicit(const Value: TObject): TValue;
begin
  Make(@Value, System.TypeInfo(TObject), Result);
end;
class operator TValue.Implicit(const Value: TClass): TValue;
begin
  Make(@Value, System.TypeInfo(TClass), Result);
end;
class operator TValue.Implicit(const Value: IInterface): TValue;
begin
  Make(@Value, System.TypeInfo(IInterface), Result);
end;

class function TGXFormatSettingsHelper.Create: TFormatSettings;
begin Result := DefaultFormatSettings; end;
class function TGXFormatSettingsHelper.Invariant: TFormatSettings;
begin
  Result := DefaultFormatSettings;
  Result.DateSeparator := '-';
  Result.TimeSeparator := ':';
  Result.DecimalSeparator := '.';
  Result.ShortDateFormat := 'yyyy-mm-dd';
  Result.LongDateFormat := 'yyyy-mm-dd';
  Result.ShortTimeFormat := 'hh:nn:ss';
  Result.LongTimeFormat := 'hh:nn:ss';
end;

function TValue.Cast(ATypeInfo: PTypeInfo): TValue;
var
  Signed: Int64;
  Unsigned: UInt64;
  MinValue, MaxValue: Int64;
  Ordinal: TOrdType;
  Number: Extended;
  SingleValue: Single;
  DoubleValue: Double;
  CurrencyValue: Currency;
  Text: UnicodeString;
  AnsiText: AnsiString;
  Obj: TObject;
  EmptyPointer: Pointer;
begin
  if ATypeInfo = nil then raise EInvalidCast.Create(SIncompatibleValue);
  if ATypeInfo = Self.TypeInfo then Exit(Self);
  if IsEmpty then
  begin
    if ATypeInfo^.Kind in [tkClass, tkInterface, tkDynArray, tkPointer] then
    begin
      EmptyPointer := nil;
      TValue.Make(@EmptyPointer, ATypeInfo, Result);
      Exit;
    end;
    raise EInvalidCast.Create(SIncompatibleValue);
  end;
  if (ATypeInfo^.Kind = tkClass) and IsObject then
  begin
    Obj := AsObject;
    if (Obj <> nil) and not Obj.InheritsFrom(GetTypeData(ATypeInfo)^.ClassType) then
      raise EInvalidCast.Create(SIncompatibleValue);
    TValue.Make(@Obj, ATypeInfo, Result);
    Exit;
  end;
  if (ATypeInfo^.Kind in [tkUString, tkAString]) and
    (Kind in [tkUString, tkAString, tkWString, tkSString]) then
  begin
    Text := AsUnicodeString;
    if ATypeInfo^.Kind = tkAString then
    begin
      AnsiText := AnsiString(Text);
      TValue.Make(@AnsiText, ATypeInfo, Result);
    end
    else
      TValue.Make(@Text, ATypeInfo, Result);
    Exit;
  end;
  if not (Kind in [tkInteger, tkEnumeration, tkInt64, tkQWord, tkBool, tkFloat]) then
    raise EInvalidCast.Create(SIncompatibleValue);
  if ATypeInfo^.Kind = tkFloat then
  begin
    if Kind = tkFloat then Number := AsExtended
    else if Kind = tkQWord then Number := AsUInt64
    else Number := AsInt64;
    case GetTypeData(ATypeInfo)^.FloatType of
      ftSingle: begin
        SingleValue := Number;
        TValue.Make(@SingleValue, ATypeInfo, Result);
      end;
      ftDouble: begin
        DoubleValue := Number;
        TValue.Make(@DoubleValue, ATypeInfo, Result);
      end;
      ftExtended: TValue.Make(@Number, ATypeInfo, Result);
      ftCurr: begin
        CurrencyValue := Number;
        TValue.Make(@CurrencyValue, ATypeInfo, Result);
      end;
      else raise EInvalidCast.Create(SIncompatibleValue);
    end;
    Exit;
  end;
  if not (ATypeInfo^.Kind in [tkInteger, tkEnumeration, tkInt64, tkQWord, tkBool]) or
    (Kind = tkFloat) then
    raise EInvalidCast.Create(SIncompatibleValue);
  if ATypeInfo^.Kind = tkQWord then
  begin
    if (Kind <> tkQWord) and (AsInt64 < 0) then
      raise ERangeError.Create(SValueRange);
    Unsigned := AsUInt64;
    TValue.Make(@Unsigned, ATypeInfo, Result);
    Exit;
  end;
  if (Kind = tkQWord) and (AsUInt64 > UInt64(High(Int64))) then
    raise ERangeError.Create(SValueRange);
  Signed := AsInt64;
  if ATypeInfo^.Kind = tkInt64 then
  begin
    TValue.Make(@Signed, ATypeInfo, Result);
    Exit;
  end;
  Ordinal := GetTypeData(ATypeInfo)^.OrdType;
  case Ordinal of
    otSByte: begin MinValue := Low(ShortInt); MaxValue := High(ShortInt); end;
    otUByte: begin MinValue := 0; MaxValue := High(Byte); end;
    otSWord: begin MinValue := Low(SmallInt); MaxValue := High(SmallInt); end;
    otUWord: begin MinValue := 0; MaxValue := High(Word); end;
    otSLong: begin MinValue := Low(Int32); MaxValue := High(Int32); end;
    otULong: begin MinValue := 0; MaxValue := High(UInt32); end;
    else raise EInvalidCast.Create(SIncompatibleValue);
  end;
  if (Signed < MinValue) or (Signed > MaxValue) then
    raise ERangeError.Create(SValueRange);
  Result := TValue.FromOrdinal(ATypeInfo, Signed);
end;

function TValue.AsType<T>(): T;
var
  Value: TValue;
  Source: TValue;
begin
  Result := Default(T);
  if (System.TypeInfo(T) = System.TypeInfo(TValue)) and
    (Self.TypeInfo <> System.TypeInfo(TValue)) then
  begin
    Source := Self;
    TValue.Make(@Source, System.TypeInfo(TValue), Value);
  end
  else
    Value := Cast(System.TypeInfo(T));
  Value.ExtractRawData(@Result);
end;

{$ENDIF}

end.
