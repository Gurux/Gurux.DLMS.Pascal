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

unit Gurux.DLMS.Objects.GXDLMSSapAssignment;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType,
Gurux.DLMS.DataType,
Gurux.DLMS.GXDLMSObject,
GXByteBuffer,
Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
TGXDLMSSapAssignment = class(TGXDLMSObject)
  FSapAssignmentList: TList<TPair<Word, string>>;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;

  public

  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property SapAssignmentList: TList<TPair<Word, string>> read FSapAssignmentList;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  //Add new SAP item.
  function AddSap(client: IGXDLMSClient; id: UInt16; name: string) : TArray<TBytes>;
  //Remove SAP item.
  function RemoveSap(client: IGXDLMSClient; name: string) : TArray<TBytes>;

end;

implementation

type
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXSapAssignmentCollection1 = TList<TPair<Word, string>>;


constructor TGXDLMSSapAssignment.Create;
begin
  inherited Create(TObjectType.otSapAssignment, '0.0.41.0.0.255', 0);
  FSapAssignmentList := TGXSapAssignmentCollection1.Create();
end;

constructor TGXDLMSSapAssignment.Create(ln: string);
begin
  inherited Create(TObjectType.otSapAssignment, ln, 0);
  FSapAssignmentList := TGXSapAssignmentCollection1.Create();
end;

constructor TGXDLMSSapAssignment.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otSapAssignment, ln, 0);
  FSapAssignmentList := TGXSapAssignmentCollection1.Create();
end;

destructor TGXDLMSSapAssignment.Destroy;
begin
  inherited;
  FreeAndNil(FSapAssignmentList);
end;


function TGXDLMSSapAssignment.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FSapAssignmentList);
end;

function TGXDLMSSapAssignment.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //SapAssignmentList
    if All or Not IsRead(2) Then
      items.Add(2);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSSapAssignment.GetAttributeCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSSapAssignment.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSSapAssignment.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 Then
  begin
    Result := TDataType.dtArray;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSSapAssignment.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  it : TPair<Word, string>;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    data := TGXByteBuffer.Create;
    try
      if SapAssignmentList = Nil Then
        TGXCommon.SetObjectCount(0, data)
      else
      begin
        data.SetUInt8(Integer(TDataType.dtArray));
        //Add count
        TGXCommon.SetObjectCount(FSapAssignmentList.Count, data);
        for it in FSapAssignmentList do
        begin
            data.SetUInt8(Integer(TDataType.dtStructure));
            data.SetUInt8(2); //Count
            TGXCommon.SetData(data, TDataType.dtUInt16, it.Key);
            TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetBytes(it.Value)));
        end;
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSSapAssignment.SetValue(e: TValueEventArgs);
var
  item, tmp : TValue;
  str : string;
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if (e.Index = 2) then
  begin
    FSapAssignmentList.Clear();
    if Not e.Value.IsEmpty Then
    begin
        for item in e.Value.AsType<TGXValueArray>() do
        begin
          tmp := item.GetArrayElement(1).AsType<TValue>();
          if (tmp.IsType<TBytes>()) Then
            str := TGXCommon.ChangeType(tmp.AsType<TBytes>(), TDataType.dtString).ToString()
          else
            str := tmp.ToString;
          FSapAssignmentList.Add(TPair<Word, string>.Create(item.GetArrayElement(0).AsType<TValue>().AsInteger, str));
        end;
    end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSSapAssignment.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

function TGXDLMSSapAssignment.AddSap(client: IGXDLMSClient; id: UInt16; name: string) : TArray<TBytes>;
var
  data: TGXByteBuffer;
begin
  try
    data := TGXByteBuffer.Create();
    data.SetUInt8(BYTE(TDataType.dtStructure));
    //Add structure size.
    data.SetUInt8(2);
    TGXCommon.SetData(data, TDataType.dtUInt16, id);
    TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetBytes(name)));
    Result := client.Method(Self, 1, TValue.From<TBytes>(data.ToArray()), TDataType.dtArray);
  finally
    FreeAndNil(data);
  end;
end;

function TGXDLMSSapAssignment.RemoveSap(client: IGXDLMSClient; name: string) : TArray<TBytes>;
var
  data: TGXByteBuffer;
begin
  try
    data := TGXByteBuffer.Create();
    data.SetUInt8(BYTE(TDataType.dtStructure));
    //Add structure size.
    data.SetUInt8(2);
    TGXCommon.SetData(data, TDataType.dtUInt16, 0);
    TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetBytes(name)));
    Result := client.Method(Self, 1, TValue.From<TBytes>(data.ToArray()), TDataType.dtArray);
  finally
    FreeAndNil(data);
  end;
end;

end.
