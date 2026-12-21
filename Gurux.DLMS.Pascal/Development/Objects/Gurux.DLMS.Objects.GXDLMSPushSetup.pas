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

unit Gurux.DLMS.Objects.GXDLMSPushSetup;

interface

uses GXCommon, SysUtils, Gurux.DLMS.GXReplyData, Rtti, Generics.Collections,
Gurux.DLMS.GXDateTime,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Objects.GXSendDestinationAndMethod,
Gurux.DLMS.Objects.ServiceType, Gurux.DLMS.Objects.MessageType,
Gurux.DLMS.GXDLMSCaptureObject, GXByteBuffer,
Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Compatibility;

type
TGXDLMSPushSetup = class(TGXDLMSObject)
  FPushObjectList: TObjectList<TGXDLMSCaptureObject>;
  FSendDestinationAndMethod : TGXSendDestinationAndMethod;
  FCommunicationWindow : TList<TPair<TGXDateTime, TGXDateTime>>;
  FRandomisationStartInterval : WORD;
  FNumberOfRetries : byte;
  FRepetitionDelay : WORD;
  FProtectionParameters, FConfirmationParameters: TGXValueArray;
  FPortReference: string;
  FPushClientSap: ShortInt;
  FOperationMethod: Byte;
  FLastConfirmation: TBytes;
  FDelayMin, FDelayExponent, FDelayMax: UInt16;
  FPendingBody: TBytes;
  FPendingDate: TGXDateTime;
  FPendingId: Cardinal;
  FStarted: UInt64;
  FRetries: Integer;
  FProtectedPush: Boolean;
  property PushConfirmation: TGXValueArray read FConfirmationParameters;
  property DelayMin: UInt16 read FDelayMin;
  property DelayExponent: UInt16 read FDelayExponent;
  property DelayMax: UInt16 read FDelayMax;
  property PushSap: ShortInt read FPushClientSap;
  property PushOperationMethod: Byte read FOperationMethod write FOperationMethod;
  property LastConfirmationDateTime: TBytes read FLastConfirmation;
  function ConfirmationPending: Boolean;
  function HandlePushConfirmation(reply: TGXReplyData): Boolean;
  function ConfirmedFrames(settings: TGXDLMSSettings; date: TGXDateTime; body: TGXByteBuffer;
    timeoutSeconds: Cardinal): TArray<TBytes>;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  destructor Destroy;override;

  property PushObjectList: TObjectList<TGXDLMSCaptureObject> read FPushObjectList;
  property SendDestinationAndMethod: TGXSendDestinationAndMethod read FSendDestinationAndMethod;
  property CommunicationWindow: TList<TPair<TGXDateTime, TGXDateTime>> read FCommunicationWindow;
  property RandomisationStartInterval: WORD read FRandomisationStartInterval write FRandomisationStartInterval;
  property NumberOfRetries: byte read FNumberOfRetries write FNumberOfRetries;
  property RepetitionDelay: WORD read FRepetitionDelay write FRepetitionDelay;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;

  //Activates the push process.
  function Activate(client: IGXDLMSClient) : TArray<TBytes>;
end;

implementation
uses GXObjectFactory, Math, Gurux.DLMS.Command, Gurux.DLMS.RequestTypes, Gurux.DLMS.Security,
Gurux.DLMS.Priority, Gurux.DLMS.GXDLMS, Gurux.DLMS.GXDLMSLNParameters, Gurux.DLMS.Objects.GXCosemValue;

type
  // Named specialization for checked TValue boxing.
  TGXPushSetupBoxed1 = TArray<TGXDLMSCaptureObject>;
  // Named specialization for checked TValue boxing.
  TGXPushSetupBoxed2 = TArray<TPair<TGXDateTime, TGXDateTime>>;


type
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXPushSetupCollection1 = TList<TPair<TGXDateTime, TGXDateTime>>;


constructor TGXDLMSPushSetup.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSPushSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSPushSetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otPushSetup, ln, 0);
  FPushObjectList := TObjectList<TGXDLMSCaptureObject>.Create();
  FSendDestinationAndMethod := TGXSendDestinationAndMethod.Create();
  FCommunicationWindow := TGXPushSetupCollection1.Create();
  FConfirmationParameters:=TGXCosemValue.DefaultValue('s(25,6)').AsType<TGXValueArray>;
  FConfirmationParameters[0]:=TValue.From<TBytes>(TBytes.Create($FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$80,0,$FF));
  FLastConfirmation:=TBytes.Create($FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$80,0,$FF);
