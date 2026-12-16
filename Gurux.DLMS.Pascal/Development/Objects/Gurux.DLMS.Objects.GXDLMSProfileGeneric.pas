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

unit Gurux.DLMS.Objects.GXDLMSProfileGeneric;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Objects.GXDLMSRegister, DateUtils,
GXByteBuffer,
Gurux.DLMS.GXDLMSCaptureObject, Gurux.DLMS.GXDateTime,
  Gurux.DLMS.Compatibility;

type

TAccessRange = (Entry, Last, Range);

TSortMethod = (FiFo = 1, LiFo, Largest, Smallest, NearestToZero, FarestFromZero);

TGXDLMSProfileGeneric = class(TGXDLMSObject)
  function GetDataType(index: Integer): TDataType;override;
  function ReadBuffer(e: TValueEventArgs): TBytes;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
  procedure SetBuffer(e: TValueEventArgs);

  protected
  FFreeObjects : TObjectList<TObject>;
  FBuffer: TList<TValue>;
  FCaptureObjects : TObjectList<TGXDLMSCaptureObject>;
  FCapturePeriod : Integer;
  FSortMethod : TSortMethod;
  FSortObject : TGXDLMSObject;
  FEntriesInUse, FProfileEntries: Integer;
  FSortAttributeIndex:Integer;
  FSortDataIndex:Integer;

  function GetColumns() : TBytes;

  public
  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  procedure Reset();
  procedure AddRow(const Row: TValue);

  //Data of profile generic.
  property Buffer: TList<TValue> read FBuffer;

  //Captured Objects.
  property CaptureObjects: TObjectList<TGXDLMSCaptureObject> read FCaptureObjects write FCaptureObjects;

  // How often values are captured.
  property CapturePeriod: Integer read FCapturePeriod write FCapturePeriod;

  // How columns are sorted.
  property SortMethod: TSortMethod read FSortMethod;

  // Column that is used for sorting.
  property SortObject : TGXDLMSObject read FSortObject;

  // Entries (rows) in Use.
  property EntriesInUse : Integer read FEntriesInUse;

  // Maximum Entries (rows) count.
  property ProfileEntries : Integer read FProfileEntries;

  //Sort object's attribute index.
  property SortAttributeIndex: Integer read FSortAttributeIndex write FSortAttributeIndex;
  //Sort object's data index.
  property SortDataIndex: Integer read FSortDataIndex write FSortDataIndex;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;

  // Get captured objects.
  function GetCaptureObject(): TArray<TGXDLMSObject>;

end;

implementation
uses Math, GXObjectFactory, Gurux.DLMS.Objects.GXCosemValue;

type
  // Named specialization for checked TValue boxing.
  TGXProfileGenericBoxed1 = TList<TValue>;
  // Named specialization for checked TValue boxing.
  TGXProfileGenericBoxed2 = TObjectList<TGXDLMSCaptureObject>;


// FPC 3.2.2 cannot generate RTTI for enums with explicitly assigned ordinals.
function SortMethodValue(Value: TSortMethod): TValue;
begin
{$IFDEF FPC}
  Result := TValue.From<Byte>(Byte(Value));
{$ELSE}
  Result := TValue.From<TSortMethod>(Value);
{$ENDIF}
end;
constructor TGXDLMSProfileGeneric.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSProfileGeneric.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSProfileGeneric.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otProfileGeneric, ln, sn);
  FCaptureObjects := TObjectList<TGXDLMSCaptureObject>.Create();
  FBuffer := TList<TValue>.Create();
  FFreeObjects := TObjectList<TObject>.Create();
end;

// Get captured objects.
function TGXDLMSProfileGeneric.GetCaptureObject(): TArray<TGXDLMSObject>;
var
  list: TList<TGXDLMSObject>;
  it: TGXDLMSCaptureObject;
begin
  list := TList<TGXDLMSObject>.Create();
  try
    for it in FCaptureObjects do
      list.Add(it.Target);
    Result := list.ToArray;
  finally
    FreeAndNil(list);
  end;
