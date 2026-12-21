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

unit Gurux.DLMS.Objects.GXDLMSRegister;

interface

uses GXCommon,
  SysUtils,
  Rtti,
  Math,
  GXByteBuffer,
  Generics.Collections,
  Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType,
  Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.TUnit,
  TypInfo,
  Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
TGXDLMSRegister = class(TGXDLMSObject)

  FUnit : TUnit;
  FScaler : Integer;
  FValue : TValue;
  protected
  function GetScaler : double;
  procedure SetScaler(value : double);
  function IsRead(index : Integer) : Boolean;override;

  public

  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  //Scaler of COSEM Register object.
  property Scaler : double read GetScaler write SetScaler;

  //Unit of COSEM Register object.
  property &Unit : TUnit read FUnit write FUnit;

  property Value: TValue read FValue write FValue;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
  function Reset(client: IGXDLMSClient) : TArray<TBytes>;
end;

implementation

constructor TGXDLMSRegister.Create;
begin
  inherited Create(TObjectType.otRegister);
  FScaler := 0;
end;

constructor TGXDLMSRegister.Create(ln: string);
begin
  inherited Create(TObjectType.otRegister, ln, 0);
  FScaler := 0;
end;

constructor TGXDLMSRegister.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otRegister, ln, sn);
  FScaler := 0;
end;

destructor TGXDLMSRegister.Destroy;
begin
  inherited;
  if FValue.IsObject then
    FValue.AsObject.Free
  else
    FValue := Nil;
end;

function TGXDLMSRegister.GetScaler : double;
begin
  Result := Math.Power(10, FScaler);
end;

procedure TGXDLMSRegister.SetScaler(value : double);
begin
  FScaler := Round(Math.Log10(value));
end;

function TGXDLMSRegister.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FValue,
  'Scaler: ' + FloatToStr(GetScaler()) + ' Unit: ' + TGXCommon.UnitToString(FUnit));
end;

function TGXDLMSRegister.IsRead(index : Integer) : Boolean;
begin
  if index = 3 Then
    Result := FUnit <> TUnit.utNone
  else
    Result := inherited IsRead(index);
end;

function TGXDLMSRegister.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //ScalerUnit
    if All or Not IsRead(3) then
      items.Add(3);
    //Value
    if All or CanRead(2) then
      items.Add(2);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSRegister.GetAttributeCount: Integer;
begin
  Result := 3;
end;

function TGXDLMSRegister.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSRegister.GetDataType(index: Integer): TDataType;
begin
 if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if (index = 2) then
  begin
    Result := inherited GetDataType(index);
  end
  else if index = 3 then
  begin
    Result := TDataType.dtStructure;
  end
  else if (index = 4) and (ObjectType = TObjectType.otExtendedRegister) then
  begin
    Result := inherited GetDataType(index);
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSRegister.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  tmp: TBytes;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 then
  begin
    //If client set new value.
    if (FScaler <> 0) and not FValue.IsEmpty Then
    begin
      Result := TValue.From<Double>(FValue.AsCurrency / Scaler);
    end
    else
      Result := FValue;
  end
  else if e.Index = 3 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(2);
      TGXCommon.SetData(data, TDataType.dtInt8, FScaler);
      TGXCommon.SetData(data, TDataType.dtEnum, Integer(FUnit));
      tmp := data.ToArray();
    finally
      data.Free;
    end;
    Result := TValue.From<TBytes>(tmp);
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSRegister.SetValue(e: TValueEventArgs);
var
  arr : TArray<TValue>;
begin
  if (e.Index = 1) then
  begin
   FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 then
  begin
    try
      if (FScaler <> 0) and TGXCommon.IsNumeric(e.Value) Then
        FValue := e.Value.AsCurrency * Self.Scaler
      else
        FValue := e.Value;
    except
      on ex: Exception do
      //Sometimes scaler is set for wrong Object type.
      FValue := e.Value;
    end;
  end
  else if e.Index = 3 then
  begin
    if e.Value.IsEmpty then
    begin
      FScaler := 1;
      FUnit := TUnit.utNone;
    end
    else
    begin
      arr := e.Value.AsType<TGXValueArray>();
      if System.Length(arr) <> 2 then
        raise Exception.Create('SetValue failed. Invalid scaler unit value.');
      FScaler := arr[0].AsInteger;
      FUnit := TUnit(arr[1].AsInteger and $FF);
    end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSRegister.Reset(client: IGXDLMSClient) : TArray<TBytes>;
begin
  Result := client.Method(Self, 1, 0, TDataType.dtInt8);
end;

function TGXDLMSRegister.Invoke(e: TValueEventArgs): TBytes;
begin
  // Resets the value to the default value.
  // The default value is an instance specific constant.
  if e.Index = 1 then
    FValue := TValue.Empty
  else
    raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
