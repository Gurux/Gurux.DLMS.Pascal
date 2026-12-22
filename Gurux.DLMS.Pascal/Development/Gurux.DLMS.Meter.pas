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

unit Gurux.DLMS.Meter;
interface
uses Gurux.DLMS.SecuritySuite, GXByteBuffer, Gurux.DLMS.Command, SysUtils, Classes, DateUtils, Generics.Collections, Rtti,
  Gurux.DLMS.GXDLMSServer, Gurux.DLMS.GXDLMSObject, Gurux.DLMS.ObjectType,
  Gurux.DLMS.InterfaceType, Gurux.DLMS.Authentication, Gurux.DLMS.SourceDiagnostic,
  Gurux.DLMS.AccessMode, Gurux.DLMS.MethodAccessMode, Gurux.DLMS.Conformance,
  Gurux.DLMS.GXDLMSConnectionEventArgs, Gurux.DLMS.GXServerReply,
  Gurux.DLMS.Objects.GXDLMSAssociationLogicalName, Gurux.DLMS.Compatibility;
type
  TMeterRight = record
    Sap, Index, Mode: Integer;
    Ln: string;
    IsMethod: Boolean;
  end;
  TGXMeter = class(TGXDLMSServer)
  private
    FAccessEvent: TValueEventArgs;
    FWriteDescriptor,FWriteData: TBytes;
    FWriteCommand: TCommand;
    FWriteInvoke: Byte;
    FWriteBlock,FLastSetBlock: UInt32;
    FExecutingSetBlock: Boolean;
    procedure HandleWriteBlock(Command: TCommand; Kind,Invoke: Byte; Data,Reply: TGXByteBuffer; CipheredCommand: TCommand);
    procedure HandleWriteList(Invoke: Byte; Data,Reply: TGXByteBuffer; CipheredCommand: TCommand; Action: Boolean);
  private
    FConfiguredSuite: TSecuritySuite;
    FCompressionClients: TArray<Integer>;
    FSettingsFile: string;
    FPersist: Boolean;
    procedure SaveSettings;
  private
    FTransportInput: TBytes;
    FLastByteTick: UInt64;
    function ProcessFrame(const Data: TBytes): TBytes;
  private
    FBlockInput, FBlockOutput, FBlockLast: TBytes;
    FBlockTx,FBlockRx: UInt16;
    procedure NextGeneralBlock(Reply: TGXByteBuffer);
    procedure HandleGeneralBlock(Data,Reply: TGXByteBuffer);
    procedure HandleAccess(Data,Reply: TGXByteBuffer; CipheredCommand: TCommand);
    procedure OpenAssociation(Data, Reply: TGXByteBuffer);
  private
    FReceiveFloor: UInt32;
    FGetData: TBytes;
    FGetPosition, FGetBlock: Integer;
    FGetSign, FGetSignedRequest, FWriteSign, FWriteSignedRequest: Boolean;
    function ProtectItem(E: TValueEventArgs; Method: Boolean; CipheredCommand: TCommand;
      var SignResponse: Boolean): Boolean;
    function WrapService(const Payload: TBytes; CipheredCommand: TCommand; SignResponse: Boolean = False): TBytes;
    function ReadDescriptor(B: TGXByteBuffer; Selection: Boolean): TValueEventArgs;
    function ReadAttribute(E: TValueEventArgs): TBytes;
  protected
    procedure InitializeObjects(const Cache: TDictionary<string,TGXDLMSObject>); virtual;
    procedure AddAssociation(Sap, Auth: Integer; const Ln: string; Ver: Integer; const Secret, Setup: string);
    procedure SetPolicy(Sap, Policy: Integer);
    procedure ApplyAccess(Sap: Integer); virtual;
    function IsWritable(const Ln: string; Index: Integer): Boolean; virtual;
    procedure GrantAttribute(Sap: Integer; const Ln: string; Index, Mode: Integer);
    procedure GrantMethod(Sap: Integer; const Ln: string; Index, Mode: Integer);
    procedure SetAttribute(const Ln: string; Index, Tag: Integer; const Value: TValue);
    procedure SetEncoded(const Ln: string; Index: Integer; const Encoded: string);
    function MeterOctets(const Encoded: string): TBytes;
    function HandleService(cmd: TCommand; data: TGXByteBuffer; reply: TGXByteBuffer; cipheredCommand: TCommand): Boolean; override;
  private
    FRoles: TDictionary<Integer,TGXDLMSAssociationLogicalName>;
    FPolicies: TDictionary<Integer,Integer>;
    FRights: TList<TMeterRight>;
    FAlias: TGXDLMSAssociationLogicalName;
    FClient: Integer;
    procedure SelectAccess;
    function AccessTarget(e: TValueEventArgs): TGXDLMSObject;
    function AssociationView: TBytes;
    procedure SetInitial(const Ln: string; Index: Integer; const Encoded: TBytes);
  public
    /// Creates a meter using ASecuritySuite for ciphering and Security Setup.
    /// Suite 2 requires 32-byte keys. Suites 0 and 1 require 16-byte keys.
    /// Invalid suites and key lengths raise EArgumentException.
    constructor Create(AType: TInterfaceType; const ModelFile: string; MaxPdu, HdlcTx, HdlcRx: Integer;
      const ServerTitle, ClientTitle, BlockKey, AuthKey, Kek: string; Persist, UseAccess, UseGbt: Boolean; const SettingsFile: string;
      ASecuritySuite: TSecuritySuite = TSecuritySuite.Suite0); overload;
    /// Creates a meter using the overridden InitializeObjects method.
    constructor Create(AType: TInterfaceType; MaxPdu, HdlcTx, HdlcRx: Integer;
      const ServerTitle, ClientTitle, BlockKey, AuthKey, Kek: string; Persist, UseAccess, UseGbt: Boolean; const SettingsFile: string;
      ASecuritySuite: TSecuritySuite = TSecuritySuite.Suite0); overload;
    destructor Destroy; override;
    /// Client SAPs permitted to use V.44 with suite 1 or 2.
    property CompressionClients: TArray<Integer> read FCompressionClients write FCompressionClients;
    procedure ConfigureFirmware(BlockSize,SlotSize: UInt32);
    function Process(const Data: TBytes): TBytes;
    function FindObject(objectType: TObjectType; sn: Integer; ln: string): TGXDLMSObject; override;
    /// Selects the configured client association and restores the meter suite.
    /// Returns False for unknown client or server addresses.
    function IsTarget(serverAddress, clientAddress: Integer): Boolean; override;
    function GetAttributeAccess(arg: TValueEventArgs): TAccessMode; override;
    function GetMethodAccess(arg: TValueEventArgs): TMethodAccessMode; override;
    function ValidateAuthentication(authentication: TAuthentication; password: TBytes): TSourceDiagnostic; override;
    procedure Connected(connectionInfo: TGXDLMSConnectionEventArgs); override;
    procedure InvalidConnection(connectionInfo: TGXDLMSConnectionEventArgs); override;
    procedure Disconnected(connectionInfo: TGXDLMSConnectionEventArgs); override;
    procedure PreRead(args: TArray<TValueEventArgs>); override;
    procedure PreWrite(args: TArray<TValueEventArgs>); override;
    procedure PreAction(args: TArray<TValueEventArgs>); override;
    procedure PostRead(args: TArray<TValueEventArgs>); override;
    procedure PostWrite(args: TArray<TValueEventArgs>); override;
    procedure PostAction(args: TArray<TValueEventArgs>); override;
  end;
implementation
uses {$IFDEF FPC}Process,{$ENDIF} Gurux.DLMS.Objects.GXDLMSImageTransfer, GXFCS16, Math, GXObjectFactory, GXCommon, GXDataInfo, Gurux.DLMS.GXDLMS, Gurux.DLMS.GXSecure, Gurux.DLMS.GXDLMSChippering, Gurux.DLMS.AesGcmParameter, Gurux.DLMS.GXReplyData, Gurux.DLMS.Storage,
  Gurux.DLMS.ConnectionState, Gurux.DLMS.DataType, Gurux.DLMS.ErrorCode, Gurux.DLMS.GXCiphering,
  Gurux.DLMS.Security, Gurux.DLMS.GXDateTime, Gurux.DLMS.AssociationStatus,
  Gurux.DLMS.Enums.ApplicationContextName,
  Gurux.DLMS.Objects.GXDLMSSecuritySetup, Gurux.DLMS.Objects.GXDLMSClock,
  Gurux.DLMS.Objects.GXDLMSProfileGeneric, Gurux.DLMS.GXDLMSCaptureObject, Gurux.DLMS.Objects.GXCosemValue, Gurux.DLMS.Objects.GXDLMSData, Gurux.DLMS.Objects.GXDLMSHdlcSetup;
var Shared: TDictionary<string,TGXDLMSObject>;
    ActiveRole: TGXDLMSAssociationLogicalName;
    ClockTicks: TDictionary<string,UInt64>;
    ChangedObjects: TDictionary<string,Boolean>;
    ServerCounter: UInt32 = 1000000000;
    ClientCounter: UInt32 = 1;
    CountersLoaded: Boolean = False;
const NoneConformance = $280800;

function Hex(const S: string): TBytes;
var I: Integer;
begin
  SetLength(Result, Length(S) div 2);
  for I:=0 to High(Result) do Result[I]:=StrToInt('$'+Copy(S,I*2+1,2));
end;
function ProvisionKey(const Literal,Name: string; KeySize: Integer): TBytes;
var Value: string;
begin
 Value:=Literal; if Value='' then Value:=GetEnvironmentVariable(Name);
 Result:=Hex(Value);
 if Length(Result) <> KeySize then
 begin
  raise EArgumentException.CreateFmt('Set %s to a %d-byte hexadecimal key', [Name, KeySize]);
 end;
end;
function Split(const S: string): TArray<string>;
var L: TStringList; I: Integer;
begin
 L:=TStringList.Create;
 try L.Delimiter:='|'; L.StrictDelimiter:=True; L.DelimitedText:=S;
 SetLength(Result,L.Count); for I:=0 to L.Count-1 do Result[I]:=L[I]; finally L.Free; end;
end;
procedure TGXMeter.AddAssociation(Sap, Auth: Integer; const Ln: string; Ver: Integer; const Secret, Setup: string);
var A: TGXDLMSAssociationLogicalName;
begin
  A := TGXDLMSAssociationLogicalName.Create(Ln);
  try
    A.Version := Ver;
    A.ClientSAP := Sap;
    A.ServerSAP := 1;
    A.AuthenticationMechanismName.MechanismId := TAuthentication(Auth);
    A.Secret := Hex(Secret);
    if (Length(A.Secret) = 0) and (A.AuthenticationMechanismName.MechanismId in
      [TAuthentication.atLow,TAuthentication.atHigh,TAuthentication.atHighMD5,TAuthentication.atHighSHA1,TAuthentication.atHighSHA256]) then
    begin
      A.Secret := TEncoding.UTF8.GetBytes(GetEnvironmentVariable('GX_PASSWORD_' + IntToStr(Sap)));
      if Length(A.Secret) = 0 then raise EArgumentException.Create('Missing password for SAP ' + IntToStr(Sap));
    end;
    A.SecuritySetupReference := Setup;
    A.XDLMSContextInfo.MaxReceivePduSize := FSettings.MaxServerPDUSize;
    A.XDLMSContextInfo.MaxSendPduSize := FSettings.MaxServerPDUSize;
    if Auth = 0 then A.XDLMSContextInfo.Conformance := TConformance(NoneConformance)
    else A.XDLMSContextInfo.Conformance := FSettings.ProposedConformance;
    FRoles.Add(Sap, A);
  except
    A.Free;
    raise;
  end;
  Items.Add(A);
