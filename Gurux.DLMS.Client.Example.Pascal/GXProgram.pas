//
// --------------------------------------------------------------------------
//  Gurux Ltd
//
//
//
// Filename:        $HeadURL$
//
// Version:         $Revision$,
//                  $Date$
//                  $Author$
//
// Copyright (c) Gurux Ltd
//
//---------------------------------------------------------------------------
//
//  DESCRIPTION
//
// This file is a part of Gurux Device Framework.
//
// Gurux Device Framework is Open Source software; you can redistribute it
// and/or modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; version 2 of the License.
// Gurux Device Framework is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
// See the GNU General Public License for more details.
//
// This code is licensed under the GNU General Public License v2.
// Full text may be retrieved at http://www.gnu.org/licenses/gpl-2.0.txt
//---------------------------------------------------------------------------

unit GXProgram;

interface

//This class implements DLMS client example.
uses Generics.Collections, DateUtils, Classes, SysUtils, Rtti,
  {$IFDEF FPC}SSockets,{$ELSE}ScktComp, ActiveX,{$ENDIF} TypInfo, Variants,
  Gurux.DLMS.DataType,
  GXByteBuffer, GXSerialPort,
  Gurux.DLMS.GXDLMSCaptureObject,
  Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Secure.GXDLMSSecureClient,
  Gurux.DLMS.GXDateTime,
  Gurux.DLMS.ObjectType,
  Gurux.DLMS.RequestTypes,
  Gurux.DLMS.GXDLMSException,
  Gurux.DLMS.InterfaceType,
  Gurux.DLMS.Authentication,
  Gurux.DLMS.AccessMode,
  Gurux.DLMS.Objects.GXDLMSClock,
  Gurux.DLMS.Objects.GXDLMSAssociationLogicalName,
  Gurux.DLMS.Objects.GXDLMSProfileGeneric,
  Gurux.DLMS.Objects.GXDLMSRegister,
  Gurux.DLMS.Objects.GXDLMSExtendedRegister,
  Gurux.DLMS.Objects.GXDLMSDemandRegister,
  GXCommon, Gurux.DLMS.GXDLMSDayProfile,
  Gurux.DLMS.GXDLMSDayProfileAction,
  Gurux.DLMS.GXDLMSConverter,
  Gurux.DLMS.GXReplyData,
  Gurux.DLMS.TraceLevel,
  Gurux.DLMS.Conformance,
  Gurux.DLMS.Security,
  Gurux.DLMS.SecuritySuite,
  Gurux.DLMS.Objects.GXDLMSData,
  Gurux.DLMS.AccessServiceCommandType,
  Gurux.DLMS.GXDLMSAccessItem, Gurux.DLMS.Compatibility;

type
TGXProgram = class
  FInvocationCounter: string;
  FProposedPdu: UInt16;
  WaitTime : Integer;
  FTrace: TTraceLevel;
  FSerial: TGXSerialPort;
  socket : {$IFDEF FPC}TInetSocket{$ELSE}TClientSocket{$ENDIF};
  Client : TGXDLMSSecureClient;
  class procedure WriteValue(line : string);
  procedure WriteTrace(line : string);
  // Read values using Access request.
  procedure ReadByAccess(AList: TList<TGXDLMSAccessItem>);
  procedure ReadScalerAndUnits;
  procedure GetProfileGenericColumns;
  procedure GetReadOut;
  procedure GetProfileGenerics;
  destructor Destroy; override;

  public
  class procedure ShowHelp;static;
  constructor Create(AUseLogicalNameReferencing : Boolean;
    //Client ID. Default is 0x10
    AClientAddress : Integer;
    //Server ID. Default is 1.
    AServerAddress : Integer;
    //Authentication type. Default is None
    AAuthentication : TAuthentication;
    //Password if authentication is used.
    APassword : string;
    //Interface type. Default is general.
    AIntefaceType : TInterfaceType;
    AHost: String;
    APort: Integer;
    ATrace: TTraceLevel;
    ASecurity: TSecurity;
    ASecuritySuite: TSecuritySuite;
    AUseV44: Boolean; AInitialCounter: LongWord;
    AInvocationCounter: string;
    AAutoIncreaseInvokeID: Boolean;
    GbtWindowSize: BYTE;
    WindowSize: Integer;
    MaxInfo: Integer;
    ManufacturerId: string;
    SystemTitle : TBytes;
    AuthenticationKey : TBytes;
    BlockCipherKey : TBytes; ASerialPort: string = '');

  procedure UpdateFrameCounter();
  procedure InitializeConnection();
  procedure Close();
  function GetAssociationView() : TGXDLMSObjectCollection;
  function Read(it : TGXDLMSObject; attributeIndex : Integer) : TValue;
  procedure Write(it : TGXDLMSObject; attributeIndex : Integer);
  function ReadRowsByEntry(it : TGXDLMSObject; index : Integer; count : Integer) : TArray<TValue>;
  function ReadRowsByRange(it : TGXDLMSObject; startTime : TDateTime; endTime :
          TDateTime; columns : TList<TPair<TGXDLMSObject, TGXDLMSCaptureObject>>) : TArray<TValue>;

  procedure ReadDLMSPacket(data: TBytes; reply: TGXReplyData);
  procedure ReadDataBlock(data: TBytes; reply: TGXReplyData);overload;
  procedure ReadDataBlock(data: TArray<TBytes>; reply: TGXReplyData);overload;

  class function GetValueAsString(value : TValue) : string;
  function Method(it : TGXDLMSObject; attributeIndex : Integer; data : TValue; dt : TDataType) : TValue;
  procedure ReadAll(AOutputFile: string);

  // Read list of attributes.
  procedure ReadList(list: TList<TPair<TGXDLMSObject, Integer>>);
  // Write list of attributes.
  procedure WriteList(list: TList<TPair<TGXDLMSObject, Integer>>);
  procedure Release();
  procedure Disconnect();
  end;

