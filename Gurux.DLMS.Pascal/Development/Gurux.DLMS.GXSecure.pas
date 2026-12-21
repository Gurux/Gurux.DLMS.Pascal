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

unit Gurux.DLMS.GXSecure;

interface
uses SysUtils, GXByteBuffer, Gurux.DLMS.GXCiphering, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Authentication, Gurux.DLMS.AesGcmParameter, Gurux.DLMS.Security,
Gurux.DLMS.CountType, Gurux.DLMS.GXDLMSChippering, Gurux.GXMD5, Gurux.GXSha1,
Gurux.GXSha256, Gurux.DLMS.GXDLMSChipperingStream, Math;

type
  //Access describes access errors.
  TGXSecure = class
public
  class function GenerateChallenge() : TBytes;
  class function Secure(settings: TGXDLMSSettings; cipher: TGXCiphering; ic: LongWord; data: TBytes; secret: TBytes) : TBytes;

  end;

implementation
uses Gurux.DLMS.Random;

// Chipher text.
class function TGXSecure.Secure(settings: TGXDLMSSettings; cipher: TGXCiphering; ic: LongWord; data: TBytes; secret: TBytes) : TBytes;
var
  r, s, challenge: TGXByteBuffer;
  p: TAesGcmParameter;
  tmp: TBytes;
  len, pos: Integer;
begin
    if settings.Authentication = TAuthentication.atHigh Then
    begin
      len := Length(data);
      s := TGXByteBuffer.Create();
      try
        r := TGXByteBuffer.Create();
        try
          if len Mod 16 <> 0 Then
            len := len + (16 - (Length(data) Mod 16));

          if Length(secret) > Length(data) Then
          begin
            len := Length(secret);
            if len Mod 16 <> 0 Then
              len := len + (16 - (Length(secret) Mod 16));
          end;
          s.SetArray(secret);
          s.Zero(s.Size, len - s.Size);

          r.SetArray(data);
          r.Zero(r.Size, len - r.Size);
          for pos := 0 to len div 16 - 1 do
            TGXDLMSChipperingStream.Aes1Encrypt(r, pos * 16, s);
          Result := r.ToArray;
          SetLength(Result, 16);
        finally
          FreeAndNil(r);
        end;
      finally
       FreeAndNil(s);
      end;
      Exit;
    end;
    // Get server Challenge.
    challenge := TGXByteBuffer.Create();
    try
      // Get shared secret
      if settings.Authentication = TAuthentication.atHighGMAC Then
        challenge.SetArray(data)
      // The server association has already assembled the directional input.
      else if settings.IsServer and (settings.Authentication = TAuthentication.atHighSHA256) then
        challenge.SetArray(secret)
      else if settings.Authentication = TAuthentication.atHighSHA256 Then
      begin
        challenge.SetArray(secret);
        challenge.SetArray(settings.Cipher.SystemTitle);
        challenge.SetArray(settings.SourceSystemTitle);
        if settings.IsServer Then
        begin
          challenge.SetArray(settings.CtoSChallenge);
          challenge.SetArray(settings.StoCChallenge);
        end
        else
        begin
          challenge.SetArray(settings.StoCChallenge);
          challenge.SetArray(settings.CtoSChallenge);
        end;
      end
      else
      begin
        challenge.SetArray(data);
        challenge.SetArray(secret);
      end;
      tmp := challenge.ToArray();
      if settings.Authentication = TAuthentication.atHighMD5 Then
        Result := TGXMD5.Encrypt(tmp)
      else if settings.Authentication = TAuthentication.atHighSHA1 Then
        Result := TGXSha1.Encrypt(challenge)
      else if settings.Authentication = TAuthentication.atHighSHA256 Then
        Result := TGXSha256.Encrypt(challenge)
      else if settings.Authentication = TAuthentication.atHighGMAC Then
      begin
        //SC is always Security.Authentication.
        p := TAesGcmParameter.Create(0, TSecurity.Authentication,
            cipher.SecuritySuite, ic,
            secret, cipher.BlockCipherKey, cipher.AuthenticationKey);
        try
          p.&Type := TCountType.Tag;
          challenge.Clear();
          challenge.SetUInt8(Byte(TSecurity.Authentication) or BYTE(cipher.SecuritySuite));
          challenge.SetUInt32(p.InvocationCounter);
          challenge.SetArray(TGXDLMSChippering.EncryptAesGcm(p, tmp));
          Result := challenge.ToArray();
        finally
          FreeAndNil(p);
        end;
      end
      else
        Result := data;
    finally
      FreeAndNil(challenge);
    end;


end;

class function TGXSecure.GenerateChallenge() : TBytes;
begin Result:=SecureRandomBytes(16); end;

end.