end;

procedure TGXMeter.SetPolicy(Sap, Policy: Integer);
begin
  FPolicies.Add(Sap, Policy);
end;

procedure TGXMeter.ApplyAccess(Sap: Integer);
begin
end;

function TGXMeter.IsWritable(const Ln: string; Index: Integer): Boolean;
var R: TMeterRight;
begin
  for R in FRights do
    if not R.IsMethod and (R.Ln = Ln) and (R.Index = Index) and ((R.Mode and 2) <> 0) then Exit(True);
  Result := False;
end;

procedure TGXMeter.GrantAttribute(Sap: Integer; const Ln: string; Index, Mode: Integer);
var Right: TMeterRight;
begin
  Right.Sap := Sap;
  Right.Ln := Ln;
  Right.Index := Index;
  Right.Mode := Mode;
  Right.IsMethod := False;
  FRights.Add(Right);
end;

procedure TGXMeter.GrantMethod(Sap: Integer; const Ln: string; Index, Mode: Integer);
var Right: TMeterRight;
begin
  Right.Sap := Sap;
  Right.Ln := Ln;
  Right.Index := Index;
  Right.Mode := Mode;
  Right.IsMethod := True;
  FRights.Add(Right);
end;

function TGXMeter.MeterOctets(const Encoded: string): TBytes;
begin
  Result := Hex(Encoded);
end;

procedure TGXMeter.SetEncoded(const Ln: string; Index: Integer; const Encoded: string);
begin
  if not Shared.ContainsKey(Ln) then SetInitial(Ln, Index, Hex(Encoded));
end;

procedure TGXMeter.SetAttribute(const Ln: string; Index, Tag: Integer; const Value: TValue);
var O: TGXDLMSObject; E: TValueEventArgs;
begin
  if Shared.ContainsKey(Ln) then Exit;
  O := Items.FindByLN(TObjectType.otNone, Ln);
  if O = nil then raise EArgumentException.Create('Initial object not found ' + Ln);
  if (Ord(O.ObjectType) in [1,3]) and (Index = 2) then O.SetDataType(Index,TDataType(Tag));
  E := TValueEventArgs.Create(FSettings, O, Index, 0, TValue.Empty);
  try
    E.Value := Value;
    O.SetValue(E);
    if E.Error <> TErrorCode.ecOk then raise EArgumentException.Create('Initial value denied ' + Ln);
  finally
    E.Free;
  end;
end;

procedure TGXMeter.InitializeObjects(const Cache: TDictionary<string,TGXDLMSObject>);
begin
  raise EArgumentException.Create('A model file or an InitializeObjects override is required');
end;

constructor TGXMeter.Create(AType: TInterfaceType; MaxPdu, HdlcTx, HdlcRx: Integer;
  const ServerTitle, ClientTitle, BlockKey, AuthKey, Kek: string; Persist, UseAccess, UseGbt: Boolean;
  const SettingsFile: string; ASecuritySuite: TSecuritySuite);
begin
  Create(AType, '', MaxPdu, HdlcTx, HdlcRx, ServerTitle, ClientTitle, BlockKey, AuthKey,
    Kek, Persist, UseAccess, UseGbt, SettingsFile, ASecuritySuite);
end;

constructor TGXMeter.Create(AType: TInterfaceType; const ModelFile: string; MaxPdu, HdlcTx, HdlcRx: Integer;
  const ServerTitle, ClientTitle, BlockKey, AuthKey, Kek: string; Persist, UseAccess, UseGbt: Boolean; const SettingsFile: string;
  ASecuritySuite: TSecuritySuite);
var Rows: TStringList; Row: string; R: TArray<string>; O, Existing: TGXDLMSObject;
    A: TGXDLMSAssociationLogicalName; S: TGXDLMSSecuritySetup; P: TPair<Integer,TGXDLMSAssociationLogicalName>;
    I, KeySize: Integer; B: TBytes; E: TValueEventArgs; Store: TFileStream; Counters: array[0..2] of UInt32;
begin
 inherited Create(True,AType);
 case ASecuritySuite of
  TSecuritySuite.Suite0, TSecuritySuite.Suite1: KeySize := 16;
  TSecuritySuite.Suite2: KeySize := 32;
 else
  raise EArgumentException.Create('Unsupported security suite');
 end;
 if not CountersLoaded then begin
  if FileExists('meter-pascal-counters.bin') then begin
   Store:=TFileStream.Create('meter-pascal-counters.bin',fmOpenRead);
   try
    if Store.Size<>SizeOf(Counters) then raise Exception.Create('Invalid counter store size');
    Store.ReadBuffer(Counters,SizeOf(Counters));
    if Counters[0]<>$47585059 then raise Exception.Create('Invalid counter store');
    ServerCounter:=Counters[1]; ClientCounter:=Counters[2];
   finally Store.Free; end;
  end;
  CountersLoaded:=True;
 end;
 FPersist:=Persist; FSettingsFile:=SettingsFile;
 FRoles:=TDictionary<Integer,TGXDLMSAssociationLogicalName>.Create;
 FPolicies:=TDictionary<Integer,Integer>.Create; FRights:=TList<TMeterRight>.Create;
 FConfiguredSuite := ASecuritySuite;
 FSettings.Cipher.SecuritySuite := ASecuritySuite;
 FSettings.Cipher.SystemTitle:=Hex(ServerTitle);
 FSettings.Cipher.BlockCipherKey:=ProvisionKey(BlockKey,'GX_BLOCK_CIPHER_KEY', KeySize); FSettings.Cipher.AuthenticationKey:=ProvisionKey(AuthKey,'GX_AUTHENTICATION_KEY', KeySize);
 FSettings.Cipher.MaxDecompressedSize := MaxPdu;
 FSettings.MaxServerPDUSize:=MaxPdu; FSettings.Hdlc.MaxInfoTX:=HdlcTx; FSettings.Hdlc.MaxInfoRX:=HdlcRx;
 FSettings.ProposedConformance:=TConformance($BA7804);
 if not UseAccess then FSettings.ProposedConformance:=TConformance(Ord(FSettings.ProposedConformance) and not $20000);
 if not UseGbt then FSettings.ProposedConformance:=TConformance(Ord(FSettings.ProposedConformance) and not 4);
 Rows:=TStringList.Create;
 try
 if ModelFile = '' then InitializeObjects(Shared)
 else begin
 Rows.LoadFromFile(ModelFile);
 for Row in Rows do begin
  R := Split(Row);
  if Length(R) = 0 then Continue;
  if R[0]='O' then begin
   if not Shared.TryGetValue(R[3],O) then begin
    O:=TGXObjectFactory.CreateObject(StrToInt(R[1]));
    if O=nil then raise Exception.Create('COSEM class not implemented: '+R[1]);
    O.LogicalName:=R[3]; O.Version:=StrToInt(R[2]); O.ShortName:=StrToInt(R[4]);
   end;
   Items.Add(O);
  end else if R[0]='L' then AddAssociation(StrToInt(R[1]), StrToInt(R[2]), R[3], StrToInt(R[4]), R[5], R[6])
  else if R[0]='S' then SetPolicy(StrToInt(R[1]),StrToInt(R[2]))
  else if R[0]='R' then GrantAttribute(StrToInt(R[1]),R[2],StrToInt(R[3]),StrToInt(R[4]))
  else if R[0]='M' then GrantMethod(StrToInt(R[1]),R[2],StrToInt(R[3]),StrToInt(R[4]));
 end;
 for Row in Rows do begin
  R := Split(Row);
  if (Length(R)>0) and (R[0]='V') then SetEncoded(R[1],StrToInt(R[2]),R[3]);
 end;
 end;
 if (Shared.Count=0) and FPersist and FileExists(FSettingsFile) then begin
  Rows.LoadFromFile(FSettingsFile);
  for Row in Rows do begin R:=Split(Row); if Length(R)<>3 then raise Exception.Create('Invalid settings record'); if not ((Items.FindByLN(TObjectType.otProfileGeneric,R[0])<>nil) and (StrToInt(R[1]) in [2,7])) then SetInitial(R[0],StrToInt(R[1]),Hex(R[2])); ChangedObjects.AddOrSetValue(R[0],True); end;
 end;
 FAlias:=TGXDLMSAssociationLogicalName.Create('0.0.40.0.0.255'); FAlias.Version:=2; Items.Insert(0,FAlias);
 for O in Items do begin
  if (O is TGXDLMSSecuritySetup) and Shared.ContainsKey(O.LogicalName) and
     (TGXDLMSSecuritySetup(O).SecuritySuite <> ASecuritySuite) then
  begin
   raise EArgumentException.Create('Shared Security Setup has a different security suite');
  end;
  if (O is TGXDLMSSecuritySetup) and not Shared.ContainsKey(O.LogicalName) then begin
   S:=TGXDLMSSecuritySetup(O); S.ServerSystemTitle:=Hex(ServerTitle); S.ClientSystemTitle:=Hex(ClientTitle);
   S.SecuritySuite := ASecuritySuite;
   S.Guek:=ProvisionKey(BlockKey,'GX_BLOCK_CIPHER_KEY', KeySize); S.Gak:=ProvisionKey(AuthKey,'GX_AUTHENTICATION_KEY', KeySize); S.Kek:=ProvisionKey(Kek,'GX_KEY_ENCRYPTION_KEY', KeySize);
  end;
  if O is TGXDLMSHdlcSetup then begin
   Hdlc:=TGXDLMSHdlcSetup(O);
   if not Shared.ContainsKey(O.LogicalName) then begin
    Hdlc.InterCharachterTimeout:=500; Hdlc.InactivityTimeout:=120;
    Hdlc.WindowSizeReceive:=1; Hdlc.WindowSizeTransmit:=1;
    Hdlc.MaximumInfoLengthTransmit:=HdlcTx; Hdlc.MaximumInfoLengthReceive:=HdlcRx;
   end;
  end;
  if not(O is TGXDLMSAssociationLogicalName) then begin
   if not Shared.ContainsKey(O.LogicalName) then Shared.Add(O.LogicalName,O);
   if (O is TGXDLMSClock) and not ClockTicks.ContainsKey(O.LogicalName) then begin
    if not ChangedObjects.ContainsKey(O.LogicalName) then begin
      if TGXDLMSClock(O).Time = nil then TGXDLMSClock(O).Time := TGXDateTime.Create(Now)
      else if YearOf(TGXDLMSClock(O).Time.Time) <= 1970 then TGXDLMSClock(O).Time.Time := Now;
    end;
    ClockTicks.Add(O.LogicalName,GetTickCount64);
   end;
  end;
 end;
 Initialize(False);
 for P in FRoles do begin
  if P.Key=16 then P.Value.XDLMSContextInfo.Conformance:=TConformance(NoneConformance);
  if FPolicies[P.Key]<>0 then P.Value.ApplicationContextName.ContextId:=TApplicationContextName.LogicalNameWithCiphering;
 end;
 finally Rows.Free; end;
