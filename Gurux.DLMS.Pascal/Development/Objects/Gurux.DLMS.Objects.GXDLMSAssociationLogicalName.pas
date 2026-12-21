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

unit Gurux.DLMS.Objects.GXDLMSAssociationLogicalName;

interface

uses GXCommon,
  Classes,
  SysUtils,
  Rtti,
  Generics.Collections,
  Gurux.DLMS.ObjectType,
  Gurux.DLMS.DataType,
  Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.AssociationStatus,
  Gurux.DLMS.GXAttributeCollection,
  Gurux.DLMS.AccessMode,
  Gurux.DLMS.MethodAccessMode,
  Gurux.DLMS.Enums.AccessMode3,
  Gurux.DLMS.Enums.MethodAccessMode3,
  Gurux.DLMS.GXAuthenticationMechanismName,
  Gurux.DLMS.GXApplicationContextName,
  Gurux.DLMS.TGXxDLMSContextType,
  GXByteBuffer,
  Gurux.DLMS.IGXDLMSClient,
  Gurux.DLMS.Authentication,
  Gurux.DLMS.GXBitString,
  Gurux.DLMS.Conformance,
  Gurux.DLMS.Compatibility;

type
TGXDLMSAssociationLogicalName = class(TGXDLMSObject)
  FAccessRights: TDictionary<TGXDLMSObject, TArray<Integer>>;
  FMethodAccessRights: TDictionary<TGXDLMSObject, TArray<Integer>>;

  FObjectList: TGXDLMSObjectCollection;
  FSecuritySetupReference : string;
  FAssociationStatus : TAssociationStatus;
  FSecret : TBytes;
  FXDLMSContextInfo : TGXxDLMSContextType;
  FAuthenticationMechanismName : TGXAuthenticationMechanismName;
  FApplicationContextName : TGXApplicationContextName;
  FClientSAP : byte;
  FServerSAP : Word;
  FUserList : TStringList;
  FCurrentUser: string;

  destructor Destroy; override;

  private
  function ReplyToHlsAuthentication(e: TValueEventArgs): TBytes;

  function GetObjects() : TBytes;
  procedure GetAccessRights(item : TGXDLMSObject; data : TGXByteBuffer);


  public
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  property ObjectList: TGXDLMSObjectCollection read FObjectList;

  // Updates secret.
  function UpdateSecret(client: IGXDLMSClient) : TArray<TBytes>;

  property ClientSAP: byte read FClientSAP write FClientSAP;

  property ServerSAP: Word read FServerSAP write FServerSAP;

  property ApplicationContextName: TGXApplicationContextName read FApplicationContextName;

  property XDLMSContextInfo: TGXxDLMSContextType read FXDLMSContextInfo;

  property AuthenticationMechanismName: TGXAuthenticationMechanismName read FAuthenticationMechanismName;

  property Secret: TBytes read FSecret write FSecret;

  property AssociationStatus: TAssociationStatus read FAssociationStatus write FAssociationStatus;

  property SecuritySetupReference: string read FSecuritySetupReference write FSecuritySetupReference;

  property UserList: TStringList read FUserList write FUserList;
  property CurrentUser: string read FCurrentUser write FCurrentUser;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;

  // Returns default attribute access mode for the selected object.
  // target: target object.
  // attributeIndex: Attribute index.
  // Returns Default access mode.
  class function GetAttributeAccess(target: TGXDLMSObject; attributeIndex: Integer): Integer;

  //Returns access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  //<returns>Access mode.
  function GetAccess(target: TGXDLMSObject; index: Integer): TAccessMode;overload;

  // Sets access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  // access: Access mode.
  procedure SetAccess(target: TGXDLMSObject; index: Integer; access: TAccessMode);overload;

  // Sets access mode for given object.
  // target: COSEM object.
  // access: Access modes.
  procedure SetAccess(target: TGXDLMSObject; access: TArray<TAccessMode>);overload;

  // Returns method access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  //<returns>Method access mode.
  function GetMethodAccess(target: TGXDLMSObject; index: Integer): TMethodAccessMode;overload;

  //Sets method access mode for given object.
  // target: COSEM object.
  // index:  Attribute index.
  // access: Method access mode.
  procedure SetMethodAccess(target: TGXDLMSObject; index: Integer; access: TMethodAccessMode);overload;

  // Sets method access mode for given object.
  // target: COSEM object.
  // access: Method access modes.
  procedure SetMethodAccess(target: TGXDLMSObject; access: TArray<TMethodAccessMode>);overload;

  //Returns access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  //<returns>Access mode.
  function GetAccess3(target: TGXDLMSObject; index: Integer): TAccessMode3;overload;

  //Sets access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  // access: Access mode.
  procedure SetAccess3(target: TGXDLMSObject; index: Integer; access: TAccessMode3);overload;

  //Sets access mode for given object.
  // target: COSEM object.
  // access: Access modes.
  procedure SetAccess3(target: TGXDLMSObject; access: TArray<TAccessMode3>);overload;

  // Returns method access mode for given object.
  // target: COSEM object.
  // index: Attribute index.
  //<returns>Method access mode.
  function GetMethodAccess3(target: TGXDLMSObject; index: Integer): TMethodAccessMode3;overload;

  // Sets method access mode for given object.
  // target: COSEM object.
  // index:  Attribute index.
  // access: Method access mode.
  procedure SetMethodAccess3(target: TGXDLMSObject; index: Integer; access: TMethodAccessMode3);overload;

  // Sets method access mode for given object.
  // target: COSEM object.
  // access: Method access modes.
  procedure SetMethodAccess3(target: TGXDLMSObject; access: TArray<TMethodAccessMode3>);overload;
