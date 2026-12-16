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

/// RFC 3394 AES-128 key unwrap; validates the integrity register before returning keys.
unit Gurux.DLMS.KeyWrap;
interface
uses SysUtils;
function UnwrapKey(const Kek, Wrapped: TBytes): TBytes;
implementation
uses Gurux.DLMS.GXDLMSChipperingStream;
function Mul(A,B: Byte): Byte;
var I: Integer;
begin
 Result:=0;
 for I:=0 to 7 do begin
  if (B and 1)<>0 then Result:=Result xor A;
  if (A and $80)<>0 then A:=Byte(A shl 1) xor $1B else A:=Byte(A shl 1);
  B:=B shr 1;
 end;
end;
procedure DecryptBlock(const Key: TBytes; var State: TBytes);
var Schedule: array[0..175] of Byte; Inv: array[0..255] of Byte;
    I,J,R,C,N: Integer; T: array[0..3] of Byte; Old: TBytes;
begin
 for I:=0 to 255 do Inv[SBox[I]]:=I;
 for I:=0 to 15 do Schedule[I]:=Key[I];
 N:=16; R:=0;
 while N<176 do begin
  for J:=0 to 3 do T[J]:=Schedule[N-4+J];
  if (N mod 16)=0 then begin
   I:=T[0]; T[0]:=SBox[T[1]] xor rcon[R]; T[1]:=SBox[T[2]]; T[2]:=SBox[T[3]]; T[3]:=SBox[I]; Inc(R);
  end;
  for J:=0 to 3 do begin Schedule[N]:=Schedule[N-16] xor T[J]; Inc(N); end;
 end;
 for I:=0 to 15 do State[I]:=State[I] xor Schedule[160+I];
 for R:=9 downto 0 do begin
  Old:=Copy(State);
  for C:=0 to 3 do for J:=0 to 3 do State[C*4+J]:=Inv[Old[((C-J+4) mod 4)*4+J]];
  for I:=0 to 15 do State[I]:=State[I] xor Schedule[R*16+I];
  if R<>0 then begin
   Old:=Copy(State);
   for C:=0 to 3 do begin
    N:=C*4;
    State[N]:=Mul(Old[N],14) xor Mul(Old[N+1],11) xor Mul(Old[N+2],13) xor Mul(Old[N+3],9);
    State[N+1]:=Mul(Old[N],9) xor Mul(Old[N+1],14) xor Mul(Old[N+2],11) xor Mul(Old[N+3],13);
    State[N+2]:=Mul(Old[N],13) xor Mul(Old[N+1],9) xor Mul(Old[N+2],14) xor Mul(Old[N+3],11);
    State[N+3]:=Mul(Old[N],11) xor Mul(Old[N+1],13) xor Mul(Old[N+2],9) xor Mul(Old[N+3],14);
   end;
  end;
 end;
 FillChar(Schedule,SizeOf(Schedule),0);
end;
function UnwrapKey(const Kek,Wrapped: TBytes): TBytes;
var A,B: TBytes; I,J,K,N,D: Integer; T: UInt64;
begin
 if (Length(Kek)<>16) or (Length(Wrapped)<>24) then raise EArgumentException.Create('Suite 0 requires a 16-byte key wrapped in 24 bytes');
 A:=Copy(Wrapped,0,8); Result:=Copy(Wrapped,8,Length(Wrapped)-8); N:=Length(Result) div 8;
 SetLength(B,16);
 for J:=5 downto 0 do for I:=N downto 1 do begin
  Move(A[0],B[0],8); T:=UInt64(N*J+I);
  for K:=7 downto 0 do begin B[K]:=B[K] xor Byte(T); T:=T shr 8; end;
  Move(Result[(I-1)*8],B[8],8); DecryptBlock(Kek,B);
  Move(B[0],A[0],8); Move(B[8],Result[(I-1)*8],8);
 end;
 D:=0; for K:=0 to 7 do D:=D or (A[K] xor $A6);
 if D<>0 then begin FillChar(Result[0],Length(Result),0); Result:=nil; raise EArgumentException.Create('Invalid wrapped key integrity'); end;
end;
end.
