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

/// COSEM interface class 127: SchcLpwanDiagnostic.
unit Gurux.DLMS.Objects.GXDLMSSchcLpwanDiagnostic;

interface

uses SysUtils, Rtti, GXCommon, Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  /// SchcLpwanDiagnostic attributes in COSEM order. Instances are not thread safe.
  /// Arrays contain native TValue fields in protocol order and are reference
  /// counted. Object-valued CHOICE alternatives remain caller owned.
  TGXDLMSSchcLpwanDiagnostic = class(TGXDLMSObject)
  private
    FPacketsTxCounter: UInt32;
    FPacketsRxCounter: UInt32;
    FFragmentsTxCounter: UInt32;
    FFragmentsRxCounter: UInt32;
    FAckTxCounter: UInt32;
    FAckRxCounter: UInt32;
    function ValueSchema(Index: Integer): string;
  public
    /// Creates the standard logical-name instance; caller frees the object.
    constructor Create; overload;
    /// Creates an instance with a six-component OBIS logical name.
    constructor Create(ln: string); overload;
    /// Creates an instance with logical name ln and short-name base sn (or zero).
    constructor Create(ln: string; sn: Word); overload;
    /// COSEM attribute 2: PacketsTxCounter. Wire type UInt32.
    property PacketsTxCounter: UInt32 read FPacketsTxCounter write FPacketsTxCounter;
    /// COSEM attribute 3: PacketsRxCounter. Wire type UInt32.
    property PacketsRxCounter: UInt32 read FPacketsRxCounter write FPacketsRxCounter;
    /// COSEM attribute 4: FragmentsTxCounter. Wire type UInt32.
    property FragmentsTxCounter: UInt32 read FFragmentsTxCounter write FFragmentsTxCounter;
    /// COSEM attribute 5: FragmentsRxCounter. Wire type UInt32.
    property FragmentsRxCounter: UInt32 read FFragmentsRxCounter write FFragmentsRxCounter;
    /// COSEM attribute 6: AckTxCounter. Wire type UInt32.
    property AckTxCounter: UInt32 read FAckTxCounter write FAckTxCounter;
    /// COSEM attribute 7: AckRxCounter. Wire type UInt32.
    property AckRxCounter: UInt32 read FAckRxCounter write FAckRxCounter;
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
    /// Builds COSEM action 1 (Reset); caller transmits returned frames.
    function Reset(Client: IGXDLMSClient): TArray<TBytes>;
    /// Handles server actions; unsupported actions report ReadWriteDenied.
    function Invoke(e: TValueEventArgs): TBytes; override;
  end;

implementation

uses Gurux.DLMS.ErrorCode;

resourcestring
  SInvalidAttributeIndex = 'Invalid COSEM attribute index.';

constructor TGXDLMSSchcLpwanDiagnostic.Create;
begin
  Create('0.0.25.13.0.255', 0);
end;

constructor TGXDLMSSchcLpwanDiagnostic.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSSchcLpwanDiagnostic.Create(ln: string; sn: Word);
begin
  inherited Create(TObjectType.otSchcLpwanDiagnostic, ln, sn);
  Version := 0;


end;

function TGXDLMSSchcLpwanDiagnostic.ValueSchema(Index: Integer): string;
begin

  case Index of
    1: Result := '9';
    2: Result := '6';
    3: Result := '6';
    4: Result := '6';
    5: Result := '6';
    6: Result := '6';
    7: Result := '6';
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSchcLpwanDiagnostic.GetAttributeCount: Integer;
begin
  Result := 7;
end;

function TGXDLMSSchcLpwanDiagnostic.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSSchcLpwanDiagnostic.GetDataType(Index: Integer): TDataType;
begin
  if (Index < 1) or (Index > GetAttributeCount) then
  begin
    raise EArgumentException.Create(SInvalidAttributeIndex);
  end;

  case Index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtUInt32;
    3: Result := TDataType.dtUInt32;
    4: Result := TDataType.dtUInt32;
    5: Result := TDataType.dtUInt32;
    6: Result := TDataType.dtUInt32;
    7: Result := TDataType.dtUInt32;
    else raise EArgumentException.Create(SInvalidAttributeIndex);
  end;
