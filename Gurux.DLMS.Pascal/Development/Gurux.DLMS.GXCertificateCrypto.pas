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

/// Software cryptography for DLMS suites 1 and 2.
unit Gurux.DLMS.GXCertificateCrypto;

interface

uses SysUtils;

type
  /// Stateless DLMS P-256 and P-384 operations. Inputs are borrowed.
  /// Scalars are big-endian and points use the uncompressed SEC1 format.
  /// Invalid keys or entropy failures raise exceptions during private operations.
  TGXCertificateCrypto = class
  public
    /// Return the 32-byte SHA-256 digest of Data for certificate pinning.
    class function Fingerprint(const Data: TBytes): TBytes; static;
    /// Return the 48-byte SHA-384 digest of Data for Security Suite 2.
    class function Sha384(const Data: TBytes): TBytes; static;
    /// Derive the 65- or 97-byte public point from a 32- or 48-byte Secret.
    class function PublicPoint(const Secret: TBytes): TBytes; static;
    /// Check the local Key and Secret and return the shared X coordinate for Peer.
    class function Agreement(const Key,Secret,Peer: TBytes): TBytes; static;
    /// Sign Data with the matching Key and Secret. Return fixed-width r followed by s.
    class function Sign(const Key,Secret,Data: TBytes): TBytes; static;
    /// Return True for a correctly encoded point on a supported DLMS curve.
    class function ValidPoint(const Key: TBytes): Boolean; static;
    /// Verify the fixed-width Signature over Data using the public point Key.
    class function Verify(const Key, Data, Signature: TBytes): Boolean; static;
  end;

implementation

uses GXByteBuffer, Gurux.GXSha256, Gurux.DLMS.Random;

{$Q-}
{$R-}

class function TGXCertificateCrypto.Fingerprint(const Data: TBytes): TBytes;
var B: TGXByteBuffer;
begin
  B := TGXByteBuffer.Create(Data);
  try Result := TGXSha256.Encrypt(B); finally B.Free; end;
end;

function Rotate(X: UInt64; N: Integer): UInt64;
begin
  Result := (X shr N) or (X shl (64 - N));
end;

// SHA-384 for the signed TBSCertificate. Constants match GXDLMSSha384.
class function TGXCertificateCrypto.Sha384(const Data: TBytes): TBytes;
const
  RoundK: array[0..79] of UInt64 = (
    UInt64($428a2f98d728ae22), UInt64($7137449123ef65cd), UInt64($b5c0fbcfec4d3b2f),
    UInt64($e9b5dba58189dbbc), UInt64($3956c25bf348b538), UInt64($59f111f1b605d019),
    UInt64($923f82a4af194f9b), UInt64($ab1c5ed5da6d8118), UInt64($d807aa98a3030242),
    UInt64($12835b0145706fbe), UInt64($243185be4ee4b28c), UInt64($550c7dc3d5ffb4e2),
    UInt64($72be5d74f27b896f), UInt64($80deb1fe3b1696b1), UInt64($9bdc06a725c71235),
    UInt64($c19bf174cf692694), UInt64($e49b69c19ef14ad2), UInt64($efbe4786384f25e3),
    UInt64($0fc19dc68b8cd5b5), UInt64($240ca1cc77ac9c65), UInt64($2de92c6f592b0275),
    UInt64($4a7484aa6ea6e483), UInt64($5cb0a9dcbd41fbd4), UInt64($76f988da831153b5),
    UInt64($983e5152ee66dfab), UInt64($a831c66d2db43210), UInt64($b00327c898fb213f),
    UInt64($bf597fc7beef0ee4), UInt64($c6e00bf33da88fc2), UInt64($d5a79147930aa725),
    UInt64($06ca6351e003826f), UInt64($142929670a0e6e70), UInt64($27b70a8546d22ffc),
    UInt64($2e1b21385c26c926), UInt64($4d2c6dfc5ac42aed), UInt64($53380d139d95b3df),
    UInt64($650a73548baf63de), UInt64($766a0abb3c77b2a8), UInt64($81c2c92e47edaee6),
    UInt64($92722c851482353b), UInt64($a2bfe8a14cf10364), UInt64($a81a664bbc423001),
    UInt64($c24b8b70d0f89791), UInt64($c76c51a30654be30), UInt64($d192e819d6ef5218),
    UInt64($d69906245565a910), UInt64($f40e35855771202a), UInt64($106aa07032bbd1b8),
    UInt64($19a4c116b8d2d0c8), UInt64($1e376c085141ab53), UInt64($2748774cdf8eeb99),
    UInt64($34b0bcb5e19b48a8), UInt64($391c0cb3c5c95a63), UInt64($4ed8aa4ae3418acb),
    UInt64($5b9cca4f7763e373), UInt64($682e6ff3d6b2b8a3), UInt64($748f82ee5defb2fc),
    UInt64($78a5636f43172f60), UInt64($84c87814a1f0ab72), UInt64($8cc702081a6439ec),
    UInt64($90befffa23631e28), UInt64($a4506cebde82bde9), UInt64($bef9a3f7b2c67915),
    UInt64($c67178f2e372532b), UInt64($ca273eceea26619c), UInt64($d186b8c721c0c207),
    UInt64($eada7dd6cde0eb1e), UInt64($f57d4f7fee6ed178), UInt64($06f067aa72176fba),
    UInt64($0a637dc5a2c898a6), UInt64($113f9804bef90dae), UInt64($1b710b35131c471b),
    UInt64($28db77f523047d84), UInt64($32caab7b40c72493), UInt64($3c9ebe0a15c9bebc),
    UInt64($431d67c49c100d4c), UInt64($4cc5d4becb3e42b6), UInt64($597f299cfc657e2a),
    UInt64($5fcb6fab3ad6faec), UInt64($6c44198c4a475817));
  Initial: array[0..7] of UInt64 = (
    UInt64($cbbb9d5dc1059ed8), UInt64($629a292a367cd507), UInt64($9159015a3070dd17),
    UInt64($152fecd8f70e5939), UInt64($67332667ffc00b31), UInt64($8eb44a8768581511),
    UInt64($db0c2e0d64f98fa7), UInt64($47b5481dbefa4fa4));
