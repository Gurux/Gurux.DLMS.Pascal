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

unit Gurux.DLMS.Ecc;

interface

uses SysUtils;

type
  /// Raw ECC keys. PublicKey identifies the peer for verification/agreement.
  /// PrivateKey is the local scalar; PrivatePublicKey is its matching SEC1 point.
  /// Arrays are reference-counted; callers must not mutate shared arrays during a call.
  TGXEccKeyPair = record
    PublicKey: TBytes;
    PrivateKey: TBytes;
    PrivatePublicKey: TBytes;
  end;
  /// Native P-256/P-384 cryptography. Keys and signatures use fixed-width big-endian
  /// SEC1 public points (04||X||Y), private scalars and IEEE P1363 signatures (R||S).
  /// Calls are synchronous and retain no caller-owned arrays. Windows uses CNG;
  /// FPC Unix loads the system OpenSSL libcrypto. Missing providers raise exceptions.
  TGXEcc = class
  public
    /// Decodes a DER SEC1/PKCS8 private key and derives its matching public point.
    /// Only P-256/P-384 keys are accepted; encrypted PKCS8 requires caller decryption.
    class function DecodePrivateKey(const der: TBytes): TGXEccKeyPair; static;
    /// Extracts and validates a SEC1 public point from DER SubjectPublicKeyInfo or X.509.
    class function DecodePublicKey(const der: TBytes): TBytes; static;
    /// Decodes the base64 body of a PEM object; invalid characters/lengths raise exceptions.
    class function PemToDer(const pem: string): TBytes; static;
    /// Derives the uncompressed SEC1 public point from a 32-byte or 48-byte scalar.
    class function PublicKey(const privateKey: TBytes): TBytes; static;
    /// Hashes data using SHA-256 for 65-byte P-256 keys or SHA-384 for 97-byte P-384 keys.
    class function Hash(const data: TBytes; publicKeySize: Integer): TBytes; static;
    /// Signs data with a matching public point/private scalar; caller owns returned bytes.
    class function Sign(const publicKey, privateKey, data: TBytes): TBytes; static;
    /// Verifies a signature over data; returns False for an invalid signature.
    /// Invalid key sizes and provider errors raise exceptions.
    class function Verify(const publicKey, data, signature: TBytes): Boolean; static;
    /// Computes the fixed-width big-endian ECDH X coordinate. The private key belongs
    /// to publicKey; peerPublicKey must use the same curve. Caller owns the secret.
    class function SharedSecret(const publicKey, privateKey, peerPublicKey: TBytes): TBytes; static;
  end;

implementation

{$IFNDEF MSWINDOWS}
{$IFDEF FPC}
uses Dynlibs;
{$ENDIF}
{$ENDIF}

