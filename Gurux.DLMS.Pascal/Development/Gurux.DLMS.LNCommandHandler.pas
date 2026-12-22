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

unit Gurux.DLMS.LNCommandHandler;

interface
uses SysUtils, Rtti, Gurux.DLMS.ObjectType, Gurux.DLMS.GXDLMSTranslatorStructure,
Gurux.DLMS.TranslatorTags, Gurux.DLMS.GXDLMSConverter, Gurux.DLMS.GXDLMSObject,
GXByteBuffer, Gurux.DLMS.ErrorCode, GXDataInfo, GXCommon, Gurux.DLMS.Command,
Gurux.DLMS.GXDLMSLNParameters, TranslatorOutputType, AccessServiceCommandType,
Gurux.DLMS.GXReplyData, Gurux.DLMS.DataType, Gurux.DLMS.GXDateTime,
Gurux.DLMS.GXDLMSServerNotifier,
Gurux.DLMS.ActionRequestType,
Gurux.DLMS.GXDLMSConnectionEventArgs,
  Gurux.DLMS.Compatibility;

type

TGXDLMSLNCommandHandler = class
private
  class procedure MethodRequest(
    settings: TGXDLMSSettings;
    tp: TActionRequestType;
    invokeId: BYTE;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    connectionInfo: TGXDLMSConnectionEventArgs;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);

  class procedure AppendAttributeDescriptor(
      xml: TGXDLMSTranslatorStructure; ci:
      Integer;
      ln: TBytes;
      attributeIndex: BYTE);

  class procedure AppendMethodDescriptor(
      xml: TGXDLMSTranslatorStructure;
      ci: Integer;
      ln: TBytes;
      attributeIndex: BYTE);

  class procedure GetRequestNormal(
      settings: TGXDLMSSettings;
      server: TGXDLMSServerNotifier;
      invokeID: BYTE;
      data: TGXByteBuffer;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand);

  class procedure GetRequestWithList(
      settings: TGXDLMSSettings;
      invokeID: BYTE;
      data: TGXByteBuffer;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand);


  class procedure HandleSetRequestNormal(
      settings: TGXDLMSSettings;
      data: TGXByteBuffer;
      ct: BYTE;
      p: TGXDLMSLNParameters;
      xml: TGXDLMSTranslatorStructure);

  class procedure HanleSetRequestWithDataBlock(
      settings: TGXDLMSSettings;
      data: TGXByteBuffer;
      p: TGXDLMSLNParameters;
      xml: TGXDLMSTranslatorStructure);

  class procedure HanleSetRequestWithList(
      settings: TGXDLMSSettings;
      invoke: BYTE;
      data: TGXByteBuffer;
      p: TGXDLMSLNParameters;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand);

public
  class procedure GetRequestNextDataBlock(
      settings: TGXDLMSSettings;
      server: TGXDLMSServerNotifier;
      invokeID: BYTE;
      data: TGXByteBuffer;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      streaming: Boolean;
      cipheredCommand: TCommand);

  class procedure HandleGetRequest(
      settings: TGXDLMSSettings;
      server: TGXDLMSServerNotifier;
      data: TGXByteBuffer ;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand);

  class procedure HandleSetRequest(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);

  // Handle action request.
  class procedure HandleMethodRequest(
      settings: TGXDLMSSettings;
      server: TGXDLMSServerNotifier;
      data: TGXByteBuffer;
      connectionInfo: TGXDLMSConnectionEventArgs;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand);

  class procedure HandleAccessRequest(
      settings: TGXDLMSSettings;
      server: TGXDLMSServerNotifier;
      data: TGXByteBuffer;
      replyData: TGXByteBuffer;
      xml: TGXDLMSTranslatorStructure;
      cipheredCommand: TCommand; response: TCommand = TCommand.AccessResponse;
      shortInvoke: Byte = 0; singleSet: Boolean = False);

  // Handle Event Notification.
  class procedure HandleEventNotification(
      settings: TGXDLMSSettings;
      reply: TGXReplyData);

end;
implementation
uses Gurux.DLMS.GetCommandType, Gurux.DLMS.SingleReadResponse,
Gurux.DLMS.SetRequestType,
Gurux.DLMS.Objects.GXDLMSAssociationLogicalName,
Gurux.DLMS.Objects.GXDLMSAssociationShortName,
Gurux.DLMS.Objects.GXDLMSProfileGeneric,
Gurux.DLMS.GXDLMS,
Gurux.DLMS.ActionResponseType,
Gurux.DLMS.ConnectionState,
Gurux.DLMS.GXDLMSConfirmedServiceError,
Gurux.DLMS.ConfirmedServiceError,
Gurux.DLMS.ServiceError,
Gurux.DLMS.Service,
Gurux.DLMS.Enums.MethodAccessMode3,
Gurux.DLMS.GXDLMSLongTransaction,
Gurux.DLMS.AssociationStatus,
Gurux.DLMS.Objects.GXDLMSSecuritySetup,
Gurux.DLMS.Conformance, Gurux.DLMS.AccessMode;

class procedure TGXDLMSLNCommandHandler.AppendAttributeDescriptor(
    xml: TGXDLMSTranslatorStructure;
    ci: Integer;
    ln: TBytes;
    attributeIndex: BYTE);
var
  tmp: String;
begin
  xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
  if xml.Comments Then
    xml.AppendComment(TGXDLMSConverter.ToString(TObjectType(ci)));

  tmp := xml.IntegerToHex(LONGWORD(ci), 4);
  xml.AppendLine(LONGWORD(TTranslatorTags.ClassId), '', tmp);
  if xml.Comments Then
    xml.AppendComment(TGXDLMSObject.toLogicalName(ln));
  tmp := TGXByteBuffer.ToHexString(ln, False, 0, 6);
  xml.AppendLine(LONGWORD(TTranslatorTags.InstanceId), '', tmp);
  tmp := xml.IntegerToHex(attributeIndex, 2);
  xml.AppendLine(LONGWORD(TTranslatorTags.AttributeId), '', tmp);
  xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
end;

class procedure TGXDLMSLNCommandHandler.AppendMethodDescriptor(
    xml: TGXDLMSTranslatorStructure;
    ci: Integer;
    ln: TBytes;
    attributeIndex: BYTE);
var
  tmp: String;
begin
  xml.AppendStartTag(LONGWORD(TTranslatorTags.MethodDescriptor));
  if xml.Comments Then
    xml.AppendComment(TGXDLMSConverter.ToString(TObjectType(ci)));

  tmp := xml.IntegerToHex(LONGWORD(ci), 4);
  xml.AppendLine(LONGWORD(TTranslatorTags.ClassId), '', tmp);
  tmp := TGXDLMSObject.toLogicalName(ln);
  xml.AppendComment(tmp);
  tmp := TGXCommon.ToHexString(ln, False, 0, 6);
  xml.AppendLine(LONGWORD(TTranslatorTags.InstanceId), '', tmp);
  tmp := xml.IntegerToHex(attributeIndex, 2);
  xml.AppendLine(LONGWORD(TTranslatorTags.MethodId), '', tmp);
  xml.AppendEndTag(LONGWORD(TTranslatorTags.MethodDescriptor));
