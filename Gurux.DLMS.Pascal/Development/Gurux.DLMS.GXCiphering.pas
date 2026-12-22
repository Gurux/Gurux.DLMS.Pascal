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

unit Gurux.DLMS.GXCiphering;

interface
uses SysUtils, Gurux.DLMS.Ecc, Gurux.DLMS.Security, GXByteBuffer, Gurux.DLMS.AesGcmParameter,
Gurux.DLMS.GXDLMSChippering,
Gurux.DLMS.SecurityPolicy,
Gurux.DLMS.SecuritySuite;

type
  ESecurityError = class(Exception);
TGXCiphering = class
  strict private
  FInvocationCounter: LongWord;
  FSecurity: TSecurity;
  FAuthenticationKey: TBytes;
  FSystemTitle: TBytes;
  FBlockCipherKey: TBytes;
  FSourceSystemTitle: TBytes;
  FDedicatedKey: TBytes;
  FSecurityPolicy: TSecurityPolicy;
  FSecuritySuite: TSecuritySuite;

  function get_SystemTitle: TBytes;
  function get_BlockCipherKey: TBytes;
  function get_AuthenticationKey: TBytes;
  procedure set_SystemTitle(Value: TBytes);
  procedure set_BlockCipherKey(Value: TBytes);
  procedure set_AuthenticationKey(Value: TBytes);
  function get_SourceSystemTitle: TBytes;
  procedure set_SourceSystemTitle(Value: TBytes);
  function get_DedicatedKey: TBytes;
  procedure set_DedicatedKey(Value: TBytes);
  public
    // Enable V.44 only on negotiated associations. Requires USE_COMPRESSION.
    UseCompression: Boolean;
    MaxDecompressedSize: UInt32;
    SigningKeyPair: TGXEccKeyPair;
    procedure VerifyAccess(const Peer: TBytes; Packet: TGXByteBuffer);
    function CanSignAccess(const Peer: TBytes): Boolean;
    function AllowAccessProtection(Flags: Integer; Command: Byte; const Peer: TBytes;
      var SignResponse: Boolean): Boolean;
    function EncryptSignedContent(const Payload: TBytes): TBytes;
    function SignAccess(const Peer, Content: TBytes): TBytes;
    constructor Create(systemTitle: TBytes); overload;
    constructor Create(frameCounter: UInt32; systemTitle: TBytes; blockCipherKey: TBytes;
      authenticationKey: TBytes); overload;
    destructor Destroy;override;

    property Security: TSecurity read FSecurity write FSecurity;
    property InvocationCounter: LongWord read FInvocationCounter write FInvocationCounter;

    property SystemTitle: TBytes read get_SystemTitle write set_SystemTitle;

    property SourceSystemTitle: TBytes read get_SourceSystemTitle write set_SourceSystemTitle;

    property DedicatedKey: TBytes read get_DedicatedKey write set_DedicatedKey;

    property BlockCipherKey: TBytes read get_BlockCipherKey write set_BlockCipherKey;
    //Authentication Key is 16 bytes value.
    property AuthenticationKey: TBytes read get_AuthenticationKey write set_AuthenticationKey;

    property SecurityPolicy: TSecurityPolicy read FSecurityPolicy write FSecurityPolicy;
    property SecuritySuite: TSecuritySuite read FSecuritySuite write FSecuritySuite;



    function Encrypt(
        tag: Byte;
        title: TBytes;
        data: TBytes): TBytes;

    function Decrypt(
        title: TBytes;
        key: TBytes;
        data: TGXByteBuffer) : TAesGcmParameter;
    procedure Reset;

    function IsCiphered: Boolean;
end;

implementation
uses GXCommon, Gurux.DLMS.Command
{$IFDEF USE_COMPRESSION}
  , Gurux.Compression.Encoder
{$ENDIF}
  ;

function SigningHeader(const Originator, Recipient: TBytes): TBytes;
begin
  // Empty transaction ID, date-time and other-information.
  SetLength(Result, 21);
  Result[0] := 0;
  Result[1] := 8;
  Move(Originator[0], Result[2], 8);
  Result[10] := 8;
  Move(Recipient[0], Result[11], 8);
  Result[19] := 0;
  Result[20] := 0;
end;