resourcestring
  SASN1NestingIsTooDeep = 'ASN.1 nesting is too deep.';
  SIncompleteASN1Element = 'Incomplete ASN.1 element.';
  SInvalidASN1Length = 'Invalid ASN.1 length.';
  SASN1LengthOverflow = 'ASN.1 length overflow.';
  SIncompleteASN1Contents = 'Incomplete ASN.1 contents.';
  SDERDoesNotContainASupportedECPrivateKey = 'DER does not contain a supported EC private key.';
  SInvalidOrUnsupportedECNamedCurve = 'Invalid or unsupported EC named curve.';
  SECPublicPrivateCurvesDoNotMatch = 'EC public/private curves do not match.';
  SECPublicPrivateKeysDoNotMatch = 'EC public/private keys do not match.';
  SDERDoesNotContainASupportedECPublicKey = 'DER does not contain a supported EC public key.';
  SInvalidPEMFraming = 'Invalid PEM framing.';
  SInvalidPEMBase64Data = 'Invalid PEM base64 data.';
  SInvalidPEMBase64Length = 'Invalid PEM base64 length.';
  SNativeCryptographicOperationFailed = 'Native cryptographic operation failed: ';
  SInvalidECCPublicKeyLength = 'Invalid ECC public key length.';
  SECCPublicKeyMustUseUncompressedSEC1Encoding = 'ECC public key must use uncompressed SEC1 encoding.';
  SInvalidECCPrivateKeyLength = 'Invalid ECC private key length.';
  SInvalidExportedECCKeyLength = 'Invalid exported ECC key length.';
  SMissingECCPrivateKey = 'Missing ECC private key.';
  SECCCurvesDoNotMatch = 'ECC curves do not match.';
  SMissingOpenSSLFunction = 'Missing OpenSSL function: ';
  STheSystemOpenSSLLibcryptoProviderIsUnavailable = 'The system OpenSSL libcrypto provider is unavailable.';
  SUnableToAllocateAnOpenSSLECKey = 'Unable to allocate an OpenSSL EC key.';
  SInvalidECCPublicPoint = 'Invalid ECC public point.';
  SUnableToAllocateAnECCPrivateScalar = 'Unable to allocate an ECC private scalar.';
  SInvalidECCPrivateScalar = 'Invalid ECC private scalar.';
  SUnableToAllocateAnECPoint = 'Unable to allocate an EC point.';
  SUnableToExportAnECCPublicPoint = 'Unable to export an ECC public point.';
  SOpenSSLECDSASigningFailed = 'OpenSSL ECDSA signing failed.';
  SInvalidECDSADERSignature = 'Invalid ECDSA DER signature.';
  SInvalidECDSAInteger = 'Invalid ECDSA integer.';
  SInvalidECDSAIntegerLength = 'Invalid ECDSA integer length.';
  SOpenSSLECDSAVerificationFailed = 'OpenSSL ECDSA verification failed.';
  SOpenSSLECDHDerivationFailed = 'OpenSSL ECDH derivation failed.';

function CurveSize(const der: TBytes): Integer;
const P256: array[0..9] of Byte = ($06, $08, $2A, $86, $48, $CE, $3D, $03, $01, $07);
      P384: array[0..6] of Byte = ($06, $05, $2B, $81, $04, $00, $22);
var i, j: Integer; matches: Boolean;
begin
  Result := 0;
  for i := 0 to Length(der) - Length(P256) do
  begin
    matches := True;
    for j := 0 to High(P256) do if der[i + j] <> P256[j] then matches := False;
    if matches then Exit(32);
  end;
  for i := 0 to Length(der) - Length(P384) do
  begin
    matches := True;
    for j := 0 to High(P384) do if der[i + j] <> P384[j] then matches := False;
    if matches then Exit(48);
  end;
end;

procedure ScanDer(const der: TBytes; start, finish, depth: Integer; var scalar, point: TBytes);
var tag, length_, count, pos, j: Integer;
begin
  if depth > 32 then raise EArgumentException.Create(SASN1NestingIsTooDeep);
  pos := start;
  while pos < finish do
  begin
    if finish - pos < 2 then raise EArgumentException.Create(SIncompleteASN1Element);
    tag := der[pos]; Inc(pos); length_ := der[pos]; Inc(pos);
    if (length_ and $80) <> 0 then
    begin
      count := length_ and $7F;
      if (count < 1) or (count > 4) or (count > finish - pos) then raise EArgumentException.Create(SInvalidASN1Length);
      length_ := 0;
      for j := 1 to count do
      begin
        if length_ > (MaxInt shr 8) then raise EArgumentException.Create(SASN1LengthOverflow);
        length_ := (length_ shl 8) or der[pos]; Inc(pos);
      end;
    end;
    if length_ > finish - pos then raise EArgumentException.Create(SIncompleteASN1Contents);
    if (tag = 4) and (length_ in [32, 48]) and (Length(scalar) = 0) then scalar := Copy(der, pos, length_);
    if (tag = 3) and (length_ in [66, 98]) and (der[pos] = 0) and (der[pos + 1] = 4) then
      point := Copy(der, pos + 1, length_ - 1);
    if (tag and $20) <> 0 then ScanDer(der, pos, pos + length_, depth + 1, scalar, point)
    else if (tag = 4) and (length_ > 2) and (der[pos] = $30) then
      ScanDer(der, pos, pos + length_, depth + 1, scalar, point);
    Inc(pos, length_);
  end;