end;

implementation

uses GXObjectFactory,
Gurux.DLMS.Enums.ApplicationContextName,
Gurux.DLMS.GXSecure,
Gurux.DLMS.ErrorCode;

type
  // Named specialization for Delphi/FPC constructor compatibility.
  TGXAssociationLogicalNameCollection1 = TDictionary<TGXDLMSObject, TArray<Integer>>;


constructor TGXDLMSAssociationLogicalName.Create;
begin
  Create('0.0.40.0.0.255', 0);
end;

constructor TGXDLMSAssociationLogicalName.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSAssociationLogicalName.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otAssociationLogicalName, ln, sn);
  FAccessRights := TGXAssociationLogicalNameCollection1.Create;
  FMethodAccessRights := TGXAssociationLogicalNameCollection1.Create;
  FObjectList := TGXDLMSObjectCollection.Create(False);
  FApplicationContextName := TGXApplicationContextName.Create();
  FXDLMSContextInfo := TGXxDLMSContextType.Create();
  FAuthenticationMechanismName := TGXAuthenticationMechanismName.Create();
  FUserList :=  TStringList.Create();
  FVersion := 3;
end;

destructor TGXDLMSAssociationLogicalName.Destroy;
begin
  FreeAndNil(FAccessRights);
  FreeAndNil(FMethodAccessRights);

  FreeAndNil(FXDLMSContextInfo);
  FreeAndNil(FObjectList);
  FreeAndNil(FApplicationContextName);
  FreeAndNil(FAuthenticationMechanismName);
  FreeAndNil(FUserList);
  inherited;
end;

// Updates secret.
function TGXDLMSAssociationLogicalName.UpdateSecret(client: IGXDLMSClient) : TArray<TBytes>;
begin
  if FAuthenticationMechanismName.MechanismId = TAuthentication.atNone Then
    raise EArgumentException.Create('Invalid authentication level in MechanismId.');
  if FAuthenticationMechanismName.MechanismId = TAuthentication.atHighGMAC Then
    raise EArgumentException.Create('HighGMAC secret is updated using Security setup.');

  if FAuthenticationMechanismName.MechanismId = TAuthentication.atLow Then
    Result := client.Write(Self, 7)
  else
    //Action is used to update High authentication password.
    Result := client.Method(Self, 2, TValue.From<TBytes>(FSecret), TDataType.dtArray);
end;

function TGXDLMSAssociationLogicalName.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FObjectList,
          IntToStr(FClientSAP) + '/' + IntToStr(FServerSAP),
          FApplicationContextName, FXDLMSContextInfo, FAuthenticationMechanismName, TValue.From<TBytes>(FSecret),
            Integer(FAssociationStatus), FSecuritySetupReference, FUserList, FCurrentUser);
end;

function TGXDLMSAssociationLogicalName.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);

    //ObjectList is static and read only once.
    if All or Not IsRead(2) Then
      items.Add(2);

    //associated_partners_id is static and read only once.
    if All or Not IsRead(3) Then
      items.Add(3);

    //Application Context Name is static and read only once.
    if All or Not IsRead(4) Then
      items.Add(4);

    //xDLMS Context Info
    if All or Not IsRead(5) Then
      items.Add(5);

    // Authentication Mechanism Name
    if All or Not IsRead(6) Then
      items.Add(6);

    // Secret
    if All or Not IsRead(7) Then
      items.Add(7);

    // Association Status
    if All or Not IsRead(8) Then
      items.Add(8);

    //Security Setup Reference is from version 1.
    if (Version > 0) and (All or Not IsRead(9)) Then
      items.Add(9);
    //User list and current user are in version 2.
    if Version > 1 Then
    begin
        if All or Not IsRead(10) Then
          items.Add(10);
        if All or Not IsRead(11) Then
          items.Add(11);
    end;
  Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSAssociationLogicalName.GetAttributeCount: Integer;
