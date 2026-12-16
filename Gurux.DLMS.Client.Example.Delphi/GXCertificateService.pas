unit GXCertificateService;

// Windows P-256 provisioning for the Gurux DLMS example. Keys are ephemeral
// in CNG. Only the PKCS#10 requests are submitted to the signing service.
interface

uses SysUtils;

type
  TCertificate = record
    Der, Serial, Issuer: TBytes;
  end;
  TCertificateList = array[0..3] of TCertificate;
  TMeterRequests = array[0..1] of TBytes;

procedure IssueCertificates(const ClientTitle, ServerTitle: string;
  const MeterRequests: TMeterRequests; out Certs: TCertificateList);

implementation

uses Windows, Classes, Gurux.DLMS.GXX509Certificate, {$IFDEF FPC}fpjson, jsonparser{$ELSE}System.JSON{$ENDIF};

const
  X509Encoding = 1;
  X509Request = 4;
  CngKeySpec = $FFFFFFFF;
  Sha256Ecdsa: PAnsiChar = '1.2.840.10045.4.3.2';
  KeyUsage: array[0..1] of Byte = ($80, $08);
  ServiceUsage: array[0..1] of Integer = (1, 16);
  Prefix: array[0..1] of Char = ('D', 'A');

type
  // The Windows SDK uses natural alignment for these CryptoAPI structures.
  TBlob = record
    Size: DWORD;
    Data: PByte;
  end;
  TAlgorithm = record
    Oid: PAnsiChar;
    Parameters: TBlob;
  end;
  TBitBlob = record
    Size: DWORD;
    Data: PByte;
    UnusedBits: DWORD;
  end;
  TPublicKey = record
    Algorithm: TAlgorithm;
    Bits: TBitBlob;
  end;
  PRequestInfo = ^TRequestInfo;
  TRequestInfo = record
    Version: DWORD;
    Subject: TBlob;
    PublicKey: TPublicKey;
    AttributeCount: DWORD;
    Attributes: Pointer;
  end;
  // Only the leading fields of CERT_INFO and CERT_CONTEXT are read.
  PCertInfo = ^TCertInfo;
  TCertInfo = record
    Version: DWORD;
    Serial: TBlob;
    Algorithm: TAlgorithm;
    Issuer: TBlob;
    NotBefore, NotAfter: TFileTime;
    Subject: TBlob;
    PublicKey: TPublicKey;
  end;
  PCertContext = ^TCertContext;
  TCertContext = record
    Encoding: DWORD;
    Encoded: PByte;
    Size: DWORD;
    Info: PCertInfo;
  end;

function NCryptOpenStorageProvider(out Provider: THandle; Name: PWideChar; Flags: DWORD): LongInt; stdcall; external 'ncrypt.dll';
function NCryptCreatePersistedKey(Provider: THandle; out Key: THandle; Algorithm, Name: PWideChar;
  Spec, Flags: DWORD): LongInt; stdcall; external 'ncrypt.dll';
function NCryptSetProperty(Key: THandle; Name: PWideChar; Data: Pointer; Size, Flags: DWORD): LongInt; stdcall; external 'ncrypt.dll';
function NCryptFinalizeKey(Key: THandle; Flags: DWORD): LongInt; stdcall; external 'ncrypt.dll';
function NCryptExportKey(Key, WrappingKey: THandle; Format: PWideChar; Params, Buffer: Pointer;
  Size: DWORD; out Written: DWORD; Flags: DWORD): LongInt; stdcall; external 'ncrypt.dll';
function NCryptFreeObject(Obj: THandle): LongInt; stdcall; external 'ncrypt.dll';

function CryptExportPublicKeyInfo(Key: THandle; Spec, Encoding: DWORD; Info: Pointer;
  var Size: DWORD): BOOL; stdcall; external 'crypt32.dll';
function CryptSignAndEncodeCertificate(Key: THandle; Spec, Encoding: DWORD; Kind: PAnsiChar;
  Info, Algorithm, Aux, Encoded: Pointer; var Size: DWORD): BOOL; stdcall; external 'crypt32.dll';
function CryptDecodeObjectEx(Encoding: DWORD; Kind: PAnsiChar; Data: Pointer; Size, Flags: DWORD;
  Params, Decoded: Pointer; var Written: DWORD): BOOL; stdcall; external 'crypt32.dll';
function CryptVerifyCertificateSignatureEx(Provider: THandle; Encoding, SubjectType: DWORD;
  Subject: Pointer; IssuerType: DWORD; Issuer: Pointer; Flags: DWORD; Extra: Pointer): BOOL; stdcall; external 'crypt32.dll';
