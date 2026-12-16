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

/// COSEM interface class 116: IEC6205541Attributes.
unit Gurux.DLMS.Objects.GXDLMSIEC6205541Attributes;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// IEC6205541Attributes attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSIEC6205541Attributes = class(TGXDLMSObject)
  private
    FMeterPan: TArray<TValue>;
    FCommodity: string;
    FTokenCarrierTypes: TArray<TValue>;
    FEncryptionAlgorithm: Byte;
    FSupplyGroupCode: UInt32;
    FTariffIndex: Byte;
    FKeyRevisionNumber: Byte;
    FKeyType: Byte;
    FKeyExpiryNumber: Byte;
    FKctSupported: Byte;
    FStsCertificate: string;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: MeterPan. Zero-based native fields; AXDR schema s(6,21,17). Managed arrays; no object ownership.
    property MeterPan: TArray<TValue> read FMeterPan write FMeterPan;
    /// COSEM attribute 3: Commodity. Wire type String.
    property Commodity: string read FCommodity write FCommodity;
    /// COSEM attribute 4: TokenCarrierTypes. Zero-based native fields; AXDR schema a(17). Managed arrays; no object ownership.
    property TokenCarrierTypes: TArray<TValue> read FTokenCarrierTypes write FTokenCarrierTypes;
    /// COSEM attribute 5: EncryptionAlgorithm. Wire type UInt8.
    property EncryptionAlgorithm: Byte read FEncryptionAlgorithm write FEncryptionAlgorithm;
    /// COSEM attribute 6: SupplyGroupCode. Wire type UInt32.
    property SupplyGroupCode: UInt32 read FSupplyGroupCode write FSupplyGroupCode;
    /// COSEM attribute 7: TariffIndex. Wire type UInt8.
    property TariffIndex: Byte read FTariffIndex write FTariffIndex;
    /// COSEM attribute 8: KeyRevisionNumber. Wire type UInt8.
    property KeyRevisionNumber: Byte read FKeyRevisionNumber write FKeyRevisionNumber;
    /// COSEM attribute 9: KeyType. Wire type UInt8.
    property KeyType: Byte read FKeyType write FKeyType;
    /// COSEM attribute 10: KeyExpiryNumber. Wire type UInt8.
    property KeyExpiryNumber: Byte read FKeyExpiryNumber write FKeyExpiryNumber;
    /// COSEM attribute 11: KctSupported. Wire type UInt8.
    property KctSupported: Byte read FKctSupported write FKctSupported;
    /// COSEM attribute 12: StsCertificate. Wire type String.
    property StsCertificate: string read FStsCertificate write FStsCertificate;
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

constructor TGXDLMSIEC6205541Attributes.Create;
begin
  Create('0.0.19.60.0.255', 0);
end;

constructor TGXDLMSIEC6205541Attributes.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSIEC6205541Attributes.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otIEC6205541Attributes, ln, sn);
  Version := 0;

  FMeterPan := TGXCosemValue.DefaultValue('s(6,21,17)').AsType<TGXValueArray>();
  FTokenCarrierTypes := TGXCosemValue.DefaultValue('a(17)').AsType<TGXValueArray>();
end;

function TGXDLMSIEC6205541Attributes.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 's(6,21,17)';
    3: Result := '10';
    4: Result := 'a(17)';
    5: Result := '17';
    6: Result := '6';
    7: Result := '17';
    8: Result := '17';
    9: Result := '17';
    10: Result := '17';
    11: Result := '17';
    12: Result := '10';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIEC6205541Attributes.GetAttributeCount: Integer;
begin
  Result := 12;
end;

function TGXDLMSIEC6205541Attributes.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSIEC6205541Attributes.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtStructure;
    3: Result := TDataType.dtString;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt8;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt8;
    11: Result := TDataType.dtUInt8;
    12: Result := TDataType.dtString;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSIEC6205541Attributes.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSIEC6205541Attributes.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FMeterPan);
    3: Result[2] := FCommodity;
    4: Result[3] := TValue.From<TGXValueArray>(FTokenCarrierTypes);
    5: Result[4] := FEncryptionAlgorithm;
    6: Result[5] := FSupplyGroupCode;
    7: Result[6] := FTariffIndex;
    8: Result[7] := FKeyRevisionNumber;
    9: Result[8] := FKeyType;
    10: Result[9] := FKeyExpiryNumber;
    11: Result[10] := FKctSupported;
    12: Result[11] := FStsCertificate;
    end;
  end;
end;

function TGXDLMSIEC6205541Attributes.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FMeterPan)));
    end;
    3: Result := FCommodity;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FTokenCarrierTypes)));
    end;
    5: Result := FEncryptionAlgorithm;
    6: Result := FSupplyGroupCode;
    7: Result := FTariffIndex;
    8: Result := FKeyRevisionNumber;
    9: Result := FKeyType;
    10: Result := FKeyExpiryNumber;
    11: Result := FKctSupported;
    12: Result := FStsCertificate;
  end;
end;

procedure TGXDLMSIEC6205541Attributes.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FMeterPan := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FCommodity := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<string>();
    4: FTokenCarrierTypes := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FEncryptionAlgorithm := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FSupplyGroupCode := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FTariffIndex := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Byte>();
    8: FKeyRevisionNumber := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FKeyType := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FKeyExpiryNumber := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Byte>();
    11: FKctSupported := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<Byte>();
    12: FStsCertificate := TGXCosemValue.Normalize(ValueSchema(12), e.Value).AsType<string>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSIEC6205541Attributes.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