implementation

destructor TGXProgram.Destroy;
begin
  try
    Close();
  finally
    FreeAndNil(FSerial);
    FreeAndNil(Client);
    inherited;
  end;
end;


class procedure TGXProgram.ShowHelp;
begin
  WriteLn('GuruxDlmsSample reads data from the DLMS/COSEM device.');
  WriteLn('GuruxDlmsSample -h [Meter IP Address] -p [Meter Port No] -c 16 -s 1 -r SN');
  WriteLn(' -h \t host name or IP address.');
  WriteLn(' -p \t port number or name (Example: 1000).');
  WriteLn(' -S \t serial port.');
  WriteLn(' -N <Security Setup LN> Generate and import P-256 certificates (Windows).');
  WriteLn(' -i Used communication interface. Use -S COM13 -i HdlcWithModeE for an optical port.');
  WriteLn(' -a \t Authentication (None, Low, High).');
  WriteLn(' -P \t Password for authentication.');
  WriteLn(' -c \t Client address. (Default: 16)');
  WriteLn(' -s \t Server address. (Default: 1)');
  WriteLn(' -n \t Server address as serial number.');
  WriteLn(' -l \t Logical Server address.');
  WriteLn(' -r [sn, ln]\t Short name or Logical Name (default) referencing is used.');
  WriteLn(' -t [Error, Warning, Info, Verbose] Trace messages.');
  WriteLn(' -g "0.0.1.0.0.255:1; 0.0.1.0.0.255:2" Get selected object(s) with given attribute index.');
  WriteLn(' -C \t Security Level. (None, Authentication, Encrypted, AuthenticationEncryption)');
  WriteLn('-Z v44   Enable V.44 compression');
  WriteLn('-F       Initial invocation counter (default: 1).');
  WriteLn('-V \t Security Suite version. (Default: Suite0). (Suite0, Suite1 or Suite2)');
  WriteLn(' -v \t Invocation counter data object Logical Name. Ex. 0.0.43.1.0.255');
  WriteLn(' -I \t Auto increase invoke ID');
  WriteLn(' -o \t Cache association view to make reading faster. Ex. -o C:\device.xml');
  WriteLn(' -W \t General Block Transfer window size.');
  WriteLn(' -w \t HDLC Window size. Default is 1');
  WriteLn(' -f \t HDLC Frame size. Default is 128');
  WriteLn(' -L \t Manufacturer ID (Flag ID) is used to use manufacturer depending functionality. -L LGZ');
  WriteLn(' -W \t General Block Transfer window size.');
  WriteLn(' -w \t HDLC Window size. Default is 1');
  WriteLn(' -f \t HDLC Frame size. Default is 128');
  WriteLn('Example:');
  WriteLn('Read LG device using TCP/IP connection.');
  WriteLn('GuruxDlmsSample -r SN -c 16 -s 1 -h [Meter IP Address] -p [Meter Port No]');
  WriteLn('Read LG device using serial port connection.');
  WriteLn('GuruxDlmsSample -r SN -c 16 -s 1 -sp COM1 -i');
  WriteLn('Read Indian device using serial port connection.');
  WriteLn('GuruxDlmsSample -S COM1 -c 16 -s 1 -a Low -P [password]');
end;

constructor TGXProgram.Create(AUseLogicalNameReferencing : Boolean;
    //Client ID. Default is 0x10
    AClientAddress : Integer;
    //Server ID. Default is 1.
    AServerAddress : Integer;
    //Authentication type. Default is None
    AAuthentication : TAuthentication;
    //Password if authentication is used.
    APassword : string;
    //Interface type. Default is general.
    AIntefaceType : TInterfaceType;
    AHost: String;
    APort: Integer;
    ATrace: TTraceLevel;
    ASecurity: TSecurity;
    ASecuritySuite: TSecuritySuite;
    AUseV44: Boolean; AInitialCounter: LongWord;
    AInvocationCounter: string;
    AAutoIncreaseInvokeID: Boolean;
    GbtWindowSize: BYTE;
    WindowSize: Integer;
    MaxInfo: Integer;
    ManufacturerId: string;
    SystemTitle : TBytes;
    AuthenticationKey : TBytes;
    BlockCipherKey : TBytes; ASerialPort: string);