end;

procedure TGXDLMSProfileGeneric.Reset();
begin
  FBuffer.Clear();
  FEntriesInUse := 0;
end;

//Release added objects.
destructor TGXDLMSProfileGeneric.Destroy;
begin
  FreeAndNil(FFreeObjects);
  FreeAndNil(FBuffer);
  FreeAndNil(FCaptureObjects);
  inherited;
end;

function TGXDLMSProfileGeneric.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TGXProfileGenericBoxed1>(FBuffer), TValue.From<TGXProfileGenericBoxed2>(FCaptureObjects),
                FCapturePeriod, SortMethodValue(FSortMethod),
                TValue.From<TGXDLMSObject>(FSortObject), FEntriesInUse, FProfileEntries);
end;

function TGXDLMSProfileGeneric.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);

    //CaptureObjects
    if All or (FCaptureObjects.Count = 0) and (Not IsRead(3)) then
      items.Add(3);

    //Buffer
    items.Add(2);
    //CapturePeriod
    if All or Not IsRead(4) then
      items.Add(4);

    //SortMethod
    if All or Not IsRead(5) then
      items.Add(5);

    //SortObject
    if All or Not IsRead(6) then
      items.Add(6);

    //EntriesInUse
    items.Add(7);
    //ProfileEntries
    if All or Not IsRead(8) Then
      items.Add(8);

    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSProfileGeneric.GetAttributeCount: Integer;
begin
  Result := 8;
end;

function TGXDLMSProfileGeneric.GetMethodCount: Integer;
begin
  Result := 2;
end;

// Returns captured objects.
function TGXDLMSProfileGeneric.GetColumns() : TBytes;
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
        data.SetUInt8(4);
        //ClassID
        TGXCommon.SetData(data, TDataType.dtUInt16, Integer(it.Target.ObjectType));
        //LN
        TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(it.Target.LogicalName)));
        //Selected Attribute Index
        TGXCommon.SetData(data, TDataType.dtInt8, it.AttributeIndex);
        //Selected Data Index
        TGXCommon.SetData(data, TDataType.dtUInt16, it.DataIndex);
    end;
    Result := data.ToArray();
  finally
    data.Free;
  end;
end;

function TGXDLMSProfileGeneric.GetDataType(index: Integer): TDataType;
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
    Result := TDataType.dtArray;
  end
  else if index = 4 then
  begin
    Result := TDataType.dtUInt32;
  end
  else if index = 5 then
  begin
    Result := TDataType.dtEnum;
  end
  else if index = 6 then
  begin
    Result := TDataType.dtStructure;
  end
  else if index = 7 then
  begin
    Result := TDataType.dtUInt32;
  end
  else if index = 8 then
  begin
    Result := TDataType.dtUInt32;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;


procedure TGXDLMSProfileGeneric.AddRow(const Row: TValue);
begin
 while (FProfileEntries>0) and (FBuffer.Count>=FProfileEntries) do FBuffer.Delete(0);
 FBuffer.Add(Row); FEntriesInUse:=FBuffer.Count;
end;
function TGXDLMSProfileGeneric.ReadBuffer(e: TValueEventArgs): TBytes;
var Rows: TList<TValue>; Row,NativeRow,Item,Lower,Upper: TValue; Cells: TGXValueArray;
    I,J,K,StartRow,EndRow,FirstColumn,LastColumn,N,RangeColumn: Integer; Selected: TArray<Integer>; Descriptor, RequestedColumns: TValue; Include: Boolean;
    Tm,Lo,Hi: TGXDateTime; Time: TDateTime;