end;
procedure TGXMeter.SetInitial(const Ln: string; Index: Integer; const Encoded: TBytes);
var O: TGXDLMSObject; E: TValueEventArgs; Info: TGXDataInfo; B: TGXByteBuffer;
begin
 O:=Items.FindByLN(TObjectType.otNone,Ln);
 if O=nil then raise Exception.Create('Initial object not found '+Ln);
 B:=TGXByteBuffer.Create(Encoded); Info:=TGXDataInfo.Create;
 E:=TValueEventArgs.Create(FSettings,O,Index,0,TValue.Empty);
 try
  if (Ord(O.ObjectType)=40) and (Index=13) and (Length(Encoded)=13) and (Encoded[0]=25) then begin
    E.Value:=TValue.From<TBytes>(Copy(Encoded,1,12));
    Info.Complete:=True;
  end else E.Value:=TGXCommon.GetData(B,Info);
  if not Info.Complete then raise Exception.Create('Incomplete AXDR initial value');
  if (Ord(O.ObjectType) in [1,3]) and (Index=2) then O.SetDataType(Index,TDataType(Encoded[0]));
  O.SetValue(E);
  if E.Error<>TErrorCode.ecOk then raise Exception.Create('Initial value denied '+Ln);
 finally E.Free; Info.Free; B.Free; end;
end;
function TGXMeter.IsTarget(serverAddress,clientAddress: Integer): Boolean;
var Sap: Integer; A: TGXDLMSAssociationLogicalName; S: TGXDLMSSecuritySetup;
begin
 Result:=(serverAddress=1) and FRoles.TryGetValue(clientAddress,A);
 if not Result then Exit;
 FSettings.Cipher.UseCompression := False;
 for Sap in FCompressionClients do
   if Sap = clientAddress then FSettings.Cipher.UseCompression := True;
 FClient:=clientAddress; FAlias.Version:=A.Version; SetAssignedAssociation(A);
 SelectAccess;
 // Changing associations clears the previous cipher suite.
 FSettings.Cipher.SecuritySuite := FConfiguredSuite;
 FSettings.ProposedConformance:=A.XDLMSContextInfo.Conformance;
 S:=TGXDLMSSecuritySetup(Items.FindByLN(TObjectType.otSecuritySetup,A.SecuritySetupReference));
 if S<>nil then begin FSettings.Cipher.BlockCipherKey:=S.Guek; FSettings.Cipher.AuthenticationKey:=S.Gak; end;
end;
function TGXMeter.FindObject(objectType: TObjectType; sn: Integer; ln: string): TGXDLMSObject;
begin
 if (ln='0.0.40.0.0.255') and FRoles.ContainsKey(FClient) then Result:=FRoles[FClient]
 else Result:=Items.FindByLN(objectType,ln);
end;
// The event loop serializes clients sharing the same meter objects.
procedure TGXMeter.SelectAccess;
var
  Target: TGXDLMSObject;
  Role: TGXDLMSAssociationLogicalName;
  R: TMeterRight;
  I: Integer;
begin
  if not FRoles.TryGetValue(FClient, Role) or (ActiveRole = Role) then Exit;
  ActiveRole := nil;
  for Target in Items do begin
    for I := 1 to Target.GetAttributeCount do Target.SetAccess(I, TAccessMode.NoAccess);
    for I := 1 to Target.GetMethodCount do Target.SetMethodAccess(I, TMethodAccessMode.NoAccess);
  end;
  ApplyAccess(FClient);
  for R in FRights do begin
    if R.Sap <> FClient then Continue;
    Target := Items.FindByLN(TObjectType.otNone, R.Ln);
    if Target = nil then Continue;
    I := R.Index;
    if not R.IsMethod then Target.SetAccess(I, TAccessMode(R.Mode))
    else Target.SetMethodAccess(I, TMethodAccessMode(R.Mode));
  end;
  ActiveRole := Role;
end;

function TGXMeter.AccessTarget(e: TValueEventArgs): TGXDLMSObject;
begin
  Result := nil;
  if (e.Target = nil) or not FRoles.ContainsKey(FClient) or (e.Index < 1) then Exit;
  SelectAccess;
  if e.Target = FAlias then Result := FRoles[FClient] else Result := e.Target;
end;

function TGXMeter.GetAttributeAccess(arg: TValueEventArgs): TAccessMode;
var Target: TGXDLMSObject;
begin
  Target := AccessTarget(arg);
  if (Target = nil) or (arg.Index > Target.GetAttributeCount) then Exit(TAccessMode.NoAccess);
  Result := Target.GetAccess(arg.Index);
  if (arg <> FAccessEvent) and ((Ord(FSettings.NegotiatedConformance) and Ord(TConformance.cfSet)) = 0) then
    Result := TAccessMode(Ord(Result) and 1);
end;

function TGXMeter.GetMethodAccess(arg: TValueEventArgs): TMethodAccessMode;
var Target: TGXDLMSObject;
begin
  Target := AccessTarget(arg);
  if (Target = nil) or (arg.Index > Target.GetMethodCount) then Exit(TMethodAccessMode.NoAccess);
  if (arg <> FAccessEvent) and ((Ord(FSettings.NegotiatedConformance) and Ord(TConformance.cfAction)) = 0) and
    not ((Target is TGXDLMSAssociationLogicalName) and (arg.Index = 1)) then
    Exit(TMethodAccessMode.NoAccess);
  Result := Target.GetMethodAccess(arg.Index);
end;

function TGXMeter.ValidateAuthentication(authentication: TAuthentication; password: TBytes): TSourceDiagnostic;
var A: TGXDLMSAssociationLogicalName; I,D: Integer;
begin
 Result:=TSourceDiagnostic.AuthenticationFailure;
 if not FRoles.TryGetValue(FClient,A) then Exit;
 if (authentication<>A.AuthenticationMechanismName.MechanismId) or
   (Ord(FSettings.Cipher.Security)<>FPolicies[FClient]*16) then Exit;
 if authentication=TAuthentication.atLow then begin
  D:=Length(password) xor Length(A.Secret);
  for I:=0 to Min(Length(password),Length(A.Secret))-1 do D:=D or (password[I] xor A.Secret[I]);
  if D<>0 then Exit;
 end;
 Result:=TSourceDiagnostic.None;
end;
function TGXMeter.AssociationView: TBytes;
var B: TGXByteBuffer; O: TGXDLMSObject; E: TValueEventArgs; I: Integer;
begin
 B:=TGXByteBuffer.Create;
 try
 B.SetUInt8(1); TGXCommon.SetObjectCount(Shared.Count+1,B);
 for O in Items do begin
  if (O is TGXDLMSAssociationLogicalName) and (O<>FAlias) then Continue;
  B.SetUInt8(2); B.SetUInt8(4); TGXCommon.SetData(B,TDataType.dtUInt16,Ord(O.ObjectType));
  TGXCommon.SetData(B,TDataType.dtUInt8,O.Version);
  TGXCommon.SetData(B,TDataType.dtOctetString,TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(O.LogicalName)));
  B.SetUInt8(2); B.SetUInt8(2); B.SetUInt8(1); TGXCommon.SetObjectCount(O.GetAttributeCount,B);
  for I:=1 to O.GetAttributeCount do begin
   E:=TValueEventArgs.Create(FSettings,O,I,0,TValue.Empty);
   try B.SetUInt8(2); B.SetUInt8(3); TGXCommon.SetData(B,TDataType.dtInt8,I);
    TGXCommon.SetData(B,TDataType.dtEnum,Ord(GetAttributeAccess(E))); B.SetUInt8(0);
   finally E.Free; end;
  end;
  B.SetUInt8(1); TGXCommon.SetObjectCount(O.GetMethodCount,B);
  for I:=1 to O.GetMethodCount do begin
   E:=TValueEventArgs.Create(FSettings,O,I,0,TValue.Empty);
   try B.SetUInt8(2); B.SetUInt8(2); TGXCommon.SetData(B,TDataType.dtInt8,I);
    TGXCommon.SetData(B,TDataType.dtEnum,Ord(GetMethodAccess(E))); finally E.Free; end;
  end;
 end;
 Result:=B.ToArray;
 finally B.Free; end;
end;



destructor TGXMeter.Destroy;
var Pair: TPair<Integer,TGXDLMSAssociationLogicalName>;
begin
 if FSettings<>nil then begin FSettings.Objects.OwnsObjects:=False; FSettings.Objects.Clear; end;
 if FRoles<>nil then for Pair in FRoles do begin
   if ActiveRole=Pair.Value then ActiveRole:=nil;
   Pair.Value.Free;
 end;
 FAlias.Free; FRoles.Free; FPolicies.Free; FRights.Free;
 inherited;
end;

function RunImageHook(const EnvironmentName,FileName: string; Size: UInt32): Boolean;
{$IFDEF FPC}var Worker: TProcess; Started: UInt64; ProgramName: string;{$ENDIF}
begin
 Result:=False;
 {$IFDEF FPC}
 ProgramName:=GetEnvironmentVariable(EnvironmentName);
 if (ProgramName='') or not FileExists(ProgramName) or (ExpandFileName(ProgramName)<>ProgramName) then Exit;
 Worker:=TProcess.Create(nil);
 try
  Worker.Executable:=ProgramName; Worker.Parameters.Add(FileName); Worker.Parameters.Add(UIntToStr(Size));
  Worker.Options:=[poNoConsole]; Worker.Execute; Started:=GetTickCount64;
  while Worker.Running and (GetTickCount64-Started<30000) do Sleep(10);
  if Worker.Running then Worker.Terminate(1) else Result:=Worker.ExitStatus=0;
 finally Worker.Free; end;
 {$ENDIF}
end;
function VerifyImage(const FileName: string; Size: UInt32): Boolean;
begin Result:=RunImageHook('GX_FIRMWARE_VERIFY_PROGRAM',FileName,Size); end;
function ActivateImage(const FileName: string; Size: UInt32): Boolean;
begin Result:=RunImageHook('GX_FIRMWARE_ACTIVATE_PROGRAM',FileName,Size); end;
procedure TGXMeter.ConfigureFirmware(BlockSize,SlotSize: UInt32);
var O: TGXDLMSObject;
begin for O in Items do if O is TGXDLMSImageTransfer then
 TGXDLMSImageTransfer(O).ConfigureStorage('firmware-'+O.LogicalName,BlockSize,SlotSize,VerifyImage,ActivateImage);
end;
procedure TGXMeter.OpenAssociation(Data, Reply: TGXByteBuffer);
var Fields: array[0..255] of TBytes; Present: array[0..255] of Boolean;
    Body,B,Init,Value,User,Err: TGXByteBuffer; Tag,Len,I,Context,Auth,Diagnostic,Provider,InitiateError,Version: Integer;
    Oid,Password,Title,Decoded,UserInfo,Response: TBytes; P: TAesGcmParameter;
    Association: TGXDLMSAssociationLogicalName; Proposed: UInt32; Accepted: Boolean;