begin
  FInvocationCounter := AInvocationCounter;
  WaitTime := 5000;
  FTrace := ATrace;

  if FileExists('trace.txt') Then
    DeleteFile('trace.txt');

  if FileExists('LogFile.txt') Then
    DeleteFile('LogFile.txt');


  // The IEC sign-on is a serial media operation. DLMS uses HDLC after the switch.
  if ASerialPort <> '' then
  begin
    FSerial := TGXSerialPort.Create(ASerialPort, AIntefaceType = TInterfaceType.HdlcWithModeE, WaitTime);
    AIntefaceType := TInterfaceType.HDLC;
  end;
  Client := TGXDLMSSecureClient.Create(AUseLogicalNameReferencing, AClientAddress, AServerAddress,
            AAuthentication, APassword, AIntefaceType);
  Client.Ciphering.Security := ASecurity;
  Client.Ciphering.SecuritySuite := ASecuritySuite;
  Client.Ciphering.InvocationCounter := AInitialCounter;
  Client.UseProtectedRelease := ASecurity <> TSecurity.None;
  {$IFDEF USE_COMPRESSION}
  Client.Ciphering.UseCompression := AUseV44;
  {$ELSE}
  if AUseV44 then raise Exception.Create('Rebuild with USE_COMPRESSION');
  {$ENDIF}
  if SystemTitle <> Nil then
    Client.Ciphering.SystemTitle := SystemTitle;
  if AuthenticationKey <> Nil then
    Client.Ciphering.AuthenticationKey := AuthenticationKey;
 if BlockCipherKey <> Nil then
    Client.Ciphering.BlockCipherKey := BlockCipherKey;

  Client.AutoIncreaseInvokeID := AAutoIncreaseInvokeID;
  Client.GbtWindowSize := GbtWindowSize;
  Client.HdlcSettings.WindowSizeTX := WindowSize;
  Client.HdlcSettings.WindowSizeRX := WindowSize;
  Client.HdlcSettings.MaxInfoTX := MaxInfo;
  Client.HdlcSettings.MaxInfoRX := MaxInfo;
  Client.ManufacturerId := ManufacturerId;
  if FSerial = nil then
  begin
    {$IFDEF FPC}
    socket := TInetSocket.Create(AHost, APort);
    socket.IOTimeout := WaitTime;
    {$ELSE}
    socket := TClientSocket.Create(Nil);
    socket.Host := AHost;
    socket.Port := APort;
    ///////////////////////////////////////////////////////
    socket.Socket.ClientType := TClientType.ctBlocking;
    socket.Open;
    {$ENDIF}
  end;
  if FTrace > TTraceLevel.tlWarning Then
    writeln('Connected.');
  FProposedPdu := Client.MaxReceivePDUSize;
  InitializeConnection;
end;

// Read values using Access request.
procedure TGXProgram.ReadByAccess(AList: TList<TGXDLMSAccessItem>);
var
  reply :TGXReplyData;
  data: TArray<TBytes>;
begin
    if AList.Count <> 0 Then
    begin
      reply := TGXReplyData.Create();
      try
      data := Client.AccessRequest(TGXDateTime.MinDateTime, AList);
      ReadDataBlock(data, reply);
      Client.ParseAccessResponse(AList, reply.Data);
      finally
        FreeAndNil(reply);
      end;
    end;
end;

procedure TGXProgram.ReadScalerAndUnits;
type TReadPair = TPair<TGXDLMSObject, Integer>;
var
  list: TList<TPair<TGXDLMSObject, Integer>>;
  accessList: TList<TGXDLMSAccessItem> ;
  tmp: TArray<TGXDLMSObject>;
  it: TGXDLMSObject;
begin
  tmp := Client.Objects.GetObjects([TObjectType.otRegister, TObjectType.otDemandRegister, TObjectType.otExtendedRegister]);
  if (Client.Ciphering.Security = TSecurity.None) and
      ((Integer(Client.NegotiatedConformance) and Integer(TConformance.cfAccess)) <> 0) Then
  begin
    accessList:= TList<TGXDLMSAccessItem>.Create;
    for it in tmp do
    begin
    if (it is TGXDLMSRegister) or (it is TGXDLMSExtendedRegister) then
      accessList.Add(TGXDLMSAccessItem.Create(TAccessServiceCommandType.ctGet, it, 3));
    if (it is TGXDLMSDemandRegister) Then
      accessList.Add(TGXDLMSAccessItem.Create(TAccessServiceCommandType.ctGet, it, 4));
    end;
    if accessList.Count <> 0 Then
      ReadByAccess(accessList);
    Exit;
  end;
  list := Nil;
  try
    if Integer(Client.NegotiatedConformance) and Integer(TConformance.cfMultipleReferences) <> 0 Then
    begin
      list := TList<TReadPair>.Create();
      for it in tmp do
      begin
      if (it is TGXDLMSRegister) or (it is TGXDLMSExtendedRegister) then
        list.Add(TPair<TGXDLMSObject, Integer>.Create(it, 3));

      if (it is TGXDLMSDemandRegister) Then
        list.Add(TPair<TGXDLMSObject, Integer>.Create(it, 4));
      end;

      if list.Count <> 0 Then
        ReadList(list);
    end;
  except
  on E: Exception do
   Client.NegotiatedConformance := TConformance(Integer(Client.NegotiatedConformance) and Not Integer(TConformance.cfMultipleReferences));
  end;
  FreeAndNil(list);
  if Integer(Client.NegotiatedConformance) and Integer(TConformance.cfMultipleReferences) = 0 Then
    for it in tmp do
    begin
      try
      if (it is TGXDLMSRegister) or (it is TGXDLMSDemandRegister) Then
        read(it, 3)
      else if it is TGXDLMSDemandRegister Then
        read(it, 4);
       except
      on E: Exception do
        // Actaric SL7000 can return error here. Continue reading.
      end;
    end;
