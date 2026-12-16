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

/// COSEM interface class 151: LteMonitoring.
unit Gurux.DLMS.Objects.GXDLMSLteMonitoring;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// LteMonitoring attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSLteMonitoring = class(TGXDLMSObject)
  private
    FNetworkParameters: TArray<TValue>;
    FQualityOfService: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: NetworkParameters. Zero-based native fields; AXDR schema s(18,18,6,18,6,18,15,15,15). Managed arrays; no object ownership.
    property NetworkParameters: TArray<TValue> read FNetworkParameters write FNetworkParameters;
    /// COSEM attribute 3: QualityOfService. Zero-based native fields; AXDR schema s(15,15,15,22). Managed arrays; no object ownership.
    property QualityOfService: TArray<TValue> read FQualityOfService write FQualityOfService;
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

constructor TGXDLMSLteMonitoring.Create;
begin
  Create('0.0.25.11.0.255', 0);
end;

constructor TGXDLMSLteMonitoring.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSLteMonitoring.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otLteMonitoring, ln, sn);
  Version := 1;

  FNetworkParameters := TGXCosemValue.DefaultValue('s(18,18,6,18,6,18,15,15,15)').AsType<TGXValueArray>();
  FQualityOfService := TGXCosemValue.DefaultValue('s(15,15,15,22)').AsType<TGXValueArray>();
end;

function TGXDLMSLteMonitoring.ValueSchema(Index: Integer): string;
begin
  if (Version = 0) and (Index = 2) then
  begin
    Result := 's(18,18,17,17,15)';
    Exit;
  end;
  case Index of
    1: Result := '9';
    2: Result := 's(18,18,6,18,6,18,15,15,15)';
    3: Result := 's(15,15,15,22)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLteMonitoring.GetAttributeCount: Integer;
begin
  if Version <= 0 then
  begin
    Result := 2;
    Exit;
  end;
  Result := 3;
end;

function TGXDLMSLteMonitoring.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSLteMonitoring.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtStructure;
    3: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSLteMonitoring.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSLteMonitoring.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FNetworkParameters);
    3: Result[2] := TValue.From<TGXValueArray>(FQualityOfService);
    end;
  end;
end;

function TGXDLMSLteMonitoring.GetValue(e: TValueEventArgs): TValue;
var
  Fields: TArray<TValue>;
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
      Fields := FNetworkParameters;
      if (Version = 0) and (Length(Fields) = 9) then
        Fields := TArray<TValue>.Create(Fields[0], Fields[1],
          FQualityOfService[0], FQualityOfService[1], Fields[7]);
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(Fields)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FQualityOfService)));
    end;
  end;
end;

procedure TGXDLMSLteMonitoring.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FNetworkParameters := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FQualityOfService := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSLteMonitoring.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