var
  State, V: array[0..7] of UInt64;
  W: array[0..79] of UInt64;
  Buf: TBytes;
  I, J, Offset: Integer;
  A, B, T1, T2: UInt64;
begin
  for I := 0 to 7 do State[I] := Initial[I];
  Buf := Copy(Data, 0, Length(Data));
  SetLength(Buf, ((Length(Data) + 144) div 128) * 128);
  Buf[Length(Data)] := $80;
  for I := 0 to 7 do Buf[High(Buf)-I] := Byte((UInt64(Length(Data)) shl 3) shr (8*I));
  Offset := 0;
  while Offset < Length(Buf) do
  begin
    for I := 0 to 15 do
    begin
      W[I] := 0;
      for J := 0 to 7 do W[I] := (W[I] shl 8) or Buf[Offset+8*I+J];
    end;
    for I := 16 to 79 do
    begin
      A := W[I-15];
      B := W[I-2];
      W[I] := W[I-16] + W[I-7] + (Rotate(A,1) xor Rotate(A,8) xor (A shr 7))
        + (Rotate(B,19) xor Rotate(B,61) xor (B shr 6));
    end;
    V := State;
    for I := 0 to 79 do
    begin
      A := V[0];
      B := V[4];
      T1 := V[7] + (Rotate(B,14) xor Rotate(B,18) xor Rotate(B,41))
        + ((B and V[5]) xor ((not B) and V[6])) + RoundK[I] + W[I];
      T2 := (Rotate(A,28) xor Rotate(A,34) xor Rotate(A,39))
        + ((A and V[1]) xor (A and V[2]) xor (V[1] and V[2]));
      for J := 7 downto 1 do V[J] := V[J-1];
      V[4] := V[4] + T1;
      V[0] := T1 + T2;
    end;
    for I := 0 to 7 do State[I] := State[I] + V[I];
    Inc(Offset, 128);
  end;
  SetLength(Result, 48);
  for I := 0 to 47 do Result[I] := Byte(State[I div 8] shr (56-8*(I mod 8)));
end;

type
  // Little-endian base 2^16 limbs. The extra limb holds addition carry.
  TNumber = array[0..24] of Cardinal;
  TPoint = record X,Y,Z: TNumber; end;
  TField = record
    Modulus, One: TNumber;
    Count: Integer;
    Factor: Cardinal;
  end;

