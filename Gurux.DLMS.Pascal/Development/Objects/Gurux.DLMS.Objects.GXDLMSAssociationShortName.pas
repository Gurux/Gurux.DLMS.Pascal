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

unit Gurux.DLMS.Objects.GXDLMSAssociationShortName;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXAttributeCollection,
Gurux.DLMS.AccessMode, Gurux.DLMS.MethodAccessMode, GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TGXDLMSAssociationShortName = class(TGXDLMSObject)
  FObjectList: TGXDLMSObjectCollection;
  FSecuritySetupReference : TValue;

  procedure UpdateAccessRights(buff : TArray<TValue>);

  procedure GetAccessRights(item : TGXDLMSObject; data : TGXByteBuffer);

  destructor Destroy; override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property ObjectList: TGXDLMSObjectCollection read FObjectList;

  property SecuritySetupReference: TValue read FSecuritySetupReference write FSecuritySetupReference;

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

uses GXObjectFactory;

constructor TGXDLMSAssociationShortName.Create;
begin
  Create('0.0.40.0.0.255', $FA00);
end;

constructor TGXDLMSAssociationShortName.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSAssociationShortName.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otAssociationShortName, ln, sn);
  FObjectList := TGXDLMSObjectCollection.Create(False);
  FVersion := 2;
end;

destructor TGXDLMSAssociationShortName.Destroy;
begin
  FreeAndNil(FObjectList);
  inherited;
end;

function TGXDLMSAssociationShortName.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName,
                  FObjectList, Nil,
                  FSecuritySetupReference);
end;

function TGXDLMSAssociationShortName.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);

    //ObjectList is static and read only once.
    if Not IsRead(2) Then
      items.Add(2);

    if FVersion > 1 Then
    begin
      //AccessRightsList is static and read only once.
      if All or Not IsRead(3) Then
        items.Add(3);

      //SecuritySetupReference is static and read only once.
      if All or Not IsRead(4) Then
        items.Add(4);
    end;

    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSAssociationShortName.GetAttributeCount: Integer;
begin
 if FVersion < 2 Then
   Result := 2
 else
   Result := 4;
end;

function TGXDLMSAssociationShortName.GetMethodCount: Integer;
begin
  Result := 8;
end;

procedure TGXDLMSAssociationShortName.GetAccessRights(item : TGXDLMSObject; data : TGXByteBuffer);
var
  it : TGXDLMSAttributeSettings;
begin
  data.SetUInt8(Integer(TDataType.dtStructure));
  data.SetUInt8(3);
  TGXCommon.SetData(data, TDataType.dtUInt16, item.ShortName);
  data.SetUInt8(Integer(TDataType.dtArray));
  TGXCommon.SetObjectCount(item.FAttributes.Count,data);
  for it in item.FAttributes do
  begin
      data.SetUInt8(Integer(TDataType.dtStructure)); //attribute_access_item
      data.SetUInt8(3);
      TGXCommon.SetData(data, TDataType.dtInt8, it.Index);
      TGXCommon.SetData(data, TDataType.dtEnum, Integer(it.Access));
      TGXCommon.SetData(data, TDataType.dtNone, Nil);
  end;
  data.SetUInt8(Integer(TDataType.dtArray));
  TGXCommon.SetObjectCount(item.FMethodAttributes.Count,data);
  for it in item.FMethodAttributes do
  begin
      data.SetUInt8(Integer(TDataType.dtStructure)); //attribute_access_item
      data.SetUInt8(2);
      TGXCommon.SetData(data, TDataType.dtInt8, it.Index);
      TGXCommon.SetData(data, TDataType.dtEnum, Integer(it.MethodAccess));
  end
end;

function TGXDLMSAssociationShortName.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 Then
  begin
    Result := TDataType.dtArray;
  end
  else if index = 3 Then
  begin
    Result := TDataType.dtArray;
  end
  else if index = 4 Then
  begin
    Result := TDataType.dtOctetString;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSAssociationShortName.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  cnt : Integer;
  it : TGXDLMSObject;
  lnExists : Boolean;
