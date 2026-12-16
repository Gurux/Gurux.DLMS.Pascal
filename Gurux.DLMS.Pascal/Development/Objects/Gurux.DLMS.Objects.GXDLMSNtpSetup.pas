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

/// COSEM interface class 100: NtpSetup.
unit Gurux.DLMS.Objects.GXDLMSNtpSetup;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// NtpSetup attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSNtpSetup = class(TGXDLMSObject)
  private
    FActivated: Boolean;
    FServerAddress: string;
    FPort: Word;
    FAuthentication: Byte;
    FKeys: TArray<TValue>;
    FClientKey: TBytes;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: Activated. Wire type Boolean.
    property Activated: Boolean read FActivated write FActivated;
    /// COSEM attribute 3: ServerAddress. Wire type OctetString.
    property ServerAddress: string read FServerAddress write FServerAddress;
    /// COSEM attribute 4: Port. Wire type UInt16.
    property Port: Word read FPort write FPort;
    /// COSEM attribute 5: Authentication. Wire type Enum.
    property Authentication: Byte read FAuthentication write FAuthentication;
    /// COSEM attribute 6: Keys. Zero-based native fields; AXDR schema a(s(6,9)). Managed arrays; no object ownership.
    property Keys: TArray<TValue> read FKeys write FKeys;
    /// COSEM attribute 7: ClientKey. Wire type OctetString.
    property ClientKey: TBytes read FClientKey write FClientKey;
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
    /// Builds COSEM action 1 (Synchronize); caller transmits returned frames.
    function Synchronize(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSNtpSetup.Create;
begin
  Create('0.0.25.10.0.255', 0);
end;

constructor TGXDLMSNtpSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSNtpSetup.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otNtpSetup, ln, sn);
  Version := 0;
  FPort := 123;
  FPort := 123;
  FKeys := TGXCosemValue.DefaultValue('a(s(6,9))').AsType<TGXValueArray>();
end;

function TGXDLMSNtpSetup.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '3';
    3: Result := '9';
    4: Result := '18';
    5: Result := '22';
    6: Result := 'a(s(6,9))';
    7: Result := '9';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSNtpSetup.GetAttributeCount: Integer;
begin
  Result := 7;
end;

function TGXDLMSNtpSetup.GetMethodCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSNtpSetup.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtBoolean;
    3: Result := TDataType.dtOctetString;
    4: Result := TDataType.dtUInt16;
    5: Result := TDataType.dtEnum;
    6: Result := TDataType.dtArray;
    7: Result := TDataType.dtOctetString;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSNtpSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSNtpSetup.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FActivated;
    3: Result[2] := FServerAddress;
    4: Result[3] := FPort;
    5: Result[4] := FAuthentication;
    6: Result[5] := TValue.From<TGXValueArray>(FKeys);
    7: Result[6] := TValue.From<TBytes>(FClientKey);
    end;
  end;
end;

function TGXDLMSNtpSetup.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FActivated;
    3: Result := TValue.From<TBytes>(TEncoding.ASCII.GetBytes(FServerAddress));
    4: Result := FPort;
    5: Result := FAuthentication;
    6: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(6), TValue.From<TGXValueArray>(FKeys)));
    end;
    7: Result := TValue.From<TBytes>(FClientKey);
  end;
end;

procedure TGXDLMSNtpSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FActivated := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<Boolean>();
    3: if (e.Value.IsType<TBytes>()) then
      FServerAddress := TEncoding.ASCII.GetString(e.Value.AsType<TBytes>())
    else
      FServerAddress := e.Value.AsString;
    4: FPort := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<Word>();
    5: FAuthentication := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<Byte>();
    6: FKeys := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<TGXValueArray>();
    7: FClientKey := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<TBytes>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSNtpSetup.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSNtpSetup.Synchronize(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSNtpSetup.Invoke(e: TValueEventArgs): TBytes;
var
  Row, Key: TValue;
  Fields: TArray<TValue>;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
      1: begin
        // The hosting server supplies the actual time synchronization.
      end;
      2: begin
        Row := TGXCosemValue.Normalize('s(6,9)', e.Parameters);
        Fields := Row.AsType<TGXValueArray>();
        TGXCosemValue.UpdateRows(FKeys, Fields[0], Row, True);
      end;
      3: begin
        Key := TGXCosemValue.Normalize('6', e.Parameters);
        TGXCosemValue.UpdateRows(FKeys, Key, TValue.Empty, False);
      end;
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