end;

procedure TGXProgram.ReadList(list: TList<TPair<TGXDLMSObject, Integer>>);
var
  reply: TGXReplyData;
  data: TArray<TBytes>;
  values: TList<TValue>;
  it: TBytes;
  pos: Integer;
begin
  data := Client.ReadList(list);
  reply := TGXReplyData.Create();
  values := TList<TValue>.Create();
  try
    for it in data do
    begin
      ReadDataBlock(it, reply);
      if (list.Count <> 1) and (reply.Value.isArray) Then
      begin
        for pos := 0 to reply.Value.GetArrayLength() - 1 do
          values.Add(reply.Value.GetArrayElement(pos).AsType<TValue>());
      end
      else if Not reply.Value.IsEmpty Then
        //Value is null if data is send in multiple frames.
        values.Add(reply.Value);
      reply.Clear();
    end;
    if values.Count <> list.Count Then
      raise EArgumentException.Create('Invalid reply. Read items count do not match.');

    Client.UpdateValues(list, values);
  finally
    FreeAndNil(reply);
    FreeAndNil(values);
  end;
end;

procedure TGXProgram.WriteList(list: TList<TPair<TGXDLMSObject, Integer>>);
var
  reply: TGXReplyData;
  data: TArray<TBytes>;
  it: TBytes;
begin
  data := Client.WriteList(list);
  reply := TGXReplyData.Create();
  try
    for it in data do
    begin
      ReadDataBlock(it, reply);
      reply.Clear();
    end;
  finally
    FreeAndNil(reply);
  end;
end;

procedure TGXProgram.GetProfileGenericColumns;
var
  cols, tmp: TArray<TGXDLMSObject>;
  col, it : TGXDLMSObject;
  First : Boolean;
  sb : TStringBuilder;
begin
  sb := TStringBuilder.Create();
  tmp := Client.Objects.GetObjects(TObjectType.otProfileGeneric);
  for it in tmp do
    try
      //Read Profile Generic columns first.
      Read(it, 3);

      if FTrace > TTraceLevel.tlWarning Then
      begin
        WriteValue('Profile Generic ' + VarToStr(it.Name) + ' Columns:');
        First := true;
        sb.Clear();
        for col in cols do
        begin
          if Not First Then
            sb.Append(' | ');

          First := false;
          sb.Append(VarToStr(col.Name));
          sb.Append(' ' );
          sb.Append(col.Description);
        end;
        WriteValue(sb.ToString());
      end;
    except
    on E: TGXDLMSException do
    begin
      if FTrace > TTraceLevel.tlOff Then
        WriteLn(E.Message);
      //Continue reading if device returns access denied error.
      if TGXDLMSException(E).ErrorCode = 3 then
        continue
      else
      begin
        if FTrace > TTraceLevel.tlOff Then
          WriteValue('Error! Index: ' + IntToStr(3) + ' ' + E.Message);
        continue;
      end
    end;
  end;
  FreeAndNil(sb);
end;

procedure TGXProgram.GetReadOut;
var
 it: TGXDLMSObject;
 pos: Integer;
 val : TValue;
begin
 for it in Client.Objects do
  begin
    // Profile generics are read later because they are special cases.
    // (There might be so lots of data and we so not want waste time to read all the data.)
    if it is TGXDLMSProfileGeneric then
      continue;

    if it.ClassType = TGXDLMSObject then
    begin
      //If interface is not implemented.
      //Example manufacturer spesific interface.
      writeln('Unknown Interface: ' + IntToStr(Integer(it.ObjectType)));
      continue;
    end;


    if FTrace > TTraceLevel.tlWarning Then
      WriteValue('-------- Reading ' + TGXDLMSSecureClient.ObjectTypeToString(it.ObjectType) + ' ' + it.LogicalName + ' ' + it.Description);
    for pos in it.GetAttributeIndexToRead(true) do
    begin
      try
        if (it.GetAccess(pos) = TAccessMode.NoAccess) or ((it is TGXDLMSAssociationLogicalName) and (pos = 7)) then Continue;
        val := Read(it, pos);
        if FTrace > TTraceLevel.tlWarning Then
          WriteValue('Index: ' + IntToStr(pos) + ' Value: ' + GetValueAsString(val));
      except
      on E: TGXDLMSException do
      begin
        if FTrace > TTraceLevel.tlOff Then
          WriteValue('Error! Index: ' + IntToStr(pos) + ' ' + E.Message);
        //Continue reading if device returns access denied error.
        if TGXDLMSException(E).ErrorCode = 3 then
          continue
        else
        begin
          continue;
        end;
      end;
      on Ex : Exception do
      begin
        if FTrace > TTraceLevel.tlOff Then
          WriteValue('Error! Index: ' + IntToStr(pos) + ' ' + Ex.Message);
        continue;
      end;
    end;
  end;
  end;
