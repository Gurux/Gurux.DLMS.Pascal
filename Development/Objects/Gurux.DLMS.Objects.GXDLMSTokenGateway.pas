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

unit Gurux.DLMS.Objects.GXDLMSTokenGateway;

interface

uses GXCommon,
  SysUtils,
  Rtti,
  Generics.Collections,
  Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType,
  Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.GXDateTime,
  Gurux.DLMS.GXBitString,
  Gurux.DLMS.TokenDelivery,
  Gurux.DLMS.TokenStatusCode,
  GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TGXDLMSTokenGateway = class(TGXDLMSObject)
private
    {
     Token.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FToken: TBytes;

    {
     Time.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FTime: TGXDateTime;

    {
     Descriptions.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FDescriptions: TArray<string>;

    {
     Token Delivery method.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FDeliveryMethod: TTokenDelivery;

    {
     Token status code.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FStatusCode: TTokenStatusCode;

    {
     Token data value.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
     }
    FDataValue: string;

  public
    constructor Create; overload;
    constructor Create(ln: string); overload;
    constructor Create(ln: string; sn: UInt16); overload;
    destructor Destroy; override;

  {
   Token.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
   property Token: TBytes read FToken write FToken;

  {
   Time.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
   property Time: TGXDateTime read FTime write FTime;

  {
   Descriptions.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
   property Descriptions: TArray<string> read FDescriptions write FDescriptions;

  {
   Token Delivery method.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
   property DeliveryMethod: TTokenDelivery read FDeliveryMethod write FDeliveryMethod;

  {
   Token status code.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
   property StatusCode: TTokenStatusCode read FStatusCode write FStatusCode;

  {
   Token data value.
   Online help:
   http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSTokenGateway
   }
  property DataValue: string read FDataValue write FDataValue;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
end;

implementation

type
  // Named specialization for checked TValue boxing.
  TGXTokenGatewayBoxed1 = TArray<string>;


constructor TGXDLMSTokenGateway.Create;
begin
  Create('0.0.19.40.0.255', 0);
end;

constructor TGXDLMSTokenGateway.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSTokenGateway.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otTokenGateway, ln, sn);
end;

destructor TGXDLMSTokenGateway.Destroy;
begin
  inherited;
  FToken := Nil;
  FreeandNil(FTime);
  FDescriptions := Nil
end;

function TGXDLMSTokenGateway.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TBytes>(FToken), FTime, TValue.From<TGXTokenGatewayBoxed1>(FDescriptions),
  TValue.From<TTokenDelivery>(FDeliveryMethod), TValue.From<TGXValueArray>(TArray<TValue>.Create(Integer(FStatusCode), TValue.From<string>(FDataValue))));
end;

function TGXDLMSTokenGateway.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //Token
    if All or CanRead(2) Then
      items.Add(2);
    //Time
    if All or CanRead(3) Then
      items.Add(3);
    //Description
    if All or CanRead(4) Then
      items.Add(4);
    //DeliveryMethod
    if All or CanRead(5) Then
      items.Add(5);
    //Status
    if All or CanRead(6) Then
      items.Add(6);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSTokenGateway.GetAttributeCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSTokenGateway.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSTokenGateway.GetDataType(index: Integer): TDataType;
begin
  case index Of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtOctetString;
    4: Result := TDataType.dtArray;
    5: Result := TDataType.dtEnum;
    6: Result := TDataType.dtStructure;
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSTokenGateway.GetValue(e: TValueEventArgs): TValue;
var
  bb: TGXByteBuffer;
  it: string;
begin
  case e.Index Of
      1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
      2: Result := TValue.From<TBytes>(FToken);
      3: Result := FTime;
      4:
      begin
        bb := TGXByteBuffer.Create();
        try
          bb.SetUInt8(Integer(TDataType.dtArray));
          bb.SetUInt8(Length(FDescriptions));
          for it in FDescriptions do
          begin
              bb.SetUInt8(Integer(TDataType.dtOctetString));
              bb.SetUInt8(it.Length);
              bb.SetArray(TGXCommon.GetBytes(it));
          end;
          Result := TValue.From<TBytes>(bb.ToArray());
        finally
          FreeAndNil(bb);
        end;
      end;
      5: Result := Integer(FDeliveryMethod);
      6:
      begin
        bb := TGXByteBuffer.Create();
        try
          bb.SetUInt8(Integer(TDataType.dtStructure));
          bb.SetUInt8(2);
          TGXCommon.SetData(bb, TDataType.dtEnum, Integer(FStatusCode));
          TGXCommon.SetData(bb, TDataType.dtBitString, DataValue);
          Result := TValue.From<TBytes>(bb.ToArray());
        finally
          FreeAndNil(bb);
        end;
      end
      else
       raise Exception.Create('GetValue failed. Invalid attribute index.');
    end;
end;

procedure TGXDLMSTokenGateway.SetValue(e: TValueEventArgs);
var
  it : TValue;
  list: TList<string>;
begin
  case e.Index Of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2: Token := e.Value.AsType<TBytes>();
    3:
    begin
      FreeAndNil(FTime);
      if e.Value.IsEmpty Then
        FTime := TGXDateTime.Create(TGXDateTime.MinDateTime)
      else
        begin
          if (e.Value.IsType<TBytes>()) Then
            e.Value := TGXCommon.ChangeType(e.Value.AsType<TBytes>(), TDataType.dtDateTime);
          FTime := e.Value.AsType<TGXDateTime>();
        end;
    end;
    4:
    begin
      FDescriptions := Nil;
      if Not e.Value.IsEmpty Then
        begin
          list := TList<string>.Create;
          try
            for it in e.Value.AsType<TGXValueArray>() do
              list.Add(TEncoding.ASCII.GetString(it.AsType<TBytes>()));

            FDescriptions := list.ToArray();
          finally
            FreeAndNil(list);
          end;
        end;
    end;
    5: FDeliveryMethod := TTokenDelivery(e.Value.AsInteger);
    6:
    begin
      FStatusCode := TTokenStatusCode(e.Value.GetArrayElement(0).AsType<TValue>().AsInteger);
      FDataValue := e.Value.GetArrayElement(1).AsType<TValue>().AsType<TGXBitString>().ToString();
    end;
    else
      raise Exception.Create('SetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSTokenGateway.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