end;

class function TGXEcc.DecodePrivateKey(const der: TBytes): TGXEccKeyPair;
var scalar, point, derived: TBytes; j: Integer; difference: Byte;
begin
  scalar := nil; point := nil;
  ScanDer(der, 0, Length(der), 0, scalar, point);
  if Length(scalar) = 0 then raise EArgumentException.Create(SDERDoesNotContainASupportedECPrivateKey);
  if CurveSize(der) <> Length(scalar) then raise EArgumentException.Create(SInvalidOrUnsupportedECNamedCurve);
  derived := PublicKey(scalar);
  if Length(point) <> 0 then
  begin
    if Length(point) <> Length(derived) then raise EArgumentException.Create(SECPublicPrivateCurvesDoNotMatch);
    difference := 0;
    for j := 0 to Length(point) - 1 do difference := difference or (point[j] xor derived[j]);
    if difference <> 0 then raise EArgumentException.Create(SECPublicPrivateKeysDoNotMatch);
  end;
  Result.PrivateKey := scalar;
  Result.PublicKey := derived;
  Result.PrivatePublicKey := derived;
end;

class function TGXEcc.DecodePublicKey(const der: TBytes): TBytes;
var scalar, point, signature: TBytes;
begin
  scalar := nil; point := nil;
  ScanDer(der, 0, Length(der), 0, scalar, point);
  if Length(point) = 0 then raise EArgumentException.Create(SDERDoesNotContainASupportedECPublicKey);
  if CurveSize(der) <> (Length(point) - 1) div 2 then raise EArgumentException.Create(SInvalidOrUnsupportedECNamedCurve);
  SetLength(signature, Length(point) - 1);
  Verify(point, nil, signature);
  Result := point;
end;

