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

unit Gurux.GXMD5;

interface
uses
{$IFDEF FPC}
  MD5,
{$ELSE}
  IdHashMessageDigest, IdGlobal,
{$ENDIF}
  //Old Windows versions need this.
  GXByteBuffer, SysUtils, Math;

type
/// Legacy digest API. Stateless; input octets remain caller owned and unchanged.
TGXMD5 = class
  public
   /// Returns a new 16-octet MD5 digest. Performs no transport I/O.
   class function Encrypt(data: TBytes): TBytes;

end;
implementation

class function TGXMD5.Encrypt(data: TBytes): TBytes;
var
{$IFDEF FPC}
  Context: TMD5Context;
  Digest: TMD5Digest;
{$ELSE}
  idmd5 : TIdHashMessageDigest5;
{$ENDIF}
begin
{$IFDEF FPC}
  MD5Init(Context);
  if Length(data) <> 0 then
    MD5Update(Context, data[0], Length(data));
  MD5Final(Context, Digest);
  SetLength(Result, SizeOf(Digest));
  Move(Digest[0], Result[0], SizeOf(Digest));
{$ELSE}
  if TOSVersion.Major >= 10 then
  begin
    //Windows 10 can use API.
    idmd5 := TIdHashMessageDigest5.Create;
  try
    Result := TBytes(idmd5.HashBytes(TIdBytes(data)));
   finally
     idmd5.Free;
   end;
  end;
{$ENDIF}
end;
end.