function Number(const Bytes: TBytes; Offset, Count: Integer): TNumber;
var I: Integer;
begin
  FillChar(Result, SizeOf(Result), 0);
  for I := 0 to Count div 2 - 1 do
    Result[I] := Bytes[Offset+Count-1-2*I] or (Cardinal(Bytes[Offset+Count-2-2*I]) shl 8);
end;

function HexNumber(const S: string): TNumber;
var I: Integer;
begin
  FillChar(Result, SizeOf(Result), 0);
  for I := 0 to Length(S) div 4 - 1 do
    Result[I] := StrToInt('$' + Copy(S, Length(S)-4*I-3, 4));
end;

function Compare(const A,B: TNumber): Integer;
var I: Integer;
begin
  for I := High(A) downto 0 do
    if A[I] <> B[I] then Exit(Integer(A[I]) - Integer(B[I]));
  Result := 0;
end;

function IsZero(const A: TNumber): Boolean;
var I: Integer;
begin
  for I := 0 to High(A) do if A[I] <> 0 then Exit(False);
  Result := True;
end;

function Plus(const A,B: TNumber): TNumber;
var I: Integer; C: Cardinal;
begin
  C := 0;
  for I := 0 to High(A) do
  begin
    C := A[I] + B[I] + (C shr 16);
    Result[I] := C and $FFFF;
  end;
end;

function Minus(const A,B: TNumber): TNumber;
var I: Integer; C: Cardinal;
begin
  C := 0;
  for I := 0 to High(A) do
  begin
    C := A[I] - B[I] - (C shr 31);
    Result[I] := C and $FFFF;
  end;
end;

function Add(const F: TField; const A,B: TNumber): TNumber;
begin
  Result := Plus(A,B);
  if Compare(Result,F.Modulus) >= 0 then Result := Minus(Result,F.Modulus);
end;

function Sub(const F: TField; const A,B: TNumber): TNumber;
begin
  if Compare(A,B) < 0 then Result := Minus(Plus(A,F.Modulus),B)
  else Result := Minus(A,B);
end;

function Encode(const F: TField; const A: TNumber): TNumber;
var I: Integer;
begin
  Result := A;
  if Compare(Result,F.Modulus) >= 0 then Result := Minus(Result,F.Modulus);
  for I := 1 to 16*F.Count do Result := Add(F,Result,Result);
end;

function Field(const M: TNumber; Width: Integer): TField;
var I: Integer; U: TNumber;
begin
  Result.Modulus := M;
  Result.Count := Width div 2;
  Result.Factor := 1;
  for I := 1 to 4 do
    Result.Factor := Result.Factor * (2 - M[0]*Result.Factor);
  Result.Factor := (0 - Result.Factor) and $FFFF;
  FillChar(U,SizeOf(U),0);
  U[0] := 1;
  Result.One := Encode(Result,U);
end;

// Montgomery multiplication, radix 2^(16*Count).
function Mul(const F: TField; const A,B: TNumber): TNumber;
var I,J: Integer; T: array[0..25] of Cardinal; C,M: Cardinal;
begin
  FillChar(T,SizeOf(T),0);
  for I := 0 to F.Count-1 do
  begin
    C := 0;
    for J := 0 to F.Count-1 do
    begin
      C := T[J] + A[J]*B[I] + (C shr 16);
      T[J] := C and $FFFF;
    end;
    C := T[F.Count] + (C shr 16);
    T[F.Count] := C and $FFFF;
    T[F.Count+1] := C shr 16;
    M := (T[0]*F.Factor) and $FFFF;
    C := T[0] + M*F.Modulus[0];
    for J := 1 to F.Count-1 do
    begin
      C := T[J] + M*F.Modulus[J] + (C shr 16);
      T[J-1] := C and $FFFF;
    end;
    C := T[F.Count] + (C shr 16);
    T[F.Count-1] := C and $FFFF;
    T[F.Count] := T[F.Count+1] + (C shr 16);
  end;
  FillChar(Result,SizeOf(Result),0);
  Move(T[0],Result[0],(F.Count+1)*SizeOf(Cardinal));
  if Compare(Result,F.Modulus) >= 0 then Result := Minus(Result,F.Modulus);
end;

function Decode(const F: TField; const A: TNumber): TNumber;
var U: TNumber;
begin
  FillChar(U,SizeOf(U),0);
  U[0] := 1;
  Result := Mul(F,A,U);
end;

function Bit(const A: TNumber; I: Integer): Boolean;
begin
  Result := (A[I div 16] and (1 shl (I mod 16))) <> 0;
