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

unit Gurux.DLMS.AesGcmParameter;

interface
uses SysUtils,
GXByteBuffer,
Gurux.DLMS.Security,
Gurux.DLMS.SecuritySuite,
Gurux.DLMS.CountType,
Gurux.DLMS.GXDLMSTranslatorStructure;

type
  TAesGcmParameter = class
    FTag: Byte;
    FSecurity: TSecurity;
    FSecuritySuite: TSecuritySuite;
    FInvocationCounter: LongWord;
    FSystemTitle: TBytes;
    FBlockCipherKey: TBytes;
    FAuthenticationKey: TBytes;
    FType: TCountType;
    FCountTag: TBytes;
    FKeyParameters: BYTE;
    FRecipientSystemTitle: TBytes;
    FDateTime: TDateTime;
    FKeyCipheredData: TBytes;
    FOtherInformation: TBytes;
  public
    /// Encoded general-ciphering header authenticated after the authentication key.
    /// The caller retains its array; assign before encryption or decryption.
    CompressionBit: Byte;
    AllowCompression: Boolean;
    MaxDecompressedSize: UInt32;
    GeneralHeader: TBytes;
    xml: TGXDLMSTranslatorStructure;
    property Tag: Byte read FTag write FTag;
    property Security: TSecurity read FSecurity write FSecurity;
    property SecuritySuite: TSecuritySuite read FSecuritySuite write FSecuritySuite;
    property InvocationCounter: LongWord read FInvocationCounter write FInvocationCounter;
    property SystemTitle: TBytes read FSystemTitle write FSystemTitle;
    property BlockCipherKey: TBytes read FBlockCipherKey write FBlockCipherKey;
    property AuthenticationKey: TBytes read FAuthenticationKey write FAuthenticationKey;
    property &Type: TCountType read FType write FType;
    property CountTag: TBytes read FCountTag write FCountTag;
    property KeyParameters: BYTE read FKeyParameters write FKeyParameters;
    property RecipientSystemTitle: TBytes read FRecipientSystemTitle write FRecipientSystemTitle;
    property DateTime: TDateTime read FDateTime write FDateTime;
    property KeyCipheredData: TBytes read FKeyCipheredData write FKeyCipheredData;
    property OtherInformation: TBytes read FOtherInformation write FOtherInformation;

  // Constructor.
  // tag: Command.
  // security
  // invocationCounter: Invocation counter.
  // systemTitle
  // blockCipherKey
  // authenticationKey
  constructor Create(
      tag: Byte;
      Security: TSecurity;
      SecuritySuite: TSecuritySuite;
      invocationCounter: LongWord;
      systemTitle: TBytes;
      blockCipherKey: TBytes;
      authenticationKey: TBytes); overload;

  // Constructor.
  // systemTitle
  // blockCipherKey
  // authenticationKey
  constructor Create(
      systemTitle: TBytes;
      blockCipherKey: TBytes;
      authenticationKey: TBytes); overload;

  function ToString: String;override;
end;

implementation

constructor TAesGcmParameter.Create(
  tag: Byte;
  Security: TSecurity;
  SecuritySuite: TSecuritySuite;
  invocationCounter: LongWord;
  systemTitle: TBytes;
  blockCipherKey: TBytes;
  authenticationKey: TBytes); overload;
begin
  FTag := tag;
  FSecurity := security;
  FSecuritySuite := SecuritySuite;
  FInvocationCounter := invocationCounter;
  FSystemTitle := systemTitle;
  FBlockCipherKey := blockCipherKey;
  FAuthenticationKey := authenticationKey;
  FType := TCountType.Packet;
  xml := Nil;
end;

constructor TAesGcmParameter.Create(
  systemTitle: TBytes;
  blockCipherKey: TBytes;
  authenticationKey: TBytes); overload;
begin
  FSystemTitle := systemTitle;
  FBlockCipherKey := blockCipherKey;
  FAuthenticationKey := authenticationKey;
  FType := TCountType.Packet;
end;

function TAesGcmParameter.ToString : String;
var
  sb: TStringBuilder;
begin
  sb := TStringBuilder.create();
  try
    sb.Append('Security: ');
    sb.Append(Integer(FSecurity));
    sb.Append(' SecuritySuite: ');
    sb.Append(Integer(FSecuritySuite));
    sb.Append(' Invocation Counter: ');
    sb.Append(FInvocationCounter);
    sb.Append(' SystemTitle: ');
    sb.Append(TGXByteBuffer.ToHexString(FSystemTitle, true, 0, Length(FSystemTitle)));
    sb.Append(' AuthenticationKey: ');
    sb.Append(TGXByteBuffer.ToHexString(FAuthenticationKey, true, 0, Length(FAuthenticationKey)));
    sb.Append(' BlockCipherKey: ');
    sb.Append(TGXByteBuffer.ToHexString(FBlockCipherKey, true, 0, Length(FBlockCipherKey)));
    Result := sb.ToString();
  finally
    sb.Free;
  end;
end;

end.