function ColumnOf(const Descriptor: TValue): Integer;
var D,Ln,Attribute: TValue; K,AttributeIndex: Integer;
begin
 D:=Descriptor.AsType<TValue>; Result:=-1;
 Ln:=D.GetArrayElement(1).AsType<TValue>;
 Attribute:=D.GetArrayElement(2).AsType<TValue>; AttributeIndex:=Attribute.AsInteger;
 for K:=0 to FCaptureObjects.Count-1 do
  if (FCaptureObjects[K].Target.LogicalName=TGXCommon.ToLogicalName(Ln)) and
     (FCaptureObjects[K].AttributeIndex=AttributeIndex) then Exit(K);
 raise EArgumentException.Create('Unknown profile capture column');
end;
function DateOf(const Value: TValue): TDateTime;
var D: TGXDateTime; V: TValue;
begin
 V:=TGXCosemValue.Native(Value.AsType<TValue>);
 if V.IsObject and (V.AsObject is TGXDateTime) then Exit(TGXDateTime(V.AsObject).Time);
 D:=TGXCommon.ChangeType(V.AsType<TBytes>,TDataType.dtDateTime).AsType<TGXDateTime>;
 try Result:=D.Time; finally D.Free; end;
end;
begin
 Rows:=TList<TValue>.Create;
 try
  StartRow:=1; EndRow:=FBuffer.Count; FirstColumn:=1; LastColumn:=FCaptureObjects.Count;
  RangeColumn:=0; Selected:=nil;
  if e.Selector=1 then begin
   RangeColumn:=ColumnOf(e.Parameters.GetArrayElement(0));
   RequestedColumns:=e.Parameters.GetArrayElement(3).AsType<TValue>;
   SetLength(Selected,RequestedColumns.GetArrayLength);
   for K:=0 to High(Selected) do Selected[K]:=ColumnOf(RequestedColumns.GetArrayElement(K));
  end;
  if e.Selector=2 then begin
   if e.Parameters.GetArrayLength<>4 then raise EArgumentException.Create('Entry selector');
   StartRow:=Max(1,e.Parameters.GetArrayElement(0).AsType<TValue>().AsInteger);
   N:=e.Parameters.GetArrayElement(1).AsType<TValue>().AsInteger; if N<>0 then EndRow:=Min(N,EndRow);
   FirstColumn:=Max(1,e.Parameters.GetArrayElement(2).AsType<TValue>().AsInteger);
   N:=e.Parameters.GetArrayElement(3).AsType<TValue>().AsInteger; if N<>0 then LastColumn:=Min(N,LastColumn);
  end else if (e.Selector<>0) and (e.Selector<>1) then raise EArgumentException.Create('Profile selector');
  for I:=StartRow-1 to EndRow-1 do begin
   Row:=FBuffer[I]; NativeRow:=TGXCosemValue.Native(Row); Include:=True;
   if e.Selector=1 then begin
    if e.Parameters.GetArrayLength<>4 then raise EArgumentException.Create('Range selector');
    Time:=DateOf(NativeRow.GetArrayElement(RangeColumn));
    Include:=(Time>=DateOf(e.Parameters.GetArrayElement(1))) and (Time<=DateOf(e.Parameters.GetArrayElement(2)));
   end;
   if Include then begin
    Item:=Row;
    if (e.Selector=2) or (Length(Selected)>0) then begin
     // Preserve tags when selecting columns.
     if Row.IsType<TGXCosemTypedValue> then Item:=Row.AsType<TGXCosemTypedValue>.Value;
     if Length(Selected)>0 then begin
      SetLength(Cells,Length(Selected)); for J:=0 to High(Selected) do Cells[J]:=Item.GetArrayElement(Selected[J]).AsType<TValue>;
     end else begin
      SetLength(Cells,Max(0,LastColumn-FirstColumn+1));
      for J:=FirstColumn to LastColumn do Cells[J-FirstColumn]:=Item.GetArrayElement(J-1).AsType<TValue>;
     end;
     Row:=TGXCosemValue.Typed(TDataType.dtStructure,TValue.From<TGXValueArray>(Cells));
    end;
    Rows.Add(Row);
   end;
  end;
  Result:=TGXCosemValue.Encode('a(*)',TValue.From<TGXValueArray>(Rows.ToArray));
 finally Rows.Free; end;
