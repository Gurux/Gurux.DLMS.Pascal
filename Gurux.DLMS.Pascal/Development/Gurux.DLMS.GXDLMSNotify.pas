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

unit Gurux.DLMS.GXDLMSNotify;

interface

uses SysUtils, Gurux.DLMS.GXReplyData,
GXByteBuffer,
Gurux.DLMS.GXDateTime,
Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Authentication,
Gurux.DLMS.InterfaceType,
Gurux.DLMS.Objects.GXDLMSPushSetup,
Gurux.DLMS.DataType;

type
 TGXDLMSNotify = class
 protected
    FSettings: TGXDLMSSettings;

    // Generates data notification message(s).
    function GenerateDataNotificationMessages(time: TGXDateTime; data: TGXByteBuffer) : TArray<TBytes>;
    function get_Authentication: TAuthentication;
    function get_InterfaceType: Gurux.DLMS.InterfaceType.TInterfaceType;
    function get_ClientAddress: Integer;
    function get_ServerAddress: Integer;
    procedure set_Authentication(Value: TAuthentication);
    procedure set_InterfaceType(Value: Gurux.DLMS.InterfaceType.TInterfaceType);
    procedure set_ClientAddress(Value: Integer);
    procedure set_ServerAddress(Value: Integer);
    function get_UseLogicalNameReferencing: Boolean;
    procedure set_UseLogicalNameReferencing(Value: Boolean);
 public
    property Authentication: TAuthentication read get_Authentication write set_Authentication;
    property InterfaceType: Gurux.DLMS.InterfaceType.TInterfaceType read get_InterfaceType write set_InterfaceType;
    property ClientAddress : Integer read get_ClientAddress write set_ClientAddress;
    property ServerAddress : Integer read get_ServerAddress write set_ServerAddress;
    property UseLogicalNameReferencing: Boolean read get_UseLogicalNameReferencing write set_UseLogicalNameReferencing default False;

  destructor Destroy; override;

  constructor Create(
        //Is Logical or short name referencing used.
        UseLogicalNameReferencing : Boolean;
        //Client ID. Default is 0x10
				ClientAddress : Integer;
        //Server ID. Default is 1.
				ServerAddress : Integer;
	      //Interface type. Default is general.
				interfaceType : Gurux.DLMS.InterfaceType.TInterfaceType);overload;

  // Generates push setup message.
  // date: Date time. Set to Nil if not added.
  // push: Target Push object.
  // Returns Generated data notification message(s).
  function GetData(buffer: TGXByteBuffer; reply: TGXReplyData): Boolean;
  function RetryPush(push: TGXDLMSPushSetup; timeoutSeconds: Cardinal): TArray<TBytes>;
  function GeneratePushSetupMessages(date: TGXDateTime; push: TGXDLMSPushSetup) : TArray<TBytes>;

end;
implementation

uses GXCommon, Rtti, Gurux.DLMS.ServiceClass,
Gurux.DLMS.Conformance,
Gurux.DLMS.GXDLMS,
Gurux.DLMS.Command,
Gurux.DLMS.GXDLMSConverter,
Gurux.DLMS.GXDLMSLNParameters,
Gurux.DLMS.GXDLMSSNParameters,
Gurux.DLMS.GXDLMSCaptureObject,
  Gurux.DLMS.Compatibility;

constructor TGXDLMSNotify.Create(
    UseLogicalNameReferencing : Boolean;
    //Client ID. Default is 0x10
    ClientAddress : Integer;
    //Server ID. Default is 1.
    ServerAddress : Integer;
    //Interface type. Default is general.
    interfaceType : Gurux.DLMS.InterfaceType.TInterfaceType);
begin
  Create;
  FSettings := TGXDLMSSettings.Create(true, interfaceType);
  Self.UseLogicalNameReferencing := UseLogicalNameReferencing;
  Self.ClientAddress := ClientAddress;
  Self.ServerAddress := ServerAddress;
  Self.Authentication := Authentication;
end;

destructor TGXDLMSNotify.Destroy;
begin
  FreeAndNil(FSettings);
  inherited;
end;
 function TGXDLMSNotify.get_Authentication: TAuthentication;
begin
  Result := FSettings.Authentication;
end;

function TGXDLMSNotify.get_InterfaceType: Gurux.DLMS.InterfaceType.TInterfaceType;
begin
  Result := FSettings.InterfaceType;
end;

procedure TGXDLMSNotify.set_Authentication(Value: TAuthentication);
begin
  FSettings.Authentication := value;
end;

procedure TGXDLMSNotify.set_InterfaceType(Value: Gurux.DLMS.InterfaceType.TInterfaceType);
begin
  FSettings.InterfaceType := value;
end;

function TGXDLMSNotify.get_ClientAddress: Integer;
begin
  Result := FSettings.ClientAddress;