end;

procedure TGXProgram.GetProfileGenerics;
var
  cols, tmp: TArray<TGXDLMSObject>;
  rows: TArray<TValue>;
  cell, row: TValue;
  it: TGXDLMSObject;
  pos, entriesInUse, entries : Integer;
  str: String;
begin
 //Find profile generics and read them.
  tmp := Client.Objects.GetObjects(TObjectType.otProfileGeneric);
  for it in tmp do
  begin
    if FTrace > TTraceLevel.tlWarning Then
      WriteValue('-------- Reading ' + TGXDLMSSecureClient.ObjectTypeToString(it.ObjectType) + ' ' + VarToStr(it.Name) + ' ' + it.Description);
    entriesInUse := Read(it, 7).AsInteger;
    entries := Read(it, 8).AsInteger;
    if FTrace > TTraceLevel.tlWarning Then
      WriteValue('Entries: ' + IntTostr(entriesInUse) + '/' + IntTostr(entries));
    //If there are no columns or rows.
    if (entriesInUse = 0) or
      ((it as TGXDLMSProfileGeneric).CaptureObjects.Count = 0) Then
        continue;

    //Note! All meters do not support this.
    //Read first row from Profile Generic.
    try
      if FTrace > TTraceLevel.tlWarning Then
        writeln('-------- Reading Profile Generic ' + VarToStr(it.Name) + ' Read first row:');
      rows := ReadRowsByEntry(it, 1, 1);
      if FTrace > TTraceLevel.tlWarning Then
      begin
        for row in rows do
        begin
          str := '';
          for pos := 0 to row.GetArrayLength - 1 do
          begin
            cell := row.GetArrayElement(pos);
            str := str + GetValueAsString(cell) + ' | ';
          end;
          WriteValue(str);
        end;
      end;
    except
    on E: TGXDLMSException do
      if FTrace > TTraceLevel.tlOff Then
        WriteValue('Error! Failed to read first row: ' + E.Message);
    on Ex : Exception do
      if FTrace > TTraceLevel.tlWarning Then
        WriteValue('Error! ' + Ex.Message);
    end;

    try
      //Note! All meters do not support this.
      if FTrace > TTraceLevel.tlWarning Then
       writeln('-------- Reading Profile Generic ' + VarToStr(it.Name) + ' Last day:');
      //Read last day from Profile Generic.
      cols := (it as TGXDLMSProfileGeneric).GetCaptureObject();
      if Length(cols) <> 0 then
      begin
        rows := ReadRowsByRange(it, DateOf(Date), IncDay(Date, 1), Nil);
        if FTrace > TTraceLevel.tlWarning Then
        begin
        for row in rows do
        begin
          str := '';
          for pos := 0 to row.GetArrayLength - 1 do
          begin
            cell := row.GetArrayElement(pos);
            str := str + GetValueAsString(cell) + ' | ';
          end;
          WriteValue(str);
        end;
        end;
      end;
    except
    on E: TGXDLMSException do
      WriteValue('Error! Failed to read last day: ' + E.Message);
      //Continue reading.
    on Ex : Exception do
      WriteValue('Error! ' + Ex.Message);
    end;
  end;
end;

procedure TGXProgram.ReadAll(AOutputFile: string);
begin
  try
  if AOutputFile <> '' then
  try
    Client.Objects.Load(AOutputFile);
  except on Ex : Exception do
    WriteValue('Error! ' + Ex.Message);
  end;
  //Read association view if objects are not saved yet.
  if Client.Objects.Count = 0 then
    GetAssociationView;
  // Read Scalers and units from the register objects.
  ReadScalerAndUnits;
  // Read Profile Generic columns.
  GetProfileGenericColumns;
  // Read all attributes from all objects.
  GetReadOut;
  // Read historical data.
  GetProfileGenerics();
  finally
    Close();
  end;
  if AOutputFile <> '' then
    Client.Objects.Save(AOutputFile);
end;

class function TGXProgram.GetValueAsString(value : TValue) : string;
{$IFDEF FPC}
var I: Integer;
begin
  if value.IsEmpty then Exit('Null');
  if value.IsType<TBytes> then Exit(TGXByteBuffer.ToHexString(value.AsType<TBytes>));
  if value.IsObject then Exit(value.AsType<TObject>().ToString);
  if not value.IsArray then Exit(value.ToString);
  Result := '';
  for I := 0 to value.GetArrayLength - 1 do
  begin
    if I <> 0 then Result := Result + ', ';
    Result := Result + GetValueAsString(value.GetArrayElement(I));
  end;
end;
{$ELSE}
var
  pos : Integer;
  it : TValue;
  bytes : TBytes;
  sb: TStringBuilder;
  row: TValue;