end;

function TGXDLMSPushSetup.ConfirmationPending: Boolean;
begin
  Result := Length(FPendingBody) <> 0;
end;

function TGXDLMSPushSetup.HandlePushConfirmation(reply: TGXReplyData): Boolean;
var
  received: TGXDateTime;
  buffer: TGXByteBuffer;
begin
  Result := False;
  if not ConfirmationPending or (reply = nil) or not reply.Complete or (reply.Error <> 0)
    or (reply.MoreData <> TRequestTypes.rtNone) or (reply.Command <> TCommand.DataNotificationConfirm)
    or ((reply.InvokeId and $40FFFFFF) <> (FPendingId and $40FFFFFF))
    or (FProtectedPush and (reply.CipheredCommand = TCommand.None)) then Exit;
  received := TGXDateTime.Create(Now);
  buffer := TGXByteBuffer.Create;
  try
    TGXCommon.SetData(buffer, TDataType.dtOctetString, received);
    FLastConfirmation := buffer.SubArray(2, 12);
    FPendingBody := nil;
    FreeAndNil(FPendingDate);
    Result := True;
  finally
    buffer.Free;
    received.Free;
  end;
end;

function TGXDLMSPushSetup.ConfirmedFrames(settings: TGXDLMSSettings; date: TGXDateTime;
  body: TGXByteBuffer; timeoutSeconds: Cardinal): TArray<TBytes>;
var
  elapsed, delay, maximum: Double;
  buffer: TGXByteBuffer;
  p: TGXDLMSLNParameters;
  secured: Boolean;
  i: Integer;
begin
  Result := nil;
  secured := (settings.Cipher <> nil) and (settings.Cipher.Security <> TSecurity.None);
  if body <> nil then
  begin
    if ConfirmationPending or not settings.UseLogicalNameReferencing then
      raise EArgumentException.Create('Confirmed push pending or logical names disabled');
    FPendingId := $40000000 or (settings.LongInvokeID and $FFFFFF);
    if settings.Priority = TPriority.prHigh then FPendingId := FPendingId or $80000000;
    FreeAndNil(FPendingDate);
    if date <> nil then
    begin
      FPendingDate := TGXDateTime.Create(date.Time);
      FPendingDate.Skip := date.Skip;
      FPendingDate.Status := date.Status;
      FPendingDate.TimeZone := date.TimeZone;
      FPendingDate.Extra := date.Extra;
    end;
    FProtectedPush := secured;
    FRetries := 0;
    buffer := TGXByteBuffer.Create(body.ToArray);
  end
  else
  begin
    elapsed := (GetTickCount64 - FStarted) / 1000;
    if not ConfirmationPending or (elapsed < timeoutSeconds) then Exit;
    if FRetries >= NumberOfRetries then
    begin
      FPendingBody := nil;
      FreeAndNil(FPendingDate);
      Exit;
    end;
    maximum := FDelayMax;
    delay := FDelayMin;
    for i := 1 to FRetries do
      delay := Min(maximum, delay * FDelayExponent / 100);
    if elapsed < timeoutSeconds + Ceil(Min(maximum, delay)) then Exit;
    if secured <> FProtectedPush then raise EArgumentException.Create('Push protection changed');
    buffer := TGXByteBuffer.Create(FPendingBody);
  end;
  try
    p := TGXDLMSLNParameters.Create(settings, FPendingId, TCommand.DataNotification, 0,
      nil, buffer, $FF, TCommand.None);
    try
      p.Time := FPendingDate;
      Result := TGXDLMS.GetLnMessages(p);
    finally
      p.Free;
    end;
    if body <> nil then
    begin
      FPendingBody := body.ToArray;
      settings.LongInvokeID := (settings.LongInvokeID + 1) and $FFFFFF;
    end
    else Inc(FRetries);
    FStarted := GetTickCount64;
  finally
    buffer.Free;
  end;
end;

destructor TGXDLMSPushSetup.Destroy;
begin
  FPendingDate.Free;
  inherited;
  FreeAndNil(FPushObjectList);
  FreeAndNil(FSendDestinationAndMethod);
  FreeAndNil(FCommunicationWindow);
end;

function TGXDLMSPushSetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, TValue.From<TGXPushSetupBoxed1>(FPushObjectList.ToArray()),
            FSendDestinationAndMethod, TValue.From<TGXPushSetupBoxed2>(FCommunicationWindow.ToArray()),
            FRandomisationStartInterval, FNumberOfRetries, FRepetitionDelay);
  SetLength(Result, GetAttributeCount);
  if Version > 0 then
  begin
    Result[7] := FPortReference;
    Result[8] := FPushClientSap;
    Result[9] := TValue.From<TGXValueArray>(FProtectionParameters);
  end;
  if Version > 1 then
  begin
    Result[6] := TValue.From<TGXValueArray>(TGXValueArray.Create(TValue.From<UInt16>(FDelayMin),
      TValue.From<UInt16>(FDelayExponent), TValue.From<UInt16>(FDelayMax)));
    Result[10] := FOperationMethod;
    Result[11] := TValue.From<TGXValueArray>(FConfirmationParameters);
    Result[12] := TValue.From<TBytes>(FLastConfirmation);
  end;
end;

function TGXDLMSPushSetup.Activate(client: IGXDLMSClient) : TArray<TBytes>;
begin
  Result := client.Method(Self, 1, 0, TDataType.dtInt8);
end;

function TGXDLMSPushSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //PushObjectList
    if All or CanRead(2) then
      items.Add(2);
    //SendDestinationAndMethod
    if All or CanRead(3) then
      items.Add(3);
    //CommunicationWindow
    if All or CanRead(4) then
      items.Add(4);
    //RandomisationStartInterval
    if All or CanRead(5) then
      items.Add(5);
    //NumberOfRetries
    if All or CanRead(6) then
      items.Add(6);
    //RepetitionDelay
    if All or CanRead(7) then
      items.Add(7);
    if Version > 0 then
    begin
      if All or CanRead(8) then items.Add(8);
      if All or CanRead(9) then items.Add(9);
      if All or CanRead(10) then items.Add(10);
    end;
    if Version > 1 then
    begin
      if All or CanRead(11) then items.Add(11);
      if All or CanRead(12) then items.Add(12);
      if All or CanRead(13) then items.Add(13);
    end;
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSPushSetup.GetAttributeCount: Integer;
begin
  if Version=0 then Result:=7 else if Version=1 then Result:=10 else Result:=13;
end;

function TGXDLMSPushSetup.GetMethodCount: Integer;
begin
  if Version<2 then Result:=1 else Result:=2;
end;

function TGXDLMSPushSetup.GetDataType(index: Integer): TDataType;
begin
  if (Version>0) and (index>7) then begin
   case index of
   8: Result:=TDataType.dtOctetString;
   13: Result:=TDataType.dtDateTime;
   9: Result:=TDataType.dtInt8;
   10: Result:=TDataType.dtArray;
   11: Result:=TDataType.dtEnum;
   12: Result:=TDataType.dtStructure;
   else raise EArgumentException.Create('Invalid push attribute'); end;
   Exit;
  end;
  if (Version>1) and (index=7) then begin Result:=TDataType.dtStructure; Exit; end;
  if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 Then
    Result := TDataType.dtArray
  else if index = 3 Then
    Result := TDataType.dtStructure
  else if index = 4 Then
    Result := TDataType.dtArray
  else if index = 5 Then
    Result := TDataType.dtUInt16
  else if index = 6 Then
    Result := TDataType.dtUInt8
  else if index = 7 Then
    Result := TDataType.dtUInt16
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

function TGXDLMSPushSetup.GetValue(e: TValueEventArgs): TValue;
var
 buff: TGXByteBuffer;
 it: TGXDLMSCaptureObject;
 it2: TPair<TGXDateTime, TGXDateTime>;
