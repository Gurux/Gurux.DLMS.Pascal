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

unit Gurux.DLMS.Objects.GXDLMSRegisterMonitor;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDLMSMonitoredValue, Gurux.DLMS.GXDLMSActionSet, GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TGXDLMSRegisterMonitor = class(TGXDLMSObject)
  FThresholds: TArray<TValue>;
  FMonitoredValue : TGXDLMSMonitoredValue;
  FActions : TObjectList<TGXDLMSActionSet>;

  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property Thresholds: TArray<TValue> read FThresholds write FThresholds;

  property MonitoredValue: TGXDLMSMonitoredValue read FMonitoredValue;

  property Actions: TObjectList<TGXDLMSActionSet> read FActions;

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
  TGXRegisterMonitorBoxed1 = TObjectList<TGXDLMSActionSet>;


constructor TGXDLMSRegisterMonitor.Create;
begin
  inherited Create(TObjectType.otRegisterMonitor);
  FMonitoredValue := TGXDLMSMonitoredValue.Create();
  FActions := TObjectList<TGXDLMSActionSet>.Create();
end;

constructor TGXDLMSRegisterMonitor.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSRegisterMonitor.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otRegisterMonitor, ln, sn);
  FMonitoredValue := TGXDLMSMonitoredValue.Create();
  FActions := TObjectList<TGXDLMSActionSet>.Create();
end;

destructor TGXDLMSRegisterMonitor.Destroy;
begin
  inherited;
  FreeAndNil(FMonitoredValue);
  FreeAndNil(FActions);
end;

function TGXDLMSRegisterMonitor.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TGXValueArray>(FThresholds), TValue.From<TGXDLMSMonitoredValue>(FMonitoredValue), TValue.From<TGXRegisterMonitorBoxed1>(FActions));
end;

function TGXDLMSRegisterMonitor.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //Thresholds
    if All or Not IsRead(2) Then
      items.Add(2);
    //MonitoredValue
    if All or Not IsRead(3) Then
      items.Add(3);
    //Actions
    if All or Not IsRead(4) Then
      items.Add(4);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;

end;

function TGXDLMSRegisterMonitor.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSRegisterMonitor.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSRegisterMonitor.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 then
  begin
    Result := TDataType.dtArray;
  end
  else if index = 3 then
  begin
    Result := TDataType.dtStructure;
  end
  else if index = 4 then
  begin
    Result := TDataType.dtArray;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSRegisterMonitor.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  it : TGXDLMSActionSet;
  it2 : TValue;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      data.setUint8(Length(FThresholds));
      for it2 in FThresholds do
      begin
        TGXCommon.SetData(data, TGXCommon.GetDLMSDataType(it2), it2);
      end;
      Result:=TValue.From<TBytes>(data.ToArray);
    finally
      data.Free;
    end;
  end
  else if e.Index = 3 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(3);
      TGXCommon.SetData(data, TDataType.dtUInt16, Integer(MonitoredValue.ObjectType)); //ClassID
      //Logical name.
      TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(MonitoredValue.LogicalName)));
      TGXCommon.SetData(data, TDataType.dtInt8, MonitoredValue.AttributeIndex); //Attribute Index
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else if e.Index = 4 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      if Actions = Nil Then
      begin
        data.SetUInt8(0);
      end
      else
      begin
          TGXCommon.SetObjectCount(FActions.Count,data);
          for it in Actions do
          begin
            data.SetUInt8(Integer(TDataType.dtStructure));
            data.SetUInt8(2);
            data.SetUInt8(Integer(TDataType.dtStructure));
            data.SetUInt8(2);
            TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(it.ActionUp.LogicalName))); //Logical name.
            TGXCommon.SetData(data, TDataType.dtUInt16, it.ActionUp.ScriptSelector); //ScriptSelector
            data.SetUInt8(Integer(TDataType.dtStructure));
            data.SetUInt8(2);
            TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(it.ActionDown.LogicalName))); //Logical name.
            TGXCommon.SetData(data, TDataType.dtUInt16, it.ActionDown.ScriptSelector); //ScriptSelector
          end
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSRegisterMonitor.SetValue(e: TValueEventArgs);
var
  action_set : TValue;
  set1 : TGXDLMSActionSet;
begin
  if e.Index = 1 then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FThresholds := e.Value.AsType<TGXValueArray>();
  end
  else if e.Index = 3 Then
  begin
    FMonitoredValue.ObjectType := TObjectType(e.Value.GetArrayElement(0).AsType<TValue>().AsInteger);
    FMonitoredValue.LogicalName := TGXCommon.ToLogicalName(e.Value.GetArrayElement(1));
    FMonitoredValue.AttributeIndex := e.Value.GetArrayElement(2).AsType<TValue>().AsInteger;
  end
  else if e.Index = 4 Then
  begin
    FActions.Clear;
    if Not e.Value.IsEmpty Then
      for action_set in e.Value.AsType<TGXValueArray>() do
      begin
        set1 := TGXDLMSActionSet.Create();
        set1.ActionUp.LogicalName := TGXCommon.ToLogicalName(action_set.GetArrayElement(0));
        set1.ActionUp.ScriptSelector := action_set.GetArrayElement(0).AsType<TValue>().GetArrayElement(1).AsType<TValue>().AsInteger;
        set1.ActionDown.LogicalName := TGXCommon.ToLogicalName(action_set.GetArrayElement(1));
        set1.ActionDown.ScriptSelector := action_set.GetArrayElement(1).AsType<TValue>().GetArrayElement(1).AsType<TValue>().AsInteger;
        FActions.Add(set1);
      end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSRegisterMonitor.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
