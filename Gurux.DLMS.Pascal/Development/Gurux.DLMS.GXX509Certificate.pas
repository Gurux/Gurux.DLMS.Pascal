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

unit Gurux.DLMS.GXX509Certificate;

interface

uses SysUtils;

type
  TGXX509Certificate = class
  public
    // Green Book Ed. 12, B.1. Plain signatures have two 32 or 48 byte scalars.
    class function EncodeSignature(const Plain: TBytes): TBytes; static;
    class function DecodeSignature(const Der: TBytes; Width: Integer): TBytes; static;
    // Check the DER ECDSA pair in a signed X.509 certificate or PKCS#10 request.
    class function HasValidSignatureEncoding(const Data: TBytes): Boolean; static;
    // Return the DER Extension, including its ID, critical flag and extnValue.
    class function EncodeBasicConstraints(IsCA: Boolean): TBytes; static;
    // Read cA from a complete DER certificate, with FALSE as the default.
    class function IsCA(const Certificate: TBytes): Boolean; static;
    {$IFDEF MSWINDOWS}
    // Check only the signature with a supplied issuer certificate.
    class function IsCertified(const Certificate, Issuer: TBytes): Boolean; static;
    {$ENDIF}
  end;

implementation

{$IFDEF MSWINDOWS}
uses Windows;
{$ENDIF}

procedure InvalidDer;
begin
  raise EConvertError.Create('Invalid X.509 DER encoding.');
end;

// Return the contents of a single, bounded DER element. The cursor advances
// to the next element. Only short tags and definite lengths are needed here.
function ReadField(const Data: TBytes; var Pos: Integer; Tag: Byte): TBytes;
var
  N, Len: Integer;
begin
  if (Length(Data) - Pos < 2) or (Data[Pos] <> Tag) then InvalidDer;
  Len := Data[Pos+1];
  Inc(Pos, 2);
  if Len >= 128 then
  begin
    N := Len and 127;
    if (N = 0) or (N > 3) or (N > Length(Data) - Pos) or (Data[Pos] = 0) then InvalidDer;
    Len := 0;
    while N > 0 do
    begin
      Len := (Len shl 8) or Data[Pos];
      Inc(Pos);
      Dec(N);
    end;
    if Len < 128 then InvalidDer;
  end;
  if Len > Length(Data) - Pos then InvalidDer;
  Result := Copy(Data, Pos, Len);
  Inc(Pos, Len);
end;

function Sequence(const Data: TBytes): TBytes;
var
  Pos: Integer;
begin
  Pos := 0;
  Result := ReadField(Data, Pos, $30);
  if Pos <> Length(Data) then InvalidDer;
end;

class function TGXX509Certificate.EncodeSignature(const Plain: TBytes): TBytes;
var
  I, Width, First, N, Pos: Integer;
begin
  if (Length(Plain) <> 64) and (Length(Plain) <> 96) then InvalidDer;
  Width := Length(Plain) div 2;
  SetLength(Result, Length(Plain) + 8);
  Result[0] := $30;
  Pos := 2;
  for I := 0 to 1 do
  begin
    First := I * Width;
    N := Width;
    while (N > 0) and (Plain[First] = 0) do
    begin
      Inc(First);
      Dec(N);
    end;
    if N = 0 then InvalidDer;
    Result[Pos] := 2;
    Result[Pos+1] := N + (Plain[First] shr 7);
    Inc(Pos, 2);
    if Plain[First] >= $80 then
    begin
      Result[Pos] := 0;
      Inc(Pos);
    end;
    Move(Plain[First], Result[Pos], N);
    Inc(Pos, N);
  end;
  Result[1] := Pos - 2;
  SetLength(Result, Pos);
end;

class function TGXX509Certificate.DecodeSignature(const Der: TBytes; Width: Integer): TBytes;
var
  I, Pos, Start, N: Integer;
  Pair, Scalar: TBytes;
begin
  if (Width <> 32) and (Width <> 48) then InvalidDer;
  Pair := Sequence(Der);
  Pos := 0;
  Result := nil;
  SetLength(Result, 2 * Width);
  for I := 0 to 1 do
  begin
    Scalar := ReadField(Pair, Pos, 2);
    if (Length(Scalar) = 0) or (Scalar[0] >= $80) then InvalidDer;
    Start := 0;
    if Scalar[0] = 0 then
    begin
      if (Length(Scalar) < 2) or (Scalar[1] < $80) then InvalidDer;
      Start := 1;
    end;
    N := Length(Scalar) - Start;
    if N > Width then InvalidDer;
    Move(Scalar[Start], Result[(I + 1) * Width - N], N);
  end;
  if Pos <> Length(Pair) then InvalidDer;
end;

class function TGXX509Certificate.HasValidSignatureEncoding(const Data: TBytes): Boolean;
const
  EcdsaSha2: array[0..6] of Byte = ($2A, $86, $48, $CE, $3D, 4, 3);
var
  Body, Algorithm, Oid, Bits: TBytes;
  Pos, Field, Width: Integer;
