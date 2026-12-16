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

/// COSEM interface class 140: HsplcMacSetup.
unit Gurux.DLMS.Objects.GXDLMSHsplcMacSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// HsplcMacSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSHsplcMacSetup = class(TGXDLMSObject)
  private
    FGroupId: UInt64;
    FSecondaryGroupId: UInt64;
    FStationId: UInt64;
    FParentStationId: UInt64;
    FRepeaterStatus: Boolean;
    FEncryptionMode: Byte;
    FInitialEncryptionKey: TBytes;
    FRtsCts: Boolean;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: GroupId. Wire type UInt64.
    property GroupId: UInt64 read FGroupId write FGroupId;
    /// COSEM attribute 3: SecondaryGroupId. Wire type UInt64.
    property SecondaryGroupId: UInt64 read FSecondaryGroupId write FSecondaryGroupId;
    /// COSEM attribute 4: StationId. Wire type UInt64.
    property StationId: UInt64 read FStationId write FStationId;
    /// COSEM attribute 5: ParentStationId. Wire type UInt64.
    property ParentStationId: UInt64 read FParentStationId write FParentStationId;
    /// COSEM attribute 6: RepeaterStatus. Wire type Boolean.
    property RepeaterStatus: Boolean read FRepeaterStatus write FRepeaterStatus;
    /// COSEM attribute 7: EncryptionMode. Wire type Enum.
    property EncryptionMode: Byte read FEncryptionMode write FEncryptionMode;
    /// COSEM attribute 8: InitialEncryptionKey. Wire type OctetString.
    property InitialEncryptionKey: TBytes read FInitialEncryptionKey write FInitialEncryptionKey;
    /// COSEM attribute 9: RtsCts. Wire type Boolean.
    property RtsCts: Boolean read FRtsCts write FRtsCts;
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

constructor TGXDLMSHsplcMacSetup.Create;
begin
  Create('0.0.33.0.0.255', 0);
end;

constructor TGXDLMSHsplcMacSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSHsplcMacSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otHsplcMacSetup, ln, sn);
  Version := 0;


end;

function TGXDLMSHsplcMacSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '21';
    3: Result := '21';
    4: Result := '21';
    5: Result := '21';
    6: Result := '3';
    7: Result := '22';
    8: Result := '9';
    9: Result := '3';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSHsplcMacSetup.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSHsplcMacSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSHsplcMacSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt64;
    3: Result := TDataType.dtUInt64;
    4: Result := TDataType.dtUInt64;
    5: Result := TDataType.dtUInt64;
    6: Result := TDataType.dtBoolean;
    7: Result := TDataType.dtEnum;
    8: Result := TDataType.dtOctetString;
    9: Result := TDataType.dtBoolean;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSHsplcMacSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSHsplcMacSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FGroupId;
    3: Result[2] := FSecondaryGroupId;
    4: Result[3] := FStationId;
    5: Result[4] := FParentStationId;
    6: Result[5] := FRepeaterStatus;
    7: Result[6] := FEncryptionMode;
    8: Result[7] := TValue.From<TBytes>(FInitialEncryptionKey);
    9: Result[8] := FRtsCts;
    end;
  end;
end;

function TGXDLMSHsplcMacSetup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FGroupId;
    3: Result := FSecondaryGroupId;
    4: Result := FStationId;
    5: Result := FParentStationId;
    6: Result := FRepeaterStatus;
    7: Result := FEncryptionMode;
    8: Result := TValue.From<TBytes>(FInitialEncryptionKey);
    9: Result := FRtsCts;
  end;
end;

procedure TGXDLMSHsplcMacSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FGroupId := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<UInt64>();
    3: FSecondaryGroupId := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<UInt64>();
    4: FStationId := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<UInt64>();
    5: FParentStationId := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt64>();
    6: FRepeaterStatus := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Boolean>();
    7: FEncryptionMode := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<Byte>();
    8: FInitialEncryptionKey := TGXCosemValue.Normalize(ValueSchema(8), e.Value).AsType<TBytes>();
    9: FRtsCts := TGXCosemValue.Normalize(ValueSchema(9), e.Value).AsType<Boolean>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSHsplcMacSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
