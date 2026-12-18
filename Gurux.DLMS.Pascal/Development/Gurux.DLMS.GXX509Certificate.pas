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

/// DER signature conversion and local DLMS certificate trust decisions.
unit Gurux.DLMS.GXX509Certificate;

interface

uses SysUtils;

type
  /// Caller-owned list of complete DER certificates.
  TGXDerList = array of TBytes;
  /// Encodes DLMS certificate signatures and checks locally provisioned trust.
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
    class function IsCertified(const Certificate, Issuer: TBytes): Boolean; static;
    /// Validate Der at the current UTC time. Width is the end-entity coordinate
    /// size in bytes (32 or 48). A nonempty Pin requires an exact DER match.
    /// Otherwise Intermediates are issuer candidates and only Roots are trusted.
    /// Returns False for malformed inputs or an untrusted path.
    class function Accept(const Der: TBytes; Width: Integer;
      const Pin: TBytes; const Roots, Intermediates: TGXDerList): Boolean; static;
  end;

implementation

uses DateUtils, Gurux.DLMS.GXCertificateCrypto;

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

type
  TProfile = record
    SignedData, Signature, Issuer, Subject, Key: TBytes;
    Limit, Usage: Integer;
    CA, Current, Anchor, Visited: Boolean;
  end;

function Same(const A,B: TBytes): Boolean;
begin
  Result := (Length(A) = Length(B)) and
    ((Length(A) = 0) or CompareMem(@A[0],@B[0],Length(A)));
end;

function Matches(const A: TBytes; const B: array of Byte): Boolean;
begin
  Result := (Length(A) = Length(B)) and CompareMem(@A[0],@B[0],Length(A));
end;

function ReadDate(const Data: TBytes; var P: Integer): TDateTime;
var V: TBytes; I,Y: Integer; Tag: Byte;
  function Digits(Index: Integer): Integer;
  begin
    Result := 10*(V[Index]-48)+V[Index+1]-48;
  end;
begin
  if P >= Length(Data) then InvalidDer;
  Tag := Data[P];
  if not (Tag in [$17,$18]) then InvalidDer;
  V := ReadField(Data,P,Tag);
  if (Length(V) <> 13+2*Ord(Tag=$18)) or (V[High(V)] <> 90) then InvalidDer;
  for I := 0 to High(V)-1 do if not (V[I] in [48..57]) then InvalidDer;
  I := Length(V)-11;
  Y := Digits(0);
  if I = 4 then Y := Y*100+Digits(2)
  else if Y < 50 then Inc(Y,2000) else Inc(Y,1900);
  Result := EncodeDate(Y,Digits(I),Digits(I+2)) +
    EncodeTime(Digits(I+4),Digits(I+6),Digits(I+8),0);
end;

function ValidTitle(const Subject: TBytes): Boolean;
var P,I,J,K,Count: Integer; Rdn,Attr,V: TBytes;
begin
  P := 0;
  Count := 0;
  while P < Length(Subject) do
  begin
    Rdn := ReadField(Subject,P,$31);
    I := 0;
    while I < Length(Rdn) do
    begin
      Attr := ReadField(Rdn,I,$30);
      J := 0;
      if not Matches(ReadField(Attr,J,6),[$55,4,3]) then Continue;
      Inc(Count);
      if (J >= Length(Attr)) or not (Attr[J] in [12,19]) then Exit(False);
      V := ReadField(Attr,J,Attr[J]);
      if (J <> Length(Attr)) or (Length(V) <> 16) then Exit(False);
      for K := 0 to High(V) do
        if not (V[K] in [48..57,65..70,97..102]) then Exit(False);
    end;
  end;
  Result := Count = 1;
end;

procedure Extensions(const Data: TBytes; var C: TProfile);
var P,I,J: Integer; E,Oid,V,Flag: TBytes; Critical: Boolean; Seen: TGXDerList;
begin
  P := 0;
  C.Limit := MaxInt;
  C.Usage := 0;
  C.CA := False;
  Seen := nil;
  while P < Length(Data) do
  begin
    E := ReadField(Data,P,$30);
    I := 0;
    Oid := ReadField(E,I,6);
    for J := 0 to High(Seen) do if Same(Seen[J],Oid) then InvalidDer;
    SetLength(Seen,Length(Seen)+1);
    Seen[High(Seen)] := Oid;
    Critical := (I < Length(E)) and (E[I] = 1);
    if Critical and not Matches(ReadField(E,I,1),[$FF]) then InvalidDer;
    V := ReadField(E,I,4);
    if I <> Length(E) then InvalidDer;
    J := 0;
    if Matches(Oid,[$55,$1D,19]) then
    begin
      V := Sequence(V);
      if Length(V) > 0 then
      begin
        C.CA := Matches(ReadField(V,J,1),[$FF]);
        if not C.CA then InvalidDer;
      end;
      if J < Length(V) then
      begin
        Flag := ReadField(V,J,2);
        if (J <> Length(V)) or not (Length(Flag) in [1,2]) or (Flag[0] >= 128) then InvalidDer;
        C.Limit := Flag[0];
        if Length(Flag) = 2 then C.Limit := 256*C.Limit + Flag[1];
      end;
    end
    else if Matches(Oid,[$55,$1D,15]) then
    begin
      Flag := ReadField(V,J,3);
      if (J <> Length(V)) or (Length(Flag) <> 2) or (Flag[0] > 7) or
        ((Flag[1] and ((1 shl Flag[0])-1)) <> 0) then InvalidDer;
      C.Usage := Flag[1];
    end
    else if Critical or Matches(Oid,[$55,$1D,30]) then InvalidDer;
  end;