begin
  value := value.AsType<TValue>;
  //If data is array.
  if value.IsEmpty then
    Result := 'Null'
  else if value.IsType<TBytes> then
    Result := TGXByteBuffer.ToHexString(value.AsType<TBytes>)
  else if value.IsType<TGXDateTime> then
    Result := value.AsType<TGXDateTime>().ToString
  else if value.IsType<TList> then
    Result := value.AsType<TObject>().ToString
  else if value.IsObject then
    Result := value.AsType<TObject>().ToString
  else if value.IsClass then
    Result := value.AsType<TObject>().ToString
  else if value.IsArray then
  begin
    if value.IsType<TArray<TValue>> then
    begin
        sb := TStringBuilder.Create;
        for row in value.AsType<TArray<TValue>> do
        begin
            if sb.Length <> 0 then
              sb.Append(', ');
            sb.Append(row.ToString);
        end;
        Result := sb.ToString;
        FreeAndNil(sb);
    end
    else
    begin
      if value.TypeData.OrdType = TypInfo.otUByte Then
      begin
        bytes := TBytes.Create();
        SetLength(bytes, value.GetArrayLength);
        for pos := 0 to value.GetArrayLength - 1 do
          bytes[pos] := value.GetArrayElement(pos).AsInteger;

        Result := TGXByteBuffer.ToHexString(bytes, true, 0, Length(bytes));
      end
      else
      begin
        Result := '';
        for pos := 0 to value.GetArrayLength - 1 do
        begin
          it := value.GetArrayElement(pos).AsType<TValue>;
          if it.IsObject then
            Result := Result + ' ' + it.ToString
          else if it.IsType<TValue> then
            if it.Kind = tkRecord then
            begin
              Result := Result + ' ' + GetValueAsString(it.AsType<TValue>)
            end
            else
              Result := Result + ' ' + GetValueAsString(it.AsType<TValue>)
          else
            Result := Result + ' ' + it.ToString;
        end;
      end;
    end;
  end
  else
    Result := value.ToString;
end;

{$ENDIF}
class procedure TGXProgram.WriteValue(line : String);
var
  FileName : string;
  logFile : TextFile;
begin
  try
    WriteLn(line);
    FileName := 'LogFile.txt';
    AssignFile(logFile, FileName);
    if Not FileExists(FileName) Then
     Rewrite(logFile)
    else
      Append(logFile);
    WriteLn(logFile, line);
  finally
   CloseFile(logFile);
  end;
end;

procedure TGXProgram.WriteTrace(line : string);
var
  FileName : string;
  logFile : TextFile;
begin
  try
    if FTrace > TTraceLevel.tlInfo then
      WriteLn(line);

    FileName := 'trace.txt';
    AssignFile(logFile, FileName);
    if Not FileExists(FileName) Then
     Rewrite(logFile)
    else
      Append(logFile);
    WriteLn(logFile, line);
  finally
   CloseFile(logFile);
  end;
end;

procedure TGXProgram.Release();
var
  reply: TGXReplyData;
begin
  if (socket <> Nil) and (Client <> Nil) then
  begin
    Writeln('Release.');
    reply := TGXReplyData.Create();
    try
      ReadDataBlock(Client.ReleaseRequest(), reply);
    finally
      FreeAndNil(reply);
    end;
  end;
end;

procedure TGXProgram.Disconnect();
var
  reply: TGXReplyData;
begin
  if ((socket <> Nil) or (FSerial <> nil)) and (Client <> Nil) then
  begin
    Writeln('Disconnecting from the meter.');
    reply := TGXReplyData.Create();
    try
      ReadDLMSPacket(Client.DisconnectRequest(), reply);
    finally
      FreeAndNil(reply);
    end;
  end;
end;


//Close connection to the meter.
procedure TGXProgram.Close();
var
  reply: TGXReplyData;
begin
  if ((socket <> Nil) or (FSerial <> nil)) and (Client <> Nil) then
  begin
    Writeln('Disconnecting from the meter.');
    reply := TGXReplyData.Create();
    try
      //Release is call only for secured connections.
      //All meters are not supporting Release and it's causing problems.
      if ((Client.InterfaceType = TInterfaceType.WRAPPER) or
      ((Client.InterfaceType = TInterfaceType.HDLC) and (Client.Ciphering.Security <> TSecurity.None))) Then
      begin
        Client.MaxReceivePDUSize := FProposedPdu;
        ReadDataBlock(Client.ReleaseRequest(), reply);
      end;
      ReadDLMSPacket(Client.DisconnectRequest(), reply);
      {$IFNDEF FPC}if socket <> nil then socket.Close;{$ENDIF}
    finally
      FreeAndNil(reply);
      FreeAndNil(socket);
      FreeAndNil(FSerial);
    end;
  end;
end;

procedure TGXProgram.UpdateFrameCounter();
var
  data : TBytes;
  reply: TGXReplyData;
  add: Integer;
  auth: TAuthentication;
  security: TSecurity;
  d: TGXDLMSData;
