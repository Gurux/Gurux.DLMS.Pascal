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

unit Gurux.DLMS.Objects.GXDLMSScriptTable;

interface

uses GXCommon, SysUtils, Rtti,
Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDLMSScriptAction, Gurux.DLMS.GXDLMSScriptActionType,
GXByteBuffer, Gurux.DLMS.Objects.GXDLMSScript,
Gurux.DLMS.GXDLMSClient,
  Gurux.DLMS.Compatibility;

type
  TGXDLMSScriptTable = class(TGXDLMSObject)
  private
  FScripts: TObjectList<TGXDLMSScript>;

  public
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  destructor Destroy;override;

  property Scripts: TObjectList<TGXDLMSScript> read FScripts;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;

  // Executes selected script by id.
  // client: DLMS client.
  // scriptId: Executed script id.
  // Returns action bytes.
  function Execute(
      client: TGXDLMSClient;
      scriptId: UInt16): TArray<TBytes>;
end;

implementation

type
  // Named specialization for checked TValue boxing.
  TGXScriptTableBoxed1 = TArray<TGXDLMSScript>;


constructor TGXDLMSScriptTable.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSScriptTable.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSScriptTable.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otScriptTable, ln, 0);
  FScripts := TObjectList<TGXDLMSScript>.Create();
end;

destructor TGXDLMSScriptTable.Destroy;
begin
  inherited;
  FreeAndNil(FScripts);
end;

// Executes selected script by id.
// client: DLMS client.
// scriptId: Executed script id.
// Returns action bytes.
function TGXDLMSScriptTable.Execute(client: TGXDLMSClient; scriptId: UInt16): TArray<TBytes>;
begin
  Result := client.Method(Self, 1, scriptId, TDataType.dtUInt16);
end;

function TGXDLMSScriptTable.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TGXScriptTableBoxed1>(FScripts.ToArray()));
end;

function TGXDLMSScriptTable.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //Scripts
    if All or Not IsRead(2) Then
      items.Add(2);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSScriptTable.GetAttributeCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSScriptTable.GetMethodCount: Integer;
begin
  Result := 1;
end;

function TGXDLMSScriptTable.GetDataType(index: Integer): TDataType;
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

function TGXDLMSScriptTable.GetValue(e: TValueEventArgs): TValue;
var
  cnt : Integer;
  data : TGXByteBuffer;
  a : TGXDLMSScriptAction;
  s : TGXDLMSScript;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    cnt := FScripts.Count;
    data := TGXByteBuffer.Create();
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      //Add count
      TGXCommon.SetObjectCount(cnt, data);
      if cnt <> 0 Then
      begin
        for s in Scripts do
        begin
          data.SetUInt8(Integer(TDataType.dtStructure));
          data.SetUInt8(2); //Count
          TGXCommon.SetData(data, TDataType.dtUInt16, s.ID); //Script_identifier:
          data.SetUInt8(Integer(TDataType.dtArray));
          data.SetUInt8(s.Actions.Count); //Count
          for a in s.Actions do
          begin
            data.SetUInt8(Integer(TDataType.dtArray));
            data.SetUInt8(5); //Count
            TGXCommon.SetData(data, TDataType.dtEnum, Integer(a.&Type)); //service_id
            TGXCommon.SetData(data, TDataType.dtUInt16, Integer(a.ObjectType)); //class_id
            TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(a.LogicalName))); //logical_name
            TGXCommon.SetData(data, TDataType.dtInt8, a.Index); //index
            TGXCommon.SetData(data, TGXCommon.GetDLMSDataType(a.Parameter), a.Parameter); //parameter
          end;
        end
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSScriptTable.SetValue(e: TValueEventArgs);
var
  it: TGXDLMSScriptAction;
  item, item2: TValue;
  s: TGXDLMSScript;
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FScripts.Clear();
    //xemex do not return values as table as it should be.
    if e.Value.IsArray Then
    begin
      if e.Value.GetArrayElement(0).AsType<TValue>().IsType<TGXValueArray> then
      begin
        for item in e.Value.AsType<TGXValueArray>() do
        begin
          s := TGXDLMSScript.Create();
          try
            s.ID := item.GetArrayElement(0).AsType<TValue>().AsInteger;
            if item.GetArrayLength = 2 Then
              for item2 in item.GetArrayElement(1).AsType<TValue>().AsType<TGXValueArray>() do
              begin
                it := TGXDLMSScriptAction.Create();
                try
                  it.&Type := TGXDLMSScriptActionType(item2.GetArrayElement(0).AsType<TValue>().AsInteger);
                  it.ObjectType := TObjectType(item2.GetArrayElement(1).AsType<TValue>().AsInteger);
                  it.LogicalName := TGXCommon.ToLogicalName(item2.GetArrayElement(2));
                  it.Index := item2.AsType<TValue>().GetArrayElement(3).AsType<TValue>().AsInteger;
                  it.Parameter := item2.GetArrayElement(4).AsType<TValue>();
                except
                  it.Free;
                  raise;
                end;
                s.Actions.Add(it);
              end;
          except
            s.Free;
            raise;
          end;
          FScripts.Add(s);
        end;
      end;
    end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSScriptTable.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
