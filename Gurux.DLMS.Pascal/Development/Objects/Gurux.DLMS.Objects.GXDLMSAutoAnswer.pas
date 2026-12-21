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

unit Gurux.DLMS.Objects.GXDLMSAutoAnswer;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDateTime, Gurux.DLMS.AutoConnectMode, Gurux.DLMS.AutoAnswerStatus,
GXByteBuffer,
  Gurux.DLMS.Compatibility;

type
TAutoAnswerValues = TArray<TValue>;
TGXDLMSAutoAnswer = class(TGXDLMSObject)
  private
    FAllowedCallers: TArray<TValue>;
  public
    /// COSEM attribute 7, version 2 and later.
    property AllowedCallers: TArray<TValue> read FAllowedCallers write FAllowedCallers;
  public
  FMode: TAutoConnectMode;
  FStatus : TAutoAnswerStatus;
  FNumberOfCalls, FNumberOfRingsInListeningWindow, FNumberOfRingsOutListeningWindow : Integer;
  FListeningWindow : TList<TPair<TGXDateTime, TGXDateTime>>;

  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property Mode: TAutoConnectMode read FMode write FMode;

  property ListeningWindow: TList<TPair<TGXDateTime, TGXDateTime>> read FListeningWindow;

  property Status: TAutoAnswerStatus read FStatus write FStatus;

  property NumberOfCalls: Integer read FNumberOfCalls write FNumberOfCalls;

  //Number of rings within the window defined by ListeningWindow.
  property NumberOfRingsInListeningWindow: Integer read FNumberOfRingsInListeningWindow write FNumberOfRingsInListeningWindow;

  //Number of rings outside the window defined by ListeningWindow.
  property NumberOfRingsOutListeningWindow: Integer read FNumberOfRingsOutListeningWindow write FNumberOfRingsOutListeningWindow;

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
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXAutoAnswerCollection1 = TList<TPair<TGXDateTime, TGXDateTime>>;


constructor TGXDLMSAutoAnswer.Create;
begin
  Create('0.0.2.2.0.255', 0);
end;

constructor TGXDLMSAutoAnswer.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSAutoAnswer.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otAutoAnswer, ln, 0);
  FListeningWindow := TGXAutoAnswerCollection1.Create();
end;

destructor TGXDLMSAutoAnswer.Destroy;
var
  it : TPair<TGXDateTime, TGXDateTime>;
begin
  inherited;
  if FListeningWindow <> Nil then
  begin
    while FListeningWindow.Count <> 0 do
    begin
      it := FListeningWindow[0];
      FListeningWindow.Remove(it);
      FreeAndNil(it.Key);
      FreeAndNil(it.Value);
    end;
    FreeAndNil(FListeningWindow);
  end;
end;

function TGXDLMSAutoAnswer.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, Integer(FMode), FListeningWindow, TValue.From<TAutoAnswerStatus>(FStatus),
                FNumberOfCalls,
                FNumberOfRingsInListeningWindow.ToString + '/' + FNumberOfRingsOutListeningWindow.ToString());
  if Version >= 2 then
  begin
    SetLength(Result, 7);
    Result[6] := TValue.From<TAutoAnswerValues>(FAllowedCallers);
  end;
end;

function TGXDLMSAutoAnswer.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);

  //Mode is static and read only once.
    if Not IsRead(2) Then
      items.Add(2);

    //ListeningWindow is static and read only once.
    if All or Not IsRead(3) Then
        items.Add(3);

    //Status is not static.
    if All or CanRead(4) Then
      items.Add(4);

    //NumberOfCalls is static and read only once.
    if All or Not IsRead(5) Then
      items.Add(5);

    //NumberOfRingsInListeningWindow is static and read only once.
    if All or Not IsRead(6) Then
      items.Add(6);

    if Version >= 2 then
    begin
      if All or CanRead(7) then items.Add(7);
    end;
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSAutoAnswer.GetAttributeCount: Integer;
begin
  if Version >= 2 then begin Result := 7; Exit; end;
  Result := 6;