begin
  if FInvocationCounter <> '' then
  try
    Client.ProposedConformance := TConformance(Integer(Client.ProposedConformance) or Integer(TConformance.cfGeneralProtection));
    add := Client.ClientAddress;
    auth := Client.Authentication;
    security := Client.Ciphering.Security;
    //challenge := Client.CtoSChallenge;
    Client.ClientAddress := 16;
    Client.Authentication := TAuthentication.atNone;
    Client.Ciphering.Security := TSecurity.None;
    data := Client.SNRMRequest;
    reply := TGXReplyData.Create();
    if (data <> nil) then
    begin
      if FTrace > TTraceLevel.tlWarning then
        writeln('Send SNRM request: ');

      ReadDLMSPacket(data, reply);
      if FTrace > TTraceLevel.tlWarning then
        writeln('Parsing UA reply: ');
      Client.ParseUAResponse(reply.Data);
      if FTrace > TTraceLevel.tlWarning then
        writeln('Parsing UA reply succeeded.');
    end;
    for data in Client.AARQRequest() do
    begin
      if FTrace > TTraceLevel.tlWarning then
        writeln('Send AARQ request: ');
      reply.Clear;
      ReadDLMSPacket(data, reply);
    end;
    if FTrace > TTraceLevel.tlWarning then
      writeln('Parsing AARE reply: ');
    Client.ParseAAREResponse(reply.Data);
    reply.Clear;
    d := TGXDLMSData.Create(FInvocationCounter);
    Read(d, 2);
    Client.Ciphering.InvocationCounter := 1 + d.Value.AsInteger;
    writeln('Invocation counter: ' + IntToStr(Client.Ciphering.InvocationCounter));
    reply.Clear();
    Disconnect();
    Client.ClientAddress := add;
    Client.Authentication := auth;
    Client.Ciphering.Security := security;
    //Client.CtoSChallenge := challenge;
  finally
    FreeAndNil(d);
    FreeAndNil(reply);
  end;
end;

//Initialize connection to the meter.
procedure TGXProgram.InitializeConnection();
var
  data : TBytes;
  reply: TGXReplyData;
begin
  UpdateFrameCounter();
  try
    data := Client.SNRMRequest;
    reply := TGXReplyData.Create();
    if (data <> nil) then
    begin
      if FTrace > TTraceLevel.tlWarning then
        writeln('Send SNRM request: ');

      ReadDLMSPacket(data, reply);
      if FTrace > TTraceLevel.tlWarning then
        writeln('Parsing UA reply: ');
      Client.ParseUAResponse(reply.Data);
      if FTrace > TTraceLevel.tlWarning then
        writeln('Parsing UA reply succeeded.');
    end;
    for data in Client.AARQRequest() do
    begin
      if FTrace > TTraceLevel.tlWarning then
        writeln('Send AARQ request: ');
      reply.Clear;
      ReadDataBlock(data, reply);
    end;
    if FTrace > TTraceLevel.tlWarning then
      writeln('Parsing AARE reply: ');
    Client.ParseAAREResponse(reply.Data);
    reply.Clear;
    if Client.Authentication > TAuthentication.atLow then
    begin
      for data in Client.GetApplicationAssociationRequest do
      begin
        reply.Clear;
        ReadDataBlock(data, reply);
      end;
      Client.ParseApplicationAssociationResponse(reply.Data);
      reply.Clear;
    end;
    if FTrace > TTraceLevel.tlWarning then
      writeln('Parsing AARE reply succeeded.');
  finally
    FreeAndNil(reply);
  end;
end;

// Read Association View from the meter.
function TGXProgram.GetAssociationView() : TGXDLMSObjectCollection;
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.GetObjectsRequest(), reply);
    Client.ParseObjects(reply.Data, True);
    Result := Client.Objects;
  finally
    FreeAndNil(reply);
  end;
end;

function TGXProgram.Method(it : TGXDLMSObject; attributeIndex : Integer; data : TValue; dt : TDataType) : TValue;
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.Method(it.Name, it.ObjectType, attributeIndex, data, dt), reply);
    Result := reply.Value;
  finally
    FreeAndNil(reply);
  end;
end;

// Read attribute value.
function TGXProgram.Read(it : TGXDLMSObject; attributeIndex : Integer) : TValue;
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.Read(it, attributeIndex), reply);
    Result := Client.UpdateValue(it, attributeIndex, reply.Value);
    //Update data type after read.
    if it.GetDataType(attributeIndex) = TDataType.dtNone Then
      it.SetDataType(attributeIndex, reply.ValueType);
  finally
    FreeAndNil(reply);
  end;
end;

// Write attribute value.
procedure TGXProgram.Write(it : TGXDLMSObject; attributeIndex : Integer);
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.Write(it, attributeIndex), reply);
  finally
    FreeAndNil(reply);
  end;
end;

// Read Profile Generic Columns by entry.
function TGXProgram.ReadRowsByEntry(it : TGXDLMSObject; index : Integer;
                                    count : Integer) : TArray<TValue>;
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.ReadRowsByEntry(TGXDLMSProfileGeneric(it), index, count, Nil), reply);
    Client.UpdateValue(it, 2, reply.Value);
    Result := (it as TGXDLMSProfileGeneric).Buffer.ToArray;
  finally
    FreeAndNil(reply);
  end;
end;