begin
  if FVersion > 1 Then
    Result := 11
  //Security Setup Reference is from version 1.
  else if FVersion > 0 Then
    Result := 9
  else
    Result := 8;
end;

function TGXDLMSAssociationLogicalName.GetMethodCount: Integer;
begin
  if FVersion > 1 Then
    Result := 6
  else
    Result := 4;
end;

// Returns Association View.
function TGXDLMSAssociationLogicalName.GetObjects() : TBytes;
var
  stream : TGXByteBuffer;
  cnt : Integer;
  it : TGXDLMSObject;
begin
  stream := TGXByteBuffer.Create;
  try
    stream.SetUInt8(Integer(TDataType.dtArray));
    //Add count
    cnt := FObjectList.Count;
    TGXCommon.SetObjectCount(cnt, stream);
    for it in FObjectList do
    begin
      stream.SetUInt8(Integer(TDataType.dtStructure));
      stream.SetUInt8(4); //Count
      TGXCommon.SetData(stream, TDataType.dtUInt16, Integer(it.ObjectType)); //ClassID
      TGXCommon.SetData(stream, TDataType.dtUInt8, it.Version); //Version
      TGXCommon.SetData(stream, TDataType.dtOctetString, TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(it.LogicalName))); //LN
      GetAccessRights(it, stream); //Access rights.
    end;
    Result := stream.ToArray();
  finally
    stream.Free;
  end;
end;

procedure TGXDLMSAssociationLogicalName.GetAccessRights(item : TGXDLMSObject; data : TGXByteBuffer);
var
  attributes : TGXAttributeCollection;
  pos, cnt : Integer;
  att : TGXDLMSAttributeSettings;
begin
  data.SetUInt8(Integer(TDataType.dtStructure));
  data.SetUInt8(2);
  data.SetUInt8(Integer(TDataType.dtArray));
  attributes := item.FAttributes;
  cnt := item.GetAttributeCount();
  TGXCommon.SetObjectCount(cnt,data);
  for pos := 0 to cnt - 1 do
  begin
      att := attributes.Find(pos + 1);
      data.SetUInt8(Integer(TDataType.dtStructure)); //attribute_access_item
      data.SetUInt8(3);
      TGXCommon.SetData(data, TDataType.dtInt8, pos + 1);
      //If attribute is not set Result := read only.
      if att = Nil Then
        TGXCommon.SetData(data, TDataType.dtEnum, Integer(TAccessMode.Read))
      else
        TGXCommon.SetData(data, TDataType.dtEnum, Integer(att.Access));

      TGXCommon.SetData(data, TDataType.dtNone, Nil);
  end;
  data.SetUInt8(Integer(TDataType.dtArray));
  attributes := item.FMethodAttributes;
  cnt := item.GetMethodCount();
  TGXCommon.SetObjectCount(cnt,data);
  for pos := 0 to cnt - 1 do
  begin
    att := attributes.Find(pos + 1);
    data.SetUInt8(Integer(TDataType.dtStructure)); //attribute_access_item
    data.SetUInt8(2);
    TGXCommon.SetData(data, TDataType.dtInt8, pos + 1);
    //If method attribute is not set Result := no access.
    if att = Nil Then
      TGXCommon.SetData(data, TDataType.dtEnum, Integer(TMethodAccessMode.NoAccess))
    else
      TGXCommon.SetData(data, TDataType.dtEnum, Integer(att.MethodAccess));
  end;
end;

function TGXDLMSAssociationLogicalName.GetDataType(index: Integer): TDataType;
begin
  case index of
  1: Result := TDataType.dtOctetString;
  2: Result := TDataType.dtArray;
  3: Result := TDataType.dtStructure;
  4: Result := TDataType.dtStructure;
  5: Result := TDataType.dtStructure;
  6: Result := TDataType.dtStructure;
  7: Result := TDataType.dtOctetString;
  8: Result := TDataType.dtEnum;
  9: Result := TDataType.dtOctetString;
  10: Result := TDataType.dtArray;
  11: Result := TDataType.dtStructure;
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

/// Returns User list.
function GetUserList(AUserList: TStringList; e: TValueEventArgs): TBytes;
var
  it: string;
  data: TGXByteBuffer;
  tmp: TStrings;