procedure TLV(Destination: TGXByteBuffer; T: Byte; const V: TBytes);
begin Destination.SetUInt8(T); TGXCommon.SetObjectCount(Length(V),Destination); Destination.SetArray(V); end;
procedure Fail(Code: Integer);
begin Diagnostic:=Code; raise EArgumentException.Create('AARQ rejected'); end;
begin
 FWriteData:=nil; FWriteDescriptor:=nil;
 FGetData:=nil; FGetPosition:=0; FGetBlock:=0; FBlockInput:=nil; FBlockOutput:=nil;
 FSettings.Cipher.Security:=TSecurity.None; FSettings.Cipher.DedicatedKey:=nil;
 FSettings.Authentication:=TAuthentication.atNone; FSettings.SourceSystemTitle:=nil;
 FSettings.IsAuthenticationRequired:=False; FSettings.Connected:=TConnectionState(Ord(FSettings.Connected) and 1);
 FSettings.ProtocolVersion:=''; FSettings.CtoSChallenge:=nil; FSettings.StoCChallenge:=nil;
 FSettings.MaxPduSize:=FSettings.MaxServerPDUSize; FSettings.DLMSVersion:=6; FSettings.QualityOfService:=0;
 FSettings.NegotiatedConformance:=TConformance.cfNone;
 Accepted:=False; Diagnostic:=1; Provider:=0; InitiateError:=0; FillChar(Present,SizeOf(Present),0);
 Body:=TGXByteBuffer.Create; Init:=nil; User:=nil;
 try
 try
  if Data.GetUInt8<>$60 then Fail(1);
  Len:=TGXCommon.GetObjectCount(Data); if Len<>Data.Available then Fail(1);
  while Data.Available>0 do begin
   Tag:=Data.GetUInt8; Len:=TGXCommon.GetObjectCount(Data);
   if (Len<0) or (Len>Data.Available) or Present[Tag] then Fail(1);
   SetLength(Fields[Tag],Len); Data.Get(Fields[Tag]); Present[Tag]:=True;
  end;
  if not FRoles.TryGetValue(FClient,Association) then Fail(1);
  Association.AssociationStatus:=TAssociationStatus.NonAssociated;
  if Present[$80] then begin
   if (Length(Fields[$80])<>2) or ((Fields[$80][1] and $80)=0) then begin Provider:=2; Fail(1); end;
  end;
  Oid:=Fields[$A1];
  if (Length(Oid)<>9) or (Oid[0]<>6) or (Oid[1]<>7) or
     (TGXCommon.ToHexString(Copy(Oid,2,6),False,0,6)<>'608574050801') then Fail(2);
  Context:=Oid[8]; if not(Context in [1,3]) then Fail(2);
  if (Context=3)<>(FPolicies[FClient]<>0) then Fail(2);
  Auth:=0;
  if Present[$8B] then begin
   Oid:=Fields[$8B];
   if (Length(Oid)<>7) or (TGXCommon.ToHexString(Copy(Oid,0,6),False,0,6)<>'608574050802') or (Oid[6]>6) then Fail(11);
   Auth:=Oid[6];
  end;
  if Auth<>Ord(Association.AuthenticationMechanismName.MechanismId) then begin
   if Auth=0 then Fail(13) else Fail(13);
  end;
  FSettings.Authentication:=TAuthentication(Auth);
  if Auth<>0 then begin
   if not Present[$8A] then Fail(12);
   if not Present[$AC] then Fail(13);
   Oid:=Fields[$AC]; if (Length(Oid)<2) or (Oid[0]<>$80) or (Oid[1]<>Length(Oid)-2) then Fail(13);
   Password:=Copy(Oid,2,Length(Oid)-2);
   if Auth=1 then begin
    if (Length(Password)<>Length(Association.Secret)) or not CompareMem(Pointer(Password),Pointer(Association.Secret),Length(Password)) then Fail(13);
   end else begin
    if (Length(Password)<8) or (Length(Password)>64) then Fail(13);
    FSettings.CtoSChallenge:=Password; FSettings.StoCChallenge:=TGXSecure.GenerateChallenge;
   end;
  end;
  if Present[$A6] then begin
   Oid:=Fields[$A6]; if (Length(Oid)<>10) or (Oid[0]<>4) or (Oid[1]<>8) then Fail(3);
   FSettings.SourceSystemTitle:=Copy(Oid,2,8);
  end;
  if (Auth=5) or (Context=3) then begin
   Title:=TGXDLMSSecuritySetup(Items.FindByLN(TObjectType.otSecuritySetup,Association.SecuritySetupReference)).ClientSystemTitle;
   if (Length(FSettings.SourceSystemTitle)<>8) or not CompareMem(Pointer(Title),Pointer(FSettings.SourceSystemTitle),8) then Fail(3);
  end;
  if not Present[$BE] then Fail(1);
  User:=TGXByteBuffer.Create(Fields[$BE]); if User.GetUInt8<>4 then Fail(1);
  Len:=TGXCommon.GetObjectCount(User); if Len<>User.Available then Fail(1);
  UserInfo:=User.Remaining;
  if Context=3 then begin
   User.Clear; User.SetArray(UserInfo);
   P:=TAesGcmParameter.Create(FSettings.SourceSystemTitle,FSettings.Cipher.BlockCipherKey,FSettings.Cipher.AuthenticationKey);
   try
    P.AllowCompression := FSettings.Cipher.UseCompression;
    P.MaxDecompressedSize := FSettings.Cipher.MaxDecompressedSize;
    Decoded:=TGXDLMSChippering.DecryptAesGcm(P,User);
    if (P.SecuritySuite<>FConfiguredSuite) or (Ord(P.Security)<>FPolicies[FClient]*16) or
       (P.InvocationCounter<FSettings.ExpectedInvocationCounter) or (P.InvocationCounter=High(UInt32)) then Fail(13);
    FSettings.ExpectedInvocationCounter:=P.InvocationCounter+1; FSettings.Cipher.Security:=P.Security;
    UserInfo:=Decoded;
   finally P.Free; end;
  end else if (Length(UserInfo)=0) or (UserInfo[0]<>1) then Fail(1);
  Init:=TGXByteBuffer.Create(UserInfo); if Init.GetUInt8<>1 then Fail(1);
  if Init.GetUInt8<>0 then begin
   Len:=TGXCommon.GetObjectCount(Init); if (Len<>16) or (Context<>3) then begin InitiateError:=4; Fail(1); end;
   SetLength(Oid,Len); Init.Get(Oid); FSettings.Cipher.DedicatedKey:=Oid;
  end;
  if Init.GetUInt8<>0 then Init.GetUInt8;
  if Init.GetUInt8<>0 then FSettings.QualityOfService:=ShortInt(Init.GetUInt8);
  Version:=Init.GetUInt8;
  if Version<6 then begin InitiateError:=1; Fail(1); end;
  if Init.GetUInt8<>$5F then Fail(1); if Init.GetUInt8<>$1F then Fail(1);
  if Init.GetUInt8<>4 then Fail(1); if Init.GetUInt8<>0 then Fail(1);
  Proposed:=UInt32(Init.GetUInt8) shl 16; Proposed:=Proposed or (UInt32(Init.GetUInt8) shl 8); Proposed:=Proposed or Init.GetUInt8;
  // DLMS conformance names enumerate bits in reverse order within each octet.
  Oid:=TBytes.Create(Byte(Proposed shr 16),Byte(Proposed shr 8),Byte(Proposed)); Proposed:=0;
  for I:=0 to 23 do if (Oid[I div 8] and (1 shl (7-I mod 8)))<>0 then Proposed:=Proposed or (UInt32(1) shl I);
  FSettings.NegotiatedConformance:=TConformance(Proposed and Ord(Association.XDLMSContextInfo.Conformance));
  if FSettings.NegotiatedConformance=TConformance.cfNone then begin InitiateError:=2; Fail(1); end;
  Len:=Init.GetUInt16; if Len<64 then begin InitiateError:=3; Fail(1); end;
  FSettings.MaxPduSize:=Min(Len,FSettings.MaxServerPDUSize);
  if Init.Available<>0 then Fail(1);
  if Auth>1 then begin
   Diagnostic:=14; FSettings.IsAuthenticationRequired:=True; Association.AssociationStatus:=TAssociationStatus.AssociationPending;
  end else begin
   Diagnostic:=0; Association.AssociationStatus:=TAssociationStatus.Associated;
   FSettings.Connected:=TConnectionState(Ord(FSettings.Connected) or 2);
  end;
  Accepted:=True;
 except on Ex: Exception do begin
  if GetEnvironmentVariable('GURUX_TRACE')='1' then begin WriteLn(StdErr,'AARQ ',Ex.Message); Flush(StdErr); end;
 end; end;
 // AARE encoder uses the configured context, even when rejecting a bad proposal.
 Context:=1; if FPolicies.ContainsKey(FClient) and (FPolicies[FClient]<>0) then Context:=3;
 TLV(Body,$A1,TBytes.Create(6,7,$60,$85,$74,5,8,1,Context));
 TLV(Body,$A2,TBytes.Create(2,1,Ord(not Accepted)));
 if Provider<>0 then TLV(Body,$A3,TBytes.Create($A2,3,2,1,Provider))
 else TLV(Body,$A3,TBytes.Create($A1,3,2,1,Diagnostic));
 if Accepted and ((FSettings.Authentication in [TAuthentication.atHighGMAC,TAuthentication.atHighSHA256]) or (Context=3)) then TLV(Body,$A4,TBytes.Create(4,8)+FSettings.Cipher.SystemTitle);
 if Accepted and (FSettings.Authentication>TAuthentication.atLow) then begin
  TLV(Body,$88,TBytes.Create(7,$80)); TLV(Body,$89,TBytes.Create($60,$85,$74,5,8,2,Ord(FSettings.Authentication)));
  TLV(Body,$AA,TBytes.Create($80,Length(FSettings.StoCChallenge))+FSettings.StoCChallenge);
 end;
 if InitiateError<>0 then UserInfo:=TBytes.Create($0E,1,6,InitiateError)
 else begin
  B:=TGXByteBuffer.Create;
  try
   B.SetUInt8(8); if FSettings.QualityOfService=0 then B.SetUInt8(0) else begin B.SetUInt8(1); B.SetUInt8(FSettings.QualityOfService); end;
   B.SetArray(TBytes.Create(6,$5F,$1F,4,0)); Proposed:=Ord(FSettings.NegotiatedConformance); SetLength(Oid,3); FillChar(Oid[0],3,0);
   for I:=0 to 23 do if (Proposed and (UInt32(1) shl I))<>0 then Oid[I div 8]:=Oid[I div 8] or (1 shl (7-I mod 8));
   B.SetArray(Oid); B.SetUInt16(FSettings.MaxPduSize); B.SetUInt16(7); UserInfo:=B.ToArray;
  finally B.Free; end;
 end;
 if Accepted and (Context=3) then UserInfo:=FSettings.Cipher.Encrypt($28,FSettings.Cipher.SystemTitle,UserInfo);
 TLV(Body,$BE,TBytes.Create(4,Length(UserInfo))+UserInfo);
 if FSettings.InterfaceType=TInterfaceType.HDLC then Reply.SetArray(TBytes.Create($E6,$E7,0));
 TLV(Reply,$61,Body.ToArray);
 finally Body.Free; Init.Free; User.Free; end;
end;

procedure TGXMeter.NextGeneralBlock(Reply: TGXByteBuffer);
var B: TGXByteBuffer; Count: Integer; Control: Byte;
begin
 B:=TGXByteBuffer.Create;
 try
  Count:=Min(Length(FBlockOutput),Integer(FSettings.MaxPduSize)-9);
  if Count<0 then raise EArgumentException.Create('GBT PDU size');
  Control:=1; if Count=Length(FBlockOutput) then Control:=Control or $80;
  if FBlockTx=High(UInt16) then raise EArgumentException.Create('GBT block exhausted');
  Inc(FBlockTx); B.SetUInt8($E0); B.SetUInt8(Control); B.SetUInt16(FBlockTx); B.SetUInt16(FBlockRx);
  TGXCommon.SetObjectCount(Count,B); if Count>0 then B.SetArray(FBlockOutput,0,Count);
  FBlockLast:=B.ToArray; FBlockOutput:=Copy(FBlockOutput,Count,Length(FBlockOutput)-Count);
  if FSettings.InterfaceType=TInterfaceType.HDLC then Reply.SetArray(TBytes.Create($E6,$E7,0));
  Reply.SetArray(FBlockLast);
 finally B.Free; end;
