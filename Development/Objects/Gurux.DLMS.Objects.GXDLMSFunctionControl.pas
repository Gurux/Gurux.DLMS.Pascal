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

/// COSEM interface class 122: FunctionControl.
unit Gurux.DLMS.Objects.GXDLMSFunctionControl;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// FunctionControl attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSFunctionControl = class(TGXDLMSObject)
  private
    FActivationStatus: TArray<TValue>;
    FFunctionList: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: ActivationStatus. Zero-based native fields; AXDR schema a(s(9,3)). Managed arrays; no object ownership.
    property ActivationStatus: TArray<TValue> read FActivationStatus write FActivationStatus;
    /// COSEM attribute 3: FunctionList. Zero-based native fields; AXDR schema a(s(9,a(s(18,9)))). Managed arrays; no object ownership.
    property FunctionList: TArray<TValue> read FFunctionList write FFunctionList;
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

constructor TGXDLMSFunctionControl.Create;
begin
  Create('0.0.44.1.0.255', 0);
end;

constructor TGXDLMSFunctionControl.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSFunctionControl.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otFunctionControl, ln, sn);
  Version := 0;

  FActivationStatus := TGXCosemValue.DefaultValue('a(s(9,3))').AsType<TGXValueArray>();
  FFunctionList := TGXCosemValue.DefaultValue('a(s(9,a(s(18,9))))').AsType<TGXValueArray>();
end;

function TGXDLMSFunctionControl.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 'a(s(9,3))';
    3: Result := 'a(s(9,a(s(18,9))))';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSFunctionControl.GetAttributeCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSFunctionControl.GetMethodCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSFunctionControl.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    3: Result := TDataType.dtArray;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSFunctionControl.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSFunctionControl.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FActivationStatus);
    3: Result[2] := TValue.From<TGXValueArray>(FFunctionList);
    end;
  end;
end;

function TGXDLMSFunctionControl.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FActivationStatus)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FFunctionList)));
    end;
  end;
end;

procedure TGXDLMSFunctionControl.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FActivationStatus := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FFunctionList := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSFunctionControl.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSFunctionControl.Invoke(e: TValueEventArgs): TBytes;
var
  Updates, Fields, Existing: TArray<TValue>;
  Row, Key: TValue;
  Index, Pos: Integer;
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
        Updates := TGXCosemValue.Normalize('a(s(9,3))', e.Parameters).AsType<TGXValueArray>();
        for Index := 0 to Length(Updates) - 1 do
        begin
          Fields := Updates[Index].AsType<TGXValueArray>();
          for Pos := 0 to Length(FActivationStatus) - 1 do
          begin
            Existing := FActivationStatus[Pos].AsType<TGXValueArray>();
            if TGXCosemValue.SameKey(Existing[0], Fields[0]) then
            begin
              FActivationStatus[Pos] := Updates[Index];
            end;
          end;
        end;
      end;
      2: begin
        Row := TGXCosemValue.Normalize('s(9,a(s(18,9)))', e.Parameters);
        Fields := Row.AsType<TGXValueArray>();
        Key := Fields[0];
        TGXCosemValue.UpdateRows(FFunctionList, Key, Row, True);
        Row := TValue.From<TGXValueArray>(TArray<TValue>.Create(Key, True));
        TGXCosemValue.UpdateRows(FActivationStatus, Key, Row, True);
      end;
      3: begin
        Key := TGXCosemValue.Normalize('9', e.Parameters);
        TGXCosemValue.UpdateRows(FFunctionList, Key, TValue.Empty, False);
        TGXCosemValue.UpdateRows(FActivationStatus, Key, TValue.Empty, False);
      end;
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