begin
  data:= TGXByteBuffer.Create();
  try
  data.SetUInt8(1); TGXCommon.SetObjectCount(AUserList.Count,data);
  tmp := TStringList.Create;
  try
    for it in AUserList do
    begin
      ExtractStrings(['='], [], PChar(it), tmp);
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(2); //Count
      TGXCommon.SetData(data, TDataType.dtUInt8, tmp[0]); //Id
      TGXCommon.SetData(data, TDataType.dtString, tmp[1]); //Name
      tmp.Clear();
    end;
    Result := data.ToArray();
  finally
    FreeAndNil(tmp);
  end;
  finally
    FreeAndNil(data);
  end;
end;

function TGXDLMSAssociationLogicalName.GetValue(e: TValueEventArgs): TValue;
var
  data: TGXByteBuffer;
  list: TStrings;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    e.ByteArray := True;
    Result := TValue.From<TBytes>(GetObjects());
  end
  else if e.Index = 3 Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      //Add count
      data.SetUInt8(2);
      data.SetUInt8(Integer(TDataType.dtInt8));
      data.SetUInt8(FClientSAP);
      data.SetUInt8(Integer(TDataType.dtUInt16));
      data.SetUInt16(FServerSAP);
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else if (e.Index = 4) Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      //Add count
      data.SetUInt8(7);
      TGXCommon.SetData(data, TDataType.dtUInt8, ApplicationContextName.JointIsoCtt);
      TGXCommon.SetData(data, TDataType.dtUInt8, ApplicationContextName.Country);
      TGXCommon.SetData(data, TDataType.dtUInt16, ApplicationContextName.CountryName);
      TGXCommon.SetData(data, TDataType.dtUInt8, ApplicationContextName.IdentifiedOrganization);
      TGXCommon.SetData(data, TDataType.dtUInt8, ApplicationContextName.DlmsUA);
      TGXCommon.SetData(data, TDataType.dtUInt8, ApplicationContextName.ApplicationContext);
      TGXCommon.SetData(data, TDataType.dtUInt8, Integer(ApplicationContextName.ContextId));
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else if (e.Index = 5) Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(6);
      TGXCommon.SetData(data, TDataType.dtBitString, TGXBitString.ToBitString(Integer(XDLMSContextInfo.Conformance), 24));
      TGXCommon.SetData(data, TDataType.dtUInt16, XDLMSContextInfo.MaxReceivePduSize);
      TGXCommon.SetData(data, TDataType.dtUInt16, XDLMSContextInfo.MaxSendPduSize);
      TGXCommon.SetData(data, TDataType.dtUInt8, XDLMSContextInfo.DlmsVersionNumber);
      TGXCommon.SetData(data, TDataType.dtInt8, XDLMSContextInfo.QualityOfService);
      TGXCommon.SetData(data, TDataType.dtOctetString, TValue.From<TBytes>(XDLMSContextInfo.CypheringInfo));
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else if (e.Index = 6) Then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      //Add count
      data.SetUInt8(7);
      TGXCommon.SetData(data, TDataType.dtUInt8, FAuthenticationMechanismName.JointIsoCtt);
      TGXCommon.SetData(data, TDataType.dtUInt8, FAuthenticationMechanismName.Country);
      TGXCommon.SetData(data, TDataType.dtUInt16, FAuthenticationMechanismName.CountryName);
      TGXCommon.SetData(data, TDataType.dtUInt8, FAuthenticationMechanismName.IdentifiedOrganization);
      TGXCommon.SetData(data, TDataType.dtUInt8, FAuthenticationMechanismName.DlmsUA);
      TGXCommon.SetData(data, TDataType.dtUInt8, FAuthenticationMechanismName.AuthenticationMechanismName);
      TGXCommon.SetData(data, TDataType.dtUInt8, Integer(FAuthenticationMechanismName.MechanismId));
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(data);
    end;
  end
  else if e.Index = 7 Then
  begin
    Result := TValue.From<TBytes>(Secret);
  end
  else if e.Index = 8 Then
  begin
    Result := Integer(AssociationStatus);
  end
  else if e.Index = 9 Then
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FSecuritySetupReference))
  else if e.Index = 10 Then
    Result := TValue.From<TBytes>(GetUserList(FUserList, e))
  else if e.Index = 11 Then
  begin
    list:= Nil;
    data:= TGXByteBuffer.Create;
    try
      if FCurrentUser = '' then
      begin
        data.SetUInt8(Integer(TDataType.dtStructure));
        //Add structure size.
        data.SetUInt8(2);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtString, '');
      end
      else
      begin
        data.SetUInt8(Integer(TDataType.dtStructure));
        ExtractStrings(['='], [], PChar(FCurrentUser), List);
        //Add structure size.
        data.SetUInt8(2);
        if List = Nil then
        begin
          TGXCommon.SetData(data, TDataType.dtUInt8, 0);
          TGXCommon.SetData(data, TDataType.dtString, '');
        end
        else
        begin
          TGXCommon.SetData(data, TDataType.dtUInt8, List[0]);
          TGXCommon.SetData(data, TDataType.dtString, List[1]);
        end;
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      FreeAndNil(list);
      FreeAndNil(data);
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure UpdateAccessRights(obj : TGXDLMSObject; buff : TArray<TValue>);
var
  it, tmp : TValue;
  mode, id : Integer;