end;

function Parse(const Der: TBytes): TProfile;
var Body,Tbs,Alg,Bits,Dates,Spki,Oid: TBytes; I,J,W: Integer;
    StartDate,EndDate,UTC: TDateTime;
begin
  if (Length(Der) > 8192) or not TGXX509Certificate.HasValidSignatureEncoding(Der) then InvalidDer;
  Body := Sequence(Der);
  I := 0;
  Tbs := ReadField(Body,I,$30);
  Result.SignedData := Copy(Body,0,I);
  Alg := ReadField(Body,I,$30);
  Bits := ReadField(Body,I,3);
  W := 16*Alg[High(Alg)];
  Result.Signature := TGXX509Certificate.DecodeSignature(Copy(Bits,1,Length(Bits)-1),W);
  I := 0;
  if not Matches(ReadField(Tbs,I,$A0),[2,1,2]) then InvalidDer;
  ReadField(Tbs,I,2);
  if not Same(ReadField(Tbs,I,$30),Alg) then InvalidDer;
  Result.Issuer := ReadField(Tbs,I,$30);
  Dates := ReadField(Tbs,I,$30);
  J := 0;
  StartDate := ReadDate(Dates,J);
  EndDate := ReadDate(Dates,J);
  if J <> Length(Dates) then InvalidDer;
  {$IFDEF FPC}
  UTC := LocalTimeToUniversal(Now);
  {$ELSE}
  UTC := TTimeZone.Local.ToUniversalTime(Now);
  {$ENDIF}
  Result.Current := (UTC >= StartDate) and (UTC <= EndDate);
  Result.Subject := ReadField(Tbs,I,$30);
  Spki := ReadField(Tbs,I,$30);
  J := 0;
  Alg := ReadField(Spki,J,$30);
  Bits := ReadField(Spki,J,3);
  if (J <> Length(Spki)) or (Length(Bits) < 2) or (Bits[0] <> 0) then InvalidDer;
  J := 0;
  if not Matches(ReadField(Alg,J,6),[$2A,$86,$48,$CE,$3D,2,1]) then InvalidDer;
  Oid := ReadField(Alg,J,6);
  if Matches(Oid,[$2A,$86,$48,$CE,$3D,3,1,7]) then W := 32
  else if Matches(Oid,[$2B,$81,4,0,$22]) then W := 48 else InvalidDer;
  if (J <> Length(Alg)) or (Length(Bits) <> 2+2*W) then InvalidDer;
  Result.Key := Copy(Bits,1,Length(Bits)-1);
  if not TGXCertificateCrypto.ValidPoint(Result.Key) then InvalidDer;
  Extensions(Sequence(ReadField(Tbs,I,$A3)),Result);
  if I <> Length(Tbs) then InvalidDer;
  Result.Visited := False;
  Result.Anchor := False;
end;

function IssuedBy(const Child, Parent: TProfile): Boolean;
begin
  Result := Same(Child.Issuer,Parent.Subject) and
    TGXCertificateCrypto.Verify(Parent.Key,Child.SignedData,Child.Signature);
end;

class function TGXX509Certificate.IsCertified(const Certificate, Issuer: TBytes): Boolean;
begin
  try Result := IssuedBy(Parse(Certificate),Parse(Issuer));
  except on E: EConvertError do Result := False; end;
end;

class function TGXX509Certificate.Accept(const Der: TBytes; Width: Integer;
  const Pin: TBytes; const Roots, Intermediates: TGXDerList): Boolean;
var
  Nodes: array of TProfile;
  Queue,Depth: array of Integer;
  Head,Tail,I,J,N: Integer;
begin
  Result := False;
  try
    N := Length(Roots)+Length(Intermediates);
    SetLength(Nodes,N+1);
    Nodes[0] := Parse(Der);
    if not Nodes[0].Current then Exit;
    if Nodes[0].CA then
    begin
      if (Length(Pin) <> 0) or ((Nodes[0].Usage and 4) = 0) or
        Same(Nodes[0].Issuer,Nodes[0].Subject) then Exit;
    end
    else if not (Nodes[0].Usage in [$80,$08,$88]) or
      (Length(Nodes[0].Key) <> 1+2*Width) or not ValidTitle(Nodes[0].Subject) then Exit;
    if Length(Pin) <> 0 then Exit(Same(Der,Pin));
    for I := 1 to N do
    begin
      if I <= Length(Roots) then
      begin
        Nodes[I] := Parse(Roots[I-1]);
        Nodes[I].Anchor := True;
      end
      else Nodes[I] := Parse(Intermediates[I-Length(Roots)-1]);
    end;
    SetLength(Queue,N+1);
    SetLength(Depth,N+1);
    Depth[0] := Ord(Nodes[0].CA);
    Head := 0;
    Tail := 1;
    while Head < Tail do
    begin
      J := Queue[Head];
      Inc(Head);
      for I := 1 to N do
      begin
        if Nodes[I].Visited or not Nodes[I].Current or not Nodes[I].CA or
          ((Nodes[I].Usage and 4) = 0) or (Nodes[I].Limit < Depth[J]) or
          not IssuedBy(Nodes[J],Nodes[I]) then Continue;
        Nodes[I].Visited := True;
        if Nodes[I].Anchor then
        begin
          if IssuedBy(Nodes[I],Nodes[I]) then Exit(True);
        end
        else if Depth[J] < 16 then
        begin
          Depth[I] := Depth[J]+1;
          Queue[Tail] := I;
          Inc(Tail);
        end;
      end;
    end;
  except
    on E: EConvertError do Result := False;
  end;
end;

end.