function CertCreateCertificateContext(Encoding: DWORD; Data: Pointer; Size: DWORD): PCertContext; stdcall; external 'crypt32.dll';
function CertFreeCertificateContext(Context: PCertContext): BOOL; stdcall; external 'crypt32.dll';
function CertComparePublicKeyInfo(Encoding: DWORD; A, B: Pointer): BOOL; stdcall; external 'crypt32.dll';
function CertGetIntendedKeyUsage(Encoding: DWORD; Info, Usage: Pointer; Size: DWORD): BOOL; stdcall; external 'crypt32.dll';
function CertStrToNameW(Encoding: DWORD; Text: PWideChar; Format: DWORD; Reserved, Data: Pointer;
  var Size: DWORD; Error: Pointer): BOOL; stdcall; external 'crypt32.dll';
function CertNameToStrW(Encoding: DWORD; Name: Pointer; Format: DWORD; Text: PWideChar;
  Size: DWORD): DWORD; stdcall; external 'crypt32.dll';
function CryptBinaryToStringA(Data: Pointer; Size, Flags: DWORD; Text: PAnsiChar;
  var Count: DWORD): BOOL; stdcall; external 'crypt32.dll';
function CryptStringToBinaryA(Text: PAnsiChar; Count, Flags: DWORD; Data: Pointer;
  var Size: DWORD; Skip, Used: Pointer): BOOL; stdcall; external 'crypt32.dll';

procedure CheckStatus(Status: LongInt);
begin
  if Status <> 0 then raise Exception.Create('CNG error 0x' + IntToHex(Status, 8));
end;

function Base64(const Data: TBytes): AnsiString;
var N: DWORD;
begin
  N := 0;
  if not CryptBinaryToStringA(@Data[0], Length(Data), $40000001, nil, N) then RaiseLastOSError;
  SetLength(Result, N);
  if not CryptBinaryToStringA(@Data[0], Length(Data), $40000001, PAnsiChar(Result), N) then RaiseLastOSError;
  SetLength(Result, N);
end;

function DecodeCertificate(const Text: AnsiString): TBytes;
var N: DWORD;
begin
  if (Length(Text) = 0) or (Length(Text) > 16384) then raise Exception.Create('Invalid certificate length.');
  N := 0;
  if not CryptStringToBinaryA(PAnsiChar(Text), Length(Text), 1, nil, N, nil, nil) then RaiseLastOSError;
  if N = 0 then raise Exception.Create('Empty certificate.');
  SetLength(Result, N);
  if not CryptStringToBinaryA(PAnsiChar(Text), Length(Text), 1, @Result[0], N, nil, nil) then RaiseLastOSError;
end;

procedure SavePem(const Path: string; const Kind: AnsiString; const Data: TBytes);
var
  Stream: TFileStream;
  Text, Header, Footer: AnsiString;
  I, Count: Integer;
const
  CRLF: AnsiString = #13#10;
begin
  Header := '-----BEGIN ' + Kind + '-----'#13#10;
  Footer := '-----END ' + Kind + '-----'#13#10;
  Stream := TFileStream.Create(Path, fmCreate);
  try
    Text := Base64(Data);
    Stream.WriteBuffer(Header[1], Length(Header));
    I := 1;
    while I <= Length(Text) do
    begin
      Count := Length(Text) - I + 1;
      if Count > 64 then Count := 64;
      Stream.WriteBuffer(Text[I], Count);
      Stream.WriteBuffer(CRLF[1], 2);
      Inc(I, Count);
    end;
    Stream.WriteBuffer(Footer[1], Length(Footer));
  finally
    if Text <> '' then FillChar(Text[1], Length(Text), 0);
    Stream.Free;
  end;
end;

function CreateRequest(Provider: THandle; const Title: string; out PrivateKey: TBytes): TBytes;
var
  Key: THandle;
  Policy, Size: DWORD;
  Subject, PublicInfo: TBytes;
  Info: TRequestInfo;
  Signature: TAlgorithm;
  Name: WideString;