begin
  for it in buff[0].AsType<TGXValueArray>() do
  begin
    id := it.GetArrayElement(0).AsType<TValue>().AsInteger;
    mode := it.GetArrayElement(1).AsType<TValue>().AsInteger;
    obj.SetAccess(id, TAccessMode(mode));
  end;
  if Length(buff) = 2 then
  begin
  for it in buff[1].AsType<TGXValueArray>() do
  begin
    id := it.GetArrayElement(0).AsType<TValue>().AsInteger;
    tmp := it.GetArrayElement(1).AsType<TValue>();
    //If version is 0.
    if (tmp.IsType<Boolean>()) then
    begin
       if tmp.AsBoolean then
        mode := 1
       else
        mode := 0
    end
    else //If version is 1.
      mode := tmp.AsInteger;

    obj.SetMethodAccess(id, TMethodAccessMode(mode));
  end;
  end;
end;

procedure TGXDLMSAssociationLogicalName.SetValue(e: TValueEventArgs);
var
  item, tmp : TValue;
  tp : TObjectType;
  ln : string;
  obj : TGXDLMSObject;
  arr: TArray<TValue>;
begin
  if (e.Index = 1) then
  begin
   FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FObjectList.Clear();
    if Not e.Value.IsEmpty Then
    begin
      for item in e.Value.AsType<TGXValueArray>() do
      begin
        tp := TObjectType(item.GetArrayElement(0).AsType<TValue>().AsInteger);
        version := item.GetArrayElement(1).AsType<TValue>().AsInteger;
        ln := TGXDLMSObject.toLogicalName(item.GetArrayElement(2).AsType<TValue>().AsType<TBytes>());
        obj := e.Settings.Objects.FindByLN(tp, ln);
        if obj <> Nil Then
        begin
          tmp := item.GetArrayElement(3).AsType<TValue>();
          UpdateAccessRights(obj, tmp.AsType<TGXValueArray>());
          ObjectList.Add(obj);
          obj.Version := version;
        end;
      end
    end;
  end
  else if e.Index = 3 Then
  begin
    FClientSAP := e.Value.GetArrayElement(0).AsType<TValue>().AsInteger;
    FServerSAP := e.Value.GetArrayElement(1).AsType<TValue>().AsInteger;
  end
  else if e.Index = 4 Then
  begin
    FApplicationContextName.JointIsoCtt := e.Value.GetArrayElement(0).AsType<TValue>().AsInteger;
    FApplicationContextName.Country := e.Value.GetArrayElement(1).AsType<TValue>().AsInteger;
    FApplicationContextName.CountryName := e.Value.GetArrayElement(2).AsType<TValue>().AsInteger;
    FApplicationContextName.IdentifiedOrganization := e.Value.GetArrayElement(3).AsType<TValue>().AsInteger;
    FApplicationContextName.DlmsUA := e.Value.GetArrayElement(4).AsType<TValue>().AsInteger;
    FApplicationContextName.ApplicationContext := e.Value.GetArrayElement(5).AsType<TValue>().AsInteger;
    FApplicationContextName.ContextId := TApplicationContextName(e.Value.GetArrayElement(6).AsType<TValue>().AsInteger);
  end
  else if e.Index = 5 Then
  begin
    FXDLMSContextInfo.Conformance := TConformance(e.Value.GetArrayElement(0).AsType<TValue>().AsType<TGXBitString>().AsInteger());
    FXDLMSContextInfo.MaxReceivePduSize := e.Value.GetArrayElement(1).AsType<TValue>().AsInteger;
    FXDLMSContextInfo.MaxSendPduSize := e.Value.GetArrayElement(2).AsType<TValue>().AsInteger;
    FXDLMSContextInfo.DlmsVersionNumber := e.Value.GetArrayElement(3).AsType<TValue>().AsInteger;
    FXDLMSContextInfo.QualityOfService := e.Value.GetArrayElement(4).AsType<TValue>().AsInteger;
    FXDLMSContextInfo.CypheringInfo := e.Value.GetArrayElement(5).AsType<TValue>().AsType<TBytes>();
  end
  else if e.Index = 6 Then
  begin
    FAuthenticationMechanismName.JointIsoCtt := e.Value.GetArrayElement(0).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.Country := e.Value.GetArrayElement(1).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.CountryName := e.Value.GetArrayElement(2).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.IdentifiedOrganization := e.Value.GetArrayElement(3).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.DlmsUA := e.Value.GetArrayElement(4).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.AuthenticationMechanismName := e.Value.GetArrayElement(5).AsType<TValue>().AsInteger;
    FAuthenticationMechanismName.MechanismId := TAuthentication(e.Value.GetArrayElement(6).AsType<TValue>().AsInteger);
  end
  else if e.Index = 7 Then
  begin
    FSecret := e.Value.AsType<TBytes>();
  end
  else if e.Index = 8 Then
  begin
    if e.Value.IsEmpty Then
      FAssociationStatus := TAssociationStatus.NonAssociated
    else
      FAssociationStatus := TAssociationStatus(e.Value.AsInteger);
  end
  else if e.Index = 9 Then
    FSecuritySetupReference := TGXCommon.ToLogicalName(e.Value)
  else if e.Index = 10 Then
  begin
    FUserList.Clear();
    if Not e.Value.IsEmpty Then
    begin
      for item in e.Value.AsType<TGXValueArray>() do
      begin
        arr := item.AsType<TGXValueArray>();
        FUserList.Add(IntToStr(arr[0].AsInteger()) + '=' + arr[1].ToString());
      end;
    end;
  end
  else if e.Index = 11 Then
  begin
    if Not e.Value.IsEmpty Then
    begin
      arr := e.Value.AsType<TGXValueArray>();
      FCurrentUser := IntToStr(arr[0].AsInteger()) + '=' + arr[1].ToString();
    end
    else
      FCurrentUser := '';
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSAssociationLogicalName.ReplyToHlsAuthentication(e: TValueEventArgs): TBytes;
var
  ic: UInt32;
  secret: TBytes;
  equals: Boolean;
  clientChallenge: TBytes;
  serverChallenge: TBytes;
  bb: TGXByteBuffer;