end;
function TGXDLMSProfileGeneric.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  emptyLn : array[0..5] of byte;
begin
  if (e.Index = 1) then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 then
  begin
    Result:=TValue.From<TBytes>(ReadBuffer(e));
  end
  else if e.Index = 3 then
  begin
      Result := TValue.From<TBytes>(GetColumns());
  end
  else if e.Index = 4 then
  begin
      Result := FCapturePeriod;
  end
  else if e.Index = 5 then
  begin
      Result := SortMethodValue(FSortMethod);
  end
  else if e.Index = 6 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(4); //Count
      if FSortObject = Nil then
      begin
        TGXCommon.SetData(data, TDataType.dtUInt16, 0); //ClassID
        TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TBytes.Create(0, 0, 0, 0, 0, 0))); //LN
        TGXCommon.SetData(data, TDataType.dtInt8, 0); //Selected Attribute Index
        TGXCommon.SetData(data, TDataType.dtUInt16, 0); //Selected Data Index
      end
      else
      begin
        TGXCommon.SetData(data, TDataType.dtUInt16, TValue.From<Word>(Word(SortObject.ObjectType))); //ClassID
        TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetLogicalName(SortObject.LogicalName))); //LN
        //Sort Attribute Index
        TGXCommon.SetData(data, TDataType.dtInt8, FSortAttributeIndex);
        //Sort Data Index
        TGXCommon.SetData(data, TDataType.dtUInt16, FSortDataIndex);
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else if e.Index = 7 then
  begin
      Result := FEntriesInUse;
  end
  else if e.Index = 8 then
  begin
      Result := FProfileEntries;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSProfileGeneric.SetBuffer(e: TValueEventArgs);
var
  it, row : TValue;
  index2, pos : Integer;
  tmp : TArray<TValue>;
  tp : TDataType;
  scaler, d : double;
  cols: TList<TGXDLMSCaptureObject>;
  lastDate: TDateTime;
  tmp2: TGXDateTime;
begin
  lastDate := 0;
  cols := FCaptureObjects;

  if (e.Value.IsType<TGXValueArray>()) then
  begin
    for row in e.Value.AsType<TGXValueArray>() do
    begin
      if row.GetArrayLength <> cols.Count then
      begin
        raise Exception.Create('Number of columns do not match.');
      end;
      for pos := 0 to row.GetArrayLength - 1 do
      begin
        tmp := row.AsType<TGXValueArray>();
        if (cols = Nil) or (cols.Count = 0) Then
          index2 := 0
        else
          index2 := cols[pos].AttributeIndex;

        //Actaris SL 7000 and ACE 6000 returns 0.
        if index2 <> 0 Then
          tp := cols[pos].Target.GetUIDataType(index2)
        else
          tp := TDataType.dtNone;

        if Not tmp[pos].IsEmpty and (tmp[pos].IsType<TBytes>()) then
        begin
          it := TGXCommon.ChangeType(row.AsType<TGXValueArray>()[pos].AsType<TBytes>(), tp);
          if (it.IsType<TGXDateTime>()) then
          begin
            lastDate := it.AsType<TGXDateTime>().LocalTime;
          end;

          //Add objects like GXdateTime to own list so they are released at the end.
          if it.IsObject then
            FFreeObjects.Add(it.AsObject);
          row.SetArrayElement(pos, it);
        end
        else if (tp = TDataType.dtDateTime) and tmp[pos].IsEmpty and (FCapturePeriod <> 0) Then
        begin
          if (lastDate = 0) and (FBuffer.Count <> 0) Then
          begin
            tmp := FBuffer[FBuffer.Count - 1].AsType<TGXValueArray>();
            lastDate := tmp[pos].AsType<TGXDateTime>().LocalTime;
          end;
          if (lastDate <> 0) Then
          begin
            lastDate := IncSecond(lastDate, FCapturePeriod);
            tmp2 := TGXDateTime.Create(lastDate);
            try
              row.SetArrayElement(pos, tmp2);
            except
              tmp2.Free;
              raise;
            end;
            FFreeObjects.Add(tmp2);
          end
        end;
        if (FCaptureObjects[pos].Target is TGXDLMSRegister) and
            (CaptureObjects[pos].AttributeIndex = 2) then
        begin
          scaler := (CaptureObjects[pos].Target as TGXDLMSRegister).Scaler;
          if scaler <> 1 then
          begin
            try
              d := (row.GetArrayElement(pos).AsType<TValue>().AsCurrency) * scaler;
              row.SetArrayElement(pos, TValue.From<double>(d));
            except
            on Exception do
              begin
                //Skip error
              end;
            end;
          end;
        end;
        tmp := Nil;
      end;
      FBuffer.Add(row);
    end;
  end;