end;

function TGXDLMSNotify.get_ServerAddress: Integer;
begin
  Result := FSettings.ServerAddress;
end;

function TGXDLMSNotify.get_UseLogicalNameReferencing: Boolean;
begin
  Result := FSettings.UseLogicalNameReferencing;
end;

procedure TGXDLMSNotify.set_UseLogicalNameReferencing(Value: Boolean);
begin
  FSettings.UseLogicalNameReferencing := value;
end;

procedure TGXDLMSNotify.set_ClientAddress(Value: Integer);
begin
  FSettings.ClientAddress := value;
end;

procedure TGXDLMSNotify.set_ServerAddress(Value: Integer);
begin
  FSettings.ServerAddress := value;
end;

// Add value of COSEM object to byte buffer.
procedure AddData(settings: TGXDLMSSettings; obj: TGXDLMSObject; index: Integer; buff: TGXByteBuffer);
var
  dt: TDataType;
  value : TValue;
  va: TValueEventArgs;
begin
  va:= TValueEventArgs.Create(settings, obj, index, 0, Nil);
  try
    value := obj.GetValue(va);
    dt := obj.GetDataType(index);
    if (dt = TDataType.dtNone) and (not value.IsEmpty) Then
    begin
        dt := TGXDLMSConverter.GetDLMSDataType(value);
    end;
    TGXCommon.SetData(buff, dt, value);
  finally
    FreeAndNil(va);
  end;
end;
// Generates data notification message(s).
function TGXDLMSNotify.GenerateDataNotificationMessages(time: TGXDateTime; data: TGXByteBuffer) : TArray<TBytes>;
var
  ln: TGXDLMSLNParameters;
  sn: TGXDLMSSNParameters;
begin
   if UseLogicalNameReferencing Then
  begin
    try
    ln := TGXDLMSLNParameters.Create(FSettings, 0, TCommand.DataNotification, 0, Nil, data, $ff, TCommand.None);
      ln.time := time;
      Result := TGXDLMS.GetLnMessages(ln);
    finally
      FreeAndNil(ln);
    end;
  end
  else
  begin
    try
      sn := TGXDLMSSNParameters.Create(FSettings, TCommand.DataNotification, 1, 0, data, Nil);
      Result := TGXDLMS.GetSnMessages(sn);
    finally
      FreeAndNil(sn);
    end;
  end;
  if ((Integer(FSettings.NegotiatedConformance) and Integer(TConformance.cfGeneralBlockTransfer)) = 0) and (Length(Result) <> 1) Then
  begin
      raise EArgumentException.Create('Data is not fit to one PDU. Use general block transfer.');
  end;
end;

function TGXDLMSNotify.GetData(buffer: TGXByteBuffer; reply: TGXReplyData): Boolean;
begin
  Result := TGXDLMS.GetData(FSettings, buffer, reply, nil);
end;

function TGXDLMSNotify.RetryPush(push: TGXDLMSPushSetup; timeoutSeconds: Cardinal): TArray<TBytes>;
begin
  Result := push.ConfirmedFrames(FSettings, nil, nil, timeoutSeconds);
end;

function TGXDLMSNotify.GeneratePushSetupMessages(date: TGXDateTime; push: TGXDLMSPushSetup) : TArray<TBytes>;
var
  buff: TGXByteBuffer;
  it : TGXDLMSCaptureObject;
  previous: TServiceClass;
  index, count: Integer;
begin
  if push = Nil Then
  begin
    raise EArgumentException.Create('Push parameter is null.');
  end;
  buff := TGXByteBuffer.Create;
  try
   buff.SetUInt8(Integer(TDataType.dtStructure));
  TGXCommon.SetObjectCount(push.PushObjectList.Count, buff);
  for it in push.PushObjectList do
  begin
    if it.AttributeIndex = 0 Then
    begin
      buff.SetUInt8(Integer(TDataType.dtStructure));
      count := it.Target.GetAttributeCount();
      TGXCommon.SetObjectCount(count, buff);
      index := 1;
      while(index <= count) do
      begin
          AddData(FSettings, it.Target, index, buff);
          index := index + 1;
      end;
    end
    else
    begin
        AddData(FSettings, it.Target, it.AttributeIndex, buff);
    end;
  end;
  if (push.Version >= 2) and (push.PushOperationMethod = 2) then
    Result := push.ConfirmedFrames(FSettings, date, buff, 0)
  else
  begin
    previous := FSettings.ServiceClass;
    try
      FSettings.ServiceClass := TServiceClass.scUnConfirmed;
      Result := GenerateDataNotificationMessages(date, buff);
    finally
      FSettings.ServiceClass := previous;
    end;
  end;
  finally
     FreeAndNil(buff);
  end;
end;
end.