end;

function TGXDLMSSchcLpwanDiagnostic.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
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

function TGXDLMSSchcLpwanDiagnostic.GetValues: TArray<TValue>;
var
  Index: Integer;
begin
  SetLength(Result, GetAttributeCount);
  Result[0] := FLogicalName;
  for Index := 2 to Length(Result) do
  begin
    case Index of
    2: Result[1] := FPacketsTxCounter;
    3: Result[2] := FPacketsRxCounter;
    4: Result[3] := FFragmentsTxCounter;
    5: Result[4] := FFragmentsRxCounter;
    6: Result[5] := FAckTxCounter;
    7: Result[6] := FAckRxCounter;
    end;
  end;
end;

function TGXDLMSSchcLpwanDiagnostic.GetValue(e: TValueEventArgs): TValue;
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
    2: Result := FPacketsTxCounter;
    3: Result := FPacketsRxCounter;
    4: Result := FFragmentsTxCounter;
    5: Result := FFragmentsRxCounter;
    6: Result := FAckTxCounter;
    7: Result := FAckRxCounter;
  end;
end;

procedure TGXDLMSSchcLpwanDiagnostic.SetValue(e: TValueEventArgs);
begin
  if (e.Index < 1) or (e.Index > GetAttributeCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: FPacketsTxCounter := TGXCosemValue.Normalize(ValueSchema(2), e.Value).AsType<UInt32>();
    3: FPacketsRxCounter := TGXCosemValue.Normalize(ValueSchema(3), e.Value).AsType<UInt32>();
    4: FFragmentsTxCounter := TGXCosemValue.Normalize(ValueSchema(4), e.Value).AsType<UInt32>();
    5: FFragmentsRxCounter := TGXCosemValue.Normalize(ValueSchema(5), e.Value).AsType<UInt32>();
    6: FAckTxCounter := TGXCosemValue.Normalize(ValueSchema(6), e.Value).AsType<UInt32>();
    7: FAckRxCounter := TGXCosemValue.Normalize(ValueSchema(7), e.Value).AsType<UInt32>();
    end;
  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

function TGXDLMSSchcLpwanDiagnostic.Request(Client: IGXDLMSClient; MethodIndex: Integer;
  const Parameters: TValue; ParameterType: TDataType): TArray<TBytes>;
begin
  if (Client = nil) or (MethodIndex < 1) or (MethodIndex > GetMethodCount) then
    raise EArgumentException.Create(SInvalidAttributeIndex);
  Result := Client.Method(Self, MethodIndex, Parameters, ParameterType);
end;

function TGXDLMSSchcLpwanDiagnostic.Reset(Client: IGXDLMSClient): TArray<TBytes>;
begin
  Result := Request(Client, 1, TValue.From<ShortInt>(0), TDataType.dtInt8);
end;

function TGXDLMSSchcLpwanDiagnostic.Invoke(e: TValueEventArgs): TBytes;
begin
  Result := nil;
  if (e.Index < 1) or (e.Index > GetMethodCount) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  try
    if e.Parameters.IsEmpty or (e.Parameters.AsInt64 <> 0) then
    begin
      e.Error := TErrorCode.ecUnmatchedType;
      Exit;
    end;
    FPacketsTxCounter := 0;
    FPacketsRxCounter := 0;
    FFragmentsTxCounter := 0;
    FFragmentsRxCounter := 0;
    FAckTxCounter := 0;
    FAckRxCounter := 0;

  except
    on Ex: EArgumentException do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: ERangeError do e.Error := TErrorCode.ecUnmatchedType;
    on Ex: EInvalidCast do e.Error := TErrorCode.ecUnmatchedType;
  end;
end;

end.