begin
    ic := 0;
    equals := False;
    clientChallenge := e.Parameters.AsType<TBytes>();
    if e.FSettings.Authentication = TAuthentication.atHighGMAC Then
    begin
        secret := e.FSettings.SourceSystemTitle;
        bb := TGXByteBuffer.Create(clientChallenge);
        try
          bb.GetUInt8();
          ic := bb.GetUInt32();
        finally
          FreeAndNil(bb);
        end;
    end
    else if e.FSettings.Authentication = TAuthentication.atHighSHA256 Then
    begin
        bb := TGXByteBuffer.Create();
        try
          bb.SetArray(FSecret);
          bb.SetArray(e.FSettings.SourceSystemTitle);
          bb.SetArray(e.FSettings.Cipher.SystemTitle);
          bb.SetArray(e.FSettings.StoCChallenge);
          bb.SetArray(e.FSettings.CtoSChallenge);
          secret := bb.ToArray();
        finally
          FreeAndNil(bb);
        end;
    end
    else
    begin
        secret := FSecret;
    end;
    if e.FSettings.Authentication <> TAuthentication.atHighECDSA Then
    begin
        serverChallenge := TGXSecure.Secure(e.FSettings, e.FSettings.Cipher, ic, e.FSettings.StoCChallenge, secret);
        equals := (serverChallenge <> Nil) and (clientChallenge <> Nil) and
        (Length(serverChallenge) = Length(clientChallenge)) and
        CompareMem(@serverChallenge[0], @clientChallenge[0], Length(serverChallenge));
    end;
    if equals Then
    begin
        if e.FSettings.Authentication = TAuthentication.atHighGMAC Then
        begin
            secret := e.FSettings.Cipher.SystemTitle;
            ic := e.FSettings.Cipher.InvocationCounter;
            e.FSettings.Cipher.InvocationCounter := e.FSettings.Cipher.InvocationCounter + 1;
        end
        else
        begin
            secret := FSecret;
        end;
        FAssociationStatus := TAssociationStatus.Associated;
        if (e.FSettings.Authentication = TAuthentication.atHighSHA256) or
            (e.FSettings.Authentication = TAuthentication.atHighECDSA) Then
        begin
            bb := TGXByteBuffer.Create();
            try
              if e.FSettings.Authentication = TAuthentication.atHighSHA256 Then
              begin
                  bb.SetArray(FSecret);
              end;
              bb.SetArray(e.FSettings.Cipher.SystemTitle);
              bb.SetArray(e.FSettings.SourceSystemTitle);
              bb.SetArray(e.FSettings.CtoSChallenge);
              bb.SetArray(e.FSettings.StoCChallenge);
              secret := bb.ToArray();
            finally
              FreeAndNil(bb);
            end;
        end;
        Result := TGXSecure.Secure(e.FSettings, e.FSettings.Cipher, ic, e.FSettings.CtoSChallenge, secret);
        bb:=TGXByteBuffer.Create;
        try TGXCommon.SetData(bb,TDataType.dtOctetString,TValue.From<TBytes>(Result)); Result:=bb.ToArray; finally bb.Free; end;
    end
    else //If the password does not match.
    begin
      FAssociationStatus := TAssociationStatus.NonAssociated;
      e.Error := TErrorCode.ecReadWriteDenied;
      Result := Nil;
    end;