end;

function Inverse(const F: TField; const A: TNumber): TNumber;
var E: TNumber; I: Integer;
begin
  E := F.Modulus;
  Dec(E[0],2);
  Result := F.One;
  for I := 16*F.Count-1 downto 0 do
  begin
    Result := Mul(F,Result,Result);
    if Bit(E,I) then Result := Mul(F,Result,A);
  end;
end;

// Jacobian coordinates, a = -3 on both DLMS curves.
procedure Twice(const F: TField; var P: TPoint);
var Delta,Gamma,Beta,Alpha,T: TNumber;
begin
  if IsZero(P.Z) then Exit;
  Delta := Mul(F,P.Z,P.Z);
  Gamma := Mul(F,P.Y,P.Y);
  Beta := Mul(F,P.X,Gamma);
  Beta := Add(F,Beta,Beta);
  Beta := Add(F,Beta,Beta);
  T := Mul(F,Sub(F,P.X,Delta),Add(F,P.X,Delta));
  Alpha := Add(F,T,Add(F,T,T));
  T := Mul(F,P.Y,P.Z);
  P.Z := Add(F,T,T);
  P.X := Sub(F,Mul(F,Alpha,Alpha),Add(F,Beta,Beta));
  T := Mul(F,Gamma,Gamma);
  T := Add(F,T,T);
  T := Add(F,T,T);
  P.Y := Sub(F,Mul(F,Alpha,Sub(F,Beta,P.X)),Add(F,T,T));
end;

procedure AddAffine(const F: TField; var P: TPoint; const Q: TPoint);
var ZZ,H,R,HH,HHH,V: TNumber;
begin
  if IsZero(P.Z) then begin P := Q; Exit; end;
  ZZ := Mul(F,P.Z,P.Z);
  H := Sub(F,Mul(F,Q.X,ZZ),P.X);
  R := Sub(F,Mul(F,Q.Y,Mul(F,ZZ,P.Z)),P.Y);
  if IsZero(H) then
  begin
    if IsZero(R) then Twice(F,P) else FillChar(P,SizeOf(P),0);
    Exit;
  end;
  HH := Mul(F,H,H);
  HHH := Mul(F,H,HH);
  V := Mul(F,P.X,HH);
  P.X := Sub(F,Sub(F,Mul(F,R,R),HHH),Add(F,V,V));
  P.Y := Sub(F,Mul(F,R,Sub(F,V,P.X)),Mul(F,P.Y,HHH));
  P.Z := Mul(F,P.Z,H);
end;

procedure InitCurve(W: Integer; out F,N: TField; out G: TPoint; out B: TNumber);
begin
  if (W <> 32) and (W <> 48) then raise EArgumentException.Create('Invalid key length');
  if W = 32 then
  begin
    F := Field(HexNumber('FFFFFFFF00000001000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFF'),W);
    N := Field(HexNumber('FFFFFFFF00000000FFFFFFFFFFFFFFFFBCE6FAADA7179E84F3B9CAC2FC632551'),W);
    G.X := Encode(F,HexNumber('6B17D1F2E12C4247F8BCE6E563A440F277037D812DEB33A0F4A13945D898C296'));
    G.Y := Encode(F,HexNumber('4FE342E2FE1A7F9B8EE7EB4A7C0F9E162BCE33576B315ECECBB6406837BF51F5'));
    B := Encode(F,HexNumber('5AC635D8AA3A93E7B3EBBD55769886BC651D06B0CC53B0F63BCE3C3E27D2604B'));
  end
  else
  begin
    F := Field(HexNumber('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFFFF0000000000000000FFFFFFFF'),W);
    N := Field(HexNumber('FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFC7634D81F4372DDF581A0DB248B0A77AECEC196ACCC52973'),W);
    G.X := Encode(F,HexNumber('AA87CA22BE8B05378EB1C71EF320AD746E1D3B628BA79B9859F741E082542A385502F25DBF55296C3A545E3872760AB7'));
    G.Y := Encode(F,HexNumber('3617DE4A96262C6F5D9E98BF9292DC29F8F41DBD289A147CE9DA3113B5F0B8C00A60B1CE1D7E819D7A431D7C90EA0E5F'));
    B := Encode(F,HexNumber('B3312FA7E23EE7E4988E056BE3F82D19181D9C6EFE8141120314088F5013875AC656398D8A2ED19D2A85C8EDD3EC2AEF'));
  end;
  G.Z := F.One;