begin
  if Version>0 then begin
   case e.Index of
   8: begin Result:=TValue.From<TBytes>(TGXCommon.GetLogicalName(FPortReference)); Exit; end;
   9: begin Result:=TValue.From<ShortInt>(FPushClientSap); Exit; end;
   10: begin Result:=TValue.From<TBytes>(TGXCosemValue.Encode('a(s(22,s(9,9,9,s(22,*))))',TValue.From<TGXValueArray>(FProtectionParameters))); Exit; end;
   11: begin Result:=Integer(FOperationMethod); Exit; end;
   12: begin Result:=TValue.From<TBytes>(TGXCosemValue.Encode('s(25,6)',TValue.From<TGXValueArray>(FConfirmationParameters))); Exit; end;
   13: begin Result:=TValue.From<TBytes>(FLastConfirmation); Exit; end;
   end;
  end;
  if (Version>1) and (e.Index=7) then begin
   Result:=TValue.From<TBytes>(TGXCosemValue.Encode('s(18,18,18)',TValue.From<TGXValueArray>(TGXValueArray.Create(TValue.From<UInt16>(FDelayMin),TValue.From<UInt16>(FDelayExponent),TValue.From<UInt16>(FDelayMax))))); Exit;
  end;
  buff:= TGXByteBuffer.Create();
  try
    if (e.Index = 1) then
      Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName))
    else if e.Index = 2 Then
    begin
      buff.SetUInt8(Integer(TDataType.dtArray));
      TGXCommon.SetObjectCount(FPushObjectList.Count, buff);
      for it in FPushObjectList do
      begin
        buff.SetUInt8(Integer(TDataType.dtStructure));
        buff.SetUInt8(4 + Ord(Version >= 1) + Ord(Version >= 2));
        TGXCommon.SetData(buff, TDataType.dtUInt16, Integer(it.Target.ObjectType));
        TGXCommon.SetData(buff, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetLogicalName(it.Target.LogicalName)));
        TGXCommon.SetData(buff, TDataType.dtInt8, it.AttributeIndex);
        TGXCommon.SetData(buff, TDataType.dtUInt16, it.DataIndex);
        if Version >= 1 then
          if it.Restriction.IsEmpty then buff.SetArray(TBytes.Create(2, 2, 22, 0, 0))
          else buff.SetArray(TGXCosemValue.Encode(TGXDLMSCaptureObject.RestrictionSchema(it.Restriction, Version >= 3), it.Restriction));
        if Version >= 2 then
          if it.Columns.IsEmpty then buff.SetArray(TBytes.Create(1, 0))
          else buff.SetArray(TGXCosemValue.Encode('a(s(18,9,15,18))', it.Columns));
      end;
      Result := TValue.From<TBytes>(buff.ToArray());
    end
    else if e.Index = 3 Then
    begin
      buff.SetUInt8(Integer(TDataType.dtStructure));
      buff.SetUInt8(3);
      TGXCommon.SetData(buff, TDataType.dtEnum, Integer(FSendDestinationAndMethod.FService));
      TGXCommon.SetData(buff, TDataType.dtOctetString, TValue.From<TBytes>(TGXCommon.GetBytes(FSendDestinationAndMethod.FDestination)));
      TGXCommon.SetData(buff, TDataType.dtEnum, Integer(FSendDestinationAndMethod.FMessage));
      Result := TValue.From<TBytes>(buff.ToArray());
    end
    else if e.Index = 4 Then
    begin
      buff.SetUInt8(Integer(TDataType.dtArray));
      TGXCommon.SetObjectCount(FCommunicationWindow.Count, buff);
      for it2 in FCommunicationWindow do
      begin
        buff.SetUInt8(Integer(TDataType.dtStructure));
        buff.SetUInt8(2);
        TGXCommon.SetData(buff, TDataType.dtOctetString, it2.Key);
        TGXCommon.SetData(buff, TDataType.dtOctetString, it2.Value);
      end;
      Result := TValue.From<TBytes>(buff.ToArray());
    end
    else if e.Index = 5 Then
      Result := FRandomisationStartInterval
    else if e.Index = 6 Then
      Result := FNumberOfRetries
    else if e.Index = 7 Then
      Result := FRepetitionDelay
    else
      raise Exception.Create('GetValue failed. Invalid attribute index.');

  finally
    FreeAndNil(buff);
  end;

end;

procedure TGXDLMSPushSetup.SetValue(e: TValueEventArgs);
var
  it : TValue;
  tmp : TArray<TValue>;
  obj : TGXDLMSObject;
  starttm, endtm : TGXDateTime;
  encodedDate: TGXByteBuffer;
  rawDate: TBytes;
  co: TGXDLMSCaptureObject;
  ln: String;
  ot: WORD;