end;

function TGXDLMSAutoAnswer.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSAutoAnswer.GetDataType(index: Integer): TDataType;
begin
  if Version >= 2 then
    case index of
      7: begin Result := TDataType.dtArray; Exit; end;
    end;
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 Then
  begin
    Result := TDataType.dtEnum;
  end
  else if index = 3 Then
  begin
    Result := TDataType.dtArray;
  end
  else if index = 4 Then
  begin
    Result := TDataType.dtEnum;
  end
  else if index = 5 Then
  begin
    Result := TDataType.dtUInt8;
  end
  else if index = 6 Then
  begin
    Result := TDataType.dtStructure;
  end
  else if index = 7 Then
  begin
    if FVersion >= 2 then
      Result := TDataType.dtArray
    else
      raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end
  else
    raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSAutoAnswer.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
  it : TPair<TGXDateTime, TGXDateTime>;
begin
  if Version >= 2 then
    case e.Index of
      7: begin Result := TValue.From<TAutoAnswerValues>(FAllowedCallers); Exit; end;
    end;
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    Result := Integer(Mode);
  end
  else if e.Index = 3 Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtArray));
      //Add count
      TGXCommon.SetObjectCount(ListeningWindow.Count, data);
      for it in ListeningWindow do
      begin
        data.SetUInt8(Integer(TDataType.dtStructure));
        data.SetUInt8(2); //Count
        TGXCommon.SetData(data, TDataType.dtOctetString, it.Key); //start_time
        TGXCommon.SetData(data, TDataType.dtOctetString, it.Value); //end_time
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else if e.Index = 4 Then
  begin
    Result := Integer(FStatus);
  end
  else if e.Index = 5 Then
  begin
    Result := FNumberOfCalls;
  end
  else if e.Index = 6 Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      //Add count
      TGXCommon.SetObjectCount(2, data);
      TGXCommon.SetData(data, TDataType.dtUInt8, NumberOfRingsInListeningWindow);
      TGXCommon.SetData(data, TDataType.dtUInt8, NumberOfRingsOutListeningWindow);
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSAutoAnswer.SetValue(e: TValueEventArgs);
var
  item : TValue;
  start1,  end1 : TGXDateTime;
begin
  if Version >= 2 then
    case e.Index of
      7: begin FAllowedCallers := e.Value.AsType<TAutoAnswerValues>(); Exit; end;
    end;
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FMode := TAutoConnectMode(e.Value.AsInteger);
  end
  else if e.Index = 3 Then
  begin
    ListeningWindow.Clear();
    if Not e.Value.IsEmpty Then
    begin
      for item in e.Value.AsType<TGXValueArray>() do
      begin
        start1 := TGXCommon.ChangeType(item.GetArrayElement(0).AsType<TValue>().AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
        end1 := TGXCommon.ChangeType(item.GetArrayElement(1).AsType<TValue>().AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
        FListeningWindow.Add(TPair<TGXDateTime, TGXDateTime>.Create(start1, end1));
      end;
    end;
  end
  else if e.Index = 4 Then
  begin
    FStatus := TAutoAnswerStatus(e.Value.AsInteger);
  end
  else if e.Index = 5 Then
  begin
    FNumberOfCalls := e.Value.AsInteger;
  end
  else if e.Index = 6 Then
  begin
    NumberOfRingsInListeningWindow := 0;
    NumberOfRingsOutListeningWindow := 0;
    if Not e.Value.IsEmpty Then
    begin
      FNumberOfRingsInListeningWindow := e.Value.GetArrayElement(0).AsType<TValue>().AsInteger;
      FNumberOfRingsOutListeningWindow := e.Value.GetArrayElement(1).AsType<TValue>().AsInteger;
    end;
  end
  else
   raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSAutoAnswer.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