begin
  // A nil key name keeps the key out of the user's Windows key store.
  CheckStatus(NCryptCreatePersistedKey(Provider, Key, 'ECDSA_P256', nil, 0, 0));
  try
    Policy := 3; // NCRYPT_ALLOW_EXPORT_FLAG and NCRYPT_ALLOW_PLAINTEXT_EXPORT_FLAG
    CheckStatus(NCryptSetProperty(Key, 'Export Policy', @Policy, SizeOf(Policy), 0));
    CheckStatus(NCryptFinalizeKey(Key, 0));
    FillChar(Info, SizeOf(Info), 0);
    Size := 0;
    Name := WideString('CN=' + Title);
    if not CertStrToNameW(X509Encoding, PWideChar(Name), 3, nil, nil, Size, nil) then RaiseLastOSError;
    SetLength(Subject, Size);
    if not CertStrToNameW(X509Encoding, PWideChar(Name), 3, nil, @Subject[0], Size, nil) then RaiseLastOSError;
    Info.Subject.Size := Size;
    Info.Subject.Data := @Subject[0];
    Size := 0;
    if not CryptExportPublicKeyInfo(Key, CngKeySpec, X509Encoding, nil, Size) then RaiseLastOSError;
    SetLength(PublicInfo, Size);
    if not CryptExportPublicKeyInfo(Key, CngKeySpec, X509Encoding, @PublicInfo[0], Size) then RaiseLastOSError;
    Move(PublicInfo[0], Info.PublicKey, SizeOf(Info.PublicKey));
    FillChar(Signature, SizeOf(Signature), 0);
    Signature.Oid := Sha256Ecdsa;
    Size := 0;
    if not CryptSignAndEncodeCertificate(Key, CngKeySpec, X509Encoding, PAnsiChar(X509Request),
      @Info, @Signature, nil, nil, Size) then RaiseLastOSError;
    SetLength(Result, Size);
    if not CryptSignAndEncodeCertificate(Key, CngKeySpec, X509Encoding, PAnsiChar(X509Request),
      @Info, @Signature, nil, @Result[0], Size) then RaiseLastOSError;
    SetLength(Result, Size);
    CheckStatus(NCryptExportKey(Key, 0, 'PKCS8_PRIVATEKEY', nil, nil, 0, Size, 0));
    SetLength(PrivateKey, Size);
    CheckStatus(NCryptExportKey(Key, 0, 'PKCS8_PRIVATEKEY', nil, @PrivateKey[0], Length(PrivateKey), Size, 0));
    SetLength(PrivateKey, Size);
  finally
    NCryptFreeObject(Key);
  end;
end;

procedure CheckSubject(const Subject: TBlob; const Title: string);
var
  Name: array[0..255] of WideChar;
  Size: DWORD;
begin
  Size := CertNameToStrW(X509Encoding, @Subject, 3, @Name[0], Length(Name));
  if (Size < 2) or (Size > Length(Name)) or (WideString(PWideChar(@Name[0])) <> WideString('CN=' + Title)) then
    raise Exception.Create('Unexpected certificate subject for ' + Title);
end;

function CheckRequest(const Request: TBytes; const Title: string): TBytes;
var
  Size: DWORD;
  Signed: TBlob;
  Info: PRequestInfo;
begin
  if (Length(Request) = 0) or (Length(Request) > 8192) then raise Exception.Create('Invalid CSR size.');
  if not TGXX509Certificate.HasValidSignatureEncoding(Request) then
    raise Exception.Create('Invalid ECDSA signature encoding in PKCS#10 request for ' + Title);
  Size := 0;
  if not CryptDecodeObjectEx(X509Encoding, PAnsiChar(X509Request), @Request[0], Length(Request),
    0, nil, nil, Size) then RaiseLastOSError;
  SetLength(Result, Size);
  if not CryptDecodeObjectEx(X509Encoding, PAnsiChar(X509Request), @Request[0], Length(Request),
    0, nil, @Result[0], Size) then RaiseLastOSError;
  Info := PRequestInfo(@Result[0]);
  CheckSubject(Info^.Subject, Title);
  Signed.Size := Length(Request);
  Signed.Data := @Request[0];
  if not CryptVerifyCertificateSignatureEx(0, X509Encoding, 1, @Signed, 1, @Info^.PublicKey, 0, nil) then
    raise Exception.Create('Invalid PKCS#10 signature for ' + Title);
end;

procedure CheckCertificate(var Cert: TCertificate; Info: PRequestInfo; const Title: string; Usage: Byte);
var
  Context: PCertContext;
  Details: PCertInfo;
  Actual: Byte;
  I, N: Integer;