begin
  if Version>0 then begin
   case e.Index of
   8: begin FPortReference:=TGXCommon.ToLogicalName(e.Value); Exit; end;
   9: begin FPushClientSap:=e.Value.AsInteger; Exit; end;
   10: begin FProtectionParameters:=TGXCosemValue.Normalize('a(s(22,s(9,9,9,s(22,*))))',e.Value).AsType<TGXValueArray>; Exit; end;
   11: begin FOperationMethod:=e.Value.AsInteger; Exit; end;
   12: begin FConfirmationParameters:=TGXCosemValue.Normalize('s(25,6)',e.Value).AsType<TGXValueArray>; Exit; end;
   13: begin
     if e.Value.IsObject and (e.Value.AsObject is TGXDateTime) then begin
       encodedDate := TGXByteBuffer.Create;
       try
         TGXCommon.SetData(encodedDate, TDataType.dtDateTime, e.Value);
         rawDate := encodedDate.SubArray(1, 12);
       finally
         encodedDate.Free;
       end;
     end else rawDate := e.Value.AsType<TBytes>;
     if Length(rawDate) <> 12 then raise EArgumentException.Create('Date-time length');
     FLastConfirmation := Copy(rawDate);
     Exit;
   end;
   end;
  end;
  if (Version>1) and (e.Index=7) then begin
   FDelayMin:=e.Value.GetArrayElement(0).AsType<TValue>().AsInteger; FDelayExponent:=e.Value.GetArrayElement(1).AsType<TValue>().AsInteger; FDelayMax:=e.Value.GetArrayElement(2).AsType<TValue>().AsInteger; Exit;
  end;

  if (e.Index = 1) then
  begin
   FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    PushObjectList.Clear();
    if (e.Value.IsType<TGXValueArray>()) Then
    begin
      for it in e.Value.AsType<TGXValueArray>() do
      begin
        tmp := it.AsType<TGXValueArray>();
        if Length(tmp) <> 4 + Ord(Version >= 1) + Ord(Version >= 2) then
          raise EArgumentException.Create('Invalid push capture definition');
        ot := tmp[0].AsInteger;
        ln := TGXCommon.ToLogicalName(tmp[1]);
        obj := e.Settings.Objects.FindByLN(TObjectType(ot), ln);
        if obj = Nil then
        begin
          obj := TGXObjectFactory.CreateObject(ot);
          obj.LogicalName := ln;
          co := TGXDLMSCaptureObject.Create(obj, tmp[2].AsInteger, tmp[3].AsInteger, True);
        end
        else
          co := TGXDLMSCaptureObject.Create(obj, tmp[2].AsInteger, tmp[3].AsInteger);
        try
          if Version >= 1 then co.Restriction := TGXCosemValue.Normalize(TGXDLMSCaptureObject.RestrictionSchema(tmp[4], Version >= 3), tmp[4]);
          if Version >= 2 then co.Columns := TGXCosemValue.Normalize('a(s(18,9,15,18))', tmp[5]);
          PushObjectList.Add(co);
        except
          co.Free;
          raise;
        end;
      end;
    end
  end
  else if e.Index = 3 Then
  begin
    if (e.Value.IsType<TGXValueArray>()) Then
    begin
      tmp := e.Value.AsType<TGXValueArray>();
      if Length(tmp) = 0 Then
      begin
        SendDestinationAndMethod.Service := TServiceType.stTCP;
        SendDestinationAndMethod.Destination := '';
        SendDestinationAndMethod.Message := TMessageType.mtCosemApdu;
      end
      else
      begin
        SendDestinationAndMethod.Service := TServiceType(tmp[0].AsInteger);
        SendDestinationAndMethod.Destination := TEncoding.ASCII.GetString(tmp[1].AsType<TBytes>());
        SendDestinationAndMethod.Message := TMessageType(tmp[2].AsInteger);
      end;
    end;
  end
  else if e.Index = 4 Then
  begin
    FCommunicationWindow.Clear();
    if (e.Value.IsType<TGXValueArray>()) Then
    begin
      for it in e.Value.AsType<TGXValueArray>() do
      begin
        tmp := it.AsType<TGXValueArray>();
        starttm := TGXCommon.ChangeType(tmp[0].AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
        endtm := TGXCommon.ChangeType(tmp[1].AsType<TBytes>(), TDataType.dtDateTime).AsType<TGXDateTime>();
        CommunicationWindow.Add(TPair<TGXDateTime, TGXDateTime>.Create(starttm, endtm));
      end;
    end;
  end
  else if e.Index = 5 Then
    FRandomisationStartInterval := e.Value.AsInteger
  else if e.Index = 6 Then
    FNumberOfRetries := e.Value.AsInteger
  else if e.Index = 7 Then
  begin
    if Version < 2 then
    begin
      FRepetitionDelay := e.Value.AsInteger;
    end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSPushSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  if e.Index <> 1 then
    raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
