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

/// COSEM interface class 30: DataProtection.
unit Gurux.DLMS.Objects.GXDLMSDataProtection;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// DataProtection attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSDataProtection = class(TGXDLMSObject)
  private
    FBuffer: TBytes;
    FObjects: TArray<TValue>;
    FGetParameters: TArray<TValue>;
    FSetParameters: TArray<TValue>;
    FRequiredProtection: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: Buffer. Wire type OctetString.
    property Buffer: TBytes read FBuffer write FBuffer;
    /// COSEM attribute 3: Objects. Zero-based native fields; AXDR schema a(s(18,9,15,18)). Managed arrays; no object ownership.
    property Objects: TArray<TValue> read FObjects write FObjects;
    /// COSEM attribute 4: GetParameters. Zero-based native fields; AXDR schema a(s(22,s(9,9,9,9,s(22,*)))). Managed arrays; no object ownership.
    property GetParameters: TArray<TValue> read FGetParameters write FGetParameters;
    /// COSEM attribute 5: SetParameters. Zero-based native fields; AXDR schema a(s(22,s(9,9,9,9,s(22,*)))). Managed arrays; no object ownership.
    property SetParameters: TArray<TValue> read FSetParameters write FSetParameters;
    /// COSEM attribute 6: RequiredProtection. Wire type Enum.
    property RequiredProtection: Byte read FRequiredProtection write FRequiredProtection;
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

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSDataProtection.Create;
begin
  Create('0.0.43.2.0.255', 0);
end;

constructor TGXDLMSDataProtection.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSDataProtection.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otDataProtection, ln, sn);
  Version := 0;

  FObjects := TGXCosemValue.DefaultValue('a(s(18,9,15,18))').AsType<TGXValueArray>();
  FGetParameters := TGXCosemValue.DefaultValue('a(s(22,s(9,9,9,9,s(22,*))))').AsType<TGXValueArray>();
  FSetParameters := TGXCosemValue.DefaultValue('a(s(22,s(9,9,9,9,s(22,*))))').AsType<TGXValueArray>();
end;

function TGXDLMSDataProtection.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := 'a(s(18,9,15,18))';
    4: Result := 'a(s(22,s(9,9,9,9,s(22,*))))';
    5: Result := 'a(s(22,s(9,9,9,9,s(22,*))))';
    6: Result := '22';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSDataProtection.GetAttributeCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSDataProtection.GetMethodCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSDataProtection.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtArray;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtEnum;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSDataProtection.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSDataProtection.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TBytes>(FBuffer);
    3: Result[2] := TValue.From<TGXValueArray>(FObjects);
    4: Result[3] := TValue.From<TGXValueArray>(FGetParameters);
    5: Result[4] := TValue.From<TGXValueArray>(FSetParameters);
    6: Result[5] := FRequiredProtection;
    end;
  end;
end;

function TGXDLMSDataProtection.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(FBuffer);
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FObjects)));
    end;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FGetParameters)));
    end;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FSetParameters)));
    end;
    6: Result := FRequiredProtection;
  end;
end;

procedure TGXDLMSDataProtection.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FBuffer := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TBytes>();
    3: FObjects := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    4: FGetParameters := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FSetParameters := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FRequiredProtection := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSDataProtection.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSDataProtection.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
