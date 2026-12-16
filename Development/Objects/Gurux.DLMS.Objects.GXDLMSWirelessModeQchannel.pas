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

/// COSEM interface class 73: WirelessModeQchannel.
unit Gurux.DLMS.Objects.GXDLMSWirelessModeQchannel;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// WirelessModeQchannel attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSWirelessModeQchannel = class(TGXDLMSObject)
  private
    FAddressState: Byte;
    FDeviceAddress: TBytes;
    FAddressMask: TBytes;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: AddressState. Wire type Enum.
    property AddressState: Byte read FAddressState write FAddressState;
    /// COSEM attribute 3: DeviceAddress. Wire type OctetString.
    property DeviceAddress: TBytes read FDeviceAddress write FDeviceAddress;
    /// COSEM attribute 4: AddressMask. Wire type OctetString.
    property AddressMask: TBytes read FAddressMask write FAddressMask;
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

constructor TGXDLMSWirelessModeQchannel.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSWirelessModeQchannel.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSWirelessModeQchannel.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otWirelessModeQchannel, ln, sn);
  Version := 1;


end;

function TGXDLMSWirelessModeQchannel.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '22';
    3: Result := '9';
    4: Result := '9';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWirelessModeQchannel.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSWirelessModeQchannel.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSWirelessModeQchannel.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtEnum;
    3: Result := TDataType.dtOctetString;
    4: Result := TDataType.dtOctetString;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSWirelessModeQchannel.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSWirelessModeQchannel.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FAddressState;
    3: Result[2] := TValue.From<TBytes>(FDeviceAddress);
    4: Result[3] := TValue.From<TBytes>(FAddressMask);
    end;
  end;
end;

function TGXDLMSWirelessModeQchannel.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FAddressState;
    3: Result := TValue.From<TBytes>(FDeviceAddress);
    4: Result := TValue.From<TBytes>(FAddressMask);
  end;
end;

procedure TGXDLMSWirelessModeQchannel.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FAddressState := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Byte>();
    3: FDeviceAddress := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TBytes>();
    4: FAddressMask := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TBytes>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSWirelessModeQchannel.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
