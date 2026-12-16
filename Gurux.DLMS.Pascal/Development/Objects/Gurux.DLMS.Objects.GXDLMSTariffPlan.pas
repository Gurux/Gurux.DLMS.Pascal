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

/// COSEM interface class 8192: TariffPlan.
unit Gurux.DLMS.Objects.GXDLMSTariffPlan;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue,
  Gurux.DLMS.Compatibility;

type
  /// TariffPlan attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSTariffPlan = class(TGXDLMSObject)
  private
    FCalendarName: string;
    FEnabled: Boolean;
    FPlan: TArray<TValue>;
    FActivationTime: TArray<TValue>;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: CalendarName. Wire type OctetString.
    property CalendarName: string read FCalendarName write FCalendarName;
    /// COSEM attribute 3: Enabled. Wire type Boolean.
    property Enabled: Boolean read FEnabled write FEnabled;
    /// COSEM attribute 4: Plan. Zero-based native fields; AXDR schema s(17,a(s(17,17,a(17),a(17),a(17))),4,a(18)). Managed arrays; no object ownership.
    property Plan: TArray<TValue> read FPlan write FPlan;
    /// COSEM attribute 5: ActivationTime. Zero-based native fields; AXDR schema s(9,9). Managed arrays; no object ownership.
    property ActivationTime: TArray<TValue> read FActivationTime write FActivationTime;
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

constructor TGXDLMSTariffPlan.Create;
begin
  Create('0.0.94.39.21.101', 0);
end;

constructor TGXDLMSTariffPlan.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSTariffPlan.Create(ln: string; sn: Word);
var
  Season, Intervals, Seasons: TArray<TValue>;
  Index: Integer;
begin
  inherited Create(TObjectType.otTariffPlan, ln, sn);
  Version := 0;

  FPlan := TGXCosemValue.DefaultValue('s(17,a(s(17,17,a(17),a(17),a(17))),4,a(18))').AsType<TGXValueArray>();
  SetLength(Intervals, 5);
  for Index := 0 to Length(Intervals) - 1 do
    Intervals[Index] := TValue.From<Byte>(0);
  SetLength(Season, 5);
  Season[0] := TValue.From<Byte>(0);
  Season[1] := TValue.From<Byte>(0);
  for Index := 2 to 4 do
    Season[Index] := TValue.From<TGXValueArray>(Intervals);
  SetLength(Seasons, 2);
  Seasons[0] := TValue.From<TGXValueArray>(Season);
  Seasons[1] := TValue.From<TGXValueArray>(Season);
  FPlan[1] := TValue.From<TGXValueArray>(Seasons);
  // 16-bit recurring holiday mask, all holidays disabled.
  FPlan[2] := '0000000000000000';
  FActivationTime := TGXCosemValue.DefaultValue('s(9,9)').AsType<TGXValueArray>();
end;

function TGXDLMSTariffPlan.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '9';
    3: Result := '3';
    4: Result := 's(17,a(s(17,17,a(17),a(17),a(17))),4,a(18))';
    5: Result := 's(9,9)';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSTariffPlan.GetAttributeCount: Integer;
begin
  Result := 5;
end;

function TGXDLMSTariffPlan.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSTariffPlan.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtBoolean;
    4: Result := TDataType.dtStructure;
    5: Result := TDataType.dtStructure;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSTariffPlan.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSTariffPlan.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FCalendarName;
    3: Result[2] := FEnabled;
    4: Result[3] := TValue.From<TGXValueArray>(FPlan);
    5: Result[4] := TValue.From<TGXValueArray>(FActivationTime);
    end;
  end;
end;

function TGXDLMSTariffPlan.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := TValue.From<TBytes>(TEncoding.ASCII.GetBytes(FCalendarName));
    3: Result := FEnabled;
    4: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(4), TValue.From<TGXValueArray>(FPlan)));
    end;
    5: begin
      e.ByteArray := True;
      Result := TValue.From<TBytes>(TGXCosemValue.Encode(ValueSchema(5), TValue.From<TGXValueArray>(FActivationTime)));
    end;
  end;
end;

procedure TGXDLMSTariffPlan.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: if (e.Value.IsType<TBytes>()) then
      FCalendarName := TEncoding.ASCII.GetString(e.Value.AsType<TBytes>())
    else
      FCalendarName := e.Value.AsString;
    3: FEnabled := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<Boolean>();
    4: FPlan := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<TGXValueArray>();
    5: FActivationTime := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<TGXValueArray>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSTariffPlan.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  e.Error := TErrorCode.ecReadWriteDenied;
end;

end.
