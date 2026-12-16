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

/// COSEM interface class 68: Arbitrator.
unit Gurux.DLMS.Objects.GXDLMSArbitrator;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// Arbitrator attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSArbitrator = class(TGXDLMSObject)
  private
    FActions: TArray<TValue>;
    FPermissionsTable: TArray<TValue>;
    FWeightingsTable: TArray<TValue>;
    FMostRecentRequestsTable: TArray<TValue>;
    FLastOutcome: Byte;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: Actions. Zero-based native fields; AXDR schema a(s(9,18)). Managed arrays; no object ownership.
    property Actions: TArray<TValue> read FActions write FActions;
    /// COSEM attribute 3: PermissionsTable. Zero-based native fields; AXDR schema a(4). Managed arrays; no object ownership.
    property PermissionsTable: TArray<TValue> read FPermissionsTable write FPermissionsTable;
    /// COSEM attribute 4: WeightingsTable. Zero-based native fields; AXDR schema a(a(18)). Managed arrays; no object ownership.
    property WeightingsTable: TArray<TValue> read FWeightingsTable write FWeightingsTable;
    /// COSEM attribute 5: MostRecentRequestsTable. Zero-based native fields; AXDR schema a(4). Managed arrays; no object ownership.
    property MostRecentRequestsTable: TArray<TValue> read FMostRecentRequestsTable write FMostRecentRequestsTable;
    /// COSEM attribute 6: LastOutcome. Wire type UInt8.
    property LastOutcome: Byte read FLastOutcome write FLastOutcome;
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
    /// Builds COSEM action 2 (Reset); caller transmits returned frames.
    function Reset(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSArbitrator.Create;
begin
  Create('0.0.96.3.20.255', 0);
end;

constructor TGXDLMSArbitrator.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSArbitrator.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otArbitrator, ln, sn);
  Version := 0;

  FActions := TGXCosemValue.DefaultValue('a(s(9,18))').AsType<TGXValueArray>();
  FPermissionsTable := TGXCosemValue.DefaultValue('a(4)').AsType<TGXValueArray>();
  FWeightingsTable := TGXCosemValue.DefaultValue('a(a(18))').AsType<TGXValueArray>();
  FMostRecentRequestsTable := TGXCosemValue.DefaultValue('a(4)').AsType<TGXValueArray>();
end;

function TGXDLMSArbitrator.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := 'a(s(9,18))';
    3: Result := 'a(4)';
    4: Result := 'a(a(18))';
    5: Result := 'a(4)';
    6: Result := '17';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSArbitrator.GetAttributeCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSArbitrator.GetMethodCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSArbitrator.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtArray;
    3: Result := TDataType.dtArray;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtArray;
    6: Result := TDataType.dtUInt8;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSArbitrator.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSArbitrator.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := TValue.From<TGXValueArray>(FActions);
    3: Result[2] := TValue.From<TGXValueArray>(FPermissionsTable);
    4: Result[3] := TValue.From<TGXValueArray>(FWeightingsTable);
    5: Result[4] := TValue.From<TGXValueArray>(FMostRecentRequestsTable);
    6: Result[5] := FLastOutcome;
    end;
  end;
end;

function TGXDLMSArbitrator.GetValue(e: TValueEventArgs): TValue;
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
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(2), TValue.From<TGXValueArray>(FActions)));
    end;
    3: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(3), TValue.From<TGXValueArray>(FPermissionsTable)));
    end;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FWeightingsTable)));
    end;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FMostRecentRequestsTable)));
    end;
    6: Result := FLastOutcome;
  end;
end;

procedure TGXDLMSArbitrator.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FActions := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<TGXValueArray>();
    3: FPermissionsTable := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<TGXValueArray>();
    4: FWeightingsTable := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FMostRecentRequestsTable := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    6: FLastOutcome := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<Byte>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSArbitrator.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSArbitrator.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 2, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSArbitrator.Invoke(e: TValueEventArgs): TBytes;
var
  Fields, Weights: TArray<TValue>;
  Index, Pos: Integer;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Index = 1 then
    begin
      Fields := TGXCosemValue.Normalize('s(17,4)', e.Parameters).AsType<TGXValueArray>();
      FLastOutcome := Fields[0].AsType<Byte>();
    end
    else
    begin
      for Index := 0 to Length(FPermissionsTable) - 1 do
      begin
        FPermissionsTable[Index] := '';
      end;
      for Index := 0 to Length(FMostRecentRequestsTable) - 1 do
      begin
        FMostRecentRequestsTable[Index] := '';
      end;
      for Index := 0 to Length(FWeightingsTable) - 1 do
      begin
        Weights := FWeightingsTable[Index].AsType<TGXValueArray>();
        Weights := Copy(Weights);
        for Pos := 0 to Length(Weights) - 1 do
        begin
          Weights[Pos] := TValue.From<Word>(0);
        end;
        FWeightingsTable[Index] := TValue.From<TGXValueArray>(Weights);
      end;
      FLastOutcome := 0;
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