procedure TGXCiphering.VerifyAccess(const Peer: TBytes; Packet: TGXByteBuffer);
var Header, Received, Content, Signature: TBytes; Size, Width: Integer;
begin
  if FSecuritySuite = TSecuritySuite.Suite1 then Width := 32
  else if FSecuritySuite = TSecuritySuite.Suite2 then Width := 48
  else raise ESecurityError.Create('Unsupported signing suite');
  if (Length(Peer) <> 8) or (Length(FSystemTitle) <> 8) or
    (Length(SigningKeyPair.PublicKey) <> 1 + 2 * Width) then
    raise ESecurityError.Create('Invalid signed ACCESS context');
  Header := SigningHeader(Peer, FSystemTitle);
  SetLength(Received, Length(Header));
  Packet.Get(Received);
  if not CompareMem(@Header[0], @Received[0], Length(Header)) then
    raise ESecurityError.Create('Invalid signing header');
  Size := TGXCommon.GetObjectCount(Packet);
  if (Size < 1) or (Size > Packet.Size - Packet.Position) then
    raise ESecurityError.Create('Invalid signed content');
  SetLength(Content, Size);
  Packet.Get(Content);
  Size := TGXCommon.GetObjectCount(Packet);
  if (Size <> Width * 2) or (Size <> Packet.Size - Packet.Position) then
    raise ESecurityError.Create('Invalid signing length');
  SetLength(Signature, Size);
  Packet.Get(Signature);
  if not TGXEcc.Verify(SigningKeyPair.PublicKey, Header + Content, Signature) then
    raise ESecurityError.Create('Invalid signed ACCESS request');
  if FSecurity = TSecurity.None then
  begin
    if not (TCommand(Content[0]) in [TCommand.AccessRequest, TCommand.GetRequest,
        TCommand.SetRequest, TCommand.MethodRequest]) then
      raise ESecurityError.Create('Invalid signed command');
  end
  else if Length(FDedicatedKey) <> 0 then
  begin
    if not (Content[0] in [$DC, $D0, $D1, $D3]) then
      raise ESecurityError.Create('Expected dedicated ciphering');
  end
  else if not (Content[0] in [$DD, $C8, $C9, $CB]) then
    raise ESecurityError.Create('Expected global ciphering');
  Packet.Clear;
  Packet.SetArray(Content);
  Packet.Position := 1;
end;

function TGXCiphering.AllowAccessProtection(Flags: Integer; Command: Byte;
  const Peer: TBytes; var SignResponse: Boolean): Boolean;
var Request, Response: Integer;
begin
  Request := (Flags and $0C) shl 2;
  Response := (Flags and $60) shr 1;
  Result := ((Request = 0) or ((Command <> Ord(TCommand.None)) and
    ((Ord(FSecurity) and Request) = Request))) and
    ((Ord(FSecurity) and Response) = Response) and
    (((Flags and $10) = 0) or (Command = Ord(TCommand.GeneralSigning)));
  if Result and (SignResponse or ((Flags and $80) <> 0)) then
  begin
    Result := CanSignAccess(Peer);
    if Result then SignResponse := True;
  end;
end;

function TGXCiphering.CanSignAccess(const Peer: TBytes): Boolean;
begin
  Result := (Length(Peer) = 8) and (Length(FSystemTitle) = 8) and
    (((FSecuritySuite = TSecuritySuite.Suite1) and (Length(SigningKeyPair.PrivateKey) = 32)) or
     ((FSecuritySuite = TSecuritySuite.Suite2) and (Length(SigningKeyPair.PrivateKey) = 48))) and
    (Length(SigningKeyPair.PrivatePublicKey) = 1 + 2 * Length(SigningKeyPair.PrivateKey));
end;

function TGXCiphering.EncryptSignedContent(const Payload: TBytes): TBytes;
var Tag: Byte; OldKey: TBytes;
begin
  if Length(Payload) = 0 then raise ESecurityError.Create('Empty signed response');
  case TCommand(Payload[0]) of
    TCommand.AccessResponse: Tag := Ord(TCommand.GeneralCiphering);
    TCommand.GetResponse: Tag := Ord(TCommand.GloGetResponse);
    TCommand.SetResponse: Tag := Ord(TCommand.GloSetResponse);
    TCommand.MethodResponse: Tag := Ord(TCommand.GloMethodResponse);
    else raise ESecurityError.Create('Invalid signed response');
  end;
  OldKey := FBlockCipherKey;
  try
    if Length(FDedicatedKey) <> 0 then
    begin
      if Tag = $DD then Tag := $DC else Inc(Tag, 8);
      FBlockCipherKey := FDedicatedKey;
    end;
    Result := Encrypt(Tag, FSystemTitle, Payload);
  finally
    FBlockCipherKey := OldKey;
  end;
end;

function TGXCiphering.SignAccess(const Peer, Content: TBytes): TBytes;
var Header, Signature: TBytes; Packet: TGXByteBuffer;
begin
  if not CanSignAccess(Peer) then raise ESecurityError.Create('Cannot sign ACCESS response');
  Header := SigningHeader(FSystemTitle, Peer);
  Signature := TGXEcc.Sign(SigningKeyPair.PrivatePublicKey, SigningKeyPair.PrivateKey, Header + Content);
  Packet := TGXByteBuffer.Create;
  try
    Packet.SetUInt8(Ord(TCommand.GeneralSigning));
    Packet.SetArray(Header);
    TGXCommon.SetObjectCount(Length(Content), Packet);
    Packet.SetArray(Content);
    TGXCommon.SetObjectCount(Length(Signature), Packet);
    Packet.SetArray(Signature);
    Result := Packet.ToArray;
  finally
    Packet.Free;
  end;
end;