end;
procedure TGXMeter.HandleGeneralBlock(Data,Reply: TGXByteBuffer);
var Control: Byte; Number,Ack: UInt16; N: Integer; Part,Raw: TBytes; Info: TGXReplyData;
begin
 if ((Ord(FSettings.NegotiatedConformance) and 4)=0) or ((Ord(FSettings.Connected) and 2)=0) then
  raise EArgumentException.Create('GBT not negotiated');
 Control:=Data.GetUInt8; Number:=Data.GetUInt16; Ack:=Data.GetUInt16; N:=TGXCommon.GetObjectCount(Data);
 if (N<>Data.Available) or ((Control and $3F)=0) then raise EArgumentException.Create('GBT length or window');
 if N=0 then begin
  if Length(FBlockOutput)=0 then Exit;
  if Ack=FBlockTx-1 then begin
   if FSettings.InterfaceType=TInterfaceType.HDLC then Reply.SetArray(TBytes.Create($E6,$E7,0));
   Reply.SetArray(FBlockLast); Exit;
  end;
  if Ack<>FBlockTx then raise EArgumentException.Create('GBT acknowledgement');
  FBlockRx:=Number; NextGeneralBlock(Reply); Exit;
 end;
 // Client block numbers may continue across separate transfers in one association.
 if (Length(FBlockInput)=0) and (Length(FBlockOutput)=0) and (Number>0) then
 begin FBlockRx:=Number-1; FBlockTx:=Ack; end;
 if Number=FBlockRx then begin
  if FSettings.InterfaceType=TInterfaceType.HDLC then Reply.SetArray(TBytes.Create($E6,$E7,0));
  Reply.SetArray(FBlockLast); Exit;
 end;
 if (Number<>FBlockRx+1) or (Ack>FBlockTx) or (Length(FBlockInput)+N>4*1024*1024) then raise EArgumentException.Create('GBT sequence or size');
 SetLength(Part,N); Data.Get(Part); FBlockInput:=FBlockInput+Part; FBlockRx:=Number;
 if (Control and $80)=0 then begin FBlockOutput:=nil; NextGeneralBlock(Reply); Exit; end;
 Info:=TGXReplyData.Create;
 try
  Info.Data.SetArray(FBlockInput); Info.Complete:=True;
  TGXDLMS.GetPdu(FSettings,Info);
  if not HandleService(Info.Command,Info.Data,Reply,Info.CipheredCommand) then raise EArgumentException.Create('GBT service');
  Raw:=Reply.ToArray;
  if FSettings.InterfaceType=TInterfaceType.HDLC then Raw:=Copy(Raw,3,Length(Raw)-3);
  if (Length(Raw)>0) and (Raw[0]<>$E0) then begin
   FBlockOutput:=Raw; Reply.Clear; NextGeneralBlock(Reply);
  end;
 finally FBlockInput:=nil; Info.Free; end;
end;
procedure TGXMeter.HandleAccess(Data,Reply: TGXByteBuffer; CipheredCommand: TCommand);
var Invoke: UInt32; N,Count,I,Descriptors, Protection: Integer; Stopped, SignResponse: Boolean; Kinds: TBytes; Events: TArray<TValueEventArgs>;
    E: TValueEventArgs; Info: TGXDataInfo; B,Values,Results: TGXByteBuffer; Encoded: TBytes;
begin
 Invoke:=Data.GetUInt32; N:=TGXCommon.GetObjectCount(Data);
 if not(N in [0,4,5,12]) or (N>Data.Available) then raise EArgumentException.Create('Access timestamp');
 Data.Position:=Data.Position+N; Count:=TGXCommon.GetObjectCount(Data);
 if (Count<1) or (Count>256) then raise EArgumentException.Create('Access count');
 Descriptors:=Data.Position;
 SetLength(Events,Count); SetLength(Kinds,Count); B:=TGXByteBuffer.Create; Values:=TGXByteBuffer.Create; Results:=TGXByteBuffer.Create;
 try
  for I:=0 to Count-1 do begin
   Kinds[I]:=Data.GetUInt8; if not(Kinds[I] in [1,2,3]) then raise EArgumentException.Create('Access operation');
   Events[I]:=ReadDescriptor(Data,False);
  end;
  if TGXCommon.GetObjectCount(Data)<>Count then raise EArgumentException.Create('Access value count');
  for I:=0 to Count-1 do begin
   Info:=TGXDataInfo.Create;
   try Events[I].Value:=TGXCommon.GetData(Data,Info); Events[I].Parameters:=Events[I].Value;
    if not Info.Complete then raise EArgumentException.Create('Access data'); finally Info.Free; end;
  end;
  if Data.Available<>0 then raise EArgumentException.Create('Trailing access data');
  Stopped:=False;
  SignResponse:=CipheredCommand=TCommand.GeneralSigning;
  if (Invoke and $10000000)<>0 then begin
   Values.SetUInt8(1);
   TGXCommon.SetObjectCount(Count,Values);
   Values.SetArray(Data.SubArray(Descriptors,10*Count));
  end else Values.SetUInt8(0);
  TGXCommon.SetObjectCount(Count,Values); TGXCommon.SetObjectCount(Count,Results);
  for I:=0 to Count-1 do begin
   E:=Events[I]; FAccessEvent:=E; Encoded:=nil;
   if Stopped then E.Error:=TErrorCode.ecReadWriteDenied
   else if E.Target=nil then E.Error:=TErrorCode.ecUnavailableObject
   else if ((Ord(FSettings.Connected) and 2)=0) or ((Ord(FSettings.NegotiatedConformance) and $20000)=0) then E.Error:=TErrorCode.ecReadWriteDenied
   else try
    if Kinds[I]=3 then Protection:=Ord(E.Target.GetMethodAccess3(E.Index))
    else if (Kinds[I]=1) and (E.Index=0) and (Ord(E.Target.ObjectType)=1) then
      Protection:=Ord(E.Target.GetAccess3(1)) or Ord(E.Target.GetAccess3(2))
    else Protection:=Ord(E.Target.GetAccess3(E.Index));
    if not FSettings.Cipher.AllowAccessProtection(Protection,Ord(CipheredCommand),
      FSettings.SourceSystemTitle,SignResponse) then
      E.Error:=TErrorCode.ecReadWriteDenied
    else case Kinds[I] of
    1: if (E.Index=0) and (Ord(E.Target.ObjectType)=1) then begin
        E.Index:=1;
        Encoded:=TBytes.Create(2,2)+ReadAttribute(E);
        if E.Error=TErrorCode.ecOk then begin
         E.Index:=2;
         E.Handled:=False;
         E.ByteArray:=False;
         Encoded:=Encoded+ReadAttribute(E);
        end;
       end else Encoded:=ReadAttribute(E);
    2: begin
     if (E.Index<2) or (E.Index>E.Target.GetAttributeCount) or ((Ord(GetAttributeAccess(E)) and 2)=0) then E.Error:=TErrorCode.ecReadWriteDenied
     else begin PreWrite(TArray<TValueEventArgs>.Create(E)); if not E.Handled and (E.Error=TErrorCode.ecOk) then E.Target.SetValue(E); PostWrite(TArray<TValueEventArgs>.Create(E)); end;
    end;
    3: begin
     if (E.Index<1) or (E.Index>E.Target.GetMethodCount) or (Ord(GetMethodAccess(E))=0) then E.Error:=TErrorCode.ecReadWriteDenied
     else begin PreAction(TArray<TValueEventArgs>.Create(E)); if not E.Handled and (E.Error=TErrorCode.ecOk) then Encoded:=E.Target.Invoke(E); PostAction(TArray<TValueEventArgs>.Create(E)); end;
    end;
    end;
   except on Ex: Exception do E.Error:=TErrorCode.ecReadWriteDenied; end;
   if (Length(Encoded)=0) or (E.Error<>TErrorCode.ecOk) then Values.SetUInt8(0) else Values.SetArray(Encoded);
   if (E.Error<>TErrorCode.ecOk) and ((Invoke and $20000000)<>0) then Stopped:=True;
   Results.SetUInt8(Kinds[I]); Results.SetUInt8(Ord(E.Error));
  end;
  if (Invoke and $40000000)=0 then Exit;
  B.SetUInt8($DA); B.SetUInt32(Invoke); B.SetUInt8(0); B.SetArray(Values); B.SetArray(Results);
  Reply.SetArray(WrapService(B.ToArray,CipheredCommand,SignResponse));
 finally FAccessEvent:=nil; for E in Events do E.Free; Results.Free; Values.Free; B.Free; end;
end;
function TGXMeter.WrapService(const Payload: TBytes; CipheredCommand: TCommand; SignResponse: Boolean): TBytes;
var Tag: Byte; Packet: TGXByteBuffer; Encoded,OldKey: TBytes; Dedicated: Boolean;
begin
 Result:=Payload;
 if SignResponse and (FSettings.Cipher.Security<>TSecurity.None) then
  Result:=FSettings.Cipher.EncryptSignedContent(Payload)
 else if FSettings.Cipher.Security<>TSecurity.None then begin
  case Payload[0] of $C4:Tag:=$CC; $C5:Tag:=$CD; $C7:Tag:=$CF; else Tag:=$DB; end;
  Dedicated:=(Length(FSettings.Cipher.DedicatedKey)>0) and
   ((cipheredCommand in [TCommand.DedGetRequest,TCommand.DedSetRequest,TCommand.DedMethodRequest,TCommand.GeneralDedCiphering]) or
    ((cipheredCommand=TCommand.None) and ((Ord(FSettings.Connected) and 2)<>0)));
  if Dedicated then begin
   if Tag=$DB then Tag:=$DC else Inc(Tag,$08);
  end;
  OldKey:=FSettings.Cipher.BlockCipherKey;
  if Dedicated then FSettings.Cipher.BlockCipherKey:=FSettings.Cipher.DedicatedKey;
  try
  if Tag in [$DB,$DC] then begin
   Encoded:=FSettings.Cipher.Encrypt($CC,FSettings.Cipher.SystemTitle,Payload);
   Packet:=TGXByteBuffer.Create(Encoded);
   try
    Packet.GetUInt8; TGXCommon.GetObjectCount(Packet); Encoded:=Packet.Remaining; Packet.Clear;
    Packet.SetUInt8(Tag); Packet.SetUInt8(8); Packet.SetArray(FSettings.Cipher.SystemTitle);
    TGXCommon.SetObjectCount(Length(Encoded),Packet); Packet.SetArray(Encoded); Result:=Packet.ToArray;
   finally Packet.Free; end;
  end else Result:=FSettings.Cipher.Encrypt(Tag,FSettings.Cipher.SystemTitle,Payload);
  finally FSettings.Cipher.BlockCipherKey:=OldKey; end;
 end;
 if SignResponse then Result:=FSettings.Cipher.SignAccess(FSettings.SourceSystemTitle,Result);
 if ((Ord(FSettings.NegotiatedConformance) and 4)<>0) and (Length(Result)>FSettings.MaxPduSize) then begin
  FBlockOutput:=Result; if Length(FBlockInput)=0 then begin FBlockTx:=0; FBlockRx:=0; end;
  Packet:=TGXByteBuffer.Create; try NextGeneralBlock(Packet); Result:=Packet.ToArray; finally Packet.Free; end;
 end else if FSettings.InterfaceType=TInterfaceType.HDLC then Result:=TBytes.Create($E6,$E7,0)+Result;