end;

class procedure TGXDLMSLNCommandHandler.GetRequestNormal(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    invokeID: BYTE;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  attributeIndex: BYTE;
  ln: TBytes;
  ci : TObjectType;
  selection, selector: BYTE;
  info: TGXDataInfo;
  obj: TGXDLMSObject;
  parameters : TValue;
  e: TValueEventArgs;
  signResponse: Boolean;
  status: TErrorCode;
  p: TGXDLMSLNParameters;
  value: TValue;
  bb : TGXByteBuffer;
  args : TArray<TValueEventArgs>;
begin
   signResponse := cipheredCommand = TCommand.GeneralSigning;
   // Get type.
  status := TErrorCode.ecOk;
  settings.count := 0;
  settings.Index := 0;
  settings.ResetBlockIndex();
  // CI
  ci := TObjectType(data.GetUInt16());
  SetLength(ln, 6);
  data.Get(ln);
  // Attribute Id
  attributeIndex := data.GetUInt8();
  // Access selection
  selection := data.GetUInt8();
  selector := 0;
  if selection <> 0 Then
    selector := data.GetUInt8();

  if xml <> Nil Then
  begin
    AppendAttributeDescriptor(xml, Integer(ci), ln, attributeIndex);
    if selection <> 0 Then
    begin
        xml.AppendStartTag(LONGWORD(TTranslatorTags.AccessSelection));
        xml.AppendLine(LONGWORD(TTranslatorTags.AccessSelector), '',
            xml.IntegerToHex(selector, 2));
        xml.AppendStartTag(LONGWORD(TTranslatorTags.AccessParameters));
        info := TGXDataInfo.Create();
        try
          info.Xml := xml;
          TGXCommon.GetData(data, info);
        finally
          FreeAndNil(info);
        end;
        xml.AppendEndTag(LONGWORD(TTranslatorTags.AccessParameters));
        xml.AppendEndTag(LONGWORD(TTranslatorTags.AccessSelection));
    end;
    Exit;
  end;
  if server.GetTransaction() <> Nil Then
  begin
    server.GetTransaction().Free;
    server.SetTransaction(Nil);
  end;
  if selection <> 0 Then
  begin
    parameters := TGXCommon.GetData(data, info);
  end;

  obj := Nil;
  if (ci = TObjectType.otAssociationLogicalName) and (TGXCommon.ToLogicalName(ln) = '0.0.40.0.0.255') Then
  begin
      obj := settings.GetAssignedAssociation();
  end;
  if obj = Nil Then
  begin
      obj := settings.Objects.FindByLN(ci, TGXCommon.ToLogicalName(ln));
  end;
  if obj = Nil Then
  begin
      obj := server.FindObject(ci, 0, TGXCommon.ToLogicalName(ln));
  end;
  bb := TGXByteBuffer.Create();
  e := TValueEventArgs.Create(obj, attributeIndex, selector, parameters);
  args := TArray<TValueEventArgs>.Create(e);
  try
    e.InvokeId := invokeID;
    if obj = Nil Then
    begin
      // "Access Error : Device reports a undefined object."
      status := TErrorCode.ecUndefinedObject;
    end
    else
    begin
        if ((Integer(server.GetAttributeAccess(e)) and Integer(TAccessMode.Read)) = 0) or
           (((Ord(obj.GetAccess3(attributeIndex)) and $FC) <> 0) and
             ((settings.Cipher = nil) or not settings.Cipher.AllowAccessProtection(
              Ord(obj.GetAccess3(attributeIndex)), Ord(cipheredCommand), settings.SourceSystemTitle, signResponse))) Then
        begin
            //Read Write denied.
            status := TErrorCode.ecReadWriteDenied;
        end
        else
        begin
            // Handle default Association LN read as a special case.
            if ((obj is TGXDLMSAssociationLogicalName)
                    or (obj is TGXDLMSAssociationShortName)) and (attributeIndex = 1) Then
            begin
                TGXDLMS.AppendData(obj, attributeIndex, bb, TValue.From<TBytes>(ln));
            end
            else
            begin
                server.PreRead(args);
                if e.Handled Then
                begin
                  value := e.Value;
                end
                else
                begin
                    settings.Count := e.RowEndIndex - e.RowBeginIndex;
                    value := obj.GetValue(e);
                end;
                if e.ByteArray then
                begin
                    bb.SetArray(value.AsType<TBytes>());
                end
                else
                begin
                    TGXDLMS.AppendData(obj, attributeIndex, bb, value);
                end;
                server.PostRead(args);
                status := e.Error;
            end;
        end;
    end;
    p := TGXDLMSLNParameters.Create(settings, e.InvokeId, TCommand.GetResponse, 1, Nil, bb, BYTE(status), cipheredCommand);
    try
      if signResponse then p.AccessMode := $80;
      TGXDLMS.GetLNPdu(p, replyData);
      // The association list is already encoded. Keep only the unread bytes.
      if (p.Command = TCommand.GetResponse) and (bb.Available <> 0) Then
      begin
        server.SetTransaction(TGXDLMSLongTransaction.Create(Nil, TCommand.GetRequest, bb));
        server.GetTransaction.SignResponse := signResponse;
        server.GetTransaction.SignedRequest := cipheredCommand = TCommand.GeneralSigning;
      end;
    finally
      p.Free;
    end;
   finally
   FreeAndNil(bb);
   FreeAndNil(e);
  end;
end;

class procedure TGXDLMSLNCommandHandler.GetRequestNextDataBlock(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    invokeID: BYTE;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    streaming: Boolean;
    cipheredCommand: TCommand);
var
  index: LONGWORD;
  transaction: TGXDLMSLongTransaction;
  p: TGXDLMSLNParameters;
  status: TErrorCode;
begin
  if streaming Then
    Exit;
  index := data.GetUInt32();
  if xml <> Nil Then
  begin
    xml.AppendLine(LONGWORD(TTranslatorTags.BlockNumber), '', xml.IntegerToHex(index, 8));
    Exit;
  end;
  transaction := server.GetTransaction();
  status := TErrorCode.ecOk;
  if (transaction = Nil) or (transaction.Command <> TCommand.GetRequest) Then
    status := TErrorCode.ecNoLongGetOrReadInProgress
  else if index <> settings.BlockIndex Then
    status := TErrorCode.ecDataBlockNumberInvalid;
  if status <> TErrorCode.ecOk Then
  begin
    p := TGXDLMSLNParameters.Create(settings, invokeID, TCommand.GetResponse, 1, Nil, Nil, Byte(status), cipheredCommand);
    try
      p.MultipleBlocks := False;
      TGXDLMS.GetLNPdu(p, replyData);
    finally
      p.Free;
    end;
    Exit;
  end;
  settings.IncreaseBlockIndex();
  if transaction.SignedRequest and (cipheredCommand <> TCommand.GeneralSigning) then
    raise EArgumentException.Create('Signed GET continuation required');
  p := TGXDLMSLNParameters.Create(settings, invokeID, TCommand.GetResponse, 2, Nil, transaction.Data, 0, cipheredCommand);
  if transaction.SignResponse then p.AccessMode := $80;
  try
    p.MultipleBlocks := True;
    TGXDLMS.GetLNPdu(p, replyData);
    if transaction.Data.Available = 0 Then
    begin
      server.SetTransaction(Nil);
      transaction.Free;
      settings.ResetBlockIndex();
    end;
  finally
    p.Free;
  end;
end;

class procedure TGXDLMSLNCommandHandler.GetRequestWithList(
    settings: TGXDLMSSettings;
    invokeID: BYTE;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  pos, cnt: Integer;
  ci: TObjectType;
  ln: TBytes;
  selection, attributeIndex: BYTE;
  info: TGXDataInfo;
  tmp: string;
begin
  cnt := TGXCommon.GetObjectCount(data);
  if xml <> Nil Then
  begin
    xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptorList), 'Qty', xml.IntegerToHex(cnt, 2), false);
  end;
  SetLength(ln, 6);
  for pos := 0 to cnt - 1 do
  begin
    ci := TObjectType(data.GetUInt16());
    data.Get(ln);
    attributeIndex := data.GetUInt8();
    // AccessSelection
    selection := data.GetUInt8();
    if selection <> 0 Then
    begin
      //selector :=
      data.GetUInt8();
      info := TGXDataInfo.Create;
      try
        info.Xml := xml;
        TGXCommon.GetData(data, info);
      finally
        FreeAndNil(info);
      end;
    end;
    if xml <> Nil Then
    begin
      xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptorWithSelection));
      xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
      xml.AppendComment(TGXDLMSConverter.ToString(ci));
      xml.AppendLine(LONGWORD(TTranslatorTags.ClassId), '', xml.IntegerToHex(LONGWORD(ci), 4));

      tmp := TGXDLMSObject.toLogicalName(ln);
      xml.AppendComment(tmp);
      tmp := TGXByteBuffer.ToHexString(ln, False, 0, Length(ln));
      xml.AppendLine(LONGWORD(TTranslatorTags.InstanceId), '', tmp);
      tmp := xml.IntegerToHex(attributeIndex, 2);
      xml.AppendLine(LONGWORD(TTranslatorTags.AttributeId), '', tmp);
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptorWithSelection));
    end;
  end;
  if xml <> Nil Then
    xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptorList));
