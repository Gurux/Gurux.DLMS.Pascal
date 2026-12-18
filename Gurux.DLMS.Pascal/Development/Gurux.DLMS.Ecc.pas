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

/// Elliptic curve keys and DLMS signing, verification and key agreement.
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
  /// Public point validation and ECDSA verification use Gurux Pascal code.
  /// The operating system provides entropy for random scalars.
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

uses Gurux.DLMS.GXCertificateCrypto;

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
  SInvalidECCPublicKeyLength = 'Invalid ECC public key length.';
  SInvalidECCPublicPoint = 'Invalid ECC public point.';
  SInvalidECDSAInteger = 'Invalid ECDSA integer.';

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
var scalar, point: TBytes;
begin
  scalar := nil; point := nil;
  ScanDer(der, 0, Length(der), 0, scalar, point);
  if Length(point) = 0 then raise EArgumentException.Create(SDERDoesNotContainASupportedECPublicKey);
  if CurveSize(der) <> (Length(point) - 1) div 2 then raise EArgumentException.Create(SInvalidOrUnsupportedECNamedCurve);
  if not TGXCertificateCrypto.ValidPoint(point) then raise EArgumentException.Create(SInvalidECCPublicPoint);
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

class function TGXEcc.Hash(const data: TBytes; publicKeySize: Integer): TBytes;
begin
  case publicKeySize of
    65: Result := TGXCertificateCrypto.Fingerprint(data);
    97: Result := TGXCertificateCrypto.Sha384(data);
  else
    raise EArgumentException.Create(SInvalidECCPublicKeyLength);
  end;
end;

class function TGXEcc.Verify(const publicKey, data, signature: TBytes): Boolean;
begin
  Result := TGXCertificateCrypto.Verify(publicKey, data, signature);
end;

class function TGXEcc.PublicKey(const privateKey: TBytes): TBytes;
begin
  Result := TGXCertificateCrypto.PublicPoint(privateKey);
end;

class function TGXEcc.Sign(const publicKey, privateKey, data: TBytes): TBytes;
begin
  Result := TGXCertificateCrypto.Sign(publicKey,privateKey,data);
end;

class function TGXEcc.SharedSecret(const publicKey, privateKey, peerPublicKey: TBytes): TBytes;
begin
  Result := TGXCertificateCrypto.Agreement(publicKey,privateKey,peerPublicKey);
end;

end.