end;
function TGXMeter.ReadDescriptor(B: TGXByteBuffer; Selection: Boolean): TValueEventArgs;
var Ci: Integer; Ln: TBytes; Id,Selector: Byte; Parameters: TValue; Info: TGXDataInfo; O: TGXDLMSObject;
begin
 Ci:=B.GetUInt16; SetLength(Ln,6); B.Get(Ln); Id:=B.GetUInt8; Selector:=0; Parameters:=TValue.Empty;
 if Selection and (B.GetUInt8<>0) then begin
  Selector:=B.GetUInt8; Info:=TGXDataInfo.Create;
  try Parameters:=TGXCommon.GetData(B,Info); if not Info.Complete then raise Exception.Create('Incomplete selector'); finally Info.Free; end;
 end;
 O:=FindObject(TObjectType(Ci),0,TGXCommon.ToLogicalName(Ln));
 Result:=TValueEventArgs.Create(FSettings,O,Id,Selector,Parameters);
 Result.RequestedLogicalName:=Ln;
end;
function TGXMeter.ReadAttribute(E: TValueEventArgs): TBytes;
var B: TGXByteBuffer; V: TValue;
begin
 Result:=nil;
 if E.Target=nil then E.Error:=TErrorCode.ecUndefinedObject
 else if (E.Index<1) or (E.Index>E.Target.GetAttributeCount) then E.Error:=TErrorCode.ecReadWriteDenied
 else if (Ord(GetAttributeAccess(E)) and 1)=0 then E.Error:=TErrorCode.ecReadWriteDenied
 else begin
  try
   PreRead(TArray<TValueEventArgs>.Create(E));
   if E.Handled then V:=E.Value else V:=E.Target.GetValue(E);
   B:=TGXByteBuffer.Create;
   try
    if E.ByteArray then B.SetArray(V.AsType<TBytes>)
    else if (E.Target is TGXDLMSAssociationLogicalName) and (E.Index=1) then
     TGXCommon.SetData(B,TDataType.dtOctetString,TValue.From<TBytes>(E.RequestedLogicalName))
    else TGXDLMS.AppendData(E.Target,E.Index,B,V);
    Result:=B.ToArray;
   finally B.Free; end;
  except on Ex: Exception do begin
   WriteLn(StdErr,'GET ',E.Target.LogicalName,':',E.Index,': ',Ex.Message); Flush(StdErr);
   E.Error:=TErrorCode.ecHardwareFault;
  end; end;
 end;
end;

function TGXMeter.ProtectItem(E: TValueEventArgs; Method: Boolean; CipheredCommand: TCommand;
  var SignResponse: Boolean): Boolean;
var Flags: Integer; Target: TGXDLMSObject;
begin
  Target := AccessTarget(E);
  if Target = nil then Exit(False);
  if Method then Flags := Ord(Target.GetMethodAccess3(E.Index))
  else Flags := Ord(Target.GetAccess3(E.Index));
  Result := FSettings.Cipher.AllowAccessProtection(Flags, Ord(CipheredCommand),
    FSettings.SourceSystemTitle, SignResponse);
end;

procedure TGXMeter.HandleWriteBlock(Command: TCommand; Kind,Invoke: Byte; Data,Reply: TGXByteBuffer; CipheredCommand: TCommand);
var First,Last: Boolean; Number: UInt32; N,Start: Integer; E: TValueEventArgs;
    Part,Header: TBytes; B,Request: TGXByteBuffer;
begin
 First:=((Command=TCommand.SetRequest) and (Kind=2)) or ((Command=TCommand.MethodRequest) and (Kind=4));
 B:=TGXByteBuffer.Create; Request:=nil;
 try
 try
  if First then begin
   FWriteData:=nil; FWriteDescriptor:=nil; FWriteBlock:=1; FWriteCommand:=Command; FWriteInvoke:=Invoke;
   Start:=Data.Position; E:=ReadDescriptor(Data,Command=TCommand.SetRequest);
   FWriteSignedRequest:=CipheredCommand=TCommand.GeneralSigning;
   FWriteSign:=FWriteSignedRequest;
   try
    if not ProtectItem(E,Command=TCommand.MethodRequest,CipheredCommand,FWriteSign) then
      raise EArgumentException.Create('Required block protection missing');
   finally E.Free; end;
   FWriteDescriptor:=Data.SubArray(Start,Data.Position-Start);
  end;
  if FWriteSignedRequest and (CipheredCommand<>TCommand.GeneralSigning) then
    raise EArgumentException.Create('Signed continuation required');
  if (FWriteCommand<>Command) or (FWriteInvoke<>Invoke) or (Length(FWriteDescriptor)=0) then raise EArgumentException.Create('No block transfer');
  Last:=Data.GetUInt8<>0; Number:=Data.GetUInt32; N:=TGXCommon.GetObjectCount(Data);
  if (Number<>FWriteBlock) or (N<>Data.Available) or (Length(FWriteData)+N>4*1024*1024) then raise EArgumentException.Create('Block sequence or bounds');
  Part:=Data.Remaining; FWriteData:=FWriteData+Part; Inc(FWriteBlock);
  if not Last then begin
   if Command=TCommand.SetRequest then B.SetArray(TBytes.Create($C5,2,Invoke)) else B.SetArray(TBytes.Create($C7,4,Invoke));
   B.SetUInt32(Number); Reply.SetArray(WrapService(B.ToArray,CipheredCommand,FWriteSign)); Exit;
  end;
  Request:=TGXByteBuffer.Create; Request.SetArray(TBytes.Create(1,Invoke)); Request.SetArray(FWriteDescriptor);
  if Command=TCommand.MethodRequest then Request.SetUInt8(1);
  Request.SetArray(FWriteData); FExecutingSetBlock:=Command=TCommand.SetRequest; FLastSetBlock:=Number;
  try HandleService(Command,Request,Reply,CipheredCommand); finally FExecutingSetBlock:=False; end;
  FWriteData:=nil; FWriteDescriptor:=nil;
 except on Ex: Exception do begin
  FWriteData:=nil; FWriteDescriptor:=nil;
  if Command=TCommand.SetRequest then begin B.Clear; B.SetArray(TBytes.Create($C5,3,Invoke,19)); B.SetUInt32(FWriteBlock); end
  else begin B.Clear; B.SetArray(TBytes.Create($C7,1,Invoke,19,0)); end;
  Reply.SetArray(WrapService(B.ToArray,CipheredCommand));
 end; end;
 finally Request.Free; B.Free; end;
end;
procedure TGXMeter.HandleWriteList(Invoke: Byte; Data,Reply: TGXByteBuffer; CipheredCommand: TCommand; Action: Boolean);
var SignResponse: Boolean; Output: TBytes; Events: TArray<TValueEventArgs>; E: TValueEventArgs; Info: TGXDataInfo; Count,I: Integer; B: TGXByteBuffer;
begin
 SignResponse:=CipheredCommand=TCommand.GeneralSigning;
 Count:=TGXCommon.GetObjectCount(Data); if (Count<1) or (Count>256) then raise EArgumentException.Create('Write list count');
 SetLength(Events,Count); B:=TGXByteBuffer.Create;
 try
  for I:=0 to Count-1 do Events[I]:=ReadDescriptor(Data,not Action);
  if TGXCommon.GetObjectCount(Data)<>Count then raise EArgumentException.Create('Write list values');
  for E in Events do begin
   Info:=TGXDataInfo.Create;
   try
    if Action then E.Parameters:=TGXCommon.GetData(Data,Info)
    else E.Value:=TGXCommon.GetData(Data,Info); if not Info.Complete then raise EArgumentException.Create('Write list value'); finally Info.Free; end;
  end;
  if Data.Available<>0 then raise EArgumentException.Create('Trailing Write list data');
  if Action then B.SetArray(TBytes.Create($C7,3,Invoke)) else B.SetArray(TBytes.Create($C5,5,Invoke)); TGXCommon.SetObjectCount(Count,B);
  for E in Events do begin
   Output:=nil;
   if E.Target=nil then E.Error:=TErrorCode.ecUndefinedObject
   else if Action then begin
    if (E.Index<1) or (E.Index>E.Target.GetMethodCount) or (Ord(GetMethodAccess(E))=0) or
       not ProtectItem(E,True,CipheredCommand,SignResponse) then E.Error:=TErrorCode.ecReadWriteDenied
    else try
     PreAction(TArray<TValueEventArgs>.Create(E));
     if (E.Error=TErrorCode.ecOk) and not E.Handled then Output:=E.Target.Invoke(E);
     PostAction(TArray<TValueEventArgs>.Create(E));
    except on Ex: Exception do E.Error:=TErrorCode.ecReadWriteDenied; end;
   end
   else if (E.Index<2) or (E.Index>E.Target.GetAttributeCount) or ((Ord(GetAttributeAccess(E)) and 2)=0) or not ProtectItem(E,False,CipheredCommand,SignResponse) then E.Error:=TErrorCode.ecReadWriteDenied
   else try
    PreWrite(TArray<TValueEventArgs>.Create(E)); if not E.Handled and (E.Error=TErrorCode.ecOk) then E.Target.SetValue(E); PostWrite(TArray<TValueEventArgs>.Create(E));
   except on Ex: Exception do E.Error:=TErrorCode.ecReadWriteDenied; end;
   B.SetUInt8(Ord(E.Error));
   if Action then
    if (E.Error=TErrorCode.ecOk) and (Length(Output)>0) then begin
     B.SetUInt8(1); B.SetUInt8(0); B.SetArray(Output);
    end else B.SetUInt8(0);
  end;
  Reply.SetArray(WrapService(B.ToArray,CipheredCommand,SignResponse));
 finally for E in Events do E.Free; B.Free; end;
end;
function TGXMeter.HandleService(cmd: TCommand; data: TGXByteBuffer; reply: TGXByteBuffer; cipheredCommand: TCommand): Boolean;
var B: TGXByteBuffer; E: TValueEventArgs; Info: TGXDataInfo; V: TValue;
    SignResponse: Boolean;
    Kind,Invoke,ResponseKind: Byte; Count,I,N,Requested: Integer; Block: UInt32;
    Encoded,Payload: TBytes; Events: TArray<TValueEventArgs>;
procedure PutResult;
begin
 if E.Error=TErrorCode.ecOk then begin B.SetUInt8(0); B.SetArray(Encoded); end
 else begin B.SetUInt8(1); B.SetUInt8(Ord(E.Error)); end;
end;
procedure PutBlock;
begin
 N:=Min(Length(FGetData)-FGetPosition,Max(1,Integer(FSettings.MaxPduSize)-40-Ord(SignResponse)*(89+32*Ord(Ord(FSettings.Cipher.SecuritySuite)=2))));
 B.SetUInt8($C4); B.SetUInt8(2); B.SetUInt8(Invoke);
 B.SetUInt8(Ord(FGetPosition+N=Length(FGetData))); B.SetUInt32(FGetBlock); B.SetUInt8(0);
 TGXCommon.SetObjectCount(N,B); if N>0 then B.SetArray(FGetData,FGetPosition,N);
 Inc(FGetPosition,N); Inc(FGetBlock);