end;

class procedure TGXDLMSLNCommandHandler.HandleGetRequest(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer ;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  ct: TGetCommandType;
  invokeID: Byte;
  tmp: string;
begin
  invokeID := 0;
  ct := TGetCommandType.ctNormal;
  //If GBT is used data is empty.
  if data.Size <> 0 Then
  begin
    // Get type.
    ct := TGetCommandType(data.GetUInt8());
    // Get invoke ID and priority.
    invokeID := data.GetUInt8();
    settings.UpdateInvokeId(invokeID);
    if xml <> Nil Then
    begin
      xml.AppendStartTag(LONGWORD(TCommand.GetRequest));
      xml.AppendStartTag(TCommand.GetRequest, LONGWORD(ct));
      tmp := xml.IntegerToHex(invokeID, 2);
      xml.AppendLine(LONGWORD(TTranslatorTags.InvokeId), '', tmp);
    end;
  end;
  // GetRequest normal
  if ct = TGetCommandType.ctNormal Then
      GetRequestNormal(settings, server, invokeID, data, replyData, xml, cipheredCommand)
  else if ct = TGetCommandType.ctNextDataBlock Then
    // Get request for next data block
    GetRequestNextDataBlock(settings, server, invokeID, data, replyData, xml, false, cipheredCommand)
  else if ct = TGetCommandType.ctWithList Then
  begin
    if xml = nil then
      HandleAccessRequest(settings, server, data, replyData, nil, cipheredCommand, TCommand.GetResponse, invokeID)
    else GetRequestWithList(settings, invokeID, data, replyData, xml, cipheredCommand);
  end;
  if xml <> Nil Then
  begin
    xml.AppendEndTag(TCommand.GetRequest, LONGWORD(ct));
    xml.AppendEndTag(LONGWORD(TCommand.GetRequest));
  end;
end;

class procedure TGXDLMSLNCommandHandler.HandleSetRequestNormal(
    settings: TGXDLMSSettings;
    data: TGXByteBuffer;
    ct: BYTE;
    p: TGXDLMSLNParameters;
    xml: TGXDLMSTranslatorStructure);
var
  info: TGXDataInfo;
  ci: UInt16;
  ln: TBytes;
  lastBlock, index: Byte;
  realSize, size, blockNumber: LONGWORD;
  str: string;
begin
  // Get type.
  ci := data.GetUInt16();
  SetLength(ln, 6);
  data.Get(ln);
  // Attribute index.
  index := data.GetUInt8();
  // Get Access Selection.
  //ch :=
  data.GetUInt8();
  if ct = 2 Then
  begin
    lastBlock := data.GetUInt8();
    p.MultipleBlocks := lastBlock = 0;
    blockNumber := data.GetUInt32();

    if blockNumber <> settings.BlockIndex Then
    begin
      p.Status := Byte(TErrorCode.ecDataBlockNumberInvalid);
      Exit;
    end;
    settings.IncreaseBlockIndex();
    size := TGXCommon.GetObjectCount(data);
    realSize := data.Size - data.Position;
    if size <> realSize Then
    begin
      p.Status := Byte(TErrorCode.ecDataBlockUnavailable);
      Exit;
    end;
    if xml <> Nil Then
    begin
      AppendAttributeDescriptor(xml, ci, ln, index);
      xml.AppendStartTag(LONGWORD(TTranslatorTags.DataBlock));
      str := xml.IntegerToHex(lastBlock, 2);
      xml.AppendLine(LONGWORD(TTranslatorTags.LastBlock), '', str);
      str := xml.IntegerToHex(blockNumber, 8);
      xml.AppendLine(LONGWORD(TTranslatorTags.BlockNumber), '', str);
      str := data.ToHex(false, data.Position, data.Available());
      xml.AppendLine(LONGWORD(TTranslatorTags.RawData), '', str);
      xml.AppendEndTag(LONGWORD(TTranslatorTags.DataBlock));
    end;
    Exit;
  end;
  if xml <> Nil Then
  begin
    AppendAttributeDescriptor(xml, ci, ln, index);
    xml.AppendStartTag(LONGWORD(TTranslatorTags.Value));
    info := TGXDataInfo.Create;
    try
      info.Xml := xml;
      TGXCommon.GetData(data, info);
    finally
      FreeAndNil(info);
    end;
    xml.AppendEndTag(LONGWORD(TTranslatorTags.VALUE));
    Exit;
  end;
end;

class procedure TGXDLMSLNCommandHandler.HanleSetRequestWithDataBlock(
    settings: TGXDLMSSettings;
    data: TGXByteBuffer;
    p: TGXDLMSLNParameters;
    xml: TGXDLMSTranslatorStructure);
var
  lastBlock: Byte;
  realSize, size, blockNumber: LONGWORD;
  str: string;
begin
  lastBlock := data.GetUInt8();
  p.MultipleBlocks := lastBlock = 0;
  blockNumber := data.GetUInt32();
  if (xml = Nil) and (blockNumber <> settings.BlockIndex) Then
  begin
     p.Status := Byte(TErrorCode.ecDataBlockNumberInvalid);
  end
  else
  begin
    settings.IncreaseBlockIndex();
    size := TGXCommon.GetObjectCount(data);
    realSize := data.Size - data.Position;
    if size <> realSize Then
    begin
      p.Status := Byte(TErrorCode.ecDataBlockUnavailable);
      Exit;
    end;
    if xml <> Nil Then
    begin
      xml.AppendStartTag(LONGWORD(TTranslatorTags.DataBlock));
      str := xml.IntegerToHex(lastBlock, 2);
      xml.AppendLine(LONGWORD(TTranslatorTags.LastBlock), '', str);
      str := xml.IntegerToHex(blockNumber, 8);
      xml.AppendLine(LONGWORD(TTranslatorTags.BlockNumber), '', str);
      str := data.ToHex(false, data.Position, data.Available());
      xml.AppendLine(LONGWORD(TTranslatorTags.RawData), '', str);
      xml.AppendEndTag(LONGWORD(TTranslatorTags.DataBlock));
      Exit;
    end;
  end;
end;

class procedure TGXDLMSLNCommandHandler.HanleSetRequestWithList(
    settings: TGXDLMSSettings;
    invoke: BYTE;
    data: TGXByteBuffer;
    p: TGXDLMSLNParameters;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  ci: UInt16;
  ln: TBytes;
  attributeIndex, selection: Byte;
  pos, cnt: LONGWORD;
  str: string;
  di: TGXDataInfo;
begin
  cnt := TGXCommon.GetObjectCount(data);
  if xml <> Nil Then
  begin
    str := xml.IntegerToHex(cnt, 2);
    xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptorList), 'Qty', str, false);
  end;
  SetLength(ln, 6);
  for pos := 1 to cnt do
  begin
    ci := data.GetUInt16();
    data.Get(ln);
    // Attribute Id
    attributeIndex := data.GetUInt8();
    // AccessSelection
    selection := data.GetUInt8();
    if selection <> 0 Then
    begin
      //selector :=
      data.GetUInt8();
      di := TGXDataInfo.Create;
      try
        di.Xml := xml;
        TGXCommon.GetData(data, di);
      finally
        FreeAndNil(di);
      end;
    end;
    if xml <> Nil Then
    begin
      xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptorWithSelection));
      xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
      xml.AppendComment(TGXDLMSConverter.ToString(TObjectType(ci)));
      xml.AppendLine(LONGWORD(TTranslatorTags.ClassId), '', xml.IntegerToHex(ci, 4));
      xml.AppendComment(TGXDLMSObject.toLogicalName(ln));
      xml.AppendLine(LONGWORD(TTranslatorTags.InstanceId), '', TGXCommon.ToHexString(ln, False, 0, 6));
      xml.AppendLine(LONGWORD(TTranslatorTags.AttributeId), '', xml.IntegerToHex(attributeIndex, 2));
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptor));
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptorWithSelection));
    end;
  end;
  cnt := TGXCommon.GetObjectCount(data);
  if xml <> Nil Then
  begin
    xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeDescriptorList));
    str := xml.IntegerToHex(cnt, 2);
    xml.AppendStartTag(LONGWORD(TTranslatorTags.ValueList), 'Qty', str, false);
  end;
  for pos := 1 to cnt do
  begin
    if (xml <> Nil) and (xml.OutputType = TTranslatorOutputType.StandardXml) Then
    begin
      xml.AppendStartTag(TCommand.WriteRequest, LONGWORD(TSingleReadResponse.Data));
    end;
    di := TGXDataInfo.Create;
    try
      di.Xml := xml;
      TGXCommon.GetData(data, di);
    finally
      FreeAndNil(di);
    end;
    if (xml <> Nil) and (xml.OutputType = TTranslatorOutputType.StandardXml) Then
        xml.AppendEndTag(TCommand.WriteRequest, LONGWORD(TSingleReadResponse.Data));
  end;
  if xml <> Nil Then
      xml.AppendEndTag(LONGWORD(TTranslatorTags.ValueList));
