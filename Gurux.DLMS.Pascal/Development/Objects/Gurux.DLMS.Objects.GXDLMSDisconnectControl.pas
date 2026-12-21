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

unit Gurux.DLMS.Objects.GXDLMSDisconnectControl;

interface

uses Gurux.DLMS.ErrorCode, GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType,
Gurux.DLMS.ControlMode, Gurux.DLMS.ControlState,
Gurux.DLMS.GXDLMSObject, Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
TGXDLMSDisconnectControl = class(TGXDLMSObject)
  FOutputState: Boolean;
  FControlState : TControlState;
  FControlMode : TControlMode;

public
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  // Forces the disconnect control object into 'disconnected' state
  // if remote disconnection is enabled(control mode > 0).
  function RemoteDisconnect(client: IGXDLMSClient) : TArray<TBytes>;

  // Forces the disconnect control object into the 'ready_for_reconnection'
  // state if a direct remote reconnection is disabled(control_mode = 1, 3, 5, 6).
  // Forces the disconnect control object into the 'connected' state if
  // a direct remote reconnection is enabled(control_mode = 2, 4).
  function RemoteReconnect(client: IGXDLMSClient) : TArray<TBytes>;
  function ManualDisconnect(client: IGXDLMSClient) : TArray<TBytes>;
  function ManualReconnect(client: IGXDLMSClient) : TArray<TBytes>;

  // Output state of COSEM Disconnect Control object.
  property OutputState: Boolean read FOutputState write FOutputState;

  // Output state of COSEM Disconnect Control object.
  property ControlState: TControlState read FControlState write FControlState;

  // Control mode of COSEM Disconnect Control object.
  property ControlMode: TControlMode read FControlMode write FControlMode;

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

constructor TGXDLMSDisconnectControl.Create;
begin
  inherited Create(TObjectType.otDisconnectControl);
end;

constructor TGXDLMSDisconnectControl.Create(ln: string);
begin
  inherited Create(TObjectType.otDisconnectControl, ln, 0);
end;

constructor TGXDLMSDisconnectControl.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otDisconnectControl, ln, 0);
  Version := 1;
end;

function TGXDLMSDisconnectControl.RemoteDisconnect(client: IGXDLMSClient) : TArray<TBytes>;
begin
  Result := client.Method(Self, 1, 0, TDataType.dtInt8);
end;

function TGXDLMSDisconnectControl.RemoteReconnect(client: IGXDLMSClient) : TArray<TBytes>;
begin
  Result := client.Method(Self, 2, 0, TDataType.dtInt8);
end;

function TGXDLMSDisconnectControl.ManualDisconnect(client: IGXDLMSClient) : TArray<TBytes>;
begin
  if Version < 2 then raise EArgumentException.Create('Manual actions require Disconnect Control version 2.');
  Result := client.Method(Self, 3, 0, TDataType.dtInt8);
end;

function TGXDLMSDisconnectControl.ManualReconnect(client: IGXDLMSClient) : TArray<TBytes>;
begin
  if Version < 2 then raise EArgumentException.Create('Manual actions require Disconnect Control version 2.');
  Result := client.Method(Self, 4, 0, TDataType.dtInt8);
end;

function TGXDLMSDisconnectControl.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FOutputState,
                TValue.From<TControlState>(FControlState), TValue.From<TControlMode>(FControlMode));
end;

function TGXDLMSDisconnectControl.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //OutputState
    if All or CanRead(2) Then
      items.Add(2);
    //ControlState
    if All or CanRead(3) Then
      items.Add(3);
    //ControlMode
    if All or CanRead(4) Then
      items.Add(4);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSDisconnectControl.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSDisconnectControl.GetMethodCount: Integer;
begin
  if Version >= 2 then Result := 4 else Result := 2;
end;

function TGXDLMSDisconnectControl.GetDataType(index: Integer): TDataType;
begin
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 Then
  begin
    Result := TDataType.dtBoolean;
  end
  else if index = 3 Then
  begin
    Result := TDataType.dtEnum;
  end
  else if index = 4 Then
  begin
    Result := TDataType.dtEnum;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSDisconnectControl.GetValue(e: TValueEventArgs): TValue;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    Result := FOutputState;
  end
  else if e.Index = 3 Then
  begin
    Result := Integer(FControlState);
  end
  else if e.Index = 4 Then
  begin
    Result := Integer(FControlMode);
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSDisconnectControl.SetValue(e: TValueEventArgs);
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FOutputState := e.Value.AsBoolean;
  end
  else if e.Index = 3 Then
  begin
    FControlState := TControlState(e.Value.AsInteger);
  end
  else if e.Index = 4 Then
  begin
    FControlMode := TControlMode(e.Value.AsInteger);
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSDisconnectControl.Invoke(e: TValueEventArgs): TBytes;
var Mode, Next: Integer;
begin
  Result := nil;
  if (Version < 2) or (e.Index < 1) or (e.Index > 4) then
  begin
    e.Error := TErrorCode.ecReadWriteDenied;
    Exit;
  end;
  Mode := Ord(FControlMode);
  Next := Ord(FControlState);
  if Mode = 0 then Next := 1
  else case e.Index of
    1: Next := 0;
    2: if Next = 0 then
       begin
         if Mode in [2,4,7] then Next := 1 else Next := 2;
       end
       else if (Next = 2) and (Mode = 7) then Next := 1;
    3: if (Next = 1) and (Mode in [1,2,5]) then Next := 2;
    4: if Next = 2 then Next := 1;
  end;
  FControlState := TControlState(Next);
  FOutputState := Next = 1;
end;

end.