begin
  if TGXX509Certificate.IsCA(Cert.Der) then
    raise Exception.Create('Expected an end-entity certificate.');
  Context := CertCreateCertificateContext(X509Encoding, @Cert.Der[0], Length(Cert.Der));
  if Context = nil then RaiseLastOSError;
  try
    Details := Context^.Info;
    CheckSubject(Details^.Subject, Title);
    if not CertComparePublicKeyInfo(X509Encoding, @Info^.PublicKey, @Details^.PublicKey) then
      raise Exception.Create('Certificate public key does not match the signing request.');
    if not CertGetIntendedKeyUsage(X509Encoding, Details, @Actual, 1) or (Actual <> Usage) then
      raise Exception.Create('Unexpected certificate key usage.');
    // CryptoAPI returns the serial in little-endian order. Security Setup
    // expects a DER INTEGER and the complete encoded issuer name.
    N := Details^.Serial.Size;
    if (N < 1) or (N > 21) or (Details^.Issuer.Size = 0) then
      raise Exception.Create('Invalid certificate identifier.');
    SetLength(Cert.Serial, N + 2);
    Cert.Serial[0] := 2;
    Cert.Serial[1] := N;
    for I := 0 to N - 1 do Cert.Serial[I + 2] := PByte(NativeUInt(Details^.Serial.Data) + NativeUInt(N - 1 - I))^;
    SetLength(Cert.Issuer, Details^.Issuer.Size);
    Move(Details^.Issuer.Data^, Cert.Issuer[0], Length(Cert.Issuer));
  finally
    CertFreeCertificateContext(Context);
  end;
end;

function WinHttpOpen(Agent: PWideChar; Access: DWORD; Proxy, Bypass: PWideChar; Flags: DWORD): Pointer; stdcall; external 'winhttp.dll';
function WinHttpConnect(Session: Pointer; Host: PWideChar; Port: Word; Reserved: DWORD): Pointer; stdcall; external 'winhttp.dll';
function WinHttpOpenRequest(Connection: Pointer; Verb, Path, Version, Referrer: PWideChar;
  Accept: Pointer; Flags: DWORD): Pointer; stdcall; external 'winhttp.dll';
function WinHttpSetTimeouts(Session: Pointer; Resolve, Connect, Send, Receive: Integer): BOOL; stdcall; external 'winhttp.dll';
function WinHttpSetOption(Request: Pointer; Option: DWORD; Data: Pointer; Size: DWORD): BOOL; stdcall; external 'winhttp.dll';
function WinHttpSendRequest(Request: Pointer; Headers: PWideChar; Count: DWORD; Data: Pointer;
  Size, Total: DWORD; Context: NativeUInt): BOOL; stdcall; external 'winhttp.dll';
function WinHttpReceiveResponse(Request, Reserved: Pointer): BOOL; stdcall; external 'winhttp.dll';
function WinHttpQueryHeaders(Request: Pointer; Level: DWORD; Name: PWideChar; Data: Pointer;
  var Size: DWORD; Index: Pointer): BOOL; stdcall; external 'winhttp.dll';
function WinHttpReadData(Request, Data: Pointer; Size: DWORD; out Count: DWORD): BOOL; stdcall; external 'winhttp.dll';
function WinHttpCloseHandle(Handle: Pointer): BOOL; stdcall; external 'winhttp.dll';

function Submit(const Body: AnsiString): AnsiString;
const
  Secure = $00800000;
  RedirectPolicy = 88;
  NumericStatus = $20000000 or 19;
var
  Session, Host, Request: Pointer;
  Policy, Size, Status, Count: DWORD;
  Buffer: array[0..4095] of Byte;
begin
  Result := '';
  Session := WinHttpOpen('Gurux DLMS', 0, nil, nil, 0);
  if Session = nil then RaiseLastOSError;
  Host := nil;
  Request := nil;
  try
    if not WinHttpSetTimeouts(Session, 15000, 15000, 15000, 60000) then RaiseLastOSError;
    Host := WinHttpConnect(Session, 'certificates.gurux.fi', 443, 0);
    if Host = nil then RaiseLastOSError;
    Request := WinHttpOpenRequest(Host, 'POST', '/api/CertificateGenerator', nil, nil, nil, Secure);
    if Request = nil then RaiseLastOSError;
    Policy := 0; // WINHTTP_OPTION_REDIRECT_POLICY_NEVER
    if not WinHttpSetOption(Request, RedirectPolicy, @Policy, SizeOf(Policy)) then RaiseLastOSError;
    if not WinHttpSendRequest(Request, 'Content-Type: application/json', High(DWORD),
      @Body[1], Length(Body), Length(Body), 0) then RaiseLastOSError;
    if not WinHttpReceiveResponse(Request, nil) then RaiseLastOSError;
    Size := SizeOf(Status);
    if not WinHttpQueryHeaders(Request, NumericStatus, nil, @Status, Size, nil) then RaiseLastOSError;
    if Status <> 200 then raise Exception.CreateFmt('Certificate service returned HTTP %d.', [Status]);
    repeat
      if not WinHttpReadData(Request, @Buffer[0], SizeOf(Buffer), Count) then RaiseLastOSError;
      if Count = 0 then Break;
      Size := Length(Result);
      if Size + Count > 131072 then raise Exception.Create('Certificate response too large.');
      SetLength(Result, Size + Count);
      Move(Buffer[0], Result[Size + 1], Count);
    until False;
  finally
    if Request <> nil then WinHttpCloseHandle(Request);
    if Host <> nil then WinHttpCloseHandle(Host);
    WinHttpCloseHandle(Session);
  end;