end;

class procedure TGXDLMSLNCommandHandler.HandleSetRequest(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  invoke: Byte;
  str: string;
  tp: TSetRequestType;
  p: TGXDLMSLNParameters;
begin
    // Get type.
    tp := TSetRequestType(data.GetUInt8());
    // Get invoke ID and priority.
    invoke := data.GetUInt8();
    settings.UpdateInvokeId(invoke);
    if (xml = nil) and (tp in [TSetRequestType.stNormal, TSetRequestType.stWithList]) then
    begin
      HandleAccessRequest(settings, server, data, replyData, nil, cipheredCommand, TCommand.SetResponse,
        invoke, tp = TSetRequestType.stNormal);
      Exit;
    end;
    if xml <> Nil Then begin
        xml.AppendStartTag(Integer(TCommand.SetRequest));
        xml.AppendStartTag(TCommand.SetRequest, Integer(tp));
        // InvokeIdAndPriority
        str := xml.IntegerToHex(invoke, 2);
        xml.AppendLine(Integer(TTranslatorTags.InvokeId), '', str);
    end;

    p := TGXDLMSLNParameters.Create(settings, invoke, TCommand.SetResponse, BYTE(tp), Nil, Nil, 0, cipheredCommand);
    if (tp = TSetRequestType.stNormal) or (tp = TSetRequestType.stFirstDataBlock) Then
        HandleSetRequestNormal(settings, data, BYTE(tp), p, xml)
    else if tp = TSetRequestType.stWithDataBlock Then
        // Set Request With Data Block
        HanleSetRequestWithDataBlock(settings, data, p, xml)
    else if tp = TSetRequestType.stWithList Then
        // Set Request With Data Block
        HanleSetRequestWithList(settings, invoke, data, p, xml, cipheredCommand)
    else
    begin
        settings.ResetBlockIndex();
        p.Status := Byte(TErrorCode.ecHardwareFault);
    end;
    if xml <> Nil Then
    begin
        xml.AppendEndTag(TCommand.SetRequest, Integer(tp));
        xml.AppendEndTag(Integer(TCommand.SetRequest));
    end;
end;

class procedure TGXDLMSLNCommandHandler.MethodRequest(
    settings: TGXDLMSSettings;
    tp: TActionRequestType;
    invokeId: BYTE;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    connectionInfo: TGXDLMSConnectionEventArgs;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  signResponse: Boolean;
  error : TErrorCode;
  bb: TGXByteBuffer;
  ci: TObjectType;
  ln: TBytes;
  id: BYTE;
  selection: BYTE;
  lastBlock: BYTE;
  p: TGXDLMSLNParameters;
  info: TGXDataInfo;
  di: TGXDataInfo;
  size: Integer;
  realSize: Integer;
  obj: TGXDLMSObject;
  e: TValueEventArgs;
  args: TArray<TValueEventArgs>;
  actionReply: TBytes;
  parameters: TValue;
  blockNumber: UINT32;
begin
    error := TErrorCode.ecOk;
    bb := TGXByteBuffer.Create();
    // CI
    ci := TObjectType(data.GetUInt16());
    SetLength(ln, 6);
    data.Get(ln);
    // Attribute Id
    id := data.GetUInt8();
    parameters := Nil;
    signResponse := cipheredCommand = TCommand.GeneralSigning;
    p := TGXDLMSLNParameters.Create(settings, invokeId, TCommand.MethodResponse,
        Integer(TActionResponseType.Normal),
        Nil, bb, 0, cipheredCommand);
    if tp = TActionRequestType.arNormal Then
    begin
        // Get parameters.
        selection := data.GetUInt8();
        if xml <> Nil Then
        begin
            AppendMethodDescriptor(xml, Integer(ci), ln, id);
            if selection <> 0 Then
            begin
                //MethodInvocationParameters
                xml.AppendStartTag(LONGWORD(TTranslatorTags.MethodInvocationParameters));
                di := TGXDataInfo.Create();
                di.xml := xml;
                TGXCommon.GetData(data, di);
                xml.AppendEndTag(LONGWORD(TTranslatorTags.MethodInvocationParameters));
            end;
            Exit;
        end;
        if selection <> 0 Then
        begin
            info := TGXDataInfo.Create();
            parameters := TGXCommon.GetData(data, info);
        end;
    end
    else if tp = TActionRequestType.arWithFirstBlock Then
    begin
        p.requestType := BYTE(TActionResponseType.NextBlock);
        p.status := $FF;
        lastBlock := data.GetUInt8();
        p.multipleBlocks := lastBlock = 0;
        blockNumber := data.GetUInt32();
        if (xml = Nil) and (blockNumber <> settings.BlockIndex) Then
        begin
            p.status := BYTE(TErrorCode.ecDataBlockNumberInvalid);
            Exit;
        end;
        settings.IncreaseBlockIndex();
        size := TGXCommon.GetObjectCount(data);
        realSize := data.Size - data.Position;
        if size <> realSize Then
        begin
            if xml = Nil Then
            begin
                p.status := BYTE(TErrorCode.ecDataBlockUnavailable);
                Exit;
            end;
            xml.AppendComment('Invalid block size.');
        end;
        if xml <> Nil Then
        begin
            AppendMethodDescriptor(xml, Integer(ci), ln, id);
            xml.AppendStartTag(LONGWORD(TTranslatorTags.DataBlock));
            xml.AppendLine(LONGWORD(TTranslatorTags.LastBlock), '', xml.IntegerToHex(lastBlock, 2));
            xml.AppendLine(LONGWORD(TTranslatorTags.BlockNumber), '', xml.IntegerToHex(blockNumber, 8));
            xml.AppendLine(LONGWORD(TTranslatorTags.RawData), '', data.RemainingHexString(false));
            xml.AppendEndTag(LONGWORD(TTranslatorTags.DataBlock));
            exit;
        end;
    end;

    obj := Nil;
    if (ci = TObjectType.otAssociationLogicalName) and (TGXCommon.ToLogicalName(ln) = '0.0.40.0.0.255') Then
    begin
      obj := settings.GetAssignedAssociation();
    end;
    if obj = Nil Then
    begin
      obj := settings.Objects.FindByLN(ci, TGXCommon.ToLogicalName(ln));
    end;
    if ((Integer(settings.Connected) and Integer(TConnectionState.csDlms)) = 0) and
     (cipheredCommand = TCommand.None) and ((ci <> TObjectType.otAssociationLogicalName) or (id <> 1)) Then
    begin
      //TODO:  replyData.SetArray(TGXDLMSServer.GenerateConfirmedServiceError(TConfirmedServiceError.InitiateError,
      //                TServiceError.Service, BYTE(TService.Unsupported)));
        Exit;
    end;
    e := Nil;
    if obj = Nil Then
    begin
      obj := server.FindObject(ci, 0, TGXCommon.ToLogicalName(ln));
    end;
    if obj = Nil Then
    begin
      // Device reports a undefined object.
      error := TErrorCode.ecUndefinedObject;
    end
    else
    begin
        e := TValueEventArgs.Create(obj, id, 0, parameters);
        e.FSettings := settings;
        args := TArray<TValueEventArgs>.Create(e);
        e.InvokeId := invokeId;
        if ((Integer(server.GetMethodAccess(e)) and Integer(TMethodAccessMode3.Access)) = 0) or
           (((Ord(obj.GetMethodAccess3(id)) and $FC) <> 0) and ((settings.Cipher = nil) or
            not settings.Cipher.AllowAccessProtection(Ord(obj.GetMethodAccess3(id)),
              Ord(cipheredCommand), settings.SourceSystemTitle, signResponse))) Then
        begin
            error := TErrorCode.ecReadWriteDenied;
        end
        else
        begin
            try
            begin
                if p.multipleBlocks Then
                begin
                  server.SetTransaction(TGXDLMSLongTransaction.Create(args, TCommand.MethodRequest, data));
                end
                //Check transaction so invoke is not called multiple times.
                //This might happen when all data can't fit to one PDU.
                else if server.GetTransaction() = Nil Then
                begin
                    p.requestType := BYTE(TActionResponseType.Normal);
                    server.PreAction(args);
                    if e.Handled Then
                    begin
                      actionReply := e.Value.AsType<TBytes>();
                    end
                    else
                    begin
                      actionReply := obj.Invoke(e);
                      server.PostAction(args);
                    end;
                    //Set default action reply if not given.
                    if (actionReply <> Nil) and (e.Error = TErrorCode.ecOk) Then
                    begin
                      //Add return parameters
                      bb.SetUInt8(1);
                      //Add parameters error code.
                      bb.SetUInt8(0);
                      TGXCommon.SetData(bb, TGXDLMSConverter.GetDLMSDataType(TValue.From<TBytes>(actionReply)), TValue.From<TBytes>(actionReply));
                    end
                    else
                    begin
                      error := e.Error;
                      //Add return parameters
                      bb.SetUInt8(0);
                    end;
                end;
            end;
            except
             on E: Exception do
             begin
              error := TErrorCode.ecReadWriteDenied;
              //Add return parameters
              bb.SetUInt8(0);
            end;
        end;
        p.InvokeId := e.InvokeId;
    end;
    if error <> TErrorCode.ecOk Then
    begin
        p.status := BYTE(error);
    end;
    if signResponse then p.AccessMode := $80;
    TGXDLMS.GetLNPdu(p, replyData);
    //If all reply data doesn't fit to one PDU.
    if (server.GetTransaction() = Nil) and (p.data.Available <> 0) Then
    begin
      server.SetTransaction(TGXDLMSLongTransaction.Create(args, TCommand.MethodResponse, p.data));
    end;
    //If High level authentication fails.
    if (error = TErrorCode.ecOk) and (obj is TGXDLMSAssociationLogicalName) and (id = 1) Then
    begin
        if TGXDLMSAssociationLogicalName(obj).AssociationStatus = TAssociationStatus.Associated Then
        begin
          server.Connected(connectionInfo);
          Settings.Connected := TConnectionState(Integer(Settings.Connected) or Integer(TConnectionState.csDlms));
        end
        else
        begin
          server.InvalidConnection(connectionInfo);
          settings.Connected := TConnectionState(Integer(Settings.Connected) and not Integer(TConnectionState.csDlms));
        end;
    end;
    //Start to use new keys.
    if (e <> Nil) and (error = TErrorcode.ecOk) and (obj is TGXDLMSSecuritySetup) and (id = 2) Then
    begin
      //TODO: TGXDLMSSecuritySetup(obj).ApplyKeys(settings, e);
    end;
end;
end;

// Handle action request.
class procedure TGXDLMSLNCommandHandler.HandleMethodRequest(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    connectionInfo: TGXDLMSConnectionEventArgs;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand);
var
  id, invokeId, selection, tp: BYTE;
  ci: UInt16;
  ln: TBytes;
  di: TGXDataInfo;
  str: string;
begin
  // Get type.
  tp := data.GetUInt8();
  // Get invoke ID and priority.
  invokeId := data.GetUInt8();
  settings.UpdateInvokeId(invokeId);
  if xml <> Nil Then
  begin
      xml.AppendStartTag(LONGWORD(TCommand.MethodRequest));
      if tp = Byte(TActionRequestType.arNormal) Then
      begin
          xml.AppendStartTag(TCommand.MethodRequest, tp);
          str := xml.IntegerToHex(invokeId, 2);
          xml.AppendLine(Integer(TTranslatorTags.InvokeId), '', str);
          ci := data.GetUInt16;
          SetLength(ln, 6);
          data.Get(ln);
          id := data.GetUInt8;
          selection := data.GetUInt8;
          AppendMethodDescriptor(xml, ci, ln, id);
          if selection <> 0 Then
          begin
              //MethodInvocationParameters
              xml.AppendStartTag(LONGWORD(TTranslatorTags.MethodInvocationParameters));
              di := TGXDataInfo.Create;
              try
                di.Xml := xml;
                TGXCommon.GetData(data, di);
              finally
                FreeAndNil(di);
              end;
              xml.AppendEndTag(LONGWORD(TTranslatorTags.MethodInvocationParameters));
          end;
          xml.AppendEndTag(TCommand.MethodRequest, tp);
      end;
      xml.AppendEndTag(LONGWORD(TCommand.MethodRequest));
      Exit;
  end;
  if tp = 3 then
    HandleAccessRequest(settings, server, data, replyData, nil, cipheredCommand, TCommand.MethodResponse, invokeID)
  else
    MethodRequest(settings, TActionRequestType(tp), invokeID, server, data, connectionInfo, replyData, xml, cipheredCommand);
end;

class procedure TGXDLMSLNCommandHandler.HandleAccessRequest(
    settings: TGXDLMSSettings;
    server: TGXDLMSServerNotifier;
    data: TGXByteBuffer;
    replyData: TGXByteBuffer;
    xml: TGXDLMSTranslatorStructure;
    cipheredCommand: TCommand; response: TCommand; shortInvoke: Byte; singleSet: Boolean);
type
  TOperation = record
    Kind: TAccessServiceCommandType;
    Target: TGXDLMSObject;
    Index: Byte;
    Input: TValue;
  end;
var
  operations: TArray<TOperation>;
  body, results, output: TGXByteBuffer;
  p: TGXDLMSLNParameters;
  invokeId: Cardinal;
  descriptors, responseType: Integer;
  stopped, signResponse: Boolean;
  status: TErrorCode;
  attributeIndex: BYTE;
  pos, len, cnt: Integer;
  tmp: TBytes;
  tmp2: string;
  ln: TBytes;
  tp: TAccessServiceCommandType;
  ci : TObjectType;
  value: TValue;
  di: TGXDataInfo;

  function ExecuteItem(const op: TOperation): TErrorCode;
  var
    e: TValueEventArgs;
    args: TArray<TValueEventArgs>;
    answer: TValue;
    raw: TBytes;
    protection: Integer;
  begin
    if op.Target = nil then Exit(TErrorCode.ecUnavailableObject);
    if (op.Index = 0) or
       ((op.Kind = TAccessServiceCommandType.asAction) and (op.Index > op.Target.GetMethodCount)) or
       ((op.Kind <> TAccessServiceCommandType.asAction) and (op.Index > op.Target.GetAttributeCount)) then
      Exit(TErrorCode.ecReadWriteDenied);
    if op.Kind = TAccessServiceCommandType.asAction then
      protection := Ord(op.Target.GetMethodAccess3(op.Index))
    else
      protection := Ord(op.Target.GetAccess3(op.Index));
    if (signResponse or ((protection and $FC) <> 0)) and
      ((settings.Cipher = nil) or not settings.Cipher.AllowAccessProtection(
        protection, Ord(cipheredCommand), settings.SourceSystemTitle, signResponse)) then
      Exit(TErrorCode.ecReadWriteDenied);
    e := TValueEventArgs.Create(op.Target, op.Index, 0, op.Input);
    try
      e.FSettings := settings;
      args := TArray<TValueEventArgs>.Create(e);
      case op.Kind of
        TAccessServiceCommandType.asGet:
          begin
            if (Integer(server.GetAttributeAccess(e)) and Integer(TAccessMode.Read)) = 0 then
              Exit(TErrorCode.ecReadWriteDenied);
            server.PreRead(args);
            if e.Error = TErrorCode.ecOk then
            begin
              if e.Handled then answer := e.Value
              else answer := op.Target.GetValue(e);
              if settings.Index <> settings.Count then
              begin
                settings.Index := 0;
                settings.Count := 0;
                e.Error := TErrorCode.ecReadWriteDenied;
              end
              else if e.Error = TErrorCode.ecOk then
              begin
                if e.ByteArray then output.SetArray(answer.AsType<TBytes>())
                else TGXDLMS.AppendData(op.Target, op.Index, output, answer);
              end;
            end;
            server.PostRead(args);
          end;
        TAccessServiceCommandType.asSet:
          begin
            if (op.Index = 1) or ((Integer(server.GetAttributeAccess(e)) and Integer(TAccessMode.Write)) = 0) then
              Exit(TErrorCode.ecReadWriteDenied);
            e.Value := op.Input;
            server.PreWrite(args);
            if not e.Handled and (e.Error = TErrorCode.ecOk) then op.Target.SetValue(e);
            server.PostWrite(args);
          end;
        TAccessServiceCommandType.asAction:
          begin
            if (Integer(server.GetMethodAccess(e)) and Integer(TMethodAccessMode3.Access)) = 0 then
              Exit(TErrorCode.ecReadWriteDenied);
            server.PreAction(args);
            if e.Error = TErrorCode.ecOk then
            begin
              if e.Handled then
              begin
                if not e.Value.IsEmpty then raw := e.Value.AsType<TBytes>();
              end
              else raw := op.Target.Invoke(e);
              if raw <> nil then
              begin
                if e.ByteArray then output.SetArray(raw)
                else TGXCommon.SetData(output, TGXDLMSConverter.GetDLMSDataType(TValue.From<TBytes>(raw)), TValue.From<TBytes>(raw));
              end;
            end;
            server.PostAction(args);
          end;
      end;
      Result := e.Error;
    finally
      e.Free;
    end;
  end;

begin
  if response <> TCommand.AccessResponse then
  begin
    if (Ord(settings.Connected) and Ord(TConnectionState.csDlms)) = 0 then
      raise EArgumentException.Create('No association');
    if ((response = TCommand.GetResponse) and ((Ord(settings.NegotiatedConformance) and Ord(TConformance.cfGet)) = 0)) or
       ((response = TCommand.SetResponse) and ((Ord(settings.NegotiatedConformance) and Ord(TConformance.cfSet)) = 0)) or
       ((response = TCommand.MethodResponse) and ((Ord(settings.NegotiatedConformance) and Ord(TConformance.cfAction)) = 0)) then
      raise EArgumentException.Create('Service was not negotiated');
    invokeId := shortInvoke;
  end
  else begin
  if (xml = nil) and (((Integer(settings.Connected) and Integer(TConnectionState.csDlms)) = 0) or
    ((Integer(settings.NegotiatedConformance) and Integer(TConformance.cfAccess)) = 0)) then
    raise EArgumentException.Create('ACCESS was not negotiated.');
  //Get long invoke id and priority.
  invokeId := data.GetUInt32();
  settings.LongInvokeID := invokeId and $FFFFFF;
  len := TGXCommon.GetObjectCount(data);
  if (xml = nil) and not (len in [0, 4, 5, 12]) then
    raise EArgumentException.Create('Invalid ACCESS timestamp.');
  // If date time is given.
  if len <> 0 Then
  begin
    SetLength(tmp, len);
    data.Get(tmp);
  end;
  end;
  if singleSet then cnt := 1 else cnt := TGXCommon.GetObjectCount(data);
  if xml <> Nil Then
  begin
    tmp2 := xml.IntegerToHex(invokeId, 8, false);
    xml.AppendStartTag(LONGWORD(TCommand.AccessRequest));
    xml.AppendLine(LONGWORD(TTranslatorTags.LongInvokeId), '', tmp2);
    tmp2 := TGXByteBuffer.ToHexString(tmp, false, 0, Length(tmp));
    xml.AppendLine(LONGWORD(TTranslatorTags.DateTime), '', tmp2);
    xml.AppendStartTag(LONGWORD(TTranslatorTags.AccessRequestBody));
    tmp2 := xml.IntegerToHex(cnt, 2);
    xml.AppendStartTag(LONGWORD(TTranslatorTags.ListOfAccessRequestSpecification), 'Qty', tmp2, false);
  end;
  if xml = nil then
  begin
    if (cnt < 1) or (cnt > 16) then raise EArgumentException.Create('Invalid ACCESS operation count.');
    SetLength(operations, cnt);
  end;
  descriptors := data.Position;
  SetLength(ln, 6);
  for pos := 0 to cnt - 1 do
  begin
    case response of
      TCommand.GetResponse: tp := TAccessServiceCommandType.asGet;
      TCommand.SetResponse: tp := TAccessServiceCommandType.asSet;
      TCommand.MethodResponse: tp := TAccessServiceCommandType.asAction;
    else tp := TAccessServiceCommandType(data.GetUInt8());
    end;
    if not((tp = TAccessServiceCommandType.asGet) or
        (tp = TAccessServiceCommandType.asSet) or
        (tp = TAccessServiceCommandType.asAction)) Then
    begin
        raise EArgumentException.Create('Invalid access service command type.');
    end;
    // CI
    ci := TObjectType(data.GetUInt16());
    data.Get(ln);
    // Attribute Id
    attributeIndex := data.GetUInt8();
    if (response in [TCommand.GetResponse, TCommand.SetResponse]) and (data.GetUInt8 <> 0) then
      raise EArgumentException.Create('Unsupported selective list access');
    if xml = nil then
    begin
      operations[pos].Kind := tp;
      operations[pos].Index := attributeIndex;
      operations[pos].Target := settings.Objects.FindByLN(ci, TGXCommon.ToLogicalName(ln));
    end;
    if xml <> Nil Then
    begin
        xml.AppendStartTag(LONGWORD(TTranslatorTags.AccessRequestSpecification));
        xml.AppendStartTag(TCommand.AccessRequest, LONGWORD(tp));
        AppendAttributeDescriptor(xml, Integer(ci), ln, attributeIndex);
        xml.AppendEndTag(TCommand.AccessRequest, LONGWORD(tp));
        xml.AppendEndTag(LONGWORD(TTranslatorTags.AccessRequestSpecification));

    end;
  end;
  if xml <> Nil Then
  begin
    tmp2 := xml.IntegerToHex(cnt, 2);
    xml.AppendEndTag(LONGWORD(TTranslatorTags.ListOfAccessRequestSpecification));
    xml.AppendStartTag(LONGWORD(TTranslatorTags.AccessRequestListOfData), 'Qty', tmp2, False);
  end;
  if not singleSet and (response <> TCommand.GetResponse) then cnt := TGXCommon.GetObjectCount(data);
  if (xml = nil) and (cnt <> Length(operations)) then
    raise EArgumentException.Create('ACCESS list sizes differ.');
  if response <> TCommand.GetResponse then for pos := 1 to cnt do
  begin
      if (xml <> Nil) and (xml.OutputType = TTranslatorOutputType.StandardXml) Then
      begin
          xml.AppendStartTag(TCommand.WriteRequest, LONGWORD(TSingleReadResponse.Data));
      end;
      di := TGXDataInfo.Create;
      try
        di.Xml := xml;
        value := TGXCommon.GetData(data, di);
        if xml = nil then
        begin
          if not di.Complete then raise EArgumentException.Create('Incomplete ACCESS data.');
          operations[pos - 1].Input := value;
        end;
      finally
        FreeAndNil(di);
      end;
      if (xml <> Nil) and (xml.OutputType = TTranslatorOutputType.StandardXml) Then
      begin
          xml.AppendEndTag(TCommand.WriteRequest, LONGWORD(TSingleReadResponse.Data));
      end;
  end;
  if xml <> Nil Then
  begin
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AccessRequestListOfData));
      xml.AppendEndTag(LONGWORD(TTranslatorTags.AccessRequestBody));
      xml.AppendEndTag(LONGWORD(TCommand.AccessRequest));
      Exit;
  end;
  if data.Available <> 0 then raise EArgumentException.Create('Unexpected ACCESS data.');
  body := TGXByteBuffer.Create;
  results := TGXByteBuffer.Create;
  output := TGXByteBuffer.Create;
  try
    stopped := False;
    signResponse := cipheredCommand = TCommand.GeneralSigning;
    if response = TCommand.AccessResponse then if (invokeId and $10000000) <> 0 then
    begin
      body.SetUInt8(1);
      TGXCommon.SetObjectCount(cnt, body);
      body.SetArray(data.SubArray(descriptors, cnt * 10));
    end
    else body.SetUInt8(0);
    if not singleSet then TGXCommon.SetObjectCount(cnt, body);
    TGXCommon.SetObjectCount(cnt, results);
    for pos := 0 to cnt - 1 do
    begin
      output.Clear;
      try
        if stopped then status := TErrorCode.ecReadWriteDenied
        else if (operations[pos].Kind = TAccessServiceCommandType.asGet) and
                (operations[pos].Index = 0) and (operations[pos].Target <> nil) and
                (Ord(operations[pos].Target.ObjectType) = 1) then
        begin
          output.SetArray(TBytes.Create(2, 2));
          operations[pos].Index := 1;
          status := ExecuteItem(operations[pos]);
          if status = TErrorCode.ecOk then
          begin
            operations[pos].Index := 2;
            status := ExecuteItem(operations[pos]);
          end;
        end
        else status := ExecuteItem(operations[pos]);
      except
        on E: Exception do status := TErrorCode.ecHardwareFault;
      end;
      if response = TCommand.GetResponse then
      begin
        if status = TErrorCode.ecOk then begin body.SetUInt8(0); body.SetArray(output); end
        else begin body.SetUInt8(1); body.SetUInt8(Ord(status)); end;
        Continue;
      end;
      if response <> TCommand.AccessResponse then
      begin
        body.SetUInt8(Ord(status));
        if response = TCommand.MethodResponse then
          if (status <> TErrorCode.ecOk) or (output.Size = 0) then body.SetUInt8(0)
          else begin body.SetUInt8(1); body.SetUInt8(0); body.SetArray(output); end;
        Continue;
      end;
      if (status <> TErrorCode.ecOk) or (output.Size = 0) then body.SetUInt8(0)
      else body.SetArray(output);
      if (status <> TErrorCode.ecOk) and ((invokeId and $20000000) <> 0) then stopped := True;
      results.SetUInt8(Byte(operations[pos].Kind));
      results.SetUInt8(Byte(status));
    end;
    case response of
      TCommand.GetResponse, TCommand.MethodResponse: responseType := 3;
      TCommand.SetResponse: if singleSet then responseType := 1 else responseType := 5;
    else
      if (invokeId and $40000000) = 0 then Exit;
      body.SetArray(results);
      responseType := $FF;
    end;
    p := TGXDLMSLNParameters.Create(settings, invokeId, response, responseType, nil, body, $FF, cipheredCommand);
    try
      if signResponse then p.AccessMode := $80;
      TGXDLMS.GetLNPdu(p, replyData);
    finally
      p.Free;
    end;
  finally
    output.Free;
    results.Free;
    body.Free;
  end;