end;
begin
 if cmd=TCommand.GeneralBlockTransfer then begin HandleGeneralBlock(data,reply); Result:=True; Exit; end;
 if cmd=TCommand.AccessRequest then begin
  try
   HandleAccess(data,reply,cipheredCommand);
  except
   on E: EArgumentException do begin
    reply.Clear;
    reply.SetArray(WrapService(TBytes.Create($D8,1,2),cipheredCommand));
   end;
  end;
  Exit(True);
 end;
 if cmd=TCommand.Aarq then begin OpenAssociation(data,reply); Result:=True; Exit; end;
 if cmd in [TCommand.ReadRequest,TCommand.WriteRequest] then begin reply.SetArray(WrapService(TBytes.Create($D8,1,1),cipheredCommand)); Result:=True; Exit; end;
 Result:=cmd in [TCommand.GetRequest,TCommand.SetRequest,TCommand.MethodRequest];
 if not Result then Exit;
 B:=TGXByteBuffer.Create;
 Invoke:=$C1;
 SignResponse:=cipheredCommand=TCommand.GeneralSigning;
 try
 try
 Kind:=data.GetUInt8; Invoke:=data.GetUInt8;
 if (Ord(FSettings.Connected) and Ord(TConnectionState.csDlms))=0 then begin
  // Only the association HLS method can complete an unauthenticated association.
  if not((cmd=TCommand.MethodRequest) and (Kind=1) and FSettings.IsAuthenticationRequired) then begin
   B.SetUInt8($D8); B.SetUInt8(1); B.SetUInt8(2); reply.SetArray(WrapService(B.ToArray,cipheredCommand,SignResponse)); Exit;
  end;
 end;

 if ((cmd=TCommand.SetRequest) and (Kind in [2,3])) or ((cmd=TCommand.MethodRequest) and (Kind in [4,6])) then begin
  HandleWriteBlock(cmd,Kind,Invoke,data,reply,cipheredCommand); Exit;
 end;
 if ((cmd=TCommand.SetRequest) and (Kind=4)) or ((cmd=TCommand.MethodRequest) and (Kind=3)) then begin
  HandleWriteList(Invoke,data,reply,cipheredCommand,cmd=TCommand.MethodRequest); Exit;
 end;
 if ((cmd=TCommand.GetRequest) and not(Kind in [1,2,3])) or
    ((cmd=TCommand.SetRequest) and not(Kind in [1])) or
    ((cmd=TCommand.MethodRequest) and (Kind<>1)) then begin
  reply.SetArray(WrapService(TBytes.Create($D8,1,1),cipheredCommand)); Exit;
 end;
 FSettings.UpdateInvokeId(Invoke);
 if cmd=TCommand.GetRequest then begin
  if Kind=2 then begin
   if FGetSignedRequest and (cipheredCommand<>TCommand.GeneralSigning) then
     raise EArgumentException.Create('Signed continuation required');
   SignResponse:=SignResponse or FGetSign;
   Block:=data.GetUInt32;
   if (Length(FGetData)=0) or (Block<>UInt32(FGetBlock-1)) then begin
    B.SetUInt8($C4); B.SetUInt8(2); B.SetUInt8(Invoke); B.SetUInt8(1); B.SetUInt32(Block);
    B.SetUInt8(1); if Length(FGetData)=0 then B.SetUInt8(16) else B.SetUInt8(19);
   end else PutBlock;
  end else begin
   if Kind=3 then Count:=TGXCommon.GetObjectCount(data) else Count:=1;
   if (Count<1) or (Count>1024) then raise Exception.Create('Invalid GET count');
   if Kind=3 then TGXCommon.SetObjectCount(Count,B);
   for I:=1 to Count do begin
    E:=ReadDescriptor(data,True);
    try
     if (E.Target<>nil) and not ProtectItem(E,False,cipheredCommand,SignResponse) then begin
      Encoded:=nil; E.Error:=TErrorCode.ecReadWriteDenied;
     end else Encoded:=ReadAttribute(E);
     PutResult;
    finally E.Free; end;
   end;
   FGetSign:=SignResponse;
   FGetSignedRequest:=cipheredCommand=TCommand.GeneralSigning;
   Encoded:=B.ToArray; B.Clear;
   if (Length(Encoded)+40>FSettings.MaxPduSize) and ((Ord(FSettings.NegotiatedConformance) and 4)=0) then begin
    // GET block payload contains the complete AXDR value, without data/result choice.
    if Kind=3 then FGetData:=Encoded else FGetData:=Copy(Encoded,1,Length(Encoded)-1);
    FGetPosition:=0; FGetBlock:=1; PutBlock;
   end else begin
    B.SetUInt8($C4); if Kind=3 then B.SetUInt8(3) else B.SetUInt8(1);
    B.SetUInt8(Invoke); B.SetArray(Encoded);
   end;
  end;
 end else if cmd=TCommand.SetRequest then begin
  B.SetUInt8($C5); if FExecutingSetBlock then B.SetUInt8(3) else B.SetUInt8(1); B.SetUInt8(Invoke);
  E:=ReadDescriptor(data,True);
  try
   Info:=TGXDataInfo.Create;
   try E.Value:=TGXCommon.GetData(data,Info); if not Info.Complete then raise Exception.Create('Incomplete SET value'); finally Info.Free; end;
   if ((Ord(FSettings.Connected) and 2)=0) and not((E.Target is TGXDLMSAssociationLogicalName) and (E.Index=1)) then E.Error:=TErrorCode.ecReadWriteDenied
   else if E.Target=nil then E.Error:=TErrorCode.ecUndefinedObject
   else if (E.Index<1) or (E.Index>E.Target.GetAttributeCount) or ((Ord(GetAttributeAccess(E)) and 2)=0) or not ProtectItem(E,False,cipheredCommand,SignResponse) then E.Error:=TErrorCode.ecReadWriteDenied
   else begin
    Events:=TArray<TValueEventArgs>.Create(E); PreWrite(Events);
    if not E.Handled then E.Target.SetValue(E); PostWrite(Events);
   end;
   B.SetUInt8(Ord(E.Error)); if FExecutingSetBlock then B.SetUInt32(FLastSetBlock);
  finally E.Free; end;
 end else begin
  B.SetUInt8($C7); B.SetUInt8(1); B.SetUInt8(Invoke);
  E:=ReadDescriptor(data,False);
  try
   if data.GetUInt8<>0 then begin Info:=TGXDataInfo.Create;
    try E.Parameters:=TGXCommon.GetData(data,Info); if not Info.Complete then raise Exception.Create('Incomplete ACTION'); finally Info.Free; end;
   end;
   Encoded:=nil;
   if ((Ord(FSettings.Connected) and 2)=0) and not((E.Target is TGXDLMSAssociationLogicalName) and (E.Index=1)) then E.Error:=TErrorCode.ecReadWriteDenied
   else if E.Target=nil then E.Error:=TErrorCode.ecUndefinedObject
   else if (E.Index<1) or (E.Index>E.Target.GetMethodCount) or (Ord(GetMethodAccess(E))=0) or not ProtectItem(E,True,cipheredCommand,SignResponse) then E.Error:=TErrorCode.ecReadWriteDenied
   else begin
    Events:=TArray<TValueEventArgs>.Create(E); PreAction(Events);
    if (E.Error=TErrorCode.ecOk) and not E.Handled then Encoded:=E.Target.Invoke(E);
    PostAction(Events);
   end;
   if (E.Target is TGXDLMSAssociationLogicalName) and (E.Index=1) and
      (TGXDLMSAssociationLogicalName(E.Target).AssociationStatus=TAssociationStatus.Associated) then begin
     FSettings.IsAuthenticationRequired:=False;
     FSettings.Connected:=TConnectionState(Ord(FSettings.Connected) or Ord(TConnectionState.csDlms));
   end;
   B.SetUInt8(Ord(E.Error));
   if Length(Encoded)>0 then begin B.SetUInt8(1); B.SetUInt8(0); B.SetArray(Encoded); end else B.SetUInt8(0);
  finally E.Free; end;
 end;
 reply.SetArray(WrapService(B.ToArray,cipheredCommand,SignResponse));
 except on Ex: Exception do begin
  B.Clear;
  case cmd of
  TCommand.GetRequest: B.SetArray(TBytes.Create($C4,1,Invoke,1,3));
  TCommand.SetRequest: B.SetArray(TBytes.Create($C5,1,Invoke,3));
  TCommand.MethodRequest: B.SetArray(TBytes.Create($C7,1,Invoke,3,0));
  end;
  reply.SetArray(WrapService(B.ToArray,cipheredCommand,SignResponse));
 end; end;
 finally B.Free; end;
end;

function TGXMeter.Process(const Data: TBytes): TBytes;
var N,I,Expected,Pos,ServerAddress,ClientAddress,AddressLength,ControlIndex,PayloadLength: Integer;
    Packet,Part: TBytes; Control: Byte; Valid: Boolean; Crc: UInt16;
