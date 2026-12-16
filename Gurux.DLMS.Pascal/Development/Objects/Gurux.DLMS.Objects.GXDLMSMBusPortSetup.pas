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

/// COSEM interface class 76: MBusPortSetup.
unit Gurux.DLMS.Objects.GXDLMSMBusPortSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// MBusPortSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSMBusPortSetup = class(TGXDLMSObject)
  private
    FProfileSelection: string;
    FPortCommunicationStatus: Byte;
    FDataHeaderType: Byte;
    FPrimaryAddress: Byte;
    FIdentificationNumber: UInt32;
    FManufacturerId: Word;
    FMBusVersion: Byte;
    FDeviceType: Byte;
    FMaxPduSize: Word;
    FListeningWindow: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ProfileSelection. Wire type OctetString.
    property ProfileSelection: string read FProfileSelection write FProfileSelection;
    /// COSEM attribute 3: PortCommunicationStatus. Wire type Enum.
    property PortCommunicationStatus: Byte read FPortCommunicationStatus write FPortCommunicationStatus;
    /// COSEM attribute 4: DataHeaderType. Wire type Enum.
    property DataHeaderType: Byte read FDataHeaderType write FDataHeaderType;
    /// COSEM attribute 5: PrimaryAddress. Wire type UInt8.
    property PrimaryAddress: Byte read FPrimaryAddress write FPrimaryAddress;
    /// COSEM attribute 6: IdentificationNumber. Wire type UInt32.
    property IdentificationNumber: UInt32 read FIdentificationNumber write FIdentificationNumber;
    /// COSEM attribute 7: ManufacturerId. Wire type UInt16.
    property ManufacturerId: Word read FManufacturerId write FManufacturerId;
    /// COSEM attribute 8: MBusVersion. Wire type UInt8.
    property MBusVersion: Byte read FMBusVersion write FMBusVersion;
    /// COSEM attribute 9: DeviceType. Wire type UInt8.
    property DeviceType: Byte read FDeviceType write FDeviceType;
    /// COSEM attribute 10: MaxPduSize. Wire type UInt16.
    property MaxPduSize: Word read FMaxPduSize write FMaxPduSize;
    /// COSEM attribute 11: ListeningWindow. Zero-based native fields; AXDR schema a(s(9,9)). Managed arrays; no object ownership.
    property ListeningWindow: TArray<TValue> read FListeningWindow write FListeningWindow;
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

constructor TGXDLMSMBusPortSetup.Create;
begin
  Create('0.0.24.8.0.255', 0);
end;

constructor TGXDLMSMBusPortSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMBusPortSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otMBusPortSetup, ln, sn);
  Version := 0;

  FProfileSelection := '0.0.0.0.0.0';
  FListeningWindow := TGXCosemValue.DefaultValue('a(s(9,9))').AsType<TGXValueArray>();
end;

function TGXDLMSMBusPortSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := '22';
    4: Result := '22';
    5: Result := '17';
    6: Result := '6';
    7: Result := '18';
    8: Result := '17';
    9: Result := '17';
    10: Result := '18';
    11: Result := 'a(s(9,9))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMBusPortSetup.GetAttributeCount: Integer;
begin
  Result := 11;
end;

function TGXDLMSMBusPortSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSMBusPortSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtEnum;
    4: Result := TDataType.dtEnum;
    5: Result := TDataType.dtUInt8;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt16;
    8: Result := TDataType.dtUInt8;
    9: Result := TDataType.dtUInt8;
    10: Result := TDataType.dtUInt16;
    11: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSMBusPortSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSMBusPortSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FProfileSelection;
    3: Result[2] := FPortCommunicationStatus;
    4: Result[3] := FDataHeaderType;
    5: Result[4] := FPrimaryAddress;
    6: Result[5] := FIdentificationNumber;
    7: Result[6] := FManufacturerId;
    8: Result[7] := FMBusVersion;
    9: Result[8] := FDeviceType;
    10: Result[9] := FMaxPduSize;
    11: Result[10] := TValue.From<TGXValueArray>(FListeningWindow);
    end;
  end;
end;

function TGXDLMSMBusPortSetup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FProfileSelection));
    3: Result := FPortCommunicationStatus;
    4: Result := FDataHeaderType;
    5: Result := FPrimaryAddress;
    6: Result := FIdentificationNumber;
    7: Result := FManufacturerId;
    8: Result := FMBusVersion;
    9: Result := FDeviceType;
    10: Result := FMaxPduSize;
    11: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(11), TValue.From<TGXValueArray>(FListeningWindow)));
    end;
  end;
end;

procedure TGXDLMSMBusPortSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FProfileSelection := TGXCommon.ToLogicalName(e.Value);
    3: FPortCommunicationStatus := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Byte>();
    4: FDataHeaderType := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Byte>();
    5: FPrimaryAddress := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FIdentificationNumber := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FManufacturerId := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Word>();
    8: FMBusVersion := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<Byte>();
    9: FDeviceType := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Byte>();
    10: FMaxPduSize := TGXCosemValue.Normalize(ValueSchema(10), e.Value).AsType<Word>();
    11: FListeningWindow := TGXCosemValue.Normalize(ValueSchema(11), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSMBusPortSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
