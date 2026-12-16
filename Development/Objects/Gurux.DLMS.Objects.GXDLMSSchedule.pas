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

unit Gurux.DLMS.Objects.GXDLMSSchedule;

interface

uses GXCommon,
Generics.Collections,
SysUtils,
Rtti,
Gurux.DLMS.ObjectType,
Gurux.DLMS.DataType,
Gurux.DLMS.GXDLMSObject,
GXByteBuffer,
Gurux.DLMS.Objects.Enums.Weekdays,
Gurux.DLMS.GXBitString,
Gurux.DLMS.GXTime,
Gurux.DLMS.GXDate,
Gurux.DLMS.Objects.GXScheduleEntry,
  Gurux.DLMS.Compatibility;

type
TGXDLMSSchedule = class(TGXDLMSObject)
  FEntries: TObjectList<TGXScheduleEntry>;
  procedure AddEntry(it: TGXScheduleEntry; data: TGXByteBuffer);
  function CreateEntry(it: TArray<TValue>): TGXScheduleEntry;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property Entries: TObjectList<TGXScheduleEntry> read FEntries write FEntries;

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

constructor TGXDLMSSchedule.Create;
begin
  Create('0.0.12.0.0.255', 0);
end;

constructor TGXDLMSSchedule.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSSchedule.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otSchedule, ln, sn);
  FEntries := TObjectList<TGXScheduleEntry>.Create();
end;

function TGXDLMSSchedule.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FEntries);
end;

function TGXDLMSSchedule.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //Entries
    if All or CanRead(2) then
      items.Add(2);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSSchedule.GetAttributeCount: Integer;
begin
  Result := 2;
end;

function TGXDLMSSchedule.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSSchedule.GetDataType(index: Integer): TDataType;
begin
  if index = 1 then
    Result := TDataType.dtOctetString
  else if index = 2 then
    Result := TDataType.dtArray
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSSchedule.AddEntry(it: TGXScheduleEntry; data: TGXByteBuffer);
begin
  data.SetUInt8(Integer(TDataType.dtStructure));
  data.SetUInt8(10);
  //Add index.
  data.SetUInt8(Integer(TDataType.dtUInt16));
  data.SetUInt16(it.Index);
  //Add enable.
  data.SetUInt8(Integer(TDataType.dtBoolean));
  data.SetUInt8(Integer(it.Enable));
  //Add logical Name.
  data.SetUInt8(Integer(TDataType.dtOctetString));
  data.SetUInt8(6);
  data.SetArray(TGXCommon.LogicalNameToBytes(it.LogicalName));
  //Add script selector.
  data.SetUInt8(Integer(TDataType.dtUInt16));
  data.SetUInt16(it.ScriptSelector);
  //Add switch time.
  TGXCommon.SetData(data, TDataType.dtOctetString, it.SwitchTime);
  //Add validity window.
  data.SetUInt8(Integer(TDataType.dtUInt16));
  data.SetUInt16(it.ValidityWindow);
  //Add exec week days.
  TGXCommon.SetData(data, TDataType.dtBitString, TGXBitString.ToBitString(Integer(it.ExecWeekdays), 7));
  //Add exec spec days.
  TGXCommon.SetData(data, TDataType.dtBitString, it.ExecSpecDays);
  //Add begin date.
  TGXCommon.SetData(data, TDataType.dtOctetString, it.BeginDate);
  //Add end date.
  TGXCommon.SetData(data, TDataType.dtOctetString, it.EndDate);
end;

function TGXDLMSSchedule.GetValue(e: TValueEventArgs): TValue;
var
  data: TGXByteBuffer;
  it: TGXScheduleEntry;
begin
  if (e.Index = 1) then
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName))
  else if (e.Index = 2) then
  begin
    data := TGXByteBuffer.Create();
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      TGXCommon.SetObjectCount(FEntries.Count, data);
      for it in FEntries do
        AddEntry(it, data);
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

function TGXDLMSSchedule.CreateEntry(it: TArray<TValue>): TGXScheduleEntry;
begin
  Result := TGXScheduleEntry.Create();
  Result.Index := it[0].AsInteger();
  Result.Enable := it[1].AsBoolean;
  Result.LogicalName := TGXCommon.ToLogicalName(it[2]);
  Result.ScriptSelector := it[3].AsInteger;
  Result.SwitchTime := TGXCommon.ChangeType(it[4].AsType<TValue>().AsType<TBytes>(), TDataType.dtTime).AsType<TGXTime>();
  Result.ValidityWindow := it[5].AsInteger;
  Result.ExecWeekdays := TWeekdays(it[6].AsType<TGXBitString>().AsInteger());
  Result.ExecSpecDays := it[7].AsType<TGXBitString>().ToString();
  Result.BeginDate := TGXCommon.ChangeType(it[8].AsType<TValue>().AsType<TBytes>(), TDataType.dtDate).AsType<TGXDate>();
  Result.EndDate := TGXCommon.ChangeType(it[9].AsType<TValue>().AsType<TBytes>(), TDataType.dtDate).AsType<TGXDate>();
end;

procedure TGXDLMSSchedule.SetValue(e: TValueEventArgs);
var
  it: TValue;
begin
  if (e.Index = 1) then
    FLogicalName := TGXCommon.ToLogicalName(e.Value)
  else if (e.Index = 2) then
  begin
    FEntries.Clear();
    for it in e.Value.AsType<TGXValueArray>() do
      FEntries.Add(CreateEntry(it.AsType<TGXValueArray>()));
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSSchedule.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
