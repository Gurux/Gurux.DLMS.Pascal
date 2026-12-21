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

unit Gurux.DLMS.Objects.GXDLMSCompactData;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSCaptureObject,
Gurux.DLMS.GXDLMSObject, Gurux.DLMS.CaptureMethod, GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TGXDLMSCompactData = class(TGXDLMSObject)
private
  FBuffer: TBytes;
  FCaptureObjects : TObjectList<TGXDLMSCaptureObject>;
  FTemplateId: BYTE;
  FTemplateDescription: TBytes;
  FCaptureMethod: TCaptureMethod;
  // Returns captured objects.
  function GetCaptureObjects(): TBytes;
  procedure SetCaptureObjects(e: TValueEventArgs);
public
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  //Compact buffer.
  property Buffer: TBytes read FBuffer write FBuffer;
  //Captured Objects.
  property CaptureObjects: TObjectList<TGXDLMSCaptureObject> read FCaptureObjects write FCaptureObjects;
  //Template ID.
  property TemplateId: BYTE read FTemplateId write FTemplateId;
  //Template description.
  property TemplateDescription: TBytes read FTemplateDescription write FTemplateDescription;
  //Capture method.
  property CaptureMethod: TCaptureMethod read FCaptureMethod write FCaptureMethod;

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
uses GXObjectFactory, Gurux.DLMS.Objects.GXCosemValue;

type
  // Named specialization for checked TValue boxing.
  TGXCompactDataBoxed1 = TObjectList<TGXDLMSCaptureObject>;


constructor TGXDLMSCompactData.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSCompactData.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSCompactData.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otCompactData, ln, sn);
  FCaptureObjects := TObjectList<TGXDLMSCaptureObject>.Create(True);
end;

function TGXDLMSCompactData.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TBytes>(FBuffer),
          TValue.From<TGXCompactDataBoxed1>(FCaptureObjects),
          FTemplateId, TValue.From<TBytes>(FTemplateDescription),
          TValue.From<TCaptureMethod>(FCaptureMethod));
end;

function TGXDLMSCompactData.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    // Buffer
    if All or CanRead(2) then
      items.Add(2);
    // CaptureObjects
    if All or CanRead(3) then
      items.Add(3);
    // TemplateId
    if All or CanRead(4) then
      items.Add(4);
    // TemplateDescription
    if All or CanRead(5) then
      items.Add(5);
    // CaptureMethod
    if All or CanRead(6) then
      items.Add(6);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSCompactData.GetAttributeCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSCompactData.GetMethodCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSCompactData.GetDataType(index: Integer): TDataType;
begin
  case index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtArray;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtOctetString;
    6: Result := TDataType.dtEnum;
    else raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSCompactData.GetCaptureObjects(): TBytes;
var
  data : TGXByteBuffer;
  it : TGXDLMSCaptureObject;
begin
  data := TGXByteBuffer.Create;
  try
    data.SetUInt8(Integer(TDataType.dtArray));
    //Add count
    TGXCommon.SetObjectCount(CaptureObjects.Count, data);
    for it in FCaptureObjects do
    begin
        data.SetUInt8(Integer(TDataType.dtStructure));
        //Count
        if Version >= 1 then data.SetUInt8(5) else data.SetUInt8(4);
        //ClassID
        TGXCommon.SetData(data, TDataType.dtUInt16, Integer(it.Target.ObjectType));
        //LN
        TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(it.Target.LogicalName)));
        //Selected Attribute Index
        TGXCommon.SetData(data, TDataType.dtInt8, it.AttributeIndex);
        //Selected Data Index
        TGXCommon.SetData(data, TDataType.dtUInt16, it.DataIndex);
        if Version >= 1 then
        begin
          if it.Restriction.IsEmpty then
            data.SetArray(TBytes.Create(2, 2, 22, 0, 0))
          else
            data.SetArray(TGXCosemValue.Encode(TGXDLMSCaptureObject.RestrictionSchema(it.Restriction, True), it.Restriction));
        end;
    end;
    Result := data.ToArray();
  finally
    data.Free;
  end;
end;

function TGXDLMSCompactData.GetValue(e: TValueEventArgs): TValue;
begin
  case e.Index of
    1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
    2: Result := TValue.From<TBytes>(FBuffer);
    3: Result := TValue.From<TBytes>(GetCaptureObjects());
    4: Result := FTemplateId;
    5: Result := TValue.From<TBytes>(FTemplateDescription);
    6: Result := Integer(FCaptureMethod);
    else raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

procedure TGXDLMSCompactData.SetCaptureObjects(e: TValueEventArgs);
var
  it: TValue;
  ot : WORD;
  tmp : TArray<TValue>;
  ln : string;
  attributeIndex, dataIndex : Integer;
  obj : TGXDLMSObject;
  item: TGXDLMSCaptureObject;
  OwnsTarget: Boolean;
begin
  FCaptureObjects.Clear();
  for it in e.Value.AsType<TGXValueArray>() do
  begin
    tmp := it.AsType<TGXValueArray>();
    if Length(tmp) <> 4 + Ord(Version >= 1) then
      raise Exception.Create('Invalid structure format.');

    ot := tmp[0].AsInteger;
    ln := TGXDLMSObject.toLogicalName(tmp[1].ASType<TBytes>);
    attributeIndex := tmp[2].AsInteger;
    dataIndex := tmp[3].AsInteger;
    obj := e.Settings.Objects.FindByLN(TObjectType(ot), ln);
    OwnsTarget := obj = nil;
    if OwnsTarget then
    begin
      obj := TGXObjectFactory.CreateObject(ot);
      obj.LogicalName := ln;
    end;
    item := TGXDLMSCaptureObject.Create(obj, attributeIndex, dataIndex, OwnsTarget);
    try
      if Version >= 1 then
        item.Restriction := TGXCosemValue.Normalize(TGXDLMSCaptureObject.RestrictionSchema(tmp[4], True), tmp[4]);
      FCaptureObjects.Add(item);
    except
      item.Free;
      raise;
    end;
  end;
end;

procedure TGXDLMSCompactData.SetValue(e: TValueEventArgs);
begin
  case e.Index of
    1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
    2:
        if (e.Value.IsType<TBytes>()) Then
          FBuffer := e.Value.ASType<TBytes>
        else if (e.Value.IsType<String>()) Then
          FBuffer := TGXByteBuffer.HexToBytes(e.Value.ASType<String>);
    3: SetCaptureObjects(e);
    4: FTemplateId := e.Value.AsInteger;
    5: FTemplateDescription := e.Value.ASType<TBytes>;
    6: FCaptureMethod := TCaptureMethod(e.Value.AsInteger);
    else raise Exception.Create('SetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSCompactData.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