begin
  Result := False;
  try
    Body := Sequence(Data);
    Pos := 0;
    ReadField(Body, Pos, $30);
    Algorithm := ReadField(Body, Pos, $30);
    Field := 0;
    Oid := ReadField(Algorithm, Field, 6);
    if (Field <> Length(Algorithm)) or (Length(Oid) <> 8) or
       not CompareMem(@Oid[0], @EcdsaSha2[0], SizeOf(EcdsaSha2)) then Exit;
    case Oid[7] of
      2: Width := 32;
      3: Width := 48;
    else
      Exit;
    end;
    Bits := ReadField(Body, Pos, 3);
    if (Pos <> Length(Body)) or (Length(Bits) < 2) or (Bits[0] <> 0) then Exit;
    DecodeSignature(Copy(Bits, 1, Length(Bits)-1), Width);
    Result := True;
  except
    on EConvertError do Result := False;
  end;
end;

class function TGXX509Certificate.EncodeBasicConstraints(IsCA: Boolean): TBytes;
begin
  if IsCA then
    Result := TBytes.Create($30, 15, 6, 3, $55, $1D, $13, 1, 1, $FF, 4, 5, $30, 3, 1, 1, $FF)
  else
    Result := TBytes.Create($30, 9, 6, 3, $55, $1D, $13, 4, 2, $30, 0);
end;

class function TGXX509Certificate.IsCA(const Certificate: TBytes): Boolean;
var
  Body, Tbs, Extensions, Ext, Oid, Value, Flag: TBytes;
  I, Pos, Index, Field: Integer;
  Found: Boolean;
begin
  Result := False;
  Found := False;
  Body := Sequence(Certificate);
  Pos := 0;
  Tbs := ReadField(Body, Pos, $30);
  ReadField(Body, Pos, $30);
  ReadField(Body, Pos, 3);
  if Pos <> Length(Body) then InvalidDer;
  Pos := 0;
  ReadField(Tbs, Pos, $A0);
  ReadField(Tbs, Pos, 2);
  for I := 1 to 5 do ReadField(Tbs, Pos, $30);
  while (Pos < Length(Tbs)) and (Tbs[Pos] in [$81, $82]) do
    ReadField(Tbs, Pos, Tbs[Pos]);
  if Pos = Length(Tbs) then Exit;
  Extensions := Sequence(ReadField(Tbs, Pos, $A3));
  if Pos <> Length(Tbs) then InvalidDer;
  Index := 0;
  while Index < Length(Extensions) do
  begin
    Ext := ReadField(Extensions, Index, $30);
    Field := 0;
    Oid := ReadField(Ext, Field, 6);
    if (Field < Length(Ext)) and (Ext[Field] = 1) then
      ReadField(Ext, Field, 1); // critical does not indicate CA status
    Value := ReadField(Ext, Field, 4);
    if Field <> Length(Ext) then InvalidDer;
    if (Length(Oid) = 3) and (Oid[0] = $55) and (Oid[1] = $1D) and (Oid[2] = $13) then
    begin
      if Found then InvalidDer;
      Found := True;
      Value := Sequence(Value);
      if Length(Value) = 0 then Continue;
      Field := 0;
      Flag := ReadField(Value, Field, 1);
      if (Length(Flag) <> 1) or (Flag[0] <> $FF) then InvalidDer;
      if Field < Length(Value) then
      begin
        Flag := ReadField(Value, Field, 2); // pathLenConstraint
        if (Length(Flag) = 0) or (Flag[0] >= $80) then InvalidDer;
      end;
      if Field <> Length(Value) then InvalidDer;
      Result := True;
    end;
  end;
end;

{$IFDEF MSWINDOWS}
function CertCreateCertificateContext(Encoding: DWORD; Data: Pointer; Size: DWORD): Pointer;
  stdcall; external 'crypt32.dll';
function CertFreeCertificateContext(Context: Pointer): BOOL; stdcall; external 'crypt32.dll';
function CryptVerifyCertificateSignatureEx(Provider: THandle; Encoding, SubjectType: DWORD;
  Subject: Pointer; IssuerType: DWORD; Issuer: Pointer; Flags: DWORD; Extra: Pointer): BOOL;
  stdcall; external 'crypt32.dll';

class function TGXX509Certificate.IsCertified(const Certificate, Issuer: TBytes): Boolean;
var
  SubjectContext, IssuerContext: Pointer;
begin
  Result := False;
  if (Length(Issuer) = 0) or not HasValidSignatureEncoding(Certificate) then Exit;
  SubjectContext := CertCreateCertificateContext(1, @Certificate[0], Length(Certificate));
  if SubjectContext = nil then Exit;
  try
    IssuerContext := CertCreateCertificateContext(1, @Issuer[0], Length(Issuer));
    if IssuerContext = nil then Exit;
    try
      Result := CryptVerifyCertificateSignatureEx(0, 1, 2, SubjectContext, 2, IssuerContext, 0, nil);
    finally
      CertFreeCertificateContext(IssuerContext);
    end;
  finally
    CertFreeCertificateContext(SubjectContext);
  end;
end;
{$ENDIF}

end.