end;

function Curve(const Key: TBytes; out F,N: TField; out G,Q: TPoint): Boolean;
var W: Integer; B,T: TNumber;
begin
  Result := False;
  if not (Length(Key) in [65,97]) or (Key[0] <> 4) then Exit;
  W := Length(Key) div 2;
  InitCurve(W,F,N,G,B);
  Q.X := Number(Key,1,W);
  Q.Y := Number(Key,1+W,W);
  if (Compare(Q.X,F.Modulus) >= 0) or (Compare(Q.Y,F.Modulus) >= 0) then Exit;
  Q.X := Encode(F,Q.X);
  Q.Y := Encode(F,Q.Y);
  Q.Z := F.One;
  G.Z := F.One;
  T := Mul(F,Mul(F,Q.X,Q.X),Q.X);
  T := Sub(F,T,Add(F,Q.X,Add(F,Q.X,Q.X)));
  Result := Compare(Mul(F,Q.Y,Q.Y),Add(F,T,B)) = 0;
end;

function RandomScalar(const F: TField): TNumber;
var Raw: TBytes; Attempt: Integer;
begin
  for Attempt := 1 to 128 do
  begin
    Raw := SecureRandomBytes(F.Count*2);
    Result := Number(Raw,0,Length(Raw));
    FillChar(Raw[0],Length(Raw),0);
    if not IsZero(Result) and (Compare(Result,F.Modulus)<0) then Exit;
  end;
  raise EArgumentException.Create('Unable to sample a scalar');
end;

function Scalar(const N: TField; const Raw: TBytes): TNumber;
begin
  if Length(Raw) <> N.Count*2 then raise EArgumentException.Create('Invalid scalar length');
  Result := Number(Raw,0,Length(Raw));
  if IsZero(Result) or (Compare(Result,N.Modulus)>=0) then
    raise EArgumentException.Create('Invalid private scalar');
end;

procedure Store(const A: TNumber; var Raw: TBytes; Offset,Width: Integer);
var I: Integer;
begin
  for I := 0 to Width-1 do
    Raw[Offset+Width-I-1] := Byte(A[I div 2] shr (8*(I mod 2)));
end;

procedure SelectNumber(var A: TNumber; const B: TNumber; Mask: Cardinal);
var I: Integer;
begin
  for I := 0 to High(A) do A[I] := A[I] xor ((A[I] xor B[I]) and Mask);
end;

// Use a fixed number of rounds and randomized initial Jacobian coordinates.
function MultiplyPoint(const F,N: TField; const Q: TPoint; const D: TNumber): TPoint;
var
  I: Integer;
  K,Z,Z2: TNumber;
  Candidate: TPoint;
  Mask: Cardinal;
begin
  K := Plus(D,N.Modulus);
  SelectNumber(K,Plus(K,N.Modulus),K[N.Count]-1);
  Z := Encode(F,RandomScalar(F));
  Z2 := Mul(F,Z,Z);
  Result.X := Mul(F,Q.X,Z2);
  Result.Y := Mul(F,Q.Y,Mul(F,Z2,Z));
  Result.Z := Z;
  for I := N.Count*16-1 downto 0 do
  begin
    Twice(F,Result);
    Candidate := Result;
    AddAffine(F,Candidate,Q);
    Mask := 0-((K[I div 16] shr (I mod 16)) and 1);
    SelectNumber(Result.X,Candidate.X,Mask);
    SelectNumber(Result.Y,Candidate.Y,Mask);
    SelectNumber(Result.Z,Candidate.Z,Mask);
  end;
  if IsZero(Result.Z) then raise EArgumentException.Create('Invalid EC result');
  Z := Inverse(F,Result.Z);
  Z2 := Mul(F,Z,Z);
  Result.X := Decode(F,Mul(F,Result.X,Z2));
  Result.Y := Decode(F,Mul(F,Result.Y,Mul(F,Z2,Z)));
  FillChar(K,SizeOf(K),0);
end;

class function TGXCertificateCrypto.PublicPoint(const Secret: TBytes): TBytes;
var F,N: TField; G,P: TPoint; B: TNumber; W: Integer;
begin
  W := Length(Secret);
  InitCurve(W,F,N,G,B);
  P := MultiplyPoint(F,N,G,Scalar(N,Secret));
  SetLength(Result,2*W+1);
  Result[0] := 4;
  Store(P.X,Result,1,W);
  Store(P.Y,Result,1+W,W);