end;

// Handle Event Notification.
class procedure TGXDLMSLNCommandHandler.HandleEventNotification(
    settings: TGXDLMSSettings;
    reply: TGXReplyData);
var
  ch: BYTE;
  tmp: TBytes;
  value: TValue;
  ci : TObjectType;
  ln: TBytes;
  di: TGXDataInfo;
  str: String;
begin
  reply.Time := 0;
  ch := reply.Data.GetUInt8();
  // If date time is given.
  if ch <> 0 Then
  begin
    ch := reply.Data.GetUInt8();
    SetLength(tmp, ch);
    reply.Data.Get(tmp);
    value := TGXCommon.ChangeType(tmp, TDataType.dtDateTime);
    reply.Time := value.AsType<TGXDateTime>().LocalTime;
  end;
  if reply.Xml <> Nil Then
  begin
      reply.Xml.AppendStartTag(LONGWORD(TCommand.EventNotification));
      if reply.Time <> 0 Then
      begin
        reply.Xml.AppendComment(DateTimeToStr(reply.Time));
        str := TGXByteBuffer.ToHexString(tmp, false, 0, Length(tmp));
        reply.Xml.AppendLine(LONGWORD(TTranslatorTags.Time), '', str);
      end;
  end;
  ci := TObjectType(reply.Data.GetUInt16());
  SetLength(ln, 6);
  reply.Data.Get(ln);
  ch := reply.Data.GetUInt8();
  if reply.Xml <> Nil Then
  begin
    AppendAttributeDescriptor(reply.Xml, Integer(ci), ln, ch);
    reply.Xml.AppendStartTag(LONGWORD(TTranslatorTags.AttributeValue));
  end;
  di := TGXDataInfo.Create;
  try
    di.Xml := reply.Xml;
    TGXCommon.GetData(reply.Data, di);
  finally
    FreeAndNil(di);
  end;
  if reply.Xml <> Nil Then
  begin
    reply.Xml.AppendEndTag(LONGWORD(TTranslatorTags.AttributeValue));
    reply.Xml.AppendEndTag(LONGWORD(TCommand.EventNotification));
  end;
end;

end.
