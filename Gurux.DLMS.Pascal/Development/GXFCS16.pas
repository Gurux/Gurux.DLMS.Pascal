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

unit GXFCS16;

interface
uses SysUtils;

const
  FCS16Table : array [0..255] of Word = ($0000, $1189, $2312, $329B, $4624, $57AD, $6536, $74BF,
            $8C48, $9DC1, $AF5A, $BED3, $CA6C, $DBE5, $E97E, $F8F7,
            $1081, $0108, $3393, $221A, $56A5, $472C, $75B7, $643E,
            $9CC9, $8D40, $BFDB, $AE52, $DAED, $CB64, $F9FF, $E876,
            $2102, $308B, $0210, $1399, $6726, $76AF, $4434, $55BD,
            $AD4A, $BCC3, $8E58, $9FD1, $EB6E, $FAE7, $C87C, $D9F5,
            $3183, $200A, $1291, $0318, $77A7, $662E, $54B5, $453C,
            $BDCB, $AC42, $9ED9, $8F50, $FBEF, $EA66, $D8FD, $C974,
            $4204, $538D, $6116, $709F, $0420, $15A9, $2732, $36BB,
            $CE4C, $DFC5, $ED5E, $FCD7, $8868, $99E1, $AB7A, $BAF3,
            $5285, $430C, $7197, $601E, $14A1, $0528, $37B3, $263A,
            $DECD, $CF44, $FDDF, $EC56, $98E9, $8960, $BBFB, $AA72,
            $6306, $728F, $4014, $519D, $2522, $34AB, $0630, $17B9,
            $EF4E, $FEC7, $CC5C, $DDD5, $A96A, $B8E3, $8A78, $9BF1,
            $7387, $620E, $5095, $411C, $35A3, $242A, $16B1, $0738,
            $FFCF, $EE46, $DCDD, $CD54, $B9EB, $A862, $9AF9, $8B70,
            $8408, $9581, $A71A, $B693, $C22C, $D3A5, $E13E, $F0B7,
            $0840, $19C9, $2B52, $3ADB, $4E64, $5FED, $6D76, $7CFF,
            $9489, $8500, $B79B, $A612, $D2AD, $C324, $F1BF, $E036,
            $18C1, $0948, $3BD3, $2A5A, $5EE5, $4F6C, $7DF7, $6C7E,
            $A50A, $B483, $8618, $9791, $E32E, $F2A7, $C03C, $D1B5,
            $2942, $38CB, $0A50, $1BD9, $6F66, $7EEF, $4C74, $5DFD,
            $B58B, $A402, $9699, $8710, $F3AF, $E226, $D0BD, $C134,
            $39C3, $284A, $1AD1, $0B58, $7FE7, $6E6E, $5CF5, $4D7C,
            $C60C, $D785, $E51E, $F497, $8028, $91A1, $A33A, $B2B3,
            $4A44, $5BCD, $6956, $78DF, $0C60, $1DE9, $2F72, $3EFB,
            $D68D, $C704, $F59F, $E416, $90A9, $8120, $B3BB, $A232,
            $5AC5, $4B4C, $79D7, $685E, $1CE1, $0D68, $3FF3, $2E7A,
            $E70E, $F687, $C41C, $D595, $A12A, $B0A3, $8238, $93B1,
            $6B46, $7ACF, $4854, $59DD, $2D62, $3CEB, $0E70, $1FF9,
            $F78F, $E606, $D49D, $C514, $B1AB, $A022, $92B9, $8330,
            $7BC7, $6A4E, $58D5, $495C, $3DE3, $2C6A, $1EF1, $0F78
    );
    CRCPOLY = $D3B6BA00;

type

TGXFCS16 = class

    public
    class function CountFCS16(buff: TBytes; index: Integer; count: Integer): Word; static;
    /// Returns the historical truncated checksum; use CountFcs24Value for PLC frames.
    class function CountFCS24(buff: TBytes; index: Integer; count: Integer): Word;
      deprecated 'Use CountFcs24Value to retain all 24 checksum bits';
    /// Computes the full 24-bit PLC FCS over the specified byte range.
    class function CountFcs24Value(buff: TBytes; index: Integer; count: Integer): Cardinal; static;
end;

implementation
class function TGXFCS16.CountFCS16(buff: TBytes; index: Integer; count: Integer): Word;
var
  pos: Integer;
  FCS16: Integer;
begin
  FCS16 := $FFFF;
  pos := index;
  while (pos < (index + count)) do
  begin
    FCS16 := (((FCS16 Shr 8) xor FCS16Table[(FCS16 xor buff[pos]) and $FF]) and $FFFF);
    pos := pos + 1;
  end;
  FCS16 := not FCS16;
  FCS16 := (FCS16 Shr 8 and $FF) or (FCS16 Shl 8);
  Result := Word(FCS16);
end;

class function TGXFCS16.CountFCS24(buff: TBytes; index: Integer; count: Integer): Word;
begin
  Result := Word(CountFcs24Value(buff, index, count));
end;

class function TGXFCS16.CountFcs24Value(buff: TBytes; index: Integer; count: Integer): Cardinal;
var
  b: Byte;
  i, j: Integer;
  crcreg : UInt32;
begin
  crcreg := 0;
  for j := 0 to count - 1 do
  begin
      b := buff[index + j];
      for i := 0 to 7 do
      begin
          crcreg := crcreg shr 1;
          if (b and $80) <> 0 then
              crcreg := crcreg or $80000000;
          if (crcreg and $80) <> 0 Then
              crcreg := crcreg xor CRCPOLY;
          b := b shl 1;
      end;
  end;
  Result := crcreg shr 8;
end;
end.