end;

procedure CheckPair(const Key,Secret: TBytes);
var Expected: TBytes;
begin
  Expected := TGXCertificateCrypto.PublicPoint(Secret);
  if (Length(Key) <> Length(Expected)) or not CompareMem(@Key[0],@Expected[0],Length(Key)) then
    raise EArgumentException.Create('Mismatched EC key pair');
end;

class function TGXCertificateCrypto.Agreement(const Key,Secret,Peer: TBytes): TBytes;
var F,N: TField; G,Q,P: TPoint;
begin
  CheckPair(Key,Secret);
  if (Length(Key) <> Length(Peer)) or not Curve(Peer,F,N,G,Q) then
    raise EArgumentException.Create('Invalid peer public key');
  P := MultiplyPoint(F,N,Q,Scalar(N,Secret));
  SetLength(Result,Length(Secret));
  Store(P.X,Result,0,Length(Result));
  FillChar(P,SizeOf(P),0);
end;

class function TGXCertificateCrypto.Sign(const Key,Secret,Data: TBytes): TBytes;
var
  F,N: TField;
  G,Q,P: TPoint;
  D,K,R,S,H: TNumber;
  Digest: TBytes;
  W,Attempt: Integer;
begin
  CheckPair(Key,Secret);
  if not Curve(Key,F,N,G,Q) then raise EArgumentException.Create('Invalid public point');
  W := Length(Secret);
  if W=32 then Digest := Fingerprint(Data) else Digest := Sha384(Data);
  H := Encode(N,Number(Digest,0,W));
  D := Encode(N,Scalar(N,Secret));
  try
    for Attempt := 1 to 128 do
    begin
      K := RandomScalar(N);
      P := MultiplyPoint(F,N,G,K);
      R := P.X;
      if Compare(R,N.Modulus)>=0 then R := Minus(R,N.Modulus);
      if IsZero(R) then Continue;
      S := Add(N,H,Mul(N,Encode(N,R),D));
      S := Decode(N,Mul(N,Inverse(N,Encode(N,K)),S));
      if IsZero(S) then Continue;
      SetLength(Result,2*W);
      Store(R,Result,0,W);
      Store(S,Result,W,W);
      Exit;
    end;
    raise EArgumentException.Create('Unable to sign');
  finally
    FillChar(D,SizeOf(D),0);
    FillChar(K,SizeOf(K),0);
  end;
end;

class function TGXCertificateCrypto.ValidPoint(const Key: TBytes): Boolean;
var F,N: TField; G,Q: TPoint;
begin
  Result := Curve(Key,F,N,G,Q);
end;

class function TGXCertificateCrypto.Verify(const Key, Data, Signature: TBytes): Boolean;
var
  F,N: TField;
  G,Q,P: TPoint;
  R,S,U,V,Z: TNumber;
  Digest: TBytes;
  W,I: Integer;
begin
  Result := False;
  if not Curve(Key,F,N,G,Q) then Exit;
  W := Length(Key) div 2;
  if Length(Signature) <> 2*W then Exit;
  R := Number(Signature,0,W);
  S := Number(Signature,W,W);
  if IsZero(R) or IsZero(S) or (Compare(R,N.Modulus) >= 0) or (Compare(S,N.Modulus) >= 0) then Exit;
  if W = 32 then Digest := Fingerprint(Data) else Digest := Sha384(Data);
  S := Inverse(N,Encode(N,S));
  U := Decode(N,Mul(N,Encode(N,Number(Digest,0,W)),S));
  V := Decode(N,Mul(N,Encode(N,R),S));
  FillChar(P,SizeOf(P),0);
  for I := W*8-1 downto 0 do
  begin
    Twice(F,P);
    if Bit(U,I) then AddAffine(F,P,G);
    if Bit(V,I) then AddAffine(F,P,Q);
  end;
  if IsZero(P.Z) then Exit;
  Z := Inverse(F,P.Z);
  V := Decode(F,Mul(F,P.X,Mul(F,Z,Z)));
  if Compare(V,N.Modulus) >= 0 then V := Minus(V,N.Modulus);
  Result := Compare(V,R) = 0;
end;

end.
