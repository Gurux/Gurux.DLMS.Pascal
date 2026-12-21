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

unit Gurux.DLMS.Objects.GXDLMSSecuritySetup;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.SecurityPolicy, Gurux.DLMS.SecuritySuite,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Compatibility;

type
TGXDLMSSecuritySetup = class(TGXDLMSObject)
  FSecurityPolicy: TSecurityPolicy;
  FSecuritySuite: TSecuritySuite;
  FClientSystemTitle, FServerSystemTitle : TBytes;
  FGuek, FGbek, FGak, FKek: TBytes;

  public

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property SecurityPolicy: TSecurityPolicy read FSecurityPolicy write FSecurityPolicy;

  property SecuritySuite: TSecuritySuite read FSecuritySuite write FSecuritySuite;

  property ClientSystemTitle: TBytes read FClientSystemTitle write FClientSystemTitle;

  property ServerSystemTitle: TBytes read FServerSystemTitle write FServerSystemTitle;

  property Guek: TBytes read FGuek write FGuek;
  property Gbek: TBytes read FGbek write FGbek;
  property Gak: TBytes read FGak write FGak;
  property Kek: TBytes read FKek write FKek;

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
uses Gurux.DLMS.KeyWrap, Gurux.DLMS.ErrorCode;

constructor TGXDLMSSecuritySetup.Create;
begin
  inherited Create(TObjectType.otSecuritySetup);
  if Version < 2 Then
  begin
    Guek := TBytes.Create( $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F);
    Gbek := TBytes.Create( $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F);
    Gak := TBytes.Create( $D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $DB, $DC, $DD, $DE, $DF);
end;
end;

constructor TGXDLMSSecuritySetup.Create(ln: string);
begin
  inherited Create(TObjectType.otSecuritySetup, ln, 0);
end;

constructor TGXDLMSSecuritySetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otSecuritySetup, ln, 0);
end;

function TGXDLMSSecuritySetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, Integer(FSecurityPolicy),
            Integer(FSecuritySuite), TValue.From<TBytes>(FClientSystemTitle),
            TValue.From<TBytes>(FServerSystemTitle));
end;

function TGXDLMSSecuritySetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //SecurityPolicy
    if All or CanRead(2) Then
      items.Add(2);
    //SecuritySuite
    if All or CanRead(3) Then
      items.Add(3);
    //ClientSystemTitle
    if All or CanRead(4) Then
      items.Add(4);
    //ServerSystemTitle
    if All or CanRead(5) Then
      items.Add(5);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSSecuritySetup.GetAttributeCount: Integer;
begin
  Result := 5;
end;

function TGXDLMSSecuritySetup.GetMethodCount: Integer;
begin
  if Version = 0 then Result := 2 else Result := 8;
end;

function TGXDLMSSecuritySetup.GetDataType(index: Integer): TDataType;
begin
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
    Result := TDataType.dtEnum;
  end
  else if index = 4 Then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 5 Then
  begin
    Result := TDataType.dtOctetString;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSSecuritySetup.GetValue(e: TValueEventArgs): TValue;
begin
  if (e.Index = 1) then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 Then
  begin
    Result := Integer(SecurityPolicy);
  end
  else if e.Index = 3 Then
  begin
    Result := Integer(SecuritySuite);
  end
  else if e.Index = 4 Then
  begin
    Result := TValue.From<TBytes>(FClientSystemTitle);
  end
  else if e.Index = 5 Then
  begin
    Result := TValue.From<TBytes>(FServerSystemTitle);
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSSecuritySetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index = 1) then
  begin
   FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    SecurityPolicy := TSecurityPolicy(e.Value.AsInteger);
  end
  else if e.Index = 3 Then
  begin
    SecuritySuite := TSecuritySuite(e.Value.AsInteger);
  end
  else if e.Index = 4 Then
  begin
    ClientSystemTitle := e.Value.AsType<TBytes>();
  end
  else if e.Index = 5 Then
  begin
    ServerSystemTitle := e.Value.AsType<TBytes>();
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSSecuritySetup.Invoke(e: TValueEventArgs): TBytes;
var Entry: TValue; Kind,I: Integer; Pending: array[0..3] of TBytes; Seen: array[0..3] of Boolean;
begin
 Result:=nil;
 if e.Index<>2 then begin e.Error:=TErrorCode.ecReadWriteDenied; Exit; end;
 FillChar(Seen,SizeOf(Seen),0);
 try
  if not e.Parameters.IsArray or (e.Parameters.GetArrayLength=0) then raise EArgumentException.Create('Empty key transfer');
  for Entry in e.Parameters.AsType<TGXValueArray> do begin
   if Entry.GetArrayLength<>2 then raise EArgumentException.Create('Key entry structure');
   Kind:=Entry.GetArrayElement(0).AsType<TValue>().AsInteger;
   if (Kind<0) or (Kind>3) or Seen[Kind] then raise EArgumentException.Create('Invalid or duplicate key type');
   Pending[Kind]:=UnwrapKey(FKek,Entry.GetArrayElement(1).AsType<TValue>().AsType<TBytes>); Seen[Kind]:=True;
  end;
  if Seen[0] then FGuek:=Pending[0]; if Seen[1] then FGbek:=Pending[1];
  if Seen[2] then FGak:=Pending[2]; if Seen[3] then FKek:=Pending[3];
 except on Ex: Exception do begin WriteLn(StdErr,'KEY TRANSFER: ',Ex.Message); Flush(StdErr); e.Error:=TErrorCode.ecReadWriteDenied; end; end;
end;

end.
