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

unit Gurux.DLMS.Objects.GXDLMSMessageHandler;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDateTime, Gurux.DLMS.GXDLMSScriptAction,
  Gurux.DLMS.Compatibility;

type
TGXDLMSMessageHandler = class(TGXDLMSObject)
  FListeningWindow : TList<TPair<TGXDateTime, TGXDateTime>>;
  FAllowedSenders : TArray<String>;
  FSendersAndActions : TList<TPair<String, TPair<Integer, TGXDLMSScriptAction>>>;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property ListeningWindow : TList<TPair<TGXDateTime, TGXDateTime>> read FListeningWindow;
  property AllowedSenders : TArray<String> read FAllowedSenders write FAllowedSenders;
  property SendersAndActions : TList<TPair<String, TPair<Integer, TGXDLMSScriptAction>>> read FSendersAndActions write FSendersAndActions;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
  public
    destructor Destroy; override;
end;

implementation

type
  // Named specialization for checked TValue boxing.
  TGXMessageHandlerBoxed1 = TArray<String>;
  // Named specialization for checked TValue boxing.
  TGXMessageHandlerBoxed2 = TList<TPair<String, TPair<Integer, TGXDLMSScriptAction>>>;


type
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXMessageHandlerCollection1 = TList<TPair<TGXDateTime, TGXDateTime>>;
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXMessageHandlerCollection2 = TList<TPair<String, TPair<Integer, TGXDLMSScriptAction>>>;


constructor TGXDLMSMessageHandler.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSMessageHandler.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSMessageHandler.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otMessageHandler, ln, 0);
  FListeningWindow := TGXMessageHandlerCollection1.Create();
  FSendersAndActions := TGXMessageHandlerCollection2.Create();
end;

destructor TGXDLMSMessageHandler.Destroy;
var
  it : TPair<TGXDateTime, TGXDateTime>;
  itA: TPair<String, TPair<Integer, TGXDLMSScriptAction>>;
begin
  if Assigned(FListeningWindow) then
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

  if Assigned(FSendersAndActions) then
  begin
    while FSendersAndActions.Count <> 0 do
    begin
      itA := FSendersAndActions[0];
      FSendersAndActions.Remove(itA);
      itA.Value.Value.Free; // TGXDLMSScriptAction
    end;
    FSendersAndActions.Free;
  end;
  inherited;
end;

function TGXDLMSMessageHandler.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FListeningWindow,
  TValue.From<TGXMessageHandlerBoxed1>(FAllowedSenders), FSendersAndActions);
end;

function TGXDLMSMessageHandler.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //ListeningWindow
    if All or CanRead(2) Then
      items.Add(2);
    //AllowedSenders
    if All or CanRead(3) Then
      items.Add(3);
    //SendersAndActions
    if All or CanRead(4) Then
      items.Add(4);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSMessageHandler.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSMessageHandler.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSMessageHandler.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  //ListeningWindow
  else if index = 2 Then
    Result := TDataType.dtArray
  //AllowedSenders
  else if index = 3 Then
    Result := TDataType.dtArray
  //SendersAndActions
  else if index = 4 Then
    Result := TDataType.dtArray
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

function TGXDLMSMessageHandler.GetValue(e: TValueEventArgs): TValue;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
    Result := FListeningWindow
  else if e.Index = 3 Then
    Result := TValue.From<TGXMessageHandlerBoxed1>(FAllowedSenders)
  else if e.Index = 4 Then
    Result := TValue.From<TGXMessageHandlerBoxed2>(FSendersAndActions)
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSMessageHandler.SetValue(e: TValueEventArgs);
var
  it : TValue;
  tmp, tmp2 : TArray<TValue>;
  starttm, endtm : TGXDateTime;
  strs : TList<String>;
begin
  if e.Index = 1 then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    ListeningWindow.Clear();
    if (e.Value.IsType<TGXValueArray>()) Then
      for it in e.Value.AsType<TGXValueArray>() do
        begin
          tmp := it.AsType<TGXValueArray>();
          starttm := TGXCommon.ChangeType(tmp[0].AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
          endtm := TGXCommon.ChangeType(tmp[1].AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
          ListeningWindow.Add(TPair<TGXDateTime, TGXDateTime>.Create(starttm, endtm));
        end;
  end
  else if e.Index = 3 Then
  begin
      if (e.Value.IsType<TGXValueArray>()) Then
      begin
          strs := TList<String>.Create();
          try
            for it in e.Value.AsType<TGXValueArray>() do
              strs.Add(TEncoding.ASCII.GetString(it.AsType<TBytes>()));

            AllowedSenders := strs.ToArray();
          finally
            strs.Free;
          end;
      end
      else
        AllowedSenders := nil;
  end
  else if e.Index = 4 Then
  begin
      SendersAndActions.Clear();
      if (e.Value.IsType<TGXValueArray>()) Then
      begin
          for it in e.Value.AsType<TGXValueArray>() do
          begin
              tmp := it.AsType<TGXValueArray>();
//              string id = ASCIIEncoding.ASCII.GetString((byte[])tmp[0]);
              tmp2 := tmp[1].AsType<TGXValueArray>();
              {TODO:
              KeyValuePair<int, GXDLMSScriptAction> executed_script = new KeyValuePair<int, GXDLMSScriptAction>(Convert.ToInt32(tmp2[1], tmp2[2]));
              SendersAndActions.Add(new KeyValuePair<string, KeyValuePair<int, GXDLMSScriptAction>>(id, tmp[1] as GXDateTime));
              }
          end;
      end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSMessageHandler.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