class function TGXEcc.PemToDer(const pem: string): TBytes;
const Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
var text: string; i, first, last, bits, value, digit, count: Integer; padding: Boolean;
begin
  first := Pos('-----BEGIN ', pem);
  if first = 0 then text := pem
  else
  begin
    first := Pos('-----', Copy(pem, first + 11, MaxInt)) + first + 15;
    last := Pos('-----END ', pem);
    if (last = 0) or (last < first) then raise EArgumentException.Create(SInvalidPEMFraming);
    text := Copy(pem, first, last - first);
  end;
  SetLength(Result, Length(text) div 4 * 3 + 3);
  bits := 0; value := 0; count := 0; padding := False;
  for i := 1 to Length(text) do
  begin
    if text[i] in [#9, #10, #13, ' '] then Continue;
    if text[i] = '=' then begin padding := True; Continue; end;
    digit := Pos(text[i], Alphabet) - 1;
    if padding or (digit < 0) then raise EArgumentException.Create(SInvalidPEMBase64Data);
    value := ((value shl 6) or digit) and $FFFFFF; Inc(bits, 6);
    if bits >= 8 then begin Dec(bits, 8); Result[count] := Byte(value shr bits); Inc(count); end;
  end;
  if (bits >= 6) or ((value and ((1 shl bits) - 1)) <> 0) then raise EArgumentException.Create(SInvalidPEMBase64Length);
  SetLength(Result, count);
end;

{$IFDEF MSWINDOWS}
type
  TCryptoHandle = Pointer;
function BCryptOpenAlgorithmProvider(out algorithm: TCryptoHandle; name, provider: PWideChar; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptCloseAlgorithmProvider(algorithm: TCryptoHandle; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptImportKeyPair(algorithm, importKey: TCryptoHandle; blobType: PWideChar; out key: TCryptoHandle; data: Pointer; size, flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptDestroyKey(key: TCryptoHandle): LongInt; stdcall; external 'bcrypt.dll';
function BCryptExportKey(key, exportKey: TCryptoHandle; blobType: PWideChar; output: Pointer;
  outputSize: Cardinal; out resultSize: Cardinal; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptCreateHash(algorithm: TCryptoHandle; out hash: TCryptoHandle; obj: Pointer; objSize: Cardinal; secret: Pointer; secretSize, flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptHashData(hash: TCryptoHandle; data: Pointer; size, flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptFinishHash(hash: TCryptoHandle; data: Pointer; size, flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptDestroyHash(hash: TCryptoHandle): LongInt; stdcall; external 'bcrypt.dll';
function BCryptSignHash(key: TCryptoHandle; padding, hash: Pointer; hashSize: Cardinal; signature: Pointer; signatureSize: Cardinal; out resultSize: Cardinal; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptVerifySignature(key: TCryptoHandle; padding, hash: Pointer; hashSize: Cardinal; signature: Pointer; signatureSize, flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptSecretAgreement(privateKey, publicKey: TCryptoHandle; out secret: TCryptoHandle; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptDeriveKey(secret: TCryptoHandle; kdf: PWideChar; parameters, output: Pointer; outputSize: Cardinal; out resultSize: Cardinal; flags: Cardinal): LongInt; stdcall; external 'bcrypt.dll';
function BCryptDestroySecret(secret: TCryptoHandle): LongInt; stdcall; external 'bcrypt.dll';

procedure Check(status: LongInt);
begin
  if status < 0 then raise EArgumentException.Create(SNativeCryptographicOperationFailed + IntToHex(status, 8));
end;

function ImportKey(const publicKey, privateKey: TBytes; agreement: Boolean;
  out algorithm: TCryptoHandle): TCryptoHandle;
var size: Integer; magic: Cardinal; blob: TBytes; name, blobType: UnicodeString;
begin
  if (Length(publicKey) <> 65) and (Length(publicKey) <> 97) then raise EArgumentException.Create(SInvalidECCPublicKeyLength);
  if publicKey[0] <> 4 then raise EArgumentException.Create(SECCPublicKeyMustUseUncompressedSEC1Encoding);
  size := (Length(publicKey) - 1) div 2;
  if (Length(privateKey) <> 0) and (Length(privateKey) <> size) then raise EArgumentException.Create(SInvalidECCPrivateKeyLength);
  if agreement then begin name := 'ECDH_P'; magic := $314B4345; end
  else begin name := 'ECDSA_P'; magic := $31534345; end;
  if size = 32 then name := name + '256' else begin name := name + '384'; Inc(magic, $02000000); end;
  blobType := 'ECCPUBLICBLOB';
  if Length(privateKey) <> 0 then begin Inc(magic, $01000000); blobType := 'ECCPRIVATEBLOB'; end;
  Check(BCryptOpenAlgorithmProvider(algorithm, PWideChar(name), nil, 0));
  SetLength(blob, 8 + 2 * size + Length(privateKey));
  Move(magic, blob[0], 4); Move(size, blob[4], 4);
  Move(publicKey[1], blob[8], 2 * size);
  if Length(privateKey) <> 0 then Move(privateKey[0], blob[8 + 2 * size], size);
  try Check(BCryptImportKeyPair(algorithm, nil, PWideChar(blobType), Result, @blob[0], Length(blob), 0));
  except BCryptCloseAlgorithmProvider(algorithm, 0); algorithm := nil; raise; end;
  FillChar(blob[0], Length(blob), 0);
end;

class function TGXEcc.PublicKey(const privateKey: TBytes): TBytes;
var algorithm, key: TCryptoHandle; zeroPoint, blob: TBytes; count: Cardinal;
begin
  if (Length(privateKey) <> 32) and (Length(privateKey) <> 48) then raise EArgumentException.Create(SInvalidECCPrivateKeyLength);
  SetLength(zeroPoint, 1 + 2 * Length(privateKey)); zeroPoint[0] := 4;
  key := ImportKey(zeroPoint, privateKey, False, algorithm);
  try
    SetLength(blob, 8 + 2 * Length(privateKey));
    Check(BCryptExportKey(key, nil, 'ECCPUBLICBLOB', @blob[0], Length(blob), count, 0));
    if count <> Cardinal(Length(blob)) then raise EArgumentException.Create(SInvalidExportedECCKeyLength);
    SetLength(Result, Length(zeroPoint)); Result[0] := 4;
    Move(blob[8], Result[1], Length(Result) - 1);
  finally BCryptDestroyKey(key); BCryptCloseAlgorithmProvider(algorithm, 0); end;
end;

class function TGXEcc.Hash(const data: TBytes; publicKeySize: Integer): TBytes;
var algorithm, hash: TCryptoHandle; name: UnicodeString;
begin
  algorithm := nil; hash := nil;
  if publicKeySize = 65 then begin name := 'SHA256'; SetLength(Result, 32); end
  else if publicKeySize = 97 then begin name := 'SHA384'; SetLength(Result, 48); end
  else raise EArgumentException.Create(SInvalidECCPublicKeyLength);
  Check(BCryptOpenAlgorithmProvider(algorithm, PWideChar(name), nil, 0));
  try
    Check(BCryptCreateHash(algorithm, hash, nil, 0, nil, 0, 0));
    if Length(data) <> 0 then Check(BCryptHashData(hash, @data[0], Length(data), 0));
    Check(BCryptFinishHash(hash, @Result[0], Length(Result), 0));
  finally if hash <> nil then BCryptDestroyHash(hash); BCryptCloseAlgorithmProvider(algorithm, 0); end;
end;

class function TGXEcc.Sign(const publicKey, privateKey, data: TBytes): TBytes;
var algorithm, key: TCryptoHandle; digest: TBytes; count: Cardinal;
begin
  if Length(privateKey) = 0 then raise EArgumentException.Create(SMissingECCPrivateKey);
  digest := Hash(data, Length(publicKey));
  key := ImportKey(publicKey, privateKey, False, algorithm);
  try
    SetLength(Result, Length(publicKey) - 1);
    Check(BCryptSignHash(key, nil, @digest[0], Length(digest), @Result[0], Length(Result), count, 0));
    SetLength(Result, count);
  finally BCryptDestroyKey(key); BCryptCloseAlgorithmProvider(algorithm, 0); end;
end;

class function TGXEcc.Verify(const publicKey, data, signature: TBytes): Boolean;
var algorithm, key: TCryptoHandle; digest: TBytes; status: LongInt;
begin
  if Length(signature) <> Length(publicKey) - 1 then Exit(False);
  digest := Hash(data, Length(publicKey));
  key := ImportKey(publicKey, nil, False, algorithm);
  try
    status := BCryptVerifySignature(key, nil, @digest[0], Length(digest), @signature[0], Length(signature), 0);
    if Cardinal(status) = $C000A000 then Exit(False);
    Check(status); Result := True;
  finally BCryptDestroyKey(key); BCryptCloseAlgorithmProvider(algorithm, 0); end;
end;

class function TGXEcc.SharedSecret(const publicKey, privateKey, peerPublicKey: TBytes): TBytes;
var algorithm, peerAlgorithm, key, peer, secret: TCryptoHandle; count: Cardinal; j: Integer; v: Byte;
begin
  if Length(publicKey) <> Length(peerPublicKey) then raise EArgumentException.Create(SECCCurvesDoNotMatch);
  if Length(privateKey) = 0 then raise EArgumentException.Create(SMissingECCPrivateKey);
  key := ImportKey(publicKey, privateKey, True, algorithm);
  peer := nil; secret := nil; peerAlgorithm := nil;
  try
    peer := ImportKey(peerPublicKey, nil, True, peerAlgorithm);
    Check(BCryptSecretAgreement(key, peer, secret, 0));
    SetLength(Result, Length(privateKey));
    Check(BCryptDeriveKey(secret, 'TRUNCATE', nil, @Result[0], Length(Result), count, 0));
    SetLength(Result, count);
    for j := 0 to Length(Result) div 2 - 1 do
    begin v := Result[j]; Result[j] := Result[Length(Result) - j - 1]; Result[Length(Result) - j - 1] := v; end;
  finally
    if secret <> nil then BCryptDestroySecret(secret);
    if peer <> nil then BCryptDestroyKey(peer);
    if peerAlgorithm <> nil then BCryptCloseAlgorithmProvider(peerAlgorithm, 0);
    BCryptDestroyKey(key); BCryptCloseAlgorithmProvider(algorithm, 0);
  end;
end;
{$ELSE}
{$IFDEF FPC}
{$ELSE}
{$MESSAGE ERROR 'The native ECC provider requires Windows or Free Pascal Unix.'}
{$ENDIF}

type
  TCurveNew = function(nid: Integer): Pointer; cdecl;
  TKeyFree = procedure(key: Pointer); cdecl;
  TOctetKey = function(key, bytes: Pointer; size: NativeUInt; context: Pointer): Integer; cdecl;
  TBigNumber = function(bytes: Pointer; size: Integer; result_: Pointer): Pointer; cdecl;
  TSetPrivate = function(key, number: Pointer): Integer; cdecl;
  TSign = function(type_: Integer; digest: Pointer; size: Integer; signature: Pointer; out count: Cardinal; key: Pointer): Integer; cdecl;
  TVerify = function(type_: Integer; digest: Pointer; size: Integer; signature: Pointer; count: Integer; key: Pointer): Integer; cdecl;
  TGetPoint = function(key: Pointer): Pointer; cdecl;
  TPointMultiply = function(group_, point, scalar, otherPoint, otherScalar, context: Pointer): Integer; cdecl;
  TPointOctets = function(group_, point: Pointer; form: Integer; output: Pointer; size: NativeUInt; context: Pointer): NativeUInt; cdecl;
  TAgreement = function(output: Pointer; size: NativeUInt; point, key, kdf: Pointer): Integer; cdecl;
  THash = function(data: Pointer; size: NativeUInt; output: Pointer): Pointer; cdecl;
  TOpenSSL = record
    Library_: TLibHandle;
    NewKey: TCurveNew;
    FreeKey, FreeNumber: TKeyFree;
    OctetKey: TOctetKey;
    Number: TBigNumber;
    SetPrivate: TSetPrivate;
    Sign: TSign;
    Verify: TVerify;
    GetPoint: TGetPoint;
    GetGroup, NewPoint: TGetPoint;
    FreePoint: TKeyFree;
    PointMultiply: TPointMultiply;
    PointOctets: TPointOctets;
    Agreement: TAgreement;
    Hash256, Hash384: THash;
  end;

procedure OpenProvider(out api: TOpenSSL);
  function Symbol(const name: AnsiString): Pointer;
  begin
    Result := GetProcedureAddress(api.Library_, name);
    if Result = nil then raise EArgumentException.Create(SMissingOpenSSLFunction + string(name));
  end;
begin
  FillChar(api, SizeOf(api), 0);
  api.Library_ := LoadLibrary('libcrypto.so.3');
  if api.Library_ = NilHandle then api.Library_ := LoadLibrary('libcrypto.so.1.1');
  if api.Library_ = NilHandle then api.Library_ := LoadLibrary('libcrypto.so');
  if api.Library_ = NilHandle then api.Library_ := LoadLibrary('libcrypto.dylib');
  if api.Library_ = NilHandle then raise EArgumentException.Create(STheSystemOpenSSLLibcryptoProviderIsUnavailable);
  try
    api.NewKey := TCurveNew(Symbol('EC_KEY_new_by_curve_name'));
    api.FreeKey := TKeyFree(Symbol('EC_KEY_free'));
    api.OctetKey := TOctetKey(Symbol('EC_KEY_oct2key'));
    api.Number := TBigNumber(Symbol('BN_bin2bn'));
    api.FreeNumber := TKeyFree(Symbol('BN_clear_free'));
    api.SetPrivate := TSetPrivate(Symbol('EC_KEY_set_private_key'));
    api.Sign := TSign(Symbol('ECDSA_sign'));
    api.Verify := TVerify(Symbol('ECDSA_verify'));
    api.GetPoint := TGetPoint(Symbol('EC_KEY_get0_public_key'));
    api.GetGroup := TGetPoint(Symbol('EC_KEY_get0_group'));
    api.NewPoint := TGetPoint(Symbol('EC_POINT_new'));
    api.FreePoint := TKeyFree(Symbol('EC_POINT_free'));
    api.PointMultiply := TPointMultiply(Symbol('EC_POINT_mul'));
    api.PointOctets := TPointOctets(Symbol('EC_POINT_point2oct'));
    api.Agreement := TAgreement(Symbol('ECDH_compute_key'));
    api.Hash256 := THash(Symbol('SHA256'));
    api.Hash384 := THash(Symbol('SHA384'));
  except UnloadLibrary(api.Library_); raise; end;
end;

function ImportKey(const api: TOpenSSL; const publicKey, privateKey: TBytes): Pointer;
var size, nid: Integer; number: Pointer;
begin
  if (Length(publicKey) <> 65) and (Length(publicKey) <> 97) then raise EArgumentException.Create(SInvalidECCPublicKeyLength);
  if publicKey[0] <> 4 then raise EArgumentException.Create(SECCPublicKeyMustUseUncompressedSEC1Encoding);
  size := (Length(publicKey) - 1) div 2;
  if (Length(privateKey) <> 0) and (Length(privateKey) <> size) then raise EArgumentException.Create(SInvalidECCPrivateKeyLength);
  if size = 32 then nid := 415 else nid := 715;
  Result := api.NewKey(nid);
  if Result = nil then raise EArgumentException.Create(SUnableToAllocateAnOpenSSLECKey);
  try
    if api.OctetKey(Result, @publicKey[0], Length(publicKey), nil) <> 1 then raise EArgumentException.Create(SInvalidECCPublicPoint);
    if Length(privateKey) <> 0 then
    begin
      number := api.Number(@privateKey[0], size, nil);
      if number = nil then raise EArgumentException.Create(SUnableToAllocateAnECCPrivateScalar);
      try
        if api.SetPrivate(Result, number) <> 1 then raise EArgumentException.Create(SInvalidECCPrivateScalar);
      finally api.FreeNumber(number); end;
    end;
  except api.FreeKey(Result); raise; end;
end;

class function TGXEcc.PublicKey(const privateKey: TBytes): TBytes;
var api: TOpenSSL; key, group_, point, scalar: Pointer; nid: Integer;
begin
  if Length(privateKey) = 32 then nid := 415
  else if Length(privateKey) = 48 then nid := 715
  else raise EArgumentException.Create(SInvalidECCPrivateKeyLength);
  OpenProvider(api); key := nil; point := nil; scalar := nil;
  try
    key := api.NewKey(nid);
    if key = nil then raise EArgumentException.Create(SUnableToAllocateAnOpenSSLECKey);
    group_ := api.GetGroup(key);
    point := api.NewPoint(group_);
    scalar := api.Number(@privateKey[0], Length(privateKey), nil);
    if (point = nil) or (scalar = nil) then raise EArgumentException.Create(SUnableToAllocateAnECPoint);
    if api.PointMultiply(group_, point, scalar, nil, nil, nil) <> 1 then raise EArgumentException.Create(SInvalidECCPrivateScalar);
    SetLength(Result, 1 + 2 * Length(privateKey));
    if api.PointOctets(group_, point, 4, @Result[0], Length(Result), nil) <> NativeUInt(Length(Result)) then
      raise EArgumentException.Create(SUnableToExportAnECCPublicPoint);
  finally
    if scalar <> nil then api.FreeNumber(scalar);
    if point <> nil then api.FreePoint(point);
    if key <> nil then api.FreeKey(key);
    UnloadLibrary(api.Library_);
  end;
end;

class function TGXEcc.Hash(const data: TBytes; publicKeySize: Integer): TBytes;
var api: TOpenSSL; input: Pointer;
begin
  if publicKeySize = 65 then SetLength(Result, 32)
  else if publicKeySize = 97 then SetLength(Result, 48)
  else raise EArgumentException.Create(SInvalidECCPublicKeyLength);
  input := nil;
  if Length(data) <> 0 then input := @data[0];
  OpenProvider(api);
  try
    if publicKeySize = 65 then api.Hash256(input, Length(data), @Result[0])
    else api.Hash384(input, Length(data), @Result[0]);
  finally UnloadLibrary(api.Library_); end;
end;

class function TGXEcc.Sign(const publicKey, privateKey, data: TBytes): TBytes;
var api: TOpenSSL; key: Pointer; digest, der: TBytes; count: Cardinal;
    pos, length_, size, j: Integer;
begin
  if Length(privateKey) = 0 then raise EArgumentException.Create(SMissingECCPrivateKey);
  digest := Hash(data, Length(publicKey));
  OpenProvider(api);
  key := nil;
  try
    key := ImportKey(api, publicKey, privateKey);
    SetLength(der, 2 * Length(privateKey) + 10);
    if api.Sign(0, @digest[0], Length(digest), @der[0], count, key) <> 1 then raise EArgumentException.Create(SOpenSSLECDSASigningFailed);
    if (count < 6) or (der[0] <> $30) or (der[1] <> count - 2) then raise EArgumentException.Create(SInvalidECDSADERSignature);
    size := Length(privateKey); SetLength(Result, 2 * size); pos := 2;
    for j := 0 to 1 do
    begin
      if der[pos] <> 2 then raise EArgumentException.Create(SInvalidECDSAInteger);
      Inc(pos); length_ := der[pos]; Inc(pos);
      if (length_ > size) and (der[pos] = 0) then begin Inc(pos); Dec(length_); end;
      if (length_ < 1) or (length_ > size) or (length_ > Integer(count) - pos) then raise EArgumentException.Create(SInvalidECDSAIntegerLength);
      Move(der[pos], Result[j * size + size - length_], length_); Inc(pos, length_);
    end;
  finally if key <> nil then api.FreeKey(key); UnloadLibrary(api.Library_); end;
end;

class function TGXEcc.Verify(const publicKey, data, signature: TBytes): Boolean;
var api: TOpenSSL; key: Pointer; digest, der: TBytes; size, j, pos, start, count, status: Integer;
begin
  if Length(signature) <> Length(publicKey) - 1 then Exit(False);
  digest := Hash(data, Length(publicKey));
  size := Length(signature) div 2; SetLength(der, 2 * size + 8); pos := 2;
  for j := 0 to 1 do
  begin
    start := j * size;
    while (start < (j + 1) * size - 1) and (signature[start] = 0) do Inc(start);
    count := (j + 1) * size - start;
    der[pos] := 2; Inc(pos);
    der[pos] := count + Ord((signature[start] and $80) <> 0); Inc(pos);
    if (signature[start] and $80) <> 0 then begin der[pos] := 0; Inc(pos); end;
    Move(signature[start], der[pos], count); Inc(pos, count);
  end;
  der[0] := $30; der[1] := pos - 2; SetLength(der, pos);
  OpenProvider(api); key := nil;
  try
    key := ImportKey(api, publicKey, nil);
    status := api.Verify(0, @digest[0], Length(digest), @der[0], Length(der), key);
    if status < 0 then raise EArgumentException.Create(SOpenSSLECDSAVerificationFailed);
    Result := status = 1;
  finally if key <> nil then api.FreeKey(key); UnloadLibrary(api.Library_); end;
end;

class function TGXEcc.SharedSecret(const publicKey, privateKey, peerPublicKey: TBytes): TBytes;
var api: TOpenSSL; key, peer: Pointer; count: Integer;
begin
  if Length(publicKey) <> Length(peerPublicKey) then raise EArgumentException.Create(SECCCurvesDoNotMatch);
  if Length(privateKey) = 0 then raise EArgumentException.Create(SMissingECCPrivateKey);
  SetLength(Result, Length(privateKey));
  OpenProvider(api); key := nil; peer := nil;
  try
    key := ImportKey(api, publicKey, privateKey);
    peer := ImportKey(api, peerPublicKey, nil);
    count := api.Agreement(@Result[0], Length(Result), api.GetPoint(peer), key, nil);
    if count <> Length(Result) then raise EArgumentException.Create(SOpenSSLECDHDerivationFailed);
  finally
    if peer <> nil then api.FreeKey(peer);
    if key <> nil then api.FreeKey(key);
    UnloadLibrary(api.Library_);
  end;
end;

{$ENDIF}

end.