end;

procedure TGXDLMSProfileGeneric.SetValue(e: TValueEventArgs);
var
  it: TValue;
  ot : WORD;
  tmp : TArray<TValue>;
  ln : string;
  attributeIndex, dataIndex : Integer;
  obj : TGXDLMSObject;
  item: TGXDLMSCaptureObject;
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 then
    SetBuffer(e)
  else if e.Index = 3 then
  begin
    FBuffer.Clear();
    FCaptureObjects.Clear();
    for it in e.Value.AsType<TGXValueArray>() do
    begin
      tmp := it.AsType<TGXValueArray>();
      if Length(tmp) <> 4 then
        raise Exception.Create('Invalid structure format.');

      ot := tmp[0].AsInteger;
      ln := TGXDLMSObject.toLogicalName(tmp[1].ASType<TBytes>);
      attributeIndex := tmp[2].AsInteger;
      dataIndex := tmp[3].AsInteger;
      obj := e.Settings.Objects.FindByLN(TObjectType(ot), ln);
      if obj = Nil then
      begin
        obj := TGXObjectFactory.CreateObject(ot);
        obj.LogicalName := ln;
        item := TGXDLMSCaptureObject.Create(obj, attributeIndex, dataIndex, True);
      end
      else
        item := TGXDLMSCaptureObject.Create(obj, attributeIndex, dataIndex);

      FCaptureObjects.Add(item);
    end;
  end
  else if e.Index = 4 then
  begin
    FCapturePeriod := e.Value.AsInteger;
  end
  else if e.Index = 5 then
  begin
    FSortMethod := TSortMethod(e.Value.AsInteger);
  end
  else if e.Index = 6 then
  begin
    tmp := e.Value.AsType<TGXValueArray>();
    if Length(tmp) <> 4 then
      raise Exception.Create('SetValue failed. Invalid structure format.');
    ot := tmp[0].AsInteger;
    ln := TGXDLMSObject.toLogicalName(tmp[1].AsType<TBytes>());
    FSortAttributeIndex := tmp[2].AsInteger;
    FSortDataIndex := tmp[3].AsInteger;
    FSortObject := Nil;
    for item in FCaptureObjects do
    begin
        if (item.Target.ObjectType = TObjectType(ot)) and (item.Target.LogicalName = ln) Then
        begin
          FSortObject := item.Target;
          break;
        end;
    end;
    if ot=0 then begin FSortObject:=nil; Exit; end;
    if (FSortObject=nil) and (e.Settings<>nil) then FSortObject:=e.Settings.Objects.FindByLN(TObjectType(ot),ln);
    if FSortObject = Nil Then
    begin
      FSortObject := TGXObjectFactory.CreateObject(ot);
      FSortObject.LogicalName := ln; FFreeObjects.Add(FSortObject);
    end;
  end
  else if e.Index = 7 then
  begin
    FEntriesInUse := e.Value.AsInteger;
  end
  else if e.Index = 8 then
  begin
    FProfileEntries := e.Value.AsInteger;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSProfileGeneric.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