begin
  if (e.Index = 1) then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      //Add count
      cnt := ObjectList.Count;
      TGXCommon.SetObjectCount(cnt, data);
      if cnt <> 0 then
      begin
        for it in FObjectList do
        begin
          data.SetUInt8(Integer(TDataType.dtStructure));
          data.SetUInt8(4); //Count
          TGXCommon.SetData(data, TDataType.dtInt16, it.ShortName); //base address.
          TGXCommon.SetData(data, TDataType.dtUInt16, Integer(it.ObjectType)); //ClassID
          TGXCommon.SetData(data, TDataType.dtUInt8, 0); //Version
          TGXCommon.SetData(data, TDataType.dtOctetString, it.LogicalName); //LN
        end;
        if FObjectList.FindBySN(ShortName) = Nil Then
        begin
          data.SetUInt8(Integer(TDataType.dtStructure));
          data.SetUInt8(4); //Count
          TGXCommon.SetData(data, TDataType.dtInt16, FShortName); //base address.
          TGXCommon.SetData(data, TDataType.dtUInt16, Integer(FObjectType)); //ClassID
          TGXCommon.SetData(data, TDataType.dtUInt8, 0); //Version
          TGXCommon.SetData(data, TDataType.dtOctetString, LogicalName); //LN
        end
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else if e.Index = 3 Then
  begin
    lnExists := FObjectList.FindBySN(FShortName) <> Nil;
    //Add count
    cnt := ObjectList.Count;
    if Not lnExists Then
      cnt := cnt + 1;

    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      TGXCommon.SetObjectCount(cnt, data);
      for it in FObjectList do
        GetAccessRights(it, data);

      if Not lnExists Then
        GetAccessRights(Self, data);
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else if e.Index = 4 Then
  begin

  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSAssociationShortName.UpdateAccessRights(buff : TArray<TValue>);
var
  obj : TGXDLMSObject;
  tmp, access, it : TValue;
  sn : Word;
  id, mode : Integer;
begin
  for access in buff do
  begin
      sn := access.GetArrayElement(0).AsType<TValue>().AsInteger;
      obj := FObjectList.FindBySN(sn);
      if obj <> Nil Then
      begin
        for it in access.GetArrayElement(1).AsType<TValue>().AsType<TGXValueArray>() do
        begin
          id := it.GetArrayElement(0).AsType<TValue>().AsInteger;
          mode := it.GetArrayElement(1).AsType<TValue>().AsInteger;
          obj.SetAccess(id, TAccessMode(mode));
        end;
        if access.GetArrayLength = 3 Then
          for it in access.GetArrayElement(2).AsType<TValue>().AsType<TGXValueArray>() do
          begin
            id := it.GetArrayElement(0).AsType<TValue>().AsInteger;
            tmp := it.GetArrayElement(1).AsType<TValue>();
            //If version is 0.
            if (tmp.IsType<Boolean>()) then
            begin
               if tmp.AsBoolean then
                mode := 1
               else
                mode := 0
            end
            else //If version is 1.
              mode := tmp.AsInteger;
            obj.SetMethodAccess(id, TMethodAccessMode(mode));
          end;
      end;
  end;
end;

procedure TGXDLMSAssociationShortName.SetValue(e: TValueEventArgs);
var
  item : TValue;
  sn : Word;
  pos : Integer;
  ln : String;
  obj : TGXDLMSObject;
  it : TGXDLMSObject;
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FObjectList.Clear();
    if Not e.Value.IsEmpty Then
    begin
      for item in e.Value.AsType<TGXValueArray>() do
      begin
        sn := (item.GetArrayElement(0).AsType<TValue>().AsInteger) and $FFFF;
        //Skip tp := TObjectType(item.GetArrayElement(1).AsType<TValue>().AsInteger);
        //Skip version := item.GetArrayElement(2).AsType<TValue>().AsInteger;
        ln := TGXDLMSObject.toLogicalName(item.GetArrayElement(3).AsType<TValue>().AsType<TBytes>());
        obj := e.Settings.Objects.FindBySN(sn);
        if obj <> Nil Then
          FObjectList.Add(obj);
      end
    end;
  end
  else if e.Index = 3 Then
  begin
    if e.Value.IsEmpty Then
    begin
      for it in FObjectList do
      begin
        for pos := 1 to it.GetAttributeCount() do
          it.SetAccess(pos, TAccessMode.NoAccess);
      end
    end
    else
      UpdateAccessRights(e.Value.AsType<TGXValueArray>());
  end
  else if e.Index = 4 Then
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSAssociationShortName.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