constructor TGXCiphering.Create(systemTitle: TBytes);
begin
  inherited Create;
  FSecurity := TSecurity.None;
  FSystemTitle := systemTitle;

  FBlockCipherKey := TBytes.Create($00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F);
  FAuthenticationKey := TBytes.Create($D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $DB, $DC, $DD, $DE, $DF);
end;

destructor TGXCiphering.Destroy;
begin
  inherited;
  FSystemTitle := Nil;
  FBlockCipherKey := Nil;
  FAuthenticationKey := Nil;
end;


constructor TGXCiphering.Create(frameCounter: UInt32; systemTitle: TBytes;
  blockCipherKey: TBytes; authenticationKey: TBytes);
begin
  inherited Create;
  Self.Security := TSecurity.None;
  Self.FInvocationCounter := frameCounter;
  Self.SystemTitle := systemTitle;
  Self.BlockCipherKey := blockCipherKey;
  Self.AuthenticationKey := authenticationKey;
end;

function TGXCiphering.get_SystemTitle: TBytes;
begin
  Result := FSystemTitle;
end;

function TGXCiphering.get_BlockCipherKey: TBytes;
begin
  Result := FBlockCipherKey;
end;

function TGXCiphering.get_AuthenticationKey: TBytes;
begin
  Result := FAuthenticationKey;
end;

procedure TGXCiphering.set_SystemTitle(Value: TBytes);
begin
  if ((value <> nil) and (Length(value) <> 8)) then
    raise Exception.Create('Invalid System Title.');
  FSystemTitle := value;
end;

function TGXCiphering.get_SourceSystemTitle: TBytes;
begin
  Result := FSourceSystemTitle;
end;

procedure TGXCiphering.set_SourceSystemTitle(Value: TBytes);
begin
  if ((value <> nil) and (Length(value) <> 8)) then
    raise Exception.Create('Invalid Source System Title.');
  FSourceSystemTitle := value;
end;

function TGXCiphering.get_DedicatedKey: TBytes;
begin
  Result := FDedicatedKey;
end;

procedure TGXCiphering.set_DedicatedKey(Value: TBytes);
begin
  if ((value <> nil) and ((Length(value) <> 16) and (Length(value) <> 32))) then
    raise Exception.Create('Invalid Dedicated key.');
  FDedicatedKey := value;
end;

procedure TGXCiphering.set_BlockCipherKey(Value: TBytes);
begin
  if ((value <> nil) and ((Length(value) <> 16) and (Length(value) <> 32))) then
    raise Exception.Create('Invalid Block Cipher Key.');
  FBlockCipherKey := value;
end;

procedure TGXCiphering.set_AuthenticationKey(Value: TBytes);
begin
  if ((value <> nil) and ((Length(value) <> 16) and (Length(value) <> 32))) then
    raise Exception.Create('Invalid Authentication Key.');
  FAuthenticationKey := value;
end;

function TGXCiphering.Encrypt(tag: Byte; title: TBytes; data: TBytes): TBytes;
var
  p: TAesGcmParameter;
{$IFDEF USE_COMPRESSION}
  Encoder: TGXV44Encoder;
  PackedData: TBytes;
{$ENDIF}
begin
  if Security <> TSecurity.None Then
  begin
    p := TAesGcmParameter.Create(tag, FSecurity, FSecuritySuite,
        FInvocationCounter, title, FBlockCipherKey, FAuthenticationKey);
    try
      if UseCompression and (Ord(FSecuritySuite) in [1,2]) and not (tag in [$21,$28,$41,$48]) then
      begin
{$IFDEF USE_COMPRESSION}
        Encoder := TGXV44Encoder.Create;
        try
          PackedData := Encoder.Compress(data);
        finally
          Encoder.Free;
        end;
        if (Length(PackedData) > 0) and (Length(PackedData) < Length(data)) then
        begin
          p.CompressionBit := $80;
          data := PackedData;
        end;
{$ELSE}
        raise ESecurityError.Create('V.44 requires USE_COMPRESSION');
{$ENDIF}
      end;
      Result := TGXDLMSChippering.EncryptAesGcm(p, data);
    finally
      FreeAndNil(p);
    end;
    FInvocationCounter := FInvocationCounter + 1;
  end
  else
    Result := data;
end;

function TGXCiphering.Decrypt(
    title: TBytes;
    key: TBytes;
    data: TGXByteBuffer) : TAesGcmParameter;
var
  tmp: TBytes;
begin
  Result := TAesGcmParameter.Create(title, key, AuthenticationKey);
  try
    Result.AllowCompression := UseCompression;
    Result.MaxDecompressedSize := MaxDecompressedSize;
    try tmp := TGXDLMSChippering.DecryptAesGcm(Result, data);
    except on E: Exception do raise ESecurityError.Create(E.Message); end;
    data.Clear(); data.SetArray(tmp);
  except Result.Free; raise; end;
end;

procedure TGXCiphering.Reset;
begin
  FSecurity := TSecurity.None;
  FInvocationCounter := 0;
end;

function TGXCiphering.IsCiphered: Boolean;
begin
  Result := FSecurity <> TSecurity.None;
end;

end.