end;

function TGXDLMSAssociationLogicalName.Invoke(e: TValueEventArgs): TBytes;
begin
  if e.FIndex = 1 then
    Result := ReplyToHlsAuthentication(e)
  else
    raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

class function TGXDLMSAssociationLogicalName.GetAttributeAccess(target: TGXDLMSObject; attributeIndex: Integer): Integer;
var
  att :TGXDLMSAttributeSettings;
begin
  if attributeIndex = 1 Then
  begin
    Result := Integer(TAccessMode.Read);
    Exit;
  end;
  att := target.FAttributes.Find(attributeIndex);
  if att <> Nil Then
  begin
    Result := Integer(att.Access);
    Exit;
  end;
  Result := Integer(TAccessMode.ReadWrite);
  case target.FObjectType of
    TObjectType.otAssociationLogicalName:
      // Association Status
      if attributeIndex = 8 Then
        Result := Integer(TAccessMode.Read);
  end;
end;


/// Returns access mode for given object.
// target: COSEM object.
// index: Attribute index.
/// <returns>Access mode.
function TGXDLMSAssociationLogicalName.GetAccess(target: TGXDLMSObject; index: Integer): TAccessMode;
var
  tmp: TArray<Integer>;
begin
  if (target = Self) or ((target is TGXDLMSAssociationLogicalName)
      and (target.LogicalName = '0.0.40.0.0.255')) Then
  begin
    Result := GetAccess(index);
    Exit;
  end;
  if Not FAccessRights.ContainsKey(target) Then
  begin
    Result := TAccessMode.ReadWrite;
    Exit;
  end;
  tmp := FAccessRights[target];
  if tmp = Nil Then
  begin
    Result := TAccessMode(GetAttributeAccess(target, index));
    Exit;
  end;
  Result := TAccessMode(tmp[index - 1]);
end;

// Sets access mode for given object.
// target: COSEM object.
// index: Attribute index.
// access: Access mode.
procedure TGXDLMSAssociationLogicalName.SetAccess(target: TGXDLMSObject; index: Integer; access: TAccessMode);
var
  list: TArray<Integer>;
begin
  if FAccessRights.ContainsKey(target) Then
  begin
    FAccessRights[target][index - 1] := Integer(access);
  end
  else
  begin
    list := nil;
    SetLength(list, target.GetAttributeCount());
    FillChar(list, Length(list)*Sizeof(Integer), 3);
    list[index - 1] := Integer(access);
    FAccessRights[target] := list;
  end;
end;

procedure TGXDLMSAssociationLogicalName.SetAccess(target: TGXDLMSObject; access: TArray<TAccessMode>);
var
  count : Integer;
  list: TArray<Integer>;
  pos: Integer;
begin
  count := target.GetAttributeCount();
  if count < Length(access) Then
    raise Exception.Create('Invalid access buffer.');

  list := nil;
  SetLength(list, target.GetAttributeCount());
  FillChar(list, Length(list)*Sizeof(Integer), 3);
  for pos := 0 to Length(access) - 1 do
      list[pos] := Integer(access[pos]);
  FAccessRights[target] := list;
end;

function TGXDLMSAssociationLogicalName.GetMethodAccess(target: TGXDLMSObject; index: Integer): TMethodAccessMode;
begin
  if Not FMethodAccessRights.ContainsKey(target) Then
  begin
    Result := TMethodAccessMode.Access;
    Exit;
  end;
  if (target = Self) or
      (target is TGXDLMSAssociationLogicalName) and (target.LogicalName = '0.0.40.0.0.255')
      or (FMethodAccessRights[target] = Nil) Then
  begin
    Result := GetMethodAccess(index);
    Exit;
  end;
  Result := TMethodAccessMode(FMethodAccessRights[target][index - 1]);
end;

procedure TGXDLMSAssociationLogicalName.SetMethodAccess(target: TGXDLMSObject; index: Integer; access: TMethodAccessMode);
var
  list: TArray<Integer>;