// Read Profile Generic Columns by range.
function TGXProgram.ReadRowsByRange(it : TGXDLMSObject; startTime : TDateTime;
                    endTime : TDateTime;
                    columns : TList<TPair<TGXDLMSObject, TGXDLMSCaptureObject>>) : TArray<TValue>;
var
  reply : TGXReplyData;
begin
  try
    reply := TGXReplyData.Create();
    ReadDataBlock(Client.ReadRowsByRange(TGXDLMSProfileGeneric(it), startTime, endTime, Nil), reply);
    Client.UpdateValue(it, 2, reply.Value);
    Result := (it as TGXDLMSProfileGeneric).Buffer.ToArray;
  finally
    FreeAndNil(reply);
  end;
end;

//Read DLMS packet from the meter.
procedure TGXProgram.ReadDLMSPacket(data: TBytes; reply: TGXReplyData);
var
  size, cnt: Integer;
  {$IFDEF FPC}buffer: array[0..8191] of Byte;{$ELSE}stream: TWinSocketStream;{$ENDIF}
  Result: TGXByteBuffer;
  notify: TGXReplyData;
begin
  if (data = nil) and Not reply.IsStreaming() then
      Exit;
  {$IFNDEF FPC}stream := Nil;{$ENDIF}
  notify := TGXReplyData.Create();
  Result := TGXByteBuffer.Create();
  try
    {$IFNDEF FPC}if socket <> nil then stream := TWinSocketStream.Create(socket.Socket, WaitTime);{$ENDIF}
    if FTrace = tlVerbose then
      WriteTrace('TX:' + chr(9) + TimeToStr(Time) + chr(9) + TGXByteBuffer.ToHexString(data));

    if FSerial <> nil then
    begin
      FSerial.Send(data);
      Result.SetArray(FSerial.ReadFrame);
    end
    else
    begin
      //Send data.
      {$IFDEF FPC}
      socket.WriteBuffer(data[0], Length(data));
      cnt := socket.Read(buffer[0], SizeOf(buffer));
      if cnt <= 0 then raise Exception.Create('No reply from meter');
      Result.Capacity(cnt);
      Move(buffer[0], Result.GetData()[0], cnt);
      Result.Size := cnt;
      {$ELSE}
      stream.Write(data, 0, Length(data));
      //Wait a new data.
      if stream.WaitForData(WaitTime) = false then
        raise Exception.Create('Failed to received reply from the meter.');

      cnt := socket.Socket.ReceiveLength;
      Result.Capacity(Result.Size + cnt);
      socket.Socket.ReceiveBuf(Result.GetData()[Result.Size], cnt);
      Result.Size := Result.Size + cnt;
      {$ENDIF}
    end;
    size := 0;

    //Loop until whole COSEM packet is received.
    while not Client.GetData(Result, reply, notify) do
    begin
      if (notify.Data.Size <> size) Then
      begin
        Result.Trim();
        size := notify.Data.Size;
        //Handle notify.
        if Not notify.IsMoreData Then
        begin
          //Show received push message.
          notify.Clear();
          continue;
        end;
      end
      else if FSerial <> nil then
        Result.SetArray(FSerial.ReadFrame)
      else
      begin
        {$IFDEF FPC}
        cnt := socket.Read(buffer[0], SizeOf(buffer));
        if cnt <= 0 then raise Exception.Create('Incomplete meter reply');
        Result.Capacity(Result.Size + cnt);
        Move(buffer[0], Result.GetData()[Result.Size], cnt);
        {$ELSE}
        //Wait a new data.
        if stream.WaitForData(WaitTime) = false then
          raise Exception.Create('Failed to received reply from the meter.');

        cnt := socket.Socket.ReceiveLength;
        Result.Capacity(Result.Size + cnt);
        socket.Socket.ReceiveBuf(Result.GetData()[Result.Size], cnt);
        {$ENDIF}
        Result.Size := Result.Size + cnt;
      end;
    end;
    if FTrace = tlVerbose then
      WriteTrace('RX:' + chr(9) + TimeToStr(Time) + chr(9) + Result.ToHex(True));

    if reply.Error <> 0 Then
      raise TGXDLMSException.Create(reply.Error);
  finally
    FreeAndNil(Result);
    FreeAndNil(notify);
    {$IFNDEF FPC}FreeAndNil(stream);{$ENDIF}
  end;
end;

procedure TGXProgram.ReadDataBlock(data: TArray<TBytes>; reply: TGXReplyData);
var
  it : TBytes;
begin
  for it in data do
  begin
    reply.Clear;
    ReadDataBlock(it, reply);
  end;
end;

//Read DLMS data block from the meter.
procedure TGXProgram.ReadDataBlock(data: TBytes; reply: TGXReplyData);
begin
  ReadDLMSPacket(data, reply);
  while (reply.IsMoreData) do
  begin
    if Not reply.IsStreaming Then
      data := Client.ReceiverReady(reply.MoreData)
    else
      data := Nil;
    ReadDLMSPacket(data, reply);
    if FTrace > TTraceLevel.tlInfo then
      //If data block is read.
      if (Integer(reply.MoreData) and Integer(TRequestTypes.rtFrame)) = 0 Then
        writeln('+')
      else
        writeln('-');
  end;
end;

end.