begin
 Result:=nil;
 if (FSettings.InterfaceType=TInterfaceType.HDLC) and (Length(FTransportInput)>0) and
    (GetTickCount64-FLastByteTick>500) then FTransportInput:=nil;
 FLastByteTick:=GetTickCount64;
 if Length(FTransportInput)+Length(Data)>1048576 then begin FTransportInput:=nil; Exit; end;
 FTransportInput:=FTransportInput+Data;
 while Length(FTransportInput)>0 do begin
  if FSettings.InterfaceType=TInterfaceType.WRAPPER then begin
   if Length(FTransportInput)<8 then Exit;
   if (FTransportInput[0]<>0) or (FTransportInput[1]<>1) then begin FTransportInput:=nil; Exit; end;
   N:=(Integer(FTransportInput[6]) shl 8) or FTransportInput[7]; Expected:=N+8;
   if Length(FTransportInput)<Expected then Exit;
   Packet:=Copy(FTransportInput,0,Expected); FTransportInput:=Copy(FTransportInput,Expected,Length(FTransportInput)-Expected);
   Result:=Result+ProcessFrame(Packet); Continue;
  end;
  if FTransportInput[0]<>$7E then begin FTransportInput:=Copy(FTransportInput,1,Length(FTransportInput)-1); Continue; end;
  if Length(FTransportInput)<3 then Exit;
  if FTransportInput[1]=$7E then begin FTransportInput:=Copy(FTransportInput,1,Length(FTransportInput)-1); Continue; end;
  if (FTransportInput[1] and $F0)<>$A0 then begin FTransportInput:=nil; Exit; end;
  Expected:=((FTransportInput[1] and 7) shl 8)+FTransportInput[2]+2;
  if (Expected<9) or (Expected>2049) then begin FTransportInput:=nil; Exit; end;
  if Length(FTransportInput)<Expected then begin
   Exit;
  end;
  if FTransportInput[Expected-1]<>$7E then begin FTransportInput:=nil; Exit; end;
  Packet:=Copy(FTransportInput,0,Expected); FTransportInput:=Copy(FTransportInput,Expected,Length(FTransportInput)-Expected);
  Pos:=3; ServerAddress:=0; AddressLength:=0;
  repeat
   if Pos>=Expected-4 then Break;
   ServerAddress:=(ServerAddress shl 7) or (Packet[Pos] shr 1); Inc(AddressLength); Inc(Pos);
  until (Packet[Pos-1] and 1)<>0;
  if not(AddressLength in [1,2,4]) or (ServerAddress<>1) or (Pos>=Expected-4) then Continue;
  // IEC 62056 HDLC client addresses are exactly one octet.
  if (Packet[Pos] and 1)=0 then Continue;
  ClientAddress:=Packet[Pos] shr 1; Inc(Pos); ControlIndex:=Pos;
  if not FRoles.ContainsKey(ClientAddress) or (Pos+3>=Expected) then Continue;
  Control:=Packet[Pos]; Inc(Pos);
  Crc:=TGXFCS16.CountFCS16(Packet,1,Expected-4);
  if Crc<>UInt16((UInt16(Packet[Expected-3]) shl 8) or Packet[Expected-2]) then Continue;
  PayloadLength:=Expected-Pos-3;
  if PayloadLength>0 then begin
   if PayloadLength<3 then Continue;
   Crc:=TGXFCS16.CountFCS16(Packet,1,Pos-1);
   if Crc<>UInt16((UInt16(Packet[Pos]) shl 8) or Packet[Pos+1]) then Continue;
   Dec(PayloadLength,2);
  end;
  if (Control<>$93) and (FDataReceived<>0) and (Hdlc<>nil) and (Hdlc.InactivityTimeout<>0) and
     (MilliSecondsBetween(Now,FDataReceived)>=Integer(Hdlc.InactivityTimeout)*1000) then Reset(False);
  FSettings.ServerAddress:=ServerAddress; FSettings.ClientAddress:=ClientAddress;
  if ((Ord(FSettings.Connected) and 1)=0) and (Control<>$93) then begin
   Result:=Result+TGXDLMS.GetHdlcFrame(FSettings,$1F,nil); Continue;
  end;
  if (Control and 1)=0 then begin
   if PayloadLength>FSettings.Hdlc.MaxInfoRX then begin
    Result:=Result+TGXDLMS.GetHdlcFrame(FSettings,$97,nil); Continue;
   end;
   if ((Control shr 1) and 7)<>FSettings.ServerReceiveSequence then begin
    Result:=Result+TGXDLMS.GetHdlcFrame(FSettings,FSettings.ReceiverReady,nil); Continue;
   end;
  end;
  if ((Control and 3)<>3) and (((Control shr 5) and 7)<>FSettings.ServerSendSequence) then begin
   Result:=Result+TGXDLMS.GetHdlcFrame(FSettings,$97,nil); Continue;
  end;
  FDataReceived:=Now;
  Result:=Result+ProcessFrame(Packet);
  FDataReceived:=Now;
 end;
end;
function TGXMeter.ProcessFrame(const Data: TBytes): TBytes;
var R: TGXServerReply; O: TGXDLMSObject; S: TGXDLMSSecuritySetup; Store: TFileStream; Counters: array[0..2] of UInt32;
begin
 if (ServerCounter>=High(UInt32)-100) or (ClientCounter>=High(UInt32)-100) then raise Exception.Create('Invocation counters exhausted; provision fresh keys and counter state');
 if FRoles.ContainsKey(FClient) then begin
  S:=TGXDLMSSecuritySetup(Items.FindByLN(TObjectType.otSecuritySetup,FRoles[FClient].SecuritySetupReference));
  if S<>nil then begin FSettings.Cipher.BlockCipherKey:=S.Guek; FSettings.Cipher.AuthenticationKey:=S.Gak; end;
 end;
 FReceiveFloor:=ClientCounter;
 FSettings.Cipher.InvocationCounter:=ServerCounter; FSettings.ExpectedInvocationCounter:=ClientCounter;
 O:=Items.FindByLN(TObjectType.otData,'0.0.43.1.0.255');
 if O<>nil then TGXDLMSData(O).Value:=TValue.From<UInt32>(ClientCounter);
 R:=TGXServerReply.Create(Data);
 try HandleRequest(R); Result:=R.Reply;
 if GetEnvironmentVariable('GURUX_TRACE')='1' then begin
  WriteLn('RX ',TGXCommon.ToHexString(Data,False,0,Length(Data)));
  WriteLn('TX ',TGXCommon.ToHexString(Result,False,0,Length(Result))); Flush(Output);
 end;
 finally
 ServerCounter:=Max(ServerCounter,FSettings.Cipher.InvocationCounter);
 ClientCounter:=Max(ClientCounter,FSettings.ExpectedInvocationCounter); R.Free;
 Counters[0]:=$47585059; Counters[1]:=ServerCounter; Counters[2]:=ClientCounter;
 AtomicWrite('meter-pascal-counters.bin',TBytes.Create(Byte(Counters[0]),Byte(Counters[0] shr 8),Byte(Counters[0] shr 16),Byte(Counters[0] shr 24),Byte(ServerCounter),Byte(ServerCounter shr 8),Byte(ServerCounter shr 16),Byte(ServerCounter shr 24),Byte(ClientCounter),Byte(ClientCounter shr 8),Byte(ClientCounter shr 16),Byte(ClientCounter shr 24)));
 end;
end;
procedure TGXMeter.PreRead(args: TArray<TValueEventArgs>);
var E: TValueEventArgs; C: TGXDLMSClock; Tick: UInt64;
begin
 for E in args do begin
  if (E.Target is TGXDLMSAssociationLogicalName) and (E.Index=2) then begin
   E.Value:=TValue.From<TBytes>(AssociationView); E.Handled:=True; E.ByteArray:=True;
  end;
  if (E.Target is TGXDLMSClock) and (E.Index=2) then begin
   C:=TGXDLMSClock(E.Target); Tick:=GetTickCount64;
   C.Time.Time:=C.Time.Time+(Tick-ClockTicks[C.LogicalName])/86400000;
   ClockTicks[C.LogicalName]:=Tick;
  end;
 end;
end;

procedure TGXMeter.SaveSettings;
var Saved: TStringList; Line: string; E: TValueEventArgs;
    O: TGXDLMSObject; B: TGXByteBuffer; V: TValue; Encoded: TBytes; Index: Integer;
begin
 if not FPersist then Exit;
 Saved:=TStringList.Create; B:=TGXByteBuffer.Create;
 try
  for O in Items do begin
   if not ChangedObjects.ContainsKey(O.LogicalName) or (O is TGXDLMSAssociationLogicalName) or (O is TGXDLMSSecuritySetup) then Continue;
   for Index := 1 to O.GetAttributeCount do begin
   if not IsWritable(O.LogicalName, Index) then Continue;
   if (O is TGXDLMSProfileGeneric) and (Index in [2,7]) then Continue;
   E:=TValueEventArgs.Create(FSettings,O,Index,0,TValue.Empty);
   try
    B.Clear; PreRead(TArray<TValueEventArgs>.Create(E));
    if E.Handled then V:=E.Value else V:=O.GetValue(E);
    if E.ByteArray then B.SetArray(V.AsType<TBytes>) else TGXDLMS.AppendData(O,Index,B,V);
    Encoded:=B.ToArray; Line:=O.LogicalName+'|'+IntToStr(Index)+'|'+TGXCommon.ToHexString(Encoded,False,0,Length(Encoded));
    if Saved.IndexOf(Line)<0 then Saved.Add(Line);
   finally E.Free; end;
  end;
  end;
  Encoded:=TEncoding.UTF8.GetBytes(Saved.Text); AtomicWrite(FSettingsFile,Encoded);
 finally B.Free; Saved.Free; end;
end;
procedure TGXMeter.PostWrite(args: TArray<TValueEventArgs>);
var E: TValueEventArgs;
begin
 for E in args do if E.Error=TErrorCode.ecOk then begin
  ChangedObjects.AddOrSetValue(E.Target.LogicalName,True);
  if E.Target is TGXDLMSClock then ClockTicks[E.Target.LogicalName]:=GetTickCount64;
 end;
 SaveSettings;
end;
procedure TGXMeter.Connected(connectionInfo: TGXDLMSConnectionEventArgs); begin end;
procedure TGXMeter.InvalidConnection(connectionInfo: TGXDLMSConnectionEventArgs); begin end;
procedure TGXMeter.Disconnected(connectionInfo: TGXDLMSConnectionEventArgs); begin end;
procedure TGXMeter.PreWrite(args: TArray<TValueEventArgs>); begin end;
procedure TGXMeter.PreAction(args: TArray<TValueEventArgs>);
var E,ReadEvent: TValueEventArgs; Proof: TBytes; Counter: UInt32; Profile: TGXDLMSProfileGeneric; Capture: TGXDLMSCaptureObject; Cells: TGXValueArray; I: Integer;
begin
 for E in args do begin
 if E.Target is TGXDLMSProfileGeneric then begin
  Profile:=TGXDLMSProfileGeneric(E.Target);
  if E.Index=1 then begin Profile.Reset; E.Handled:=True; end
  else if E.Index=2 then begin
   SetLength(Cells,Profile.CaptureObjects.Count); I:=0;
   for Capture in Profile.CaptureObjects do begin
    ReadEvent:=TValueEventArgs.Create(FSettings,Capture.Target,Capture.AttributeIndex,0,TValue.Empty);
    try Proof:=ReadAttribute(ReadEvent); if ReadEvent.Error<>TErrorCode.ecOk then raise Exception.Create('Capture denied'); Cells[I]:=TGXCosemValue.Decode(Proof);
    finally ReadEvent.Free; end; Inc(I);
   end;
   Profile.AddRow(TGXCosemValue.Typed(TDataType.dtStructure,TValue.From<TGXValueArray>(Cells)));
   E.Handled:=True;
  end;
 end;
 if (E.Target is TGXDLMSAssociationLogicalName) and (E.Index=1) and
   (FSettings.Authentication=TAuthentication.atHighGMAC) then begin
  Proof:=E.Parameters.AsType<TBytes>;
  if (Length(Proof)<>17) or (Proof[0]<>($10 or Ord(FConfiguredSuite))) then E.Error:=TErrorCode.ecReadWriteDenied
  else begin
   Counter:=(UInt32(Proof[1]) shl 24) or (UInt32(Proof[2]) shl 16) or (UInt32(Proof[3]) shl 8) or Proof[4];
   if Counter<FReceiveFloor then E.Error:=TErrorCode.ecReadWriteDenied;
  end;
 end;
end;
end;
procedure TGXMeter.PostRead(args: TArray<TValueEventArgs>); begin end;
procedure TGXMeter.PostAction(args: TArray<TValueEventArgs>);
var E: TValueEventArgs; Proof: TBytes; Counter: UInt32;
begin
 for E in args do if (E.Error=TErrorCode.ecOk) and (E.Target is TGXDLMSAssociationLogicalName) and
   (E.Index=1) and (FSettings.Authentication=TAuthentication.atHighGMAC) and
   (TGXDLMSAssociationLogicalName(E.Target).AssociationStatus=TAssociationStatus.Associated) then begin
  Proof:=E.Parameters.AsType<TBytes>; Counter:=(UInt32(Proof[1]) shl 24) or (UInt32(Proof[2]) shl 16) or (UInt32(Proof[3]) shl 8) or Proof[4];
  FSettings.ExpectedInvocationCounter:=Max(FSettings.ExpectedInvocationCounter,Counter+1);
 end;
end;
initialization
 Shared:=TDictionary<string,TGXDLMSObject>.Create;
 ClockTicks:=TDictionary<string,UInt64>.Create;
 ChangedObjects:=TDictionary<string,Boolean>.Create;
end.