end;

procedure ParseResponse(const Response: AnsiString; out Certs: TCertificateList);
var
  I: Integer;
  {$IFDEF FPC}
  Root, Items: TJSONData;
  {$ELSE}
  Root, Items: TJSONValue;
  {$ENDIF}
begin
  {$IFDEF FPC}
  Root := GetJSON(Response);
  {$ELSE}
  Root := TJSONObject.ParseJSONValue(string(Response));
  {$ENDIF}
  try
    if not (Root is TJSONObject) then raise Exception.Create('Invalid certificate response.');
    {$IFDEF FPC}
    Items := TJSONObject(Root).Find('Certificates');
    if Items = nil then Items := TJSONObject(Root).Find('certificates');
    {$ELSE}
    Items := TJSONObject(Root).Values['Certificates'];
    if Items = nil then Items := TJSONObject(Root).Values['certificates'];
    {$ENDIF}
    if not (Items is TJSONArray) or (TJSONArray(Items).Count <> 4) then
      raise Exception.Create('Expected four signed certificates.');
    for I := 0 to 3 do
      {$IFDEF FPC}
      Certs[I].Der := DecodeCertificate(AnsiString(Items.Items[I].AsString));
      {$ELSE}
      Certs[I].Der := DecodeCertificate(AnsiString(TJSONArray(Items).Items[I].Value));
      {$ENDIF}
  finally
    Root.Free;
  end;
end;

procedure IssueCertificates(const ClientTitle, ServerTitle: string;
  const MeterRequests: TMeterRequests; out Certs: TCertificateList);
var
  Provider: THandle;
  I: Integer;
  Request: TBytes;
  PrivateKeys: array[0..1] of TBytes;
  Info: array[0..3] of TBytes;
  Titles: array[0..3] of string;
  Body: AnsiString;
begin
  if (Length(ClientTitle) <> 16) or (Length(ServerTitle) <> 16) or (ClientTitle = ServerTitle) then
    raise Exception.Create('Invalid system titles.');
  ForceDirectories('Keys');
  ForceDirectories('Certificates');
  CheckStatus(NCryptOpenStorageProvider(Provider, 'Microsoft Software Key Storage Provider', 0));
  try
    Body := '{"Certificates":[';
    for I := 0 to 3 do
    begin
      if I < 2 then
      begin
        Titles[I] := ClientTitle;
        Request := CreateRequest(Provider, ClientTitle, PrivateKeys[I]);
      end
      else
      begin
        Titles[I] := ServerTitle;
        Request := MeterRequests[I - 2];
      end;
      Info[I] := CheckRequest(Request, Titles[I]);
      if I > 0 then Body := Body + ',';
      Body := Body + '{"KeyUsage":' + AnsiString(IntToStr(ServiceUsage[I mod 2])) +
        ',"CSR":"' + Base64(Request) + '"}';
    end;
    ParseResponse(Submit(Body + ']}'), Certs);
    for I := 0 to 3 do
      CheckCertificate(Certs[I], PRequestInfo(@Info[I][0]), Titles[I], KeyUsage[I mod 2]);
    for I := 0 to 1 do
      SavePem('Keys\' + Prefix[I] + ClientTitle + '.pem', 'PRIVATE KEY', PrivateKeys[I]);
    for I := 0 to 3 do
      SavePem('Certificates\' + Prefix[I mod 2] + Titles[I] + '.pem', 'CERTIFICATE', Certs[I].Der);
  finally
    for I := 0 to 1 do
      if Length(PrivateKeys[I]) <> 0 then FillChar(PrivateKeys[I][0], Length(PrivateKeys[I]), 0);
    NCryptFreeObject(Provider);
  end;
end;

end.