begin
  if FMethodAccessRights.ContainsKey(target) Then
  begin
      FMethodAccessRights[target][index - 1] := Integer(access);
  end
  else
  begin
    list := nil;
    SetLength(list, target.GetMethodCount());
    FillChar(list, Length(list)*Sizeof(Integer), 1);
    list[index - 1] := Integer(access);
    FMethodAccessRights[target] := list;
  end;
end;

procedure TGXDLMSAssociationLogicalName.SetMethodAccess(target: TGXDLMSObject; access: TArray<TMethodAccessMode>);
var
  count : Integer;
  list: TArray<Integer>;
  pos: Integer;
begin
  count := target.GetMethodCount();
  if count < Length(access) Then
        raise Exception.Create('Invalid access buffer.');

  list := nil;
  SetLength(list, count);
  FillChar(list, Length(list)*Sizeof(Integer), 1);
  for pos := 0 to Length(access) - 1 do
  begin
      list[pos] := Integer(access[pos]);
  end;
  FMethodAccessRights[target] := list;
end;

function TGXDLMSAssociationLogicalName.GetAccess3(target: TGXDLMSObject; index: Integer): TAccessMode3;
var
  tmp: TArray<Integer>;
begin
  if (target = Self) or ((target is TGXDLMSAssociationLogicalName)
      and (target.LogicalName = '0.0.40.0.0.255')) Then
  begin
    Result := TAccessMode3(GetAccess3(index));
    Exit;
  end;
  tmp := FAccessRights[target];
  if tmp = Nil Then
    Result := TAccessMode3(GetAttributeAccess(target, index))
  else
    Result := TAccessMode3(tmp[index - 1]);
end;

procedure TGXDLMSAssociationLogicalName.SetAccess3(target: TGXDLMSObject; index: Integer; access: TAccessMode3);
var
 list: TArray<Integer>;
begin
  if FAccessRights.ContainsKey(target) Then
  begin
      FAccessRights[target][index - 1] := Integer(access);
  end
  else
  begin
    list := nil;
    SetLength(list, target.GetAttributeCount());
    FillChar(list, Length(list)*Sizeof(Integer), 3);
    list[index - 1] := Integer(access);
    FAccessRights[target] := list;
  end;
end;

procedure TGXDLMSAssociationLogicalName.SetAccess3(target: TGXDLMSObject; access: TArray<TAccessMode3>);
var
  count : Integer;
  list: TArray<Integer>;
  pos: Integer;
begin
  count := target.GetAttributeCount();
  if count < Length(access) Then
    raise Exception.Create('Invalid access buffer.');

  list := nil;
  SetLength(list, target.GetAttributeCount());
  FillChar(list, Length(list)*Sizeof(Integer), 3);
  for pos := 0 to Length(access) - 1 do
      list[pos] := Integer(access[pos]);
  FAccessRights[target] := list;
end;

function TGXDLMSAssociationLogicalName.GetMethodAccess3(target: TGXDLMSObject; index: Integer): TMethodAccessMode3;
begin
  if (target = Self) or
      ((target is TGXDLMSAssociationLogicalName) and (target.LogicalName = '0.0.40.0.0.255'))
      or (FMethodAccessRights[target] = Nil) Then
    Result := TMethodAccessMode3(GetMethodAccess3(index))
  else
    Result := TMethodAccessMode3(FMethodAccessRights[target][index - 1]);
end;

procedure TGXDLMSAssociationLogicalName.SetMethodAccess3(target: TGXDLMSObject; index: Integer; access: TMethodAccessMode3);
var
  list: TArray<Integer>;
begin
  if (FMethodAccessRights.ContainsKey(target)) Then
  begin
      FMethodAccessRights[target][index - 1] := Integer(access);
  end
  else
  begin
    list := nil;
    SetLength(list, target.GetMethodCount());
    FillChar(list, Length(list)*Sizeof(Integer), 1);
    list[index - 1] := Integer(access);
    FMethodAccessRights[target] := list;
  end;
end;

procedure TGXDLMSAssociationLogicalName.SetMethodAccess3(target: TGXDLMSObject; access: TArray<TMethodAccessMode3>);
var
  count : Integer;
  list: TArray<Integer>;
  pos: Integer;
begin
  count := target.GetMethodCount();
  if count < Length(access) Then
    raise Exception.Create('Invalid access buffer.');

  list := nil;
  SetLength(list, target.GetAttributeCount());
  FillChar(list, Length(list)*Sizeof(Integer), 1);
  for pos := 0 to Length(access) - 1 do
      list[pos] := Integer(access[pos]);
  FMethodAccessRights[target] := list;
end;

end.
