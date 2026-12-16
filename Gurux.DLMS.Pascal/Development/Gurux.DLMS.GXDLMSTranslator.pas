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

unit Gurux.DLMS.GXDLMSTranslator;

interface
uses SysUtils, Rtti, Generics.Collections, GXByteBuffer,
Gurux.DLMS.Compatibility,
Gurux.DLMS.Ecc, Gurux.DLMS.Standard,
Gurux.DLMS.GXDLMSTranslatorMessage, Gurux.DLMS.RequestTypes,
Gurux.DLMS.InterfaceType,
Gurux.DLMS.GXDLMSTranslatorStructure,
TranslatorOutputType, Gurux.DLMS.Security, Gurux.DLMS.SourceDiagnostic,
Gurux.DLMS.AssociationResult, Gurux.DLMS.GXReplyData, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.Command, GXAPDU, HDLCInfo, Gurux.DLMS.LNCommandHandler,
Gurux.DLMS.SNCommandHandler, Gurux.DLMS.GXDLMS, ReleaseRequestReason,
ReleaseResponseReason, Gurux.DLMS.TranslatorTags, GXCommon, Gurux.DLMS.SecuritySuite,
Gurux.DLMS.ErrorCode,
GXDataInfo;

type
/// Purpose of an externally supplied elliptic-curve key.
TGXTranslatorKeyPurpose = (Signing, KeyAgreement, Tls, Ephemeral,
  BlockCipher, Authentication, Dedicated);
/// A transient key request. Set Key to raw SEC1 public bytes or a raw private scalar.
/// Request arrays are borrowed for the synchronous callback and are not cached.
TGXTranslatorKeyRequest = record
  Purpose: TGXTranslatorKeyPurpose;
  SecuritySuite: TSecuritySuite;
  SystemTitle: TBytes;
  PrivateKey: Boolean;
  Key: TBytes;
end;
/// Supplies a missing key synchronously; handlers must not reenter this translator.
TGXTranslatorKeysEvent = procedure(Sender: TObject; var Request: TGXTranslatorKeyRequest) of object;
/// A synchronous external cryptographic operation. Data contains a complete protected
/// APDU; set Result to authenticated plaintext, or leave nil to use the native provider.
TGXTranslatorCryptoRequest = record
  Encrypt: Boolean;
  Command: TCommand;
  SecuritySuite: TSecuritySuite;
  SystemTitle: TBytes;
  RecipientSystemTitle: TBytes;
  Data: TBytes;
  Result: TBytes;
end;
/// External cryptography callback. A returned plaintext is trusted as authenticated.
TGXTranslatorCryptoEvent = procedure(Sender: TObject; var Request: TGXTranslatorCryptoRequest) of object;
/// An owned-list entry associating a key purpose and system title with decoded raw
/// keys. Certificate optionally retains the original DER X.509 data for callers.
TGXTranslatorKey = record
  Purpose: TGXTranslatorKeyPurpose;
  SystemTitle: TBytes;
  Pair: TGXEccKeyPair;
  Certificate: TBytes;
end;
// Enumerates Translator output types.
TGXDLMSTranslator = class
  /// Adds or replaces a protocol tag, allowing common/dialect tables to overlap.
  class procedure AddTag(list: TDictionary<LONGWORD, string>; value: LONGWORD; text: string); static;
private
  FSecurity: TSecurity;
  FSecuritySuite: TSecuritySuite;
  FStandard: TStandard;
  FPduFrames: TGXByteBuffer;
  FLastFramePdu: TBytes;
  FLastCommand: TCommand;
  FLastMessageFragment: Boolean;
  FCoapFrames: TGXByteBuffer;
  FCoapLastPayload: TBytes;
  FCoapPending, FCoapHadBlock, FCoapMoreData: Boolean;
  FCoapToken: UInt64;
  FCoapNextBlock: Cardinal;
  FSigningKeyPair: TGXEccKeyPair;
  FKeyAgreementKeyPair: TGXEccKeyPair;
  FTlsKeyPair, FEphemeralKeyPair: TGXEccKeyPair;
  FKeys: TList<TGXTranslatorKey>;
  FOnKeys: TGXTranslatorKeysEvent;
  FOnCrypto: TGXTranslatorCryptoEvent;
  FUseGeneralProtection: Boolean;
  FSystemTitle: TBytes;
  FBlockCipherKey: TBytes;
  FAuthenticationKey: TBytes;
  FInvocationCounter: LongWord;
  FServerSystemTitle: TBytes;
  FDedicatedKey: TBytes;
  FOutputType: TTranslatorOutputType;
  FSAck, FRAck: WORD;
  FSending: Boolean;
  FSSendSequence: Byte;
  FSReceiveSequence: Byte;
  FRSendSequence: Byte;
  FRReceiveSequence: Byte;
  FComments: Boolean;
  FTags: TDictionary<LONGWORD, string>;
  FTagsByName: TDictionary<string, LONGWORD>;
  FPduOnly: Boolean;
  FCompletePdu: Boolean;
  FHex: Boolean;
  FShowStringAsHex: Boolean;
  FOmitXmlDeclaration: Boolean;
  FOmitXmlNameSpace: Boolean;
  // Sending data in multiple frames.
  FMultipleFrames: Boolean;
  FNextHdlcFrame: Boolean;
  FFirstSource: Integer;
  FLastInformation: array[0..1] of Integer;
  function HdlcComments(frame, source: Integer): string;

  class procedure GetTags(
    AType: TTranslatorOutputType;
    list: TDictionary<LONGWORD, string>;
    tagsByName: TDictionary<string, LONGWORD>);

  function PduToXml(
    value: TGXByteBuffer;
    omitDeclaration: boolean;
    omitNameSpace: boolean): string; overload;

  function PduToXml(
  xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer;
  omitDeclaration: Boolean;
  omitNameSpace: Boolean;
  allowUnknownCommand: Boolean): string; overload;

  procedure GetCiphering(settings: TGXDLMSSettings; AForce: Boolean);
  procedure GetUa(data: TGXByteBuffer; xml: TGXDLMSTranslatorStructure);
  procedure AppendDecryptComment(xml: TGXDLMSTranslatorStructure;
    value: TGXByteBuffer; start: Integer; command: TCommand);
  procedure GeneralProtectionToXml(xml: TGXDLMSTranslatorStructure;
    value: TGXByteBuffer; command: TCommand);
  procedure LnRequestToXml(xml: TGXDLMSTranslatorStructure;
    value: TGXByteBuffer; command: TCommand);
  procedure AccessToXml(xml: TGXDLMSTranslatorStructure;
    value: TGXByteBuffer; command: TCommand);
  procedure MethodResponseToXml(xml: TGXDLMSTranslatorStructure; value: TGXByteBuffer);
  procedure NotificationToXml(xml: TGXDLMSTranslatorStructure;
    value: TGXByteBuffer; command: TCommand);
  function XmlToBytes(const xml: string; ADataOnly: Boolean): TBytes;
  function ResolveKey(purpose: TGXTranslatorKeyPurpose; const title: TBytes;
    privateKey: Boolean; const value: TBytes): TBytes;
  function ExtractTransport(value: TGXByteBuffer; AType: TInterfaceType;
    out frameLength: Integer; out metadata: string): TBytes;
public
  /// Clears accumulated message fragments and sequence state; preserves keys.
  procedure Clear;
  /// Detects HDLC or wrapper at Position without consuming bytes; raises on invalid framing.
  class function GetDlmsFraming(value: TGXByteBuffer): TInterfaceType; static;
  /// Reads target/source addresses without consuming bytes; raises on truncated headers.
  class procedure GetAddressInfo(AType: TInterfaceType; value: TGXByteBuffer;
    out target: Integer; out source: Integer); static;
  /// Scans for a complete frame and leaves Position at its beginning.
  /// Replaces optional caller-owned pdu with the extracted application payload.
  function FindNextFrame(value: TGXByteBuffer; pdu: TGXByteBuffer): Boolean; overload;
  /// Scans complete frames using an explicitly selected transport.
  function FindNextFrame(value: TGXByteBuffer; pdu: TGXByteBuffer; AType: TInterfaceType): Boolean; overload;
  /// Finds a frame and updates its borrowed message metadata, optionally filtering addresses.
  /// Zero address filters accept any address. The buffer remains at the found frame.
  function FindNextFrame(msg: TGXDLMSTranslatorMessage; pdu: TGXByteBuffer;
    clientAddress: Integer = 0; serverAddress: Integer = 0): Boolean; overload;
  /// Extracts a validated payload, advancing Position; returns empty for HDLC fragments.
  function GetPdu(value: TGXByteBuffer): TBytes; overload;
  /// Extracts a PDU using an explicit transport, required for ambiguous SMS packets.
  function GetPdu(value: TGXByteBuffer; AType: TInterfaceType): TBytes; overload;
  /// Extracts a payload from caller-owned bytes without retaining the array.
  function GetPdu(value: TBytes): TBytes; overload;
  /// Converts one transport frame to XML. Fragment state requires external synchronization.
  function MessageToXml(value: TGXByteBuffer): string; overload;
  /// Translates an explicitly selected transport, including CoAP, PLC, M-Bus and SMS.
  function MessageToXml(value: TGXByteBuffer; AType: TInterfaceType): string; overload;
  /// Converts caller-owned transport bytes to XML.
  function MessageToXml(value: TBytes): string; overload;
  /// Translates into message XML and metadata, capturing errors in msg.Exception.
  /// The message and its borrowed buffer remain caller-owned.
  procedure MessageToXml(msg: TGXDLMSTranslatorMessage); overload;
  /// Converts a native value to typed DLMS XML using SimpleXml defaults.
  class function ValueToXml(value: TValue): string; static;
  /// Parses hexadecimal protocol text into newly allocated bytes.
  class function HexToBytes(const value: string): TBytes; static;
  /// Formats bytes in uppercase hexadecimal with optional spaces.
  class function ToHex(value: TBytes; addSpace: Boolean = True): string; overload; static;
  /// Formats a checked subrange of caller-owned bytes.
  class function ToHex(value: TBytes; addSpace: Boolean; index, count: Integer): string; overload; static;
  /// Splits a two- or four-octet HDLC server address into logical and physical parts.
  class procedure GetLogicalAndPhysicalAddress(value: Integer; out logical, physical: Integer); static;
  /// Reads HDLC addresses and control without consuming the caller's buffer.
  class procedure GetHdlcAddressInfo(value: TGXByteBuffer; out target, source: Integer; out frameType: Byte); overload; static;
  /// Reads HDLC addresses without consuming bytes.
  class procedure GetHdlcAddressInfo(value: TGXByteBuffer; out target, source: Integer); overload; static;
  /// Reads wrapper addresses without consuming bytes; invalid headers raise exceptions.
  class procedure GetWrapperAddressInfo(value: TGXByteBuffer; out target, source: Integer); static;
  /// XML output dialect selected at construction.
  property OutputType: TTranslatorOutputType read FOutputType;
  /// Accumulate segmented HDLC application payloads before XML conversion.
  property CompletePdu: Boolean read FCompletePdu write FCompletePdu;
  /// Format SimpleXml numeric values as hexadecimal.
  property Hex: Boolean read FHex write FHex;
  /// Format visible strings as hexadecimal bytes.
  property ShowStringAsHex: Boolean read FShowStringAsHex write FShowStringAsHex;
  /// Suppress the StandardXml declaration.
  property OmitXmlDeclaration: Boolean read FOmitXmlDeclaration write FOmitXmlDeclaration;
  /// Suppress StandardXml namespace wrappers.
  property OmitXmlNameSpace: Boolean read FOmitXmlNameSpace write FOmitXmlNameSpace;
  /// Security suite used for application cryptography.
  property SecuritySuite: TSecuritySuite read FSecuritySuite write FSecuritySuite;
  /// Selects national compact-array conventions; default is the common DLMS profile.
  property Standard: TStandard read FStandard write FStandard;
  /// Peer verification key and optional local signing key, encoded as raw SEC1/scalar bytes.
  property SigningKeyPair: TGXEccKeyPair read FSigningKeyPair write FSigningKeyPair;
  /// Peer agreement key and local private key with its matching public point.
  property KeyAgreementKeyPair: TGXEccKeyPair read FKeyAgreementKeyPair write FKeyAgreementKeyPair;
  /// Local/peer TLS key material available to external cryptographic callbacks.
  property TlsKeyPair: TGXEccKeyPair read FTlsKeyPair write FTlsKeyPair;
  /// Ephemeral key material used when generating one-pass agreement envelopes.
  property EphemeralKeyPair: TGXEccKeyPair read FEphemeralKeyPair write FEphemeralKeyPair;
  /// Translator-owned mutable key registry. Do not free the list; synchronize access.
  property Keys: TList<TGXTranslatorKey> read FKeys;
  /// Supplies missing private/public keys without retaining callback results.
  property OnKeys: TGXTranslatorKeysEvent read FOnKeys write FOnKeys;
  /// Delegates complete APDU cryptography to an HSM or another native provider.
  property OnCrypto: TGXTranslatorCryptoEvent read FOnCrypto write FOnCrypto;
  /// Requests general protection when generating protected application PDUs.
  property UseGeneralProtection: Boolean read FUseGeneralProtection write FUseGeneralProtection;
  constructor Create(); overload;
  constructor Create(AType: TTranslatorOutputType); overload;

  destructor Destroy; override;

  // Are comments added.
  property Comments: Boolean read FComments write FComments;
  // Is only PDU shown when data is parsed with MessageToXml.
  property PduOnly: Boolean read FPduOnly write FPduOnly;
  //Used security.
  property Security: TSecurity read FSecurity write FSecurity;

  // System title.
  property SystemTitle: TBytes read FSystemTitle write FSystemTitle;
  // Block cipher key.
  property BlockCipherKey: TBytes read FBlockCipherKey write FBlockCipherKey;
  // Authentication key.
  property AuthenticationKey: TBytes read FAuthenticationKey write FAuthenticationKey;
  // Invocation Counter.
  property InvocationCounter: LongWord read FInvocationCounter write FInvocationCounter;
  // Server system title.
  property ServerSystemTitle: TBytes read FServerSystemTitle write FServerSystemTitle;
  // Dedicated key.
  property DedicatedKey: TBytes read FDedicatedKey write FDedicatedKey;

  // Convert bytes to xml.
  // value: Bytes to convert.
  // Returns Converted xml.
  function PduToXml(value: TGXByteBuffer): string; overload;
  /// Translates caller-owned application bytes without retaining their array.
  function PduToXml(value: TBytes): string; overload;
  /// Parses hexadecimal application bytes and translates them to XML.
  function PduToXml(const value: string): string; overload;

  function DataToXml(value: TGXByteBuffer): string; overload;
  /// Translates a caller-owned typed DLMS value.
  function DataToXml(value: TBytes): string; overload;
  /// Translates hexadecimal typed DLMS data.
  function DataToXml(const value: string): string; overload;

  /// Parses one typed DLMS XML value into newly allocated wire bytes.
  /// Accepts both dialects; malformed XML, values and unknown tags raise exceptions.
  function XmlToData(const xml: string): TBytes;
  /// Parses application protocol XML into wire bytes; no transport framing is added.
  /// Invalid or unsupported protocol elements raise EArgumentException.
  function XmlToPdu(const xml: string): TBytes;
  /// Serializes protocol XML and formats the result as hexadecimal without spaces.
  function XmlToHexPdu(const xml: string): string;
  /// Converts typed XML to a native TValue. Date/time objects in the returned value
  /// are caller-owned, including objects nested in returned value arrays.
  class function XmlToValue(const xml: string): TValue; static;
  /// Decodes and registers an EC private key (SEC1/PKCS8 DER) and optional X.509 or
  /// SubjectPublicKeyInfo DER. Empty private DER registers a peer public key only.
  procedure AddKey(purpose: TGXTranslatorKeyPurpose; const systemTitle,
    privateDer, publicDer: TBytes);

  class function ErrorCodeToString(AType: TTranslatorOutputType; value: TErrorCode): string;
end;

implementation

uses TranslatorStandardTags, TranslatorSimpleTags, Gurux.DLMS.GXCiphering, GXFCS16,
Classes, Gurux.DLMS.DataType, TranslatorGeneralTags, Gurux.DLMS.AesGcmParameter,
Gurux.DLMS.GXDLMSChippering,
{$IFDEF FPC}DOM, XMLRead{$ELSE}XMLDoc, XMLIntf{$ENDIF};

resourcestring
  SIncompleteDLMSDataValue = 'Incomplete DLMS data value.';
  SIncompleteCOSEMDescriptor = 'Incomplete COSEM descriptor.';
  SInvalidLastBlockFlag = 'Invalid last-block flag.';
  SIncompleteApplicationBlock = 'Incomplete application block.';
  SInvalidAccessSelectionFlag = 'Invalid access-selection flag.';
  SAnAttributeListMustNotBeEmpty = 'An attribute list must not be empty.';
  SInvalidSETRequestType = 'Invalid SET request type.';
  SInvalidMethodParameterFlag = 'Invalid method-parameter flag.';
  SUnsupportedACTIONRequestType = 'Unsupported ACTION request type.';
  STrailingLNRequestData = 'Trailing LN request data.';
  SInvalidAccessOperation = 'Invalid access operation.';
  SInvalidAccessDateTimeLength = 'Invalid access date-time length.';
  SIncompleteAccessDateTime = 'Incomplete access date-time.';
  SInvalidAccessDescriptorPresenceFlag = 'Invalid access descriptor-presence flag.';
  SInvalidAccessResponseOperation = 'Invalid access response operation.';
  SInvalidActionReturnPresenceFlag = 'Invalid action return-presence flag.';
  SInvalidActionReturnChoice = 'Invalid action return choice.';
  SUnsupportedACTIONResponseType = 'Unsupported ACTION response type.';
  SInvalidNotificationDateTimeLength = 'Invalid notification date-time length.';
  SIncompleteNotificationDateTime = 'Incomplete notification date-time.';
  SInvalidGeneralProtectionFieldLength = 'Invalid general-protection field length.';
  SInvalidGeneralProtectionDateTimeLength = 'Invalid general-protection date-time length.';
  SUnsupportedGeneralCipheringKeyInformation = 'Unsupported general-ciphering key information.';
  SInvalidKeyAgreementScheme = 'Invalid key agreement scheme.';
  SInvalidSignatureLength = 'Invalid signature length.';
  STrailingGeneralSigningData = 'Trailing general-signing data.';
  SInvalidGeneralSigningSignature = 'Invalid general-signing signature.';
  SInvalidEphemeralKeyLength = 'Invalid ephemeral key length.';
  SMissingEphemeralVerificationKey = 'Missing ephemeral verification key.';
  SInvalidEphemeralKeySignature = 'Invalid ephemeral key signature.';
  SInvalidStaticKeyParameters = 'Invalid static key parameters.';
  SInvalidParameter = 'Invalid parameter';
  SIncompleteCipheredService = 'Incomplete ciphered service.';
  SInvalidCommand = 'Invalid command.';
  SInvalidDLMSFraming = 'Invalid DLMS framing.';
  SInvalidHDLCAddress = 'Invalid HDLC address.';
  SIncompleteWrapperHeader = 'Incomplete wrapper header.';
  SIncompleteHDLCHeader = 'Incomplete HDLC header.';
  SIncompleteSMSHeader = 'Incomplete SMS header.';
  SIncompletePLCHeader = 'Incomplete PLC header.';
  SIncompleteMBusHeader = 'Incomplete M-Bus header.';
  SIncompleteWirelessMBusHeader = 'Incomplete wireless M-Bus header.';
  SReservedCoAPOptionField = 'Reserved CoAP option field.';
  SIncompleteSMSPacket = 'Incomplete SMS packet.';
  SIncompleteCoAPHeader = 'Incomplete CoAP header.';
  SUnsupportedCoAPVersion = 'Unsupported CoAP version.';
  SInvalidCoAPTokenLength = 'Invalid CoAP token length.';
  SInvalidCoAPBlockSequence = 'Invalid CoAP block sequence or token.';
  SInvalidAssociationTitle = 'Invalid association system-title BER encoding.';
  SIncompleteCoAPOption = 'Incomplete CoAP option.';
  SInvalidCoAPContentFormat = 'Invalid CoAP content format.';
  SIncompletePLCFrame = 'Incomplete PLC frame.';
  SInvalidPLCStartByte = 'Invalid PLC start byte.';
  SIncompletePLCPayload = 'Incomplete PLC payload.';
  SInvalidPLCChecksum = 'Invalid PLC checksum.';
  SIncompletePLCHDLCFrame = 'Incomplete PLC HDLC frame.';
  SIncompletePLCHDLCPayload = 'Incomplete PLC HDLC payload.';
  SInvalidPLCHDLCChecksum = 'Invalid PLC HDLC checksum.';
  SIncompleteMBusFrame = 'Incomplete M-Bus frame.';
  SInvalidMBusFrame = 'Invalid M-Bus frame.';
  SInvalidMBusChecksumOrTerminator = 'Invalid M-Bus checksum or terminator.';
  SIncompleteWirelessMBusPayload = 'Incomplete wireless M-Bus payload.';
  SInvalidWirelessMBusLength = 'Invalid wireless M-Bus length.';
  SUnsupportedDLMSTransport = 'Unsupported DLMS transport.';
  SIncompleteWrapperPayload = 'Incomplete wrapper payload.';
  SIncompleteHDLCFrame = 'Incomplete HDLC frame.';
  SInvalidHDLCFrameFormat = 'Invalid HDLC frame format.';
  SInvalidHDLCClosingFlag = 'Invalid HDLC closing flag.';
  SInvalidHDLCFrameChecksum = 'Invalid HDLC frame checksum.';
  SInvalidHDLCHeaderChecksum = 'Invalid HDLC header checksum.';
  SMissingTranslatorMessage = 'Missing translator message.';
  SInvocationCounterExhausted = 'Invocation counter exhausted.';
  SInvalidCompactArrayDescription = 'Invalid compact array description: ';
  SCompactArrayNestingIsTooDeep = 'Compact array nesting is too deep.';
  SMissingCompactArrayQuantity = 'Missing compact array quantity.';
  SMissingCompactArrayElementType = 'Missing compact array element type.';
  SIncompleteCompactArrayRow = 'Incomplete compact array row.';
  SInvalidCompactArrayXML = 'Invalid compact array XML.';
  SEmptyCompactArrayDescription = 'Empty compact array description.';
  SUnexpectedCompactArrayColumns = 'Unexpected compact array columns.';
  SXMLNestingIsTooDeep = 'XML nesting is too deep.';
  SUnknownDLMSDataTag = 'Unknown DLMS data tag: ';
  SUnknownDLMSProtocolTag = 'Unknown DLMS protocol tag: ';
  SUnsupportedAssociationElement = 'Unsupported association element: ';
  SInvalidExceptionStateError = 'Invalid exception state error.';
  SInvalidExceptionServiceError = 'Invalid exception service error.';
  SUnsupportedDLMSProtocolTag = 'Unsupported DLMS protocol tag: ';
  SInvalidBoolean = 'Invalid boolean.';
  SInvalidBitString = 'Invalid bit string.';
  SInvalidDateTimeLength = 'Invalid date/time length.';
  SUnsupportedDLMSDataTag = 'Unsupported DLMS data tag: ';
  SIncompleteHDLCAddress = 'Incomplete HDLC address.';
  SInvalidHexadecimalByteRange = 'Invalid hexadecimal byte range.';
  SIncompleteDLMSXMLData = 'Incomplete DLMS XML data.';
  SAKeySystemTitleMustContainEightOctets = 'A key system title must contain eight octets.';
  SNoECKeyMaterialWasProvided = 'No EC key material was provided.';

type
  TTranslatorXmlNode = {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF};

{$IFDEF FPC}
function IsUtf8Xml(const value: string): Boolean;
var pos, size, j, first, second: Integer;
begin
  pos := 1;
  while pos <= Length(value) do
  begin
    first := Ord(value[pos]); Inc(pos);
    if first < $80 then Continue;
    if (first >= $C2) and (first <= $DF) then size := 1
    else if (first >= $E0) and (first <= $EF) then size := 2
    else if (first >= $F0) and (first <= $F4) then size := 3
    else Exit(False);
    if size > Length(value) - pos + 1 then Exit(False);
    second := Ord(value[pos]);
    if ((first = $E0) and (second < $A0)) or ((first = $ED) and (second > $9F)) or
      ((first = $F0) and (second < $90)) or ((first = $F4) and (second > $8F)) then Exit(False);
    for j := 1 to size do
    begin
      if (Ord(value[pos]) and $C0) <> $80 then Exit(False);
      Inc(pos);
    end;
  end;
  Result := True;
end;
{$ENDIF}

function CoapCodeName(code: Byte): string;
begin
  case code of
    0: Result := 'Method.None';
    1: Result := 'Method.Get';
    2: Result := 'Method.Post';
    3: Result := 'Method.Put';
    4: Result := 'Method.Delete';
    5: Result := 'Method.Fetch';
    6: Result := 'Method.Patch';
    7: Result := 'Method.IPatch';
    64: Result := 'Success.None';
    65: Result := 'Success.Created';
    66: Result := 'Success.Deleted';
    67: Result := 'Success.Valid';
    68: Result := 'Success.Changed';
    69: Result := 'Success.Content';
    95: Result := 'Success.Continue';
    128: Result := 'ClientError.BadRequest';
    129: Result := 'ClientError.Unauthorized';
    130: Result := 'ClientError.BadOption';
    131: Result := 'ClientError.Forbidden';
    132: Result := 'ClientError.NotFound';
    133: Result := 'ClientError.MethodNotAllowed';
    134: Result := 'ClientError.NotAcceptable';
    136: Result := 'ClientError.RequestEntityIncomplete';
    137: Result := 'ClientError.Conflict';
    140: Result := 'ClientError.PreconditionFailed';
    141: Result := 'ClientError.RequestEntityTooLarge';
    143: Result := 'ClientError.UnsupportedContentFormat';
    224: Result := 'Signaling.Unassigned';
    225: Result := 'Signaling.CSM';
    226: Result := 'Signaling.Ping';
    227: Result := 'Signaling.Pong';
    228: Result := 'Signaling.Release';
    229: Result := 'Signaling.Abort';
    else Result := IntToStr(code);
  end;
end;

procedure ReleaseTranslatorValue(value: TValue);
var values: TGXValueArray; j: Integer;
begin
  if value.IsType<TGXValueArray> then
  begin
    values := value.AsType<TGXValueArray>;
    for j := 0 to Length(values) - 1 do ReleaseTranslatorValue(values[j]);
  end
  else if value.IsObject and (value.AsObject <> nil) then value.AsObject.Free;
end;

procedure AppendTypedValue(xml: TGXDLMSTranslatorStructure; value: TGXByteBuffer;
  standard: TStandard = TStandard.DLMS);
var info: TGXDataInfo; decoded: TValue;
begin
  info := TGXDataInfo.Create;
  try
    info.Xml := xml;
    info.Standard := standard;
    decoded := TGXCommon.GetData(value, info);
    try
      if not info.Complete then raise EArgumentException.Create(SIncompleteDLMSDataValue);
    finally ReleaseTranslatorValue(decoded); end;
  finally info.Free; end;
end;

procedure AppendWireDescriptor(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; method: Boolean);
var tag: LongWord;
begin
  if value.Available < 9 then raise EArgumentException.Create(SIncompleteCOSEMDescriptor);
  if method then tag := Ord(TTranslatorTags.MethodDescriptor) else tag := Ord(TTranslatorTags.AttributeDescriptor);
  xml.AppendStartTag(tag);
  xml.AppendLine(Ord(TTranslatorTags.ClassId), '', xml.IntegerToHex(value.GetUInt16, 4));
  xml.AppendLine(Ord(TTranslatorTags.InstanceId), '', value.ToHex(False, value.Position, 6));
  value.Position := value.Position + 6;
  if method then tag := Ord(TTranslatorTags.MethodId) else tag := Ord(TTranslatorTags.AttributeId);
  xml.AppendLine(tag, '', xml.IntegerToHex(value.GetUInt8, 2));
  if method then tag := Ord(TTranslatorTags.MethodDescriptor) else tag := Ord(TTranslatorTags.AttributeDescriptor);
  xml.AppendEndTag(tag);
end;

procedure AppendWireBlock(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; tag: LongWord);
var count, last: Integer;
begin
  last := value.GetUInt8;
  if not (last in [0, 1]) then raise EArgumentException.Create(SInvalidLastBlockFlag);
  xml.AppendStartTag(tag);
  xml.AppendLine(Ord(TTranslatorTags.LastBlock), '', xml.IntegerToHex(last, 2));
  xml.AppendLine(Ord(TTranslatorTags.BlockNumber), '', xml.IntegerToHex(value.GetUInt32, 8, False));
  count := TGXCommon.GetObjectCount(value);
  if count > value.Available then raise EArgumentException.Create(SIncompleteApplicationBlock);
  xml.AppendLine(Ord(TTranslatorTags.RawData), '', value.ToHex(False, value.Position, count));
  value.Position := value.Position + count;
  xml.AppendEndTag(tag);
end;

constructor TGXDLMSTranslator.Create();
begin
  Create(TTranslatorOutputType.SimpleXml);
end;

destructor TGXDLMSTranslator.Destroy;
begin
  FreeAndNil(FCoapFrames);
  FreeAndNil(FKeys);
  FreeAndNil(FPduFrames);
  if FTags <> Nil then
  begin
    FTags.Clear();
    FreeAndNil(FTags);
  end;
  if FTagsByName <> Nil then
  begin
    FTagsByName.Clear();
    FreeAndNil(FTagsByName);
  end;
  inherited;
end;

class procedure TGXDLMSTranslator.GetTags(
  AType: TTranslatorOutputType;
  list: TDictionary<LONGWORD, string>;
  tagsByName: TDictionary<string, LONGWORD>);
var
  lowercase: Boolean;
  it: TPair<LONGWORD, string>;
  str_: string;
begin
 if AType = TTranslatorOutputType.SimpleXml Then
 begin
  TTranslatorSimpleTags.GetGeneralTags(AType, list);
  TTranslatorSimpleTags.GetSnTags(AType, list);
  TTranslatorSimpleTags.GetLnTags(AType, list);
  TTranslatorSimpleTags.GetGloTags(AType, list);
  TTranslatorSimpleTags.GetDedTags(AType, list);
  TTranslatorSimpleTags.GetTranslatorTags(AType, list);
  TTranslatorSimpleTags.GetDataTypeTags(list);
  end
  else
  begin
  TTranslatorStandardTags.GetGeneralTags(AType, list);
  TTranslatorStandardTags.GetSnTags(AType, list);
  TTranslatorStandardTags.GetLnTags(AType, list);
  TTranslatorStandardTags.GetGloTags(AType, list);
  TTranslatorStandardTags.GetDedTags(AType, list);
  TTranslatorStandardTags.GetTranslatorTags(AType, list);
  TTranslatorStandardTags.GetDataTypeTags(list);
  end;
  if AType = TTranslatorOutputType.StandardXml then
  begin
    list.AddOrSetValue(Ord(TCommand.Aarq), 'aarq');
    list.AddOrSetValue(Ord(TCommand.Aare), 'aare');
    list.AddOrSetValue(Ord(TCommand.ReleaseRequest), 'rlrq');
    list.AddOrSetValue(Ord(TCommand.ReleaseResponse), 'rlre');
    list.AddOrSetValue(Ord(TCommand.InitiateRequest), 'initiateRequest');
    list.AddOrSetValue(Ord(TCommand.ConfirmedServiceError), 'confirmedServiceError');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ApplicationContextName), 'application-context-name');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.AssociationResult), 'result');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ResultSourceDiagnostic), 'result-source-diagnostic');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ACSEServiceUser), 'acse-service-user');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ACSEServiceProvider), 'acse-service-provider');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.CallingAuthentication), 'calling-authentication-value');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.CallingMechanismName), 'mechanism-name');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.SenderACSERequirements), 'sender-acse-requirements');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ProposedDlmsVersionNumber), 'proposed-dlms-version-number');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ProposedConformance), 'proposed-conformance');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.ProposedMaxPduSize), 'client-max-receive-pdu-size');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.UserInformation), 'user-information');
    list.AddOrSetValue(Ord(TTranslatorTags.ResponseAllowed), 'response-allowed');
    list.AddOrSetValue(Ord(TTranslatorGeneralTags.CharString), 'charstring');
    list.AddOrSetValue($C302, 'action-request-next-pblock');
    list.AddOrSetValue($C304, 'action-request-first-pblock');
    list.AddOrSetValue($C305, 'action-request-with-list-and-first-pblock');
    list.AddOrSetValue($C306, 'action-request-with-pblock');
    list.AddOrSetValue($C702, 'action-response-with-pblock');
    list.AddOrSetValue($C704, 'action-response-next-pblock');
    list.AddOrSetValue(Ord(TCommand.DataNotificationConfirm), 'data-notification-confirm');
    list.AddOrSetValue(Ord(TTranslatorTags.PBlock), 'pblock');
    list.AddOrSetValue($C105, 'set-request-with-list-and-first-data-block');
    list.AddOrSetValue($C504, 'set-response-last-data-block-with-list');
    list.AddOrSetValue(Ord(TCommand.GeneralSigning), 'general-signing');
    list.AddOrSetValue(Ord(TCommand.GeneralCiphering), 'general-ciphering');
    list.AddOrSetValue(Ord(TTranslatorTags.Content), 'content');
    list.AddOrSetValue(Ord(TTranslatorTags.Signature), 'signature');
    list.AddOrSetValue(Ord(TCommand.ExceptionResponse), 'exception-response');
    list.AddOrSetValue(Ord(TTranslatorTags.StateError), 'state-error');
    list.AddOrSetValue(Ord(TTranslatorTags.LastBlock), 'last-block');
    list.AddOrSetValue(Ord(TTranslatorTags.RawData), 'raw-data');
  end;
  if AType = TTranslatorOutputType.SimpleXml then
  begin
    list.AddOrSetValue($C302, 'ActionRequestForNextPBlock');
    list.AddOrSetValue($C304, 'ActionRequestWithFirstBlock');
    list.AddOrSetValue($C305, 'ActionRequestWithListAndFirstBlock');
    list.AddOrSetValue($C306, 'ActionRequestWithBlock');
    list.AddOrSetValue($C702, 'ActionResponseWithPBlock');
    list.AddOrSetValue($C704, 'ActionResponseNextBlock');
    list.AddOrSetValue(Ord(TCommand.DataNotificationConfirm), 'DataNotificationConfirm');
    list.AddOrSetValue(Ord(TTranslatorTags.PBlock), 'PBlock');
    list.AddOrSetValue($C105, 'SetRequestWithListAndFirstDataBlock');
    list.AddOrSetValue($C504, 'SetResponseLastDataBlockWithList');
    list.AddOrSetValue(Ord(TCommand.GeneralSigning), 'GeneralSigning');
    list.AddOrSetValue(Ord(TCommand.GeneralCiphering), 'GeneralCiphering');
    list.AddOrSetValue(Ord(TTranslatorTags.Content), 'Content');
    list.AddOrSetValue(Ord(TTranslatorTags.Signature), 'Signature');
    list.AddOrSetValue(Ord(TCommand.ExceptionResponse), 'ExceptionResponse');
    list.AddOrSetValue(Ord(TTranslatorTags.StateError), 'StateError');
  end;
  // Simple is not case sensitive.
  lowercase := AType = TTranslatorOutputType.SimpleXml;
  for it in list do
  begin
  str_ := it.Value;
  if lowercase Then
    str_ := str_.ToLower();

  if Not tagsByName.ContainsKey(str_) Then
    tagsByName.Add(str_, it.Key);
  end;
end;

constructor TGXDLMSTranslator.Create(AType: TTranslatorOutputType);
begin
  FCoapFrames := TGXByteBuffer.Create;
  FKeys := TList<TGXTranslatorKey>.Create;
  FPduFrames := TGXByteBuffer.Create;
  FSecurity := TSecurity.None;
  FOutputType := AType;
  FTags := TDictionary<LONGWORD, string>.Create();
  FTagsByName := TDictionary<string, LONGWORD>.Create();
  GetTags(AType, FTags, FTagsByName);
  FSAck := 0;
  FRAck := 0;
  FSending := false;
  FSSendSequence := 0;
  FSReceiveSequence := 0;
  FRSendSequence := 0;
  FRReceiveSequence := 0;
  FComments := false;
  FPduOnly := false;
  FCompletePdu := false;
  FHex := false;
  FShowStringAsHex := false;
  FOmitXmlDeclaration := false;
  FOmitXmlNameSpace := false;
  FMultipleFrames := false;
  FFirstSource := -1;
  FLastInformation[0] := -1;
  FLastInformation[1] := -1;
  FSystemTitle := TEncoding.ASCII.GetBytes('ABCDEFGH');
  FServerSystemTitle := TEncoding.ASCII.GetBytes('ABCDEFGH');
  FBlockCipherKey := TBytes.Create($00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F);
  FAuthenticationKey := TBytes.Create($D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $DB, $DC, $DD, $DE, $DF);
  if AType = TTranslatorOutputType.SimpleXml Then FHex := true;
end;

class procedure TGXDLMSTranslator.AddTag(list: TDictionary<LONGWORD, string>; value: LONGWORD; text: string);
begin
  list.AddOrSetValue(value, text);
end;

function TGXDLMSTranslator.PduToXml(value: TGXByteBuffer; omitDeclaration: boolean; omitNameSpace: boolean): string;
var
  xml: TGXDLMSTranslatorStructure;
begin
  xml := TGXDLMSTranslatorStructure.Create(FOutputType, FOmitXmlNameSpace, FHex,
      FShowStringAsHex, FComments, FTags);
  try
    Result := PduToXml(xml, value, omitDeclaration, omitNameSpace, True);
  finally
    FreeAndNil(xml);
  end;
end;

procedure TGXDLMSTranslator.GetCiphering(settings: TGXDLMSSettings; AForce: Boolean);
begin
  if settings.Cipher <> Nil then
  begin
    settings.Cipher.Free();
    settings.Cipher := Nil;
  end;
  if AForce or (FSecurity <> TSecurity.None) Then
  begin
    settings.Cipher := TGXCiphering.Create(FSystemTitle);
    settings.Cipher.Security := FSecurity;
    settings.Cipher.SecuritySuite := FSecuritySuite;
    settings.Cipher.BlockCipherKey := FBlockCipherKey;
    settings.Cipher.AuthenticationKey := FAuthenticationKey;
    settings.Cipher.InvocationCounter := FInvocationCounter;
    settings.Cipher.DedicatedKey := FDedicatedKey;
    settings.Cipher.SourceSystemTitle := FServerSystemTitle;
  end
end;

function TGXDLMSTranslator.ResolveKey(purpose: TGXTranslatorKeyPurpose;
  const title: TBytes; privateKey: Boolean; const value: TBytes): TBytes;
var entry: TGXTranslatorKey; request: TGXTranslatorKeyRequest;
begin
  Result := value;
  if Length(Result) <> 0 then Exit;
  for entry in FKeys do
    if (entry.Purpose = purpose) and (ToHex(entry.SystemTitle, False) = ToHex(title, False)) then
    begin
      if privateKey then Result := entry.Pair.PrivateKey else Result := entry.Pair.PublicKey;
      if Length(Result) <> 0 then Exit;
    end;
  if Assigned(FOnKeys) then
  begin
    request.Purpose := purpose;
    request.SecuritySuite := FSecuritySuite;
    request.SystemTitle := title;
    request.PrivateKey := privateKey;
    request.Key := nil;
    FOnKeys(Self, request);
    Result := request.Key;
  end;
end;

procedure TGXDLMSTranslator.AppendDecryptComment(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; start: Integer; command: TCommand);
var clone: TGXByteBuffer; cipher: TGXCiphering; parameter: TAesGcmParameter;
    key, title: TBytes; xmlLength: Integer;
    request: TGXTranslatorCryptoRequest; purpose: TGXTranslatorKeyPurpose;
begin
  if not FComments then Exit;
  key := FBlockCipherKey;
  purpose := TGXTranslatorKeyPurpose.BlockCipher;
  if command in [TCommand.GeneralDedCiphering, TCommand.DedGetRequest,
    TCommand.DedSetRequest, TCommand.DedMethodRequest, TCommand.DedGetResponse,
    TCommand.DedSetResponse, TCommand.DedMethodResponse] then
  begin key := FDedicatedKey; purpose := TGXTranslatorKeyPurpose.Dedicated; end;
  title := FSystemTitle;
  if command in [TCommand.GloGetResponse, TCommand.GloSetResponse,
    TCommand.GloMethodResponse, TCommand.DedGetResponse, TCommand.DedSetResponse,
    TCommand.DedMethodResponse] then title := FServerSystemTitle;
  key := ResolveKey(purpose, title, False, key);
  if (Length(key) = 0) and not Assigned(FOnCrypto) then Exit;
  clone := TGXByteBuffer.Create(value.SubArray(start, value.Size - start));
  cipher := TGXCiphering.Create(title);
  xmlLength := xml.GetXmlLength;
  try
    cipher.AuthenticationKey := ResolveKey(TGXTranslatorKeyPurpose.Authentication, title, False, FAuthenticationKey);
    try
      request.Result := nil;
      if Assigned(FOnCrypto) then
      begin
        request.Encrypt := False; request.Command := command;
        request.SecuritySuite := FSecuritySuite; request.SystemTitle := title;
        request.RecipientSystemTitle := FSystemTitle; request.Data := clone.ToArray;
        FOnCrypto(Self, request);
      end;
      parameter := nil;
      if request.Result <> nil then
      begin clone.Clear; clone.SetArray(request.Result); end
      else parameter := cipher.Decrypt(title, key, clone);
      try
        xml.StartComment('Decrypt data: ' + clone.ToHex(True, 0, clone.Size));
        try PduToXml(xml, clone, True, True, False);
        finally xml.EndComment; end;
      finally parameter.Free; end;
    except xml.SetXmlLength(xmlLength); end;
  finally cipher.Free; clone.Free; end;
end;

procedure TGXDLMSTranslator.LnRequestToXml(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; command: TCommand);
var kind, invoke, count, j, selection: Integer;
  procedure SelectionValue;
  begin
    selection := value.GetUInt8;
    if not (selection in [0, 1]) then raise EArgumentException.Create(SInvalidAccessSelectionFlag);
    if selection <> 0 then
    begin
      xml.AppendStartTag(Ord(TTranslatorTags.AccessSelection));
      xml.AppendLine(Ord(TTranslatorTags.AccessSelector), '', xml.IntegerToHex(value.GetUInt8, 2));
      xml.AppendStartTag(Ord(TTranslatorTags.AccessParameters));
      AppendTypedValue(xml, value, FStandard);
      xml.AppendEndTag(Ord(TTranslatorTags.AccessParameters));
      xml.AppendEndTag(Ord(TTranslatorTags.AccessSelection));
    end;
  end;
begin
  kind := value.GetUInt8; invoke := value.GetUInt8;
  xml.AppendStartTag(Ord(command)); xml.AppendStartTag(command, kind);
  xml.AppendLine(Ord(TTranslatorTags.InvokeId), '', xml.IntegerToHex(invoke, 2));
  if command = TCommand.SetRequest then
  begin
    if kind in [1, 2] then
    begin AppendWireDescriptor(xml, value, False); SelectionValue; end
    else if kind in [4, 5] then
    begin
      count := TGXCommon.GetObjectCount(value);
      if count = 0 then raise EArgumentException.Create(SAnAttributeListMustNotBeEmpty);
      xml.AppendStartTag(Ord(TTranslatorTags.AttributeDescriptorList), 'Qty', xml.IntegerToHex(count, 2), False);
      for j := 1 to count do
      begin
        xml.AppendStartTag(Ord(TTranslatorTags.AttributeDescriptorWithSelection));
        AppendWireDescriptor(xml, value, False); SelectionValue;
        xml.AppendEndTag(Ord(TTranslatorTags.AttributeDescriptorWithSelection));
      end;
      xml.AppendEndTag(Ord(TTranslatorTags.AttributeDescriptorList));
    end;
    if kind = 1 then
    begin
      xml.AppendStartTag(Ord(TTranslatorTags.Value)); AppendTypedValue(xml, value, FStandard);
      xml.AppendEndTag(Ord(TTranslatorTags.Value));
    end
    else if kind in [2, 3, 5] then AppendWireBlock(xml, value, Ord(TTranslatorTags.DataBlock))
    else if kind = 4 then
    begin
      count := TGXCommon.GetObjectCount(value);
      xml.AppendStartTag(Ord(TTranslatorTags.ValueList), 'Qty', xml.IntegerToHex(count, 2), False);
      for j := 1 to count do AppendTypedValue(xml, value, FStandard);
      xml.AppendEndTag(Ord(TTranslatorTags.ValueList));
    end
    else raise EArgumentException.Create(SInvalidSETRequestType);
  end
  else
  begin
    case kind of
      1:
      begin
        AppendWireDescriptor(xml, value, True);
        selection := value.GetUInt8;
        if not (selection in [0, 1]) then raise EArgumentException.Create(SInvalidMethodParameterFlag);
        if selection <> 0 then
        begin
          xml.AppendStartTag(Ord(TTranslatorTags.MethodInvocationParameters));
          AppendTypedValue(xml, value, FStandard);
          xml.AppendEndTag(Ord(TTranslatorTags.MethodInvocationParameters));
        end;
      end;
      2: xml.AppendLine(Ord(TTranslatorTags.BlockNumber), '', xml.IntegerToHex(value.GetUInt32, 8, False));
      4:
      begin AppendWireDescriptor(xml, value, True); AppendWireBlock(xml, value, Ord(TTranslatorTags.DataBlock)); end;
      6: AppendWireBlock(xml, value, Ord(TTranslatorTags.DataBlock));
      else raise EArgumentException.Create(SUnsupportedACTIONRequestType);
    end;
  end;
  if value.Available <> 0 then raise EArgumentException.Create(STrailingLNRequestData);
  xml.AppendEndTag(command, kind); xml.AppendEndTag(Ord(command));
end;

procedure TGXDLMSTranslator.AccessToXml(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; command: TCommand);
var invoke: Cardinal; count, j, operation, status, dateLength, present: Integer;
  procedure Descriptors;
  var total, index, op: Integer;
  begin
    total := TGXCommon.GetObjectCount(value);
    xml.AppendStartTag(Ord(TTranslatorTags.ListOfAccessRequestSpecification), 'Qty', xml.IntegerToHex(total, 2), False);
    for index := 1 to total do
    begin
      op := value.GetUInt8;
      if not (op in [1, 2, 3]) then raise EArgumentException.Create(SInvalidAccessOperation);
      xml.AppendStartTag(Ord(TTranslatorTags.AccessRequestSpecification));
      xml.AppendStartTag(TCommand.AccessRequest, op);
      AppendWireDescriptor(xml, value, op = 3);
      xml.AppendEndTag(TCommand.AccessRequest, op);
      xml.AppendEndTag(Ord(TTranslatorTags.AccessRequestSpecification));
    end;
    xml.AppendEndTag(Ord(TTranslatorTags.ListOfAccessRequestSpecification));
  end;
begin
  invoke := value.GetUInt32;
  xml.AppendStartTag(Ord(command));
  xml.AppendLine(Ord(TTranslatorTags.LongInvokeId), '', xml.IntegerToHex(invoke, 2, False));
  dateLength := TGXCommon.GetObjectCount(value);
  if (dateLength <> 0) and (dateLength <> 12) then raise EArgumentException.Create(SInvalidAccessDateTimeLength);
  if dateLength > value.Available then raise EArgumentException.Create(SIncompleteAccessDateTime);
  xml.AppendLine(Ord(TTranslatorTags.DateTime), '', value.ToHex(False, value.Position, dateLength));
  value.Position := value.Position + dateLength;
  if command = TCommand.AccessRequest then
  begin
    xml.AppendStartTag(Ord(TTranslatorTags.AccessRequestBody)); Descriptors;
  end
  else
  begin
    xml.AppendStartTag(Ord(TTranslatorTags.AccessResponseBody));
    present := value.GetUInt8;
    if not (present in [0, 1]) then raise EArgumentException.Create(SInvalidAccessDescriptorPresenceFlag);
    if present = 1 then Descriptors;
  end;
  count := TGXCommon.GetObjectCount(value);
  if command = TCommand.AccessRequest then operation := Ord(TTranslatorTags.AccessRequestListOfData)
  else operation := Ord(TTranslatorTags.AccessResponseListOfData);
  xml.AppendStartTag(operation, 'Qty', xml.IntegerToHex(count, 2), False);
  for j := 1 to count do
  begin
    if FOutputType = TTranslatorOutputType.StandardXml then xml.AppendStartTag(TCommand.WriteRequest, 0);
    AppendTypedValue(xml, value, FStandard);
    if FOutputType = TTranslatorOutputType.StandardXml then xml.AppendEndTag(TCommand.WriteRequest, 0);
  end;
  xml.AppendEndTag(operation);
  if command = TCommand.AccessResponse then
  begin
    count := TGXCommon.GetObjectCount(value);
    xml.AppendStartTag(Ord(TTranslatorTags.ListOfAccessResponseSpecification), 'Qty', xml.IntegerToHex(count, 2), False);
    for j := 1 to count do
    begin
      operation := value.GetUInt8; status := value.GetUInt8;
      if not (operation in [1, 2, 3]) then raise EArgumentException.Create(SInvalidAccessResponseOperation);
      xml.AppendStartTag(Ord(TTranslatorTags.AccessResponseSpecification));
      xml.AppendStartTag(TCommand.AccessResponse, operation);
      xml.AppendLine(Ord(TTranslatorTags.Result), '', ErrorCodeToString(FOutputType, TErrorCode(status)));
      xml.AppendEndTag(TCommand.AccessResponse, operation);
      xml.AppendEndTag(Ord(TTranslatorTags.AccessResponseSpecification));
    end;
    xml.AppendEndTag(Ord(TTranslatorTags.ListOfAccessResponseSpecification));
    xml.AppendEndTag(Ord(TTranslatorTags.AccessResponseBody));
  end
  else xml.AppendEndTag(Ord(TTranslatorTags.AccessRequestBody));
  xml.AppendEndTag(Ord(command));
end;

procedure TGXDLMSTranslator.MethodResponseToXml(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer);
var kind, invoke, status, present, choice: Integer;
begin
  kind := value.GetUInt8; invoke := value.GetUInt8;
  xml.AppendStartTag(Ord(TCommand.MethodResponse)); xml.AppendStartTag(TCommand.MethodResponse, kind);
  xml.AppendLine(Ord(TTranslatorTags.InvokeId), '', xml.IntegerToHex(invoke, 2));
  case kind of
    1:
    begin
      if FOutputType = TTranslatorOutputType.StandardXml then xml.AppendStartTag(Ord(TTranslatorTags.SingleResponse));
      status := value.GetUInt8;
      xml.AppendLine(Ord(TTranslatorTags.Result), '', ErrorCodeToString(FOutputType, TErrorCode(status)));
      if value.Available <> 0 then
      begin
        present := value.GetUInt8;
        if not (present in [0, 1]) then raise EArgumentException.Create(SInvalidActionReturnPresenceFlag);
        if present = 1 then
        begin
          xml.AppendStartTag(Ord(TTranslatorTags.ReturnParameters)); choice := value.GetUInt8;
          if choice = 0 then
          begin
            xml.AppendStartTag(Ord(TTranslatorTags.Data)); AppendTypedValue(xml, value, FStandard);
            xml.AppendEndTag(Ord(TTranslatorTags.Data));
          end
          else if choice = 1 then xml.AppendLine(Ord(TTranslatorTags.DataAccessError), '', ErrorCodeToString(FOutputType, TErrorCode(value.GetUInt8)))
          else raise EArgumentException.Create(SInvalidActionReturnChoice);
          xml.AppendEndTag(Ord(TTranslatorTags.ReturnParameters));
        end;
      end;
      if FOutputType = TTranslatorOutputType.StandardXml then xml.AppendEndTag(Ord(TTranslatorTags.SingleResponse));
    end;
    2: AppendWireBlock(xml, value, Ord(TTranslatorTags.PBlock));
    4: xml.AppendLine(Ord(TTranslatorTags.BlockNumber), '', xml.IntegerToHex(value.GetUInt32, 8, False));
    else raise EArgumentException.Create(SUnsupportedACTIONResponseType);
  end;
  xml.AppendEndTag(TCommand.MethodResponse, kind); xml.AppendEndTag(Ord(TCommand.MethodResponse));
end;

procedure TGXDLMSTranslator.NotificationToXml(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; command: TCommand);
var invoke: Cardinal; count: Integer;
begin
  xml.AppendStartTag(Ord(command));
  if command = TCommand.DataNotificationConfirm then
  begin
    invoke := value.GetUInt32;
    xml.AppendLine(Ord(TTranslatorTags.LongInvokeId), '', xml.IntegerToHex(invoke, 8, False));
  end
  else
  begin
    invoke := value.GetUInt8;
    if invoke <> $C1 then xml.AppendLine(Ord(TTranslatorTags.InvokeId), '', xml.IntegerToHex(invoke, 2));
  end;
  count := TGXCommon.GetObjectCount(value);
  if (count <> 0) and (count <> 12) then raise EArgumentException.Create(SInvalidNotificationDateTimeLength);
  if count > value.Available then raise EArgumentException.Create(SIncompleteNotificationDateTime);
  xml.AppendLine(Ord(TTranslatorTags.DateTime), '', value.ToHex(False, value.Position, count));
  value.Position := value.Position + count;
  if command = TCommand.EventNotification then
  begin
    AppendWireDescriptor(xml, value, False);
    xml.AppendStartTag(Ord(TTranslatorTags.AttributeValue)); AppendTypedValue(xml, value, FStandard);
    xml.AppendEndTag(Ord(TTranslatorTags.AttributeValue));
  end;
  xml.AppendEndTag(Ord(command));
end;

procedure TGXDLMSTranslator.GeneralProtectionToXml(xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer; command: TCommand);
var transaction, origin, recipient, dateTime, other, header, content, signature,
    keyData, key, peer, secret, digest, plain: TBytes;
    start, scheme, count, size, j: Integer;
    preimage, packet: TGXByteBuffer;
    parameter: TAesGcmParameter;
    verified, decrypt: Boolean;
    transactionValue: UInt64;
    signingPair, agreementPair: TGXEccKeyPair;
    request: TGXTranslatorCryptoRequest;
  function ReadField(minimum, maximum: Integer): TBytes;
  var length_: Integer;
  begin
    length_ := TGXCommon.GetObjectCount(value);
    if (length_ < minimum) or (length_ > maximum) or (length_ > value.Available) then
      raise EArgumentException.Create(SInvalidGeneralProtectionFieldLength);
    Result := value.SubArray(value.Position, length_);
    value.Position := value.Position + length_;
  end;
begin
  signingPair := FSigningKeyPair;
  agreementPair := FKeyAgreementKeyPair;
  start := value.Position;
  transaction := ReadField(0, 8);
  origin := ReadField(8, 8);
  recipient := ReadField(8, 8);
  dateTime := ReadField(0, 12);
  if (Length(dateTime) <> 0) and (Length(dateTime) <> 12) then
    raise EArgumentException.Create(SInvalidGeneralProtectionDateTimeLength);
  other := ReadField(0, value.Available);
  header := value.SubArray(start, value.Position - start);
  signingPair.PublicKey := ResolveKey(TGXTranslatorKeyPurpose.Signing, origin, False, signingPair.PublicKey);
  agreementPair.PublicKey := ResolveKey(TGXTranslatorKeyPurpose.KeyAgreement, origin, False, agreementPair.PublicKey);
  agreementPair.PrivateKey := ResolveKey(TGXTranslatorKeyPurpose.KeyAgreement, recipient, True, agreementPair.PrivateKey);
  if (Length(agreementPair.PrivatePublicKey) = 0) and (Length(agreementPair.PrivateKey) <> 0) then
    agreementPair.PrivatePublicKey := TGXEcc.PublicKey(agreementPair.PrivateKey);
  scheme := 0;
  keyData := nil;
  if command = TCommand.GeneralCiphering then
  begin
    count := value.GetUInt8;
    if count <> 0 then
    begin
      if (count <> 1) or (value.GetUInt8 <> 2) or (TGXCommon.GetObjectCount(value) <> 1) then
        raise EArgumentException.Create(SUnsupportedGeneralCipheringKeyInformation);
      scheme := value.GetUInt8;
      if not (scheme in [1, 2]) then raise EArgumentException.Create(SInvalidKeyAgreementScheme);
      keyData := ReadField(0, value.Available);
    end;
  end;
  content := ReadField(1, value.Available);
  signature := nil;
  verified := False;
  preimage := TGXByteBuffer.Create;
  packet := TGXByteBuffer.Create;
  parameter := nil;
  try
    if command = TCommand.GeneralSigning then
    begin
      signature := ReadField(64, 96);
      if not (Length(signature) in [64, 96]) then raise EArgumentException.Create(SInvalidSignatureLength);
      if value.Available <> 0 then raise EArgumentException.Create(STrailingGeneralSigningData);
      if Length(signingPair.PublicKey) <> 0 then
      begin
        preimage.SetArray(header); preimage.SetArray(content);
        verified := TGXEcc.Verify(signingPair.PublicKey, preimage.ToArray, signature);
        if not verified then raise ESecurityError.Create(SInvalidGeneralSigningSignature);
      end;
    end;
    request.Result := nil;
    if Assigned(FOnCrypto) then
    begin
      request.Encrypt := False; request.Command := command; request.SecuritySuite := FSecuritySuite;
      request.SystemTitle := origin; request.RecipientSystemTitle := recipient;
      request.Data := value.SubArray(start - 1, value.Position - start + 1);
      FOnCrypto(Self, request);
      if request.Result <> nil then verified := True;
    end;
    key := ResolveKey(TGXTranslatorKeyPurpose.BlockCipher, origin, False, FBlockCipherKey);
    decrypt := FComments;
    if command = TCommand.GeneralSigning then
      decrypt := decrypt and verified;
    if decrypt and (request.Result = nil) and (command = TCommand.GeneralCiphering) and (scheme <> 0) then
    begin
      decrypt := (Length(agreementPair.PrivateKey) <> 0) and
        (Length(agreementPair.PrivatePublicKey) <> 0);
      if decrypt then
      begin
        peer := agreementPair.PublicKey;
        if scheme = 1 then
        begin
          size := Length(agreementPair.PrivateKey);
          if Length(keyData) <> 4 * size then raise EArgumentException.Create(SInvalidEphemeralKeyLength);
          if Length(signingPair.PublicKey) = 0 then raise ESecurityError.Create(SMissingEphemeralVerificationKey);
          preimage.Clear; preimage.SetUInt8(1); preimage.SetArray(keyData, 0, 2 * size);
          if not TGXEcc.Verify(signingPair.PublicKey, preimage.ToArray, Copy(keyData, 2 * size, 2 * size)) then
            raise ESecurityError.Create(SInvalidEphemeralKeySignature);
          SetLength(peer, 1 + 2 * size); peer[0] := 4;
          Move(keyData[0], peer[1], 2 * size);
        end
        else if Length(keyData) <> 0 then raise EArgumentException.Create(SInvalidStaticKeyParameters);
        secret := TGXEcc.SharedSecret(agreementPair.PrivatePublicKey,
          agreementPair.PrivateKey, peer);
        preimage.Clear; preimage.SetUInt32(1); preimage.SetArray(secret);
        preimage.SetArray(HexToBytes('608574050803'));
        if FSecuritySuite = TSecuritySuite.Suite1 then preimage.SetUInt8(0) else preimage.SetUInt8(1);
        preimage.SetArray(origin);
        if scheme = 2 then
        begin
          TGXCommon.SetObjectCount(Length(transaction), preimage);
          preimage.SetArray(transaction);
        end;
        preimage.SetArray(recipient);
        digest := TGXEcc.Hash(preimage.ToArray, Length(agreementPair.PrivatePublicKey));
        if FSecuritySuite = TSecuritySuite.Suite1 then key := Copy(digest, 0, 16)
        else key := Copy(digest, 0, 32);
      end;
    end;
    plain := request.Result;
    if decrypt and (plain = nil) then
    begin
      if command = TCommand.GeneralCiphering then
      begin
        packet.SetUInt8(Ord(TCommand.GloGetRequest));
        TGXCommon.SetObjectCount(Length(content), packet); packet.SetArray(content);
      end
      else packet.SetArray(content);
      if (command = TCommand.GeneralCiphering) or
        (content[0] in [$21, $25, $26, $28, $2C, $2D, $C8..$CF, $D0..$D7, $DB, $DC]) then
      begin
        parameter := TAesGcmParameter.Create(origin, key, ResolveKey(TGXTranslatorKeyPurpose.Authentication, origin, False, FAuthenticationKey));
        if command = TCommand.GeneralCiphering then parameter.GeneralHeader := header;
        plain := TGXDLMSChippering.DecryptAesGcm(parameter, packet);
      end
      else plain := content;
    end;
    xml.AppendStartTag(Ord(command));
    transactionValue := 0;
    for j := 0 to Length(transaction) - 1 do transactionValue := (transactionValue shl 8) or transaction[j];
    xml.AppendLine(Ord(TTranslatorTags.TransactionId), '', xml.IntegerToHex(transactionValue, 16));
    xml.AppendLine(Ord(TTranslatorTags.OriginatorSystemTitle), '', ToHex(origin, False));
    xml.AppendLine(Ord(TTranslatorTags.RecipientSystemTitle), '', ToHex(recipient, False));
    xml.AppendLine(Ord(TTranslatorTags.DateTime), '', ToHex(dateTime, False));
    xml.AppendLine(Ord(TTranslatorTags.OtherInformation), '', ToHex(other, False));
    if command = TCommand.GeneralCiphering then
    begin
      xml.AppendStartTag(Ord(TTranslatorTags.KeyInfo));
      xml.AppendStartTag(Ord(TTranslatorTags.AgreedKey));
      xml.AppendLine(Ord(TTranslatorTags.KeyParameters), '', IntToHex(scheme, 2));
      xml.AppendLine(Ord(TTranslatorTags.KeyCipheredData), '', ToHex(keyData, False));
      xml.AppendEndTag(Ord(TTranslatorTags.AgreedKey));
      xml.AppendEndTag(Ord(TTranslatorTags.KeyInfo));
    end;
    if Length(plain) <> 0 then
    begin
      packet.Clear; packet.SetArray(plain);
      xml.StartComment('Decrypt data: ' + ToHex(plain, True));
      PduToXml(xml, packet, True, True, False);
      xml.EndComment;
    end;
    if command = TCommand.GeneralSigning then
    begin
      xml.AppendLine(Ord(TTranslatorTags.Content), '', ToHex(content, False));
      xml.AppendLine(Ord(TTranslatorTags.Signature), '', ToHex(signature, False));
    end
    else xml.AppendLine(Ord(TTranslatorTags.CipheredContent), '', ToHex(content, False));
    xml.AppendEndTag(Ord(command));
  finally
    if Length(secret) <> 0 then FillChar(secret[0], Length(secret), 0);
    parameter.Free; packet.Free; preimage.Free;
  end;
end;

procedure TGXDLMSTranslator.GetUa(data: TGXByteBuffer; xml: TGXDLMSTranslatorStructure);
var
  len: BYTE;
  id: THDLCInfo;
  value: LONGWORD;
begin
  // Skip FromatID
  data.GetUInt8();
  // Skip Group ID.
  data.GetUInt8();
  // Skip Group len
  data.GetUInt8();
  while (data.Position < data.Size) do
  begin
    id := THDLCInfo(data.GetUInt8());
    len := data.GetUInt8();
    case len of
    1:
    begin
    value := data.GetUInt8();
    end;
    2:
    begin
    value := data.GetUInt16();
    end;
    4:
    begin
    value := data.GetUInt32();
    end;
    else
    raise EArgumentException.Create(SInvalidParameter);
    end;
    case id of
    THDLCInfo.MaxInfoTX:
    begin
      xml.AppendLine('<MaxInfoTX Value="' + IntToStr(value) + '" />');
    end;
    HDLCInfo.MaxInfoRX:
    begin
      xml.AppendLine('<MaxInfoRX Value="' + IntToStr(value) + '" />');
    end;
    HDLCInfo.WindowSizeTX:
    begin
      xml.AppendLine('<WindowSizeTX Value="' + IntToStr(value) + '" />');
    end;
    HDLCInfo.WindowSizeRX:
    begin
      xml.AppendLine('<WindowSizeRX Value="' + IntToStr(value) + '" />');
    end;
    else
    raise EArgumentException.Create(SInvalidParameter);
    end;
  end;
end;

function TGXDLMSTranslator.PduToXml(
  xml: TGXDLMSTranslatorStructure;
  value: TGXByteBuffer;
  omitDeclaration: Boolean;
  omitNameSpace: Boolean;
  allowUnknownCommand: Boolean): string;
var
  str_: string;
  data: TGXReplyData;
  ch: BYTE;
  cmd: BYTE;
  len: WORD;
  cnt: Integer;
  settings: TGXDLMSSettings;
  s: TGXDLMSSettings;
  tmpStr: string;
  originalPosition, len2: Integer;
  st: TBytes;
begin
  Result := '';
  settings := TGXDLMSSettings.Create(True);
  try
  GetCiphering(settings, False);
  cmd := value.GetUInt8();
  FLastCommand := TCommand(cmd);
  //If UA
  if cmd = $81 then
  begin
    value.Position := 0;
    GetUa(value, xml);
  end
  else
  case TCommand(cmd) of
  TCommand.AARQ:
  begin
    value.Position := 0;
    TGXAPDU.ParsePDU(settings, settings.Cipher, value, xml);
  end;
  TCommand.InitiateRequest:
  begin
    value.Position := 0;
    TGXAPDU.ParseInitiate(true, settings, settings.Cipher, value, xml);
  end;
  TCommand.InitiateResponse:
begin
    value.Position := 0;
    s := TGXDLMSSettings.Create(false);
  try
    GetCiphering(s, True);
    TGXAPDU.ParseInitiate(true, s, s.Cipher, value, xml);
  finally
    FreeAndNil(s);
  end;
  end;
  TCommand.AARE:
  begin
    value.Position := 0;
    s := TGXDLMSSettings.Create(false);
    try
      GetCiphering(s, True);
      TGXAPDU.ParsePDU(s, s.Cipher, value, xml);
    finally
      FreeAndNil(s);
    end;
  end;
  TCommand.GetRequest:
    TGXDLMSLNCommandHandler.HandleGetRequest(settings, Nil, value, Nil, xml, TCommand.None);
  TCommand.SetRequest:
    LnRequestToXml(xml, value, TCommand(cmd));
  TCommand.ReadRequest:
    TGXDLMSSNCommandHandler.HandleReadRequest(settings, Nil, value, Nil, xml, TCommand.None);
  TCommand.MethodRequest:
    LnRequestToXml(xml, value, TCommand(cmd));
  TCommand.WriteRequest:
     TGXDLMSSNCommandHandler.HandleWriteRequest(settings, Nil, value, Nil, xml, TCommand.None);
  TCommand.AccessRequest, TCommand.AccessResponse:
    AccessToXml(xml, value, TCommand(cmd));
  TCommand.MethodResponse:
    MethodResponseToXml(xml, value);
  TCommand.DataNotificationConfirm:
    NotificationToXml(xml, value, TCommand(cmd));
  TCommand.DataNotification:
  begin
    data := TGXReplyData.Create();
    try
      data.Xml := xml;
      data.Data := value;
      value.Position := 0;
      TGXDLMS.GetPdu(settings, data);
    finally
      data.Data := Nil;
      FreeAndNil(data);
    end;
  end;
  TCommand.InformationReport:
  begin
    data := TGXReplyData.Create();
    try
      data.Xml := xml;
      data.Data := value;
      TGXDLMSSNCommandHandler.HandleInformationReport(settings, data);
    finally
      data.Data := Nil;
      FreeAndNil(data);
    end;
  end;
  TCommand.EventNotification:
    NotificationToXml(xml, value, TCommand(cmd));
  TCommand.GatewayRequest, TCommand.GatewayResponse:
  begin
    xml.AppendStartTag(cmd);
    xml.AppendLine(Ord(TTranslatorTags.NetworkId), '', IntToStr(value.GetUInt8));
    cnt := TGXCommon.GetObjectCount(value);
    xml.AppendLine(Ord(TTranslatorTags.PhysicalDeviceAddress), '', value.ToHex(False, value.Position, cnt));
    value.Position := value.Position + cnt;
    PduToXml(xml, value, True, True, False);
    xml.AppendEndTag(cmd);
  end;
  TCommand.ExceptionResponse,
  TCommand.ReadResponse, TCommand.WriteResponse, TCommand.GetResponse, TCommand.SetResponse, TCommand.GeneralBlockTransfer:
  begin
    data := TGXReplyData.Create();
    try
      data.Xml := xml;
      data.Data := value;
      value.Position := 0;
      TGXDLMS.GetPdu(settings, data);
    finally
      data.Data := Nil;
      FreeAndNil(data);
    end;
  end;
  TCommand.GeneralCiphering, TCommand.GeneralSigning:
    GeneralProtectionToXml(xml, value, TCommand(cmd));
  TCommand.ReleaseRequest:
  begin
    xml.AppendStartTag(cmd);
    value.GetUInt8();
    // Len.
    if value.Available() <> 0 Then
    begin
    // BerType
    value.GetUInt8();
    // Len.
    value.GetUInt8();
    ch := value.GetUInt8();
    if xml.OutputType = TTranslatorOutputType.SimpleXml Then
      str_ := TTranslatorSimpleTags.ReleaseRequestReasonToString(TReleaseRequestReason(ch))
    else
      str_ := TTranslatorStandardTags.ReleaseRequestReasonToString(TReleaseRequestReason(ch));
    xml.AppendLine(LONGWORD(TTranslatorTags.Reason), '', str_);
    if value.Available() <> 0 Then
      try
        TGXAPDU.ParsePDU2(settings, settings.Cipher, value, xml);
      except
        // It's OK if this fails. Ciphering settings are not correct.
      end;
    end;
    xml.AppendEndTag(cmd);
  end;
  TCommand.ReleaseResponse:
  begin
    xml.AppendStartTag(cmd);
    ch := value.GetUInt8();
    if ch <> 0 Then
    begin
    //BerType
    value.GetUInt8();
    //Len.
    value.GetUInt8();
    ch := value.GetUInt8();
    if xml.OutputType = TTranslatorOutputType.SimpleXml Then
      str_ := TTranslatorSimpleTags.ReleaseResponseReasonToString(TReleaseResponseReason(ch))
    else
      str_ := TTranslatorStandardTags.ReleaseResponseReasonToString(TReleaseResponseReason(ch));
    xml.AppendLine(LONGWORD(TTranslatorTags.Reason), '', str_);
    if value.Available() <> 0 Then
      TGXAPDU.ParsePDU2(settings, settings.Cipher, value, xml);
    end;
    xml.AppendEndTag(cmd);
  end;
  TCommand.GloReadRequest, TCommand.GloWriteRequest,TCommand.GloGetRequest,TCommand.GloSetRequest, TCommand.GloMethodRequest,
  TCommand.GloReadResponse, TCommand.GloWriteResponse,TCommand.GloGetResponse,TCommand.GloSetResponse,TCommand.GloMethodResponse,
  TCommand.DedGetRequest, TCommand.DedSetRequest,TCommand.DedMethodRequest,
  TCommand.DedGetResponse,TCommand.DedSetResponse,TCommand.DedMethodResponse:
  begin
    AppendDecryptComment(xml, value, value.Position - 1, TCommand(cmd));
    cnt := TGXCommon.GetObjectCount(value);
    if cnt <> (value.Size - value.Position) Then
    begin
    tmpStr := 'Invalid length: ';
    tmpStr := tmpStr + IntToStr(cnt);
    tmpStr := tmpStr + '. It should be: ';
    tmpStr := tmpStr + IntToStr(value.Available());
    xml.AppendComment(tmpStr);
    end;
    str_ := value.ToHex(False, value.Position, value.Available());
    xml.AppendLine(cmd, '', str_);
  end;
  TCommand.GeneralGloCiphering, TCommand.GeneralDedCiphering:
  begin
    AppendDecryptComment(xml, value, value.Position - 1, TCommand(cmd));
    xml.AppendStartTag(cmd);
    cnt := TGXCommon.GetObjectCount(value);
    xml.AppendLine(Ord(TTranslatorTags.SystemTitle), '', value.ToHex(False, value.Position, cnt));
    value.Position := value.Position + cnt;
    cnt := TGXCommon.GetObjectCount(value);
    if cnt > value.Available then raise EArgumentException.Create(SIncompleteCipheredService);
    xml.AppendLine(Ord(TTranslatorTags.CipheredService), '', value.ToHex(False, value.Position, cnt));
    value.Position := value.Position + cnt;
    xml.AppendEndTag(cmd);
  end;
  TCommand.ConfirmedServiceError:
  begin
    data := TGXReplyData.Create();
    try
      data.Xml := xml;
      data.Data := value;
      TGXDLMS.HandleConfirmedServiceError(data);
    finally
      data.Data := Nil;
      FreeAndNil(data);
    end;
  end
  else
  begin
    if Not allowUnknownCommand Then
     raise EArgumentException.Create(SInvalidCommand);
    str_ := '<UnknownCommand Value="';
    value.Position := value.Position - 1;
    str_ := str_ + value.ToHex(False, value.Position, value.Available());
    str_ := str_ +'" />';
    xml.AppendLine(str_);
  end;
  end;
  FLastCommand := TCommand(cmd);
  if xml.OutputType = TTranslatorOutputType.StandardXml Then
  begin
    if Not omitDeclaration Then
      Result := Result + '<?xml version="1.0" encoding="utf-8"?>' + sLineBreak + '';
    if Not omitNameSpace Then
    begin
      if (TCommand(cmd) <> TCommand.Aare) and (TCommand(cmd) <> TCommand.Aarq) Then
      Result := Result + '<x:xDLMS-APDU xmlns:x="http://www.dlms.com/COSEMpdu">' + sLineBreak + ''
      else
      Result := Result + '<x:aCSE-APDU xmlns:x="http://www.dlms.com/COSEMpdu">' + sLineBreak + '';
    end;
    Result := Result + xml.ToString();
    if Not omitNameSpace Then
    begin
      if (TCommand(cmd) <> TCommand.Aare) and (TCommand(cmd) <> TCommand.Aarq) Then
      Result := Result + '</x:xDLMS-APDU>' + sLineBreak + ''
      else
      Result := Result + '</x:aCSE-APDU>' + sLineBreak + '';
    end;
    Exit;
  end;
  Result := xml.ToString();
finally
  FreeAndNil(settings);
end;
end;

function TGXDLMSTranslator.PduToXml(value: TGXByteBuffer): string;
begin
  Result := PduToXml(value, FOmitXmlDeclaration, FOmitXmlNameSpace);
end;

class function TGXDLMSTranslator.ErrorCodeToString(AType: TTranslatorOutputType; value: TErrorCode): string;
begin
  if AType = TTranslatorOutputType.StandardXml Then
    Result := TTranslatorStandardTags.ErrorCodeToString(value)
  else
    Result := TTranslatorSimpleTags.ErrorCodeToString(value);
end;

function TGXDLMSTranslator.DataToXml(value: TGXByteBuffer): string;
var structure: TGXDLMSTranslatorStructure;
begin
  structure := nil;
  try
    structure := TGXDLMSTranslatorStructure.Create(FOutputType, FOmitXmlNameSpace,
      FHex, FShowStringAsHex, FComments, FTags);
    AppendTypedValue(structure, value, FStandard);
    Result := structure.ToString;
  finally structure.Free; end;
end;

procedure TGXDLMSTranslator.Clear;
begin
  FCoapFrames.Clear;
  FCoapLastPayload := nil;
  FCoapPending := False; FCoapHadBlock := False; FCoapMoreData := False;
  FCoapNextBlock := 0; FCoapToken := 0;
  FPduFrames.Clear;
  FLastFramePdu := nil;
  FLastCommand := TCommand.None;
  FLastMessageFragment := False;
  FMultipleFrames := False;
  FNextHdlcFrame := False;
  FFirstSource := -1;
  FLastInformation[0] := -1;
  FLastInformation[1] := -1;
  FSending := False;
  FSSendSequence := 0;
  FSReceiveSequence := 0;
  FRSendSequence := 0;
  FRReceiveSequence := 0;
  FSAck := 0;
  FRAck := 0;
end;

class function TGXDLMSTranslator.HexToBytes(const value: string): TBytes;
begin
  Result := TGXByteBuffer.HexToBytes(value);
end;

class function TGXDLMSTranslator.ToHex(value: TBytes; addSpace: Boolean): string;
var b: TGXByteBuffer;
begin
  b := TGXByteBuffer.Create(value);
  try
    Result := b.ToHex(addSpace, 0, b.Size);
  finally
    b.Free;
  end;
end;

class function TGXDLMSTranslator.GetDlmsFraming(value: TGXByteBuffer): TInterfaceType;
begin
  if (value.Available >= 1) and (value.GetUInt8(value.Position) = $7E) then
    Result := TInterfaceType.HDLC
  else if (value.Available >= 2) and (value.GetUInt16(value.Position) = 1) then
    Result := TInterfaceType.WRAPPER
  else if (value.Available >= 1) and (value.GetUInt8(value.Position) = 2) then
    Result := TInterfaceType.Plc
  else if (value.Available >= 2) and ((value.GetUInt16(value.Position) = $6C6C) or (value.GetUInt16(value.Position) = $3A3A) or
    (value.GetUInt16(value.Position) = $5656) or (value.GetUInt16(value.Position) = $7171) or
    (value.GetUInt16(value.Position) = $1D1D) or (value.GetUInt16(value.Position) = $4B4B) or
    (value.GetUInt16(value.Position) = $2727)) then
    Result := TInterfaceType.PlcHdlc
  else if (value.Available >= 1) and (value.GetUInt8(value.Position) = $68) then
    Result := TInterfaceType.WiredMBus
  else if (value.Available >= 4) and ((value.GetUInt8(value.Position) shr 6) = 1) and
    ((value.GetUInt8(value.Position) and 15) <= 8) then
    Result := TInterfaceType.CoAP
  else if (value.Available >= 17) and ((value.GetUInt8(value.Position + 1) and $44) <> 0) then
    Result := TInterfaceType.WirelessMBus
  else
    raise EArgumentException.Create(SInvalidDLMSFraming);
end;

class procedure TGXDLMSTranslator.GetAddressInfo(AType: TInterfaceType;
  value: TGXByteBuffer; out target: Integer; out source: Integer);
var pos, n, v: Integer;
  function ReadAddress: Integer;
  var c, count: Integer;
  begin
    Result := 0;
    count := 0;
    repeat
      if (pos >= value.Size) or (count = 4) then
        raise EArgumentException.Create(SInvalidHDLCAddress);
      c := value.GetUInt8(pos);
      Inc(pos);
      Inc(count);
      Result := (Result shl 7) or (c shr 1);
    until (c and 1) <> 0;
  end;
begin
  pos := value.Position;
  if AType = TInterfaceType.WRAPPER then
  begin
    if value.Available < 8 then
      raise EArgumentException.Create(SIncompleteWrapperHeader);
    source := value.GetUInt16(pos + 2);
    target := value.GetUInt16(pos + 4);
  end
  else if (AType = TInterfaceType.HDLC) or (AType = TInterfaceType.HdlcWithModeE) then
  begin
    if value.Available < 7 then
      raise EArgumentException.Create(SIncompleteHDLCHeader);
    Inc(pos, 3);
    target := ReadAddress;
    source := ReadAddress;
  end
  else if AType in [TInterfaceType.PDU, TInterfaceType.CoAP] then
  begin target := 0; source := 0; end
  else if AType = TInterfaceType.SMS then
  begin
    if value.Available < 2 then raise EArgumentException.Create(SIncompleteSMSHeader);
    target := value.GetUInt8(pos); source := value.GetUInt8(pos + 1);
  end
  else if AType in [TInterfaceType.Plc, TInterfaceType.PlcHdlc] then
  begin
    if value.Available < 7 then raise EArgumentException.Create(SIncompletePLCHeader);
    if AType = TInterfaceType.Plc then Inc(pos, 4) else Inc(pos, 3);
    source := (Integer(value.GetUInt8(pos)) shl 4) or (value.GetUInt8(pos + 1) shr 4);
    target := value.GetUInt16(pos + 1) and $FFF;
  end
  else if AType = TInterfaceType.PrimeDcWrapper then
    GetAddressInfo(TInterfaceType.WRAPPER, value, target, source)
  else if AType = TInterfaceType.WiredMBus then
  begin
    if value.Available < 9 then raise EArgumentException.Create(SIncompleteMBusHeader);
    if (value.GetUInt8(pos + 4) and $40) <> 0 then
    begin target := value.GetUInt8(pos + 7); source := value.GetUInt8(pos + 8); end
    else begin source := value.GetUInt8(pos + 7); target := value.GetUInt8(pos + 8); end;
  end
  else if AType = TInterfaceType.WirelessMBus then
  begin
    if value.Available < 17 then raise EArgumentException.Create(SIncompleteWirelessMBusHeader);
    source := value.GetUInt8(pos + 16); target := value.GetUInt8(pos + 15);
  end
  else
    raise EArgumentException.Create(SInvalidDLMSFraming);
end;

function TGXDLMSTranslator.ExtractTransport(value: TGXByteBuffer; AType: TInterfaceType;
  out frameLength: Integer; out metadata: string): TBytes;
var start, finish, length_, padding, source, target, pos, tokenSize, code,
    option, delta, size, contentType, messageId, j, checksum: Integer;
    token, optionNumber: UInt64; nested: TGXByteBuffer; name, host, path, unknown: string; crc: Cardinal;
    port, maxAge, ifNoneMatch, blockNumber, blockSize: Cardinal; optionBytes: TBytes;
  function ReadExtended(part: Integer): Integer;
  begin
    case part of
      13: Result := value.GetUInt8 + 13;
      14: Result := value.GetUInt16 + 269;
      15: raise EArgumentException.Create(SReservedCoAPOptionField);
      else Result := part;
    end;
  end;
  procedure Addresses(const sourceName, targetName: string);
  begin
    metadata := '<' + sourceName + ' Value="' + IntToHex(source, 1) + '" />' + sLineBreak +
      '<' + targetName + ' Value="' + IntToHex(target, 1) + '" />' + sLineBreak;
  end;
begin
  start := value.Position;
  metadata := '';
  frameLength := 0;
  Result := nil;
  case AType of
    TInterfaceType.SMS:
    begin
      if value.Available < 3 then raise EArgumentException.Create(SIncompleteSMSPacket);
      target := value.GetUInt8; source := value.GetUInt8;
      metadata := '<DestinationAP Value="' + IntToHex(target, 1) + '" />' + sLineBreak +
        '<SourceAP Value="' + IntToHex(source, 1) + '" />' + sLineBreak;
      frameLength := value.Available;
      Result := value.SubArray(value.Position, value.Available); value.Position := value.Size;
    end;
    TInterfaceType.CoAP:
    begin
      if value.Available < 4 then raise EArgumentException.Create(SIncompleteCoAPHeader);
      code := value.GetUInt8;
      if (code shr 6) <> 1 then raise EArgumentException.Create(SUnsupportedCoAPVersion);
      tokenSize := code and 15;
      if tokenSize > 8 then raise EArgumentException.Create(SInvalidCoAPTokenLength);
      code := value.GetUInt8; messageId := value.GetUInt16;
      token := 0;
      for j := 1 to tokenSize do token := (token shl 8) or value.GetUInt8;
      option := 0; contentType := 0; host := ''; path := ''; unknown := '';
      port := 0; maxAge := 0; ifNoneMatch := 0; blockNumber := 0; blockSize := 0;
      FCoapHadBlock := False; FCoapMoreData := False;
      while value.Available <> 0 do
      begin
        size := value.GetUInt8;
        if size = $FF then Break;
        delta := ReadExtended(size shr 4); size := ReadExtended(size and 15);
        if size > value.Available then raise EArgumentException.Create(SIncompleteCoAPOption);
        if delta > High(Word) - option then raise EArgumentException.Create(SReservedCoAPOptionField);
        Inc(option, delta);
        optionBytes := value.SubArray(value.Position, size);
        value.Position := value.Position + size;
        optionNumber := 0;
        if option in [5, 7, 12, 14, 23, 27] then
        begin
          if size > 4 then raise EArgumentException.Create(SInvalidCoAPContentFormat);
          for j := 0 to size - 1 do optionNumber := (optionNumber shl 8) or optionBytes[j];
          case option of
            5: ifNoneMatch := optionNumber;
            7: port := optionNumber;
            12: contentType := optionNumber;
            14: maxAge := optionNumber;
            23, 27:
            begin
              if size > 3 then raise EArgumentException.Create(SReservedCoAPOptionField);
              FCoapHadBlock := True; FCoapMoreData := (optionNumber and 8) <> 0;
              blockNumber := optionNumber shr 4;
              blockSize := 1 shl ((optionNumber and 7) + 4);
            end;
          end;
        end
        else if option = 3 then host := TEncoding.ASCII.GetString(optionBytes)
        else if option = 11 then
        begin
          if path <> '' then path := path + '/';
          path := path + TEncoding.UTF8.GetString(optionBytes);
        end
        else unknown := unknown + '<Unknown Number="' + IntToStr(option) + '" Value="0x' + ToHex(optionBytes, True) + '" />' + sLineBreak;
      end;
      metadata := '<Code Value="' + CoapCodeName(code) + '" />' + sLineBreak +
        '<MessageId Value="' + IntToStr(messageId) + '" />' + sLineBreak +
        '<Token Value="' + IntToHex(token, 1) + '" />' + sLineBreak;
      host := StringReplace(StringReplace(StringReplace(host, '&', '&amp;', [rfReplaceAll]), '<', '&lt;', [rfReplaceAll]), '"', '&quot;', [rfReplaceAll]);
      path := StringReplace(StringReplace(StringReplace(path, '&', '&amp;', [rfReplaceAll]), '<', '&lt;', [rfReplaceAll]), '"', '&quot;', [rfReplaceAll]);
      if host <> '' then metadata := metadata + '<Host Value="' + host + '" />' + sLineBreak;
      if port <> 0 then metadata := metadata + '<Port Value="' + UIntToStr(port) + '" />' + sLineBreak;
      if path <> '' then metadata := metadata + '<Path Value="' + path + '" />' + sLineBreak;
      if contentType <> 0 then
      begin
        if contentType = 10001 then name := 'ApplicationOscore' else name := IntToStr(contentType);
        metadata := metadata + '<ContentType Value="' + name + '" />' + sLineBreak;
      end;
      if ifNoneMatch <> 0 then metadata := metadata + '<IfNoneMatch Value="' + UIntToStr(ifNoneMatch) + '" />' + sLineBreak;
      if maxAge <> 0 then metadata := metadata + '<MaxAge Value="' + UIntToStr(maxAge) + '" />' + sLineBreak;
      if FCoapMoreData then metadata := metadata + '<MoreData BlockNumber="' + UIntToStr(UInt64(blockNumber) + 1) + '" />' + sLineBreak;
      metadata := metadata + unknown;
      frameLength := value.Available;
      FCoapLastPayload := value.SubArray(value.Position, value.Available); value.Position := value.Size;
      if FCoapHadBlock then
      begin
        if (Cardinal(frameLength) > blockSize) or (FCoapMoreData and (Cardinal(frameLength) <> blockSize)) then
          raise EArgumentException.Create(SIncompleteCoAPOption);
        if blockNumber = 0 then
        begin FCoapFrames.Clear; FCoapPending := False; FCoapNextBlock := 0; end;
        if (blockNumber <> 0) and not FCoapPending then raise EArgumentException.Create(SInvalidCoAPBlockSequence);
        if FCoapPending and ((token <> FCoapToken) or (blockNumber <> FCoapNextBlock)) then
          raise EArgumentException.Create(SInvalidCoAPBlockSequence);
        FCoapToken := token; FCoapNextBlock := blockNumber + 1;
        FCoapFrames.SetArray(FCoapLastPayload); FCoapPending := FCoapMoreData;
        if FCoapMoreData then Result := nil
        else begin Result := FCoapFrames.ToArray; FCoapFrames.Clear; FCoapNextBlock := 0; end;
      end
      else
      begin
        FCoapFrames.Clear; FCoapPending := False; FCoapNextBlock := 0;
        Result := FCoapLastPayload;
      end;
    end;
    TInterfaceType.Plc:
    begin
      if value.Available < 13 then raise EArgumentException.Create(SIncompletePLCFrame);
      if value.GetUInt8 <> 2 then raise EArgumentException.Create(SInvalidPLCStartByte);
      length_ := value.GetUInt8;
      padding := value.GetUInt8(start + 7);
      finish := start + length_ + padding + 2;
      if (length_ < 11) or (finish > value.Size) then raise EArgumentException.Create(SIncompletePLCPayload);
      if TGXFCS16.CountFCS16(value.GetData, start, length_ + padding) <> value.GetUInt16(finish - 2) then
        raise EArgumentException.Create(SInvalidPLCChecksum);
      source := (Integer(value.GetUInt8(start + 4)) shl 4) or (value.GetUInt8(start + 5) shr 4);
      target := value.GetUInt16(start + 5) and $FFF;
      Addresses('SourceAddress', 'DestinationAddress');
      frameLength := length_;
      Result := value.SubArray(start + 11, length_ - 11); value.Position := finish;
    end;
    TInterfaceType.PlcHdlc:
    begin
      if value.Available < 19 then raise EArgumentException.Create(SIncompletePLCHDLCFrame);
      source := (Integer(value.GetUInt8(start + 3)) shl 4) or (value.GetUInt8(start + 4) shr 4);
      target := value.GetUInt16(start + 4) and $FFF;
      padding := value.GetUInt8(start + 6);
      length_ := (value.GetUInt16(start + 8) and $7FF) + 2;
      finish := start + 7 + length_ + padding + 3;
      if finish > value.Size then raise EArgumentException.Create(SIncompletePLCHDLCPayload);
      crc := TGXFCS16.CountFcs24Value(value.GetData, start + 2, finish - start - 5);
      if crc <> ((Cardinal(value.GetUInt8(finish - 3)) shl 16) or value.GetUInt16(finish - 2)) then
        raise EArgumentException.Create(SInvalidPLCHDLCChecksum);
      nested := TGXByteBuffer.Create(value.SubArray(start + 7, length_));
      try Result := GetPdu(nested); finally nested.Free; end;
      Addresses('SourceAddress', 'DestinationAddress');
      frameLength := finish - start - 3; value.Position := finish;
    end;
    TInterfaceType.WiredMBus:
    begin
      if value.Available < 11 then raise EArgumentException.Create(SIncompleteMBusFrame);
      length_ := value.GetUInt8(start + 1);
      finish := start + length_ + 6;
      if (value.GetUInt8(start) <> $68) or (value.GetUInt8(start + 2) <> length_) or
        (value.GetUInt8(start + 3) <> $68) or (length_ < 5) or (finish > value.Size) then
        raise EArgumentException.Create(SInvalidMBusFrame);
      checksum := 0;
      for pos := start + 4 to finish - 3 do checksum := (checksum + value.GetUInt8(pos)) and $FF;
      if (value.GetUInt8(finish - 1) <> $16) or (value.GetUInt8(finish - 2) <> checksum) then
        raise EArgumentException.Create(SInvalidMBusChecksumOrTerminator);
      if (value.GetUInt8(start + 4) and $40) <> 0 then
      begin target := value.GetUInt8(start + 7); source := value.GetUInt8(start + 8); end
      else begin source := value.GetUInt8(start + 7); target := value.GetUInt8(start + 8); end;
      Addresses('SourceAddress', 'TargetAddress');
      Result := value.SubArray(start + 9, length_ - 5); frameLength := length_; value.Position := finish;
    end;
    TInterfaceType.WirelessMBus:
    begin
      if value.Available < 17 then raise EArgumentException.Create(SIncompleteWirelessMBusHeader);
      length_ := value.GetUInt8(start) + 1;
      if length_ = value.Available + 1 then Dec(length_);
      if length_ > value.Available then raise EArgumentException.Create(SIncompleteWirelessMBusPayload);
      if length_ < 17 then raise EArgumentException.Create(SInvalidWirelessMBusLength);
      source := value.GetUInt8(start + 16); target := value.GetUInt8(start + 15);
      Addresses('SourceAddress', 'TargetAddress');
      Result := value.SubArray(start + 17, length_ - 17); frameLength := length_; value.Position := start + length_;
    end;
    else raise EArgumentException.Create(SUnsupportedDLMSTransport);
  end;
end;

function TGXDLMSTranslator.GetPdu(value: TGXByteBuffer; AType: TInterfaceType): TBytes;
var length_: Integer; metadata: string;
begin
  if AType in [TInterfaceType.HDLC, TInterfaceType.HdlcWithModeE,
    TInterfaceType.WRAPPER, TInterfaceType.PrimeDcWrapper] then Result := GetPdu(value)
  else if AType = TInterfaceType.PDU then
  begin Result := value.SubArray(value.Position, value.Available); value.Position := value.Size; end
  else Result := ExtractTransport(value, AType, length_, metadata);
end;

function TGXDLMSTranslator.GetPdu(value: TGXByteBuffer): TBytes;
var start, count, finish, pos, addrCount, control: Integer;
    kind: TInterfaceType;
    segmented: Boolean;
    crc: Word;
begin
  Result := nil;
  FLastFramePdu := nil;
  start := value.Position;
  kind := GetDlmsFraming(value);
  if not (kind in [TInterfaceType.WRAPPER, TInterfaceType.HDLC]) then
    Exit(GetPdu(value, kind));
  if kind = TInterfaceType.WRAPPER then
  begin
    if value.Available < 8 then
      raise EArgumentException.Create(SIncompleteWrapperHeader);
    count := value.GetUInt16(start + 6);
    if count > value.Available - 8 then
      raise EArgumentException.Create(SIncompleteWrapperPayload);
    Result := value.SubArray(start + 8, count);
    FLastFramePdu := Result;
    value.Position := start + 8 + count;
    Exit;
  end;
  if value.Available < 9 then
    raise EArgumentException.Create(SIncompleteHDLCFrame);
  if (value.GetUInt8(start + 1) and $F0) <> $A0 then
    raise EArgumentException.Create(SInvalidHDLCFrameFormat);
  count := value.GetUInt16(start + 1) and $7FF;
  if (count < 7) or (count > value.Available - 2) then
    raise EArgumentException.Create(SIncompleteHDLCFrame);
  finish := start + count + 1;
  if value.GetUInt8(finish) <> $7E then
    raise EArgumentException.Create(SInvalidHDLCClosingFlag);
  crc := TGXFCS16.CountFCS16(value.GetData, start + 1, count - 2);
  if crc <> value.GetUInt16(finish - 2) then
    raise EArgumentException.Create(SInvalidHDLCFrameChecksum);
  pos := start + 3;
  for addrCount := 1 to 2 do
  begin
    count := 0;
    repeat
      if (pos >= finish - 3) or (count = 4) then
        raise EArgumentException.Create(SInvalidHDLCAddress);
      Inc(count);
      Inc(pos);
    until (value.GetUInt8(pos - 1) and 1) <> 0;
  end;
  control := value.GetUInt8(pos);
  Inc(pos); // Control octet.
  if pos < finish - 2 then
  begin
    crc := TGXFCS16.CountFCS16(value.GetData, start + 1, pos - start - 1);
    if crc <> value.GetUInt16(pos) then
      raise EArgumentException.Create(SInvalidHDLCHeaderChecksum);
    Inc(pos, 2);
  end;
  if (pos + 3 <= finish - 2) and (value.GetUInt8(pos) = $E6) and
    ((value.GetUInt8(pos + 1) = $E6) or (value.GetUInt8(pos + 1) = $E7)) and
    (value.GetUInt8(pos + 2) = 0) then
    Inc(pos, 3);
  segmented := (value.GetUInt8(start + 1) and 8) <> 0;
  if pos < finish - 2 then
    Result := value.SubArray(pos, finish - 2 - pos);
  FLastFramePdu := Result;
  value.Position := finish + 1;
  // Supervisory acknowledgements do not terminate an in-progress information PDU.
  if ((control and 3) = 1) and (Length(Result) = 0) then Exit;
  if segmented or FMultipleFrames then
  begin
    FPduFrames.SetArray(Result);
    FMultipleFrames := segmented;
    if segmented then
      Result := nil
    else
    begin
      Result := FPduFrames.ToArray;
      FPduFrames.Clear;
    end;
  end;
end;

function TGXDLMSTranslator.GetPdu(value: TBytes): TBytes;
var b: TGXByteBuffer;
begin
  b := TGXByteBuffer.Create(value);
  try
    Result := GetPdu(b);
  finally
    b.Free;
  end;
end;

function TGXDLMSTranslator.FindNextFrame(value: TGXByteBuffer; pdu: TGXByteBuffer): Boolean;
begin
  Result := FindNextFrame(value, pdu, TInterfaceType.HDLC);
end;

function TGXDLMSTranslator.FindNextFrame(value: TGXByteBuffer;
  pdu: TGXByteBuffer; AType: TInterfaceType): Boolean;
var copy: TGXByteBuffer; parser: TGXDLMSTranslator; start: Integer; bytes: TBytes;
    kind: TInterfaceType;
begin
  Result := False; start := value.Position;
  copy := TGXByteBuffer.Create(value.ToArray); parser := TGXDLMSTranslator.Create(FOutputType);
  try
    while start < value.Size do
    begin
      copy.Position := start; parser.Clear;
      try
        kind := AType;
        if kind = TInterfaceType.HDLC then kind := GetDlmsFraming(copy);
        bytes := parser.GetPdu(copy, kind);
        if copy.Position > start then
        begin
          if pdu <> nil then begin pdu.Clear; pdu.SetArray(bytes); end;
          value.Position := start; Exit(True);
        end;
      except on E: Exception do begin end; end;
      Inc(start);
    end;
    value.Position := value.Size;
  finally parser.Free; copy.Free; end;
end;

function TGXDLMSTranslator.FindNextFrame(msg: TGXDLMSTranslatorMessage;
  pdu: TGXByteBuffer; clientAddress, serverAddress: Integer): Boolean;
var kind: TInterfaceType; target, source: Integer;
begin
  if (msg = nil) or (msg.Message = nil) then raise EArgumentException.Create(SMissingTranslatorMessage);
  Result := False; msg.Clear;
  while FindNextFrame(msg.Message, pdu, msg.InterfaceType) do
  begin
    kind := msg.InterfaceType;
    if kind = TInterfaceType.HDLC then kind := GetDlmsFraming(msg.Message);
    GetAddressInfo(kind, msg.Message, target, source);
    if ((clientAddress = 0) or (clientAddress = source) or (clientAddress = target)) and
      ((serverAddress = 0) or (serverAddress = source) or (serverAddress = target)) then
    begin
      msg.InterfaceType := kind; msg.SourceAddress := source; msg.TargetAddress := target;
      if (pdu <> nil) and (pdu.Size <> 0) then msg.Command := TCommand(pdu.GetUInt8(0));
      Exit(True);
    end;
    msg.Message.Position := msg.Message.Position + 1;
  end;
end;

function TGXDLMSTranslator.HdlcComments(frame, source: Integer): string;
const SupervisoryTypes: array[0..3] of string = ('RR', 'RNR', 'REJ', 'SREJ');
var direction: Integer; text: string;
begin
  Result := '';
  if not FComments then Exit;
  if frame in [$93, $73] then
  begin
    FFirstSource := -1;
    FLastInformation[0] := -1;
    FLastInformation[1] := -1;
  end;
  if (frame and 3) = 3 then
  begin
    case frame of
      $93: text := 'SNRM frame.';
      $73: text := 'UA frame.';
      $53: text := 'Disconnect Request frame.';
      $1F: text := 'Disconnect mode.';
      $13: text := 'Notification frame.';
    else text := 'U frame.';
    end;
  end
  else
  begin
    if (frame and 1) = 0 then
    begin
      if FFirstSource = -1 then FFirstSource := source;
      direction := Ord(source <> FFirstSource);
      if FLastInformation[direction] = frame then
        Result := '<!-- Repeated I frame. -->' + sLineBreak
      else if FLastInformation[direction] = -1 then
        case frame of
          $10: Result := '<!-- AARQ frame. -->' + sLineBreak;
          $30: Result := '<!-- AARE frame. -->' + sLineBreak;
        end;
      FLastInformation[direction] := frame;
      text := 'N(S): ' + IntToStr((frame shr 1) and 7);
    end
    else text := SupervisoryTypes[(frame shr 2) and 3];
    text := text + ' N(R): ' + IntToStr(frame shr 5);
  end;
  Result := Result + '<!-- ' + text + ' -->' + sLineBreak;
end;

function TGXDLMSTranslator.MessageToXml(value: TGXByteBuffer): string;
var bytes: TBytes; b: TGXByteBuffer; target, source, start, pos, j, frame, length_: Integer;
    kind: TInterfaceType; tag, prefix, lengthText: string;
    fragmented, wasMultiple: Boolean;
begin
  FLastCommand := TCommand.None;
  FLastMessageFragment := False;
  start := value.Position;
  kind := GetDlmsFraming(value);
  if not (kind in [TInterfaceType.WRAPPER, TInterfaceType.HDLC]) then
    Exit(MessageToXml(value, kind));
  GetAddressInfo(kind, value, target, source);
  frame := 0;
  if kind = TInterfaceType.HDLC then
  begin
    pos := start + 3;
    for j := 1 to 2 do
      repeat Inc(pos); until (value.GetUInt8(pos - 1) and 1) <> 0;
    frame := value.GetUInt8(pos);
  end;
  wasMultiple := FMultipleFrames;
  bytes := GetPdu(value);
  fragmented := (kind = TInterfaceType.HDLC) and (wasMultiple or FMultipleFrames);
  if kind = TInterfaceType.HDLC then
  begin
    if ((frame and 3) = 1) and (Length(FLastFramePdu) = 0) then
    begin
      FNextHdlcFrame := not FCompletePdu;
      fragmented := True;
    end
    else if Length(FLastFramePdu) <> 0 then
    begin
      fragmented := fragmented or (FNextHdlcFrame and not FCompletePdu);
      FNextHdlcFrame := False;
    end;
  end;
  FLastMessageFragment := fragmented and ((Length(bytes) = 0) or not FCompletePdu);
  if FOutputType = TTranslatorOutputType.StandardXml then prefix := 'x:' else prefix := '';
  if fragmented and not FCompletePdu then
  begin
    if Length(FLastFramePdu) = 0 then Result := '<Command Value="NextFrame" />' + sLineBreak
    else Result := '<NextFrame Value="' + ToHex(FLastFramePdu, False) + '" />' + sLineBreak;
  end
  else if fragmented and (Length(bytes) = 0) then Result := ''
  else if Length(bytes) = 0 then
  begin
    if frame = $93 then tag := 'Snrm'
    else if frame = $53 then
    begin if FOutputType = TTranslatorOutputType.StandardXml then tag := 'Disc' else tag := 'DisconnectRequest'; end
    else tag := 'ReceiverReady';
    if frame in [$93, $53, $73, $1F, $97] then FLastCommand := TCommand(frame);
    Result := '<' + prefix + tag + '>' + sLineBreak + '</' + prefix + tag + '>' + sLineBreak;
  end
  else
  begin
    b := TGXByteBuffer.Create(bytes);
    try
      if frame in [$73, $93] then
      begin
        if frame = $73 then tag := 'Ua' else tag := 'Snrm';
        Result := '<' + prefix + tag + '>' + sLineBreak + PduToXml(b, True, True) + '</' + prefix + tag + '>' + sLineBreak;
        FLastCommand := TCommand(frame);
      end
      else Result := PduToXml(b, True, FOmitXmlNameSpace);
    finally b.Free; end;
    Result := '<PDU>' + sLineBreak + Result + '</PDU>' + sLineBreak;
  end;
  if FPduOnly then
  begin
    if (Length(bytes) <> 0) and (not fragmented or FCompletePdu) then
    begin
      b := TGXByteBuffer.Create(bytes);
      try
        if FCompletePdu then Result := PduToXml(b, True, FOmitXmlNameSpace) else Result := PduToXml(b);
      finally b.Free; end;
    end;
    Exit;
  end;
  if kind = TInterfaceType.HDLC then
  begin
    tag := 'HDLC';
    if Length(FLastFramePdu) = 0 then length_ := value.Position - start
    else length_ := (value.GetUInt16(start + 1) and $7FF) - 1;
    lengthText := IntToHex(length_, 1);
    Result := '<TargetAddress Value="' + IntToHex(target, 1) + '" />' + sLineBreak +
      '<SourceAddress Value="' + IntToHex(source, 1) + '" />' + sLineBreak +
      HdlcComments(frame, source) + '<FrameType Value="' + IntToHex(frame, 2) + '" />' + sLineBreak + Result;
  end
  else
  begin
    tag := 'WRAPPER';
    if FOutputType = TTranslatorOutputType.SimpleXml then lengthText := IntToHex(Length(bytes), 1)
    else lengthText := IntToStr(Length(bytes));
    Result := '<SourceAddress Value="' + IntToHex(source, 1) + '" />' + sLineBreak +
      '<TargetAddress Value="' + IntToHex(target, 1) + '" />' + sLineBreak + Result;
  end;
  Result := '<' + tag + ' len="' + lengthText + '" >' + sLineBreak + Result + '</' + tag + '>' + sLineBreak;
end;

function TGXDLMSTranslator.MessageToXml(value: TGXByteBuffer; AType: TInterfaceType): string;
var bytes: TBytes; metadata, name, lengthText: string; length_: Integer; b: TGXByteBuffer;
begin
  if AType in [TInterfaceType.HDLC, TInterfaceType.HdlcWithModeE,
    TInterfaceType.WRAPPER, TInterfaceType.PrimeDcWrapper] then Exit(MessageToXml(value));
  if AType = TInterfaceType.PDU then Exit(PduToXml(value));
  bytes := ExtractTransport(value, AType, length_, metadata);
  FLastCommand := TCommand.None;
  if (AType = TInterfaceType.CoAP) and FCoapHadBlock and not FCompletePdu then
    Result := '<Block Value="' + ToHex(FCoapLastPayload, False) + '" />'
  else if Length(bytes) = 0 then Result := ''
  else
  begin
  b := TGXByteBuffer.Create(bytes);
  try
    if FPduOnly then Exit(PduToXml(b));
    Result := PduToXml(b, True, FOmitXmlNameSpace);
  finally b.Free; end;
  end;
  if FPduOnly then Exit;
  case AType of
    TInterfaceType.SMS: name := 'SMS';
    TInterfaceType.CoAP: name := 'CoAP';
    TInterfaceType.Plc: name := 'Plc';
    TInterfaceType.PlcHdlc: name := 'PlcSFsk';
    TInterfaceType.WiredMBus: name := 'WiredMBus';
    TInterfaceType.WirelessMBus: name := 'WirelessMBus';
    else raise EArgumentException.Create(SUnsupportedDLMSTransport);
  end;
  if (AType = TInterfaceType.CoAP) and (FOutputType = TTranslatorOutputType.StandardXml) then lengthText := IntToStr(length_)
  else lengthText := IntToHex(length_, 1);
  Result := '<' + name + ' len="' + lengthText + '" >' + sLineBreak + metadata +
    '<PDU>' + sLineBreak + Result + '</PDU>' + sLineBreak + '</' + name + '>' + sLineBreak;
end;

function TGXDLMSTranslator.MessageToXml(value: TBytes): string;
var b: TGXByteBuffer;
begin
  b := TGXByteBuffer.Create(value);
  try
    Result := MessageToXml(b);
  finally
    b.Free;
  end;
end;

class function TGXDLMSTranslator.ValueToXml(value: TValue): string;
var b: TGXByteBuffer; t: TGXDLMSTranslator;
begin
  b := TGXByteBuffer.Create;
  t := TGXDLMSTranslator.Create;
  try
    TGXCommon.SetData(b, TGXCommon.GetDLMSDataType(value), value);
    Result := t.DataToXml(b);
  finally
    t.Free;
    b.Free;
  end;
end;


function TGXDLMSTranslator.XmlToData(const xml: string): TBytes;
begin
  Result := XmlToBytes(xml, True);
end;

function TGXDLMSTranslator.XmlToPdu(const xml: string): TBytes;
var cipher: TGXCiphering; command, protectedCommand: TCommand; b, encoded: TGXByteBuffer;
    length_: Integer; key: TBytes; request: TGXTranslatorCryptoRequest;
begin
  Result := XmlToBytes(xml, False);
  if (Length(Result) = 0) or (FSecurity = TSecurity.None) then Exit;
  command := TCommand(Result[0]);
  if not (command in [TCommand.GetRequest, TCommand.SetRequest, TCommand.MethodRequest,
    TCommand.GetResponse, TCommand.SetResponse, TCommand.MethodResponse,
    TCommand.ReadRequest, TCommand.ReadResponse, TCommand.WriteRequest, TCommand.WriteResponse]) then Exit;
  if FInvocationCounter = High(LongWord) then raise ESecurityError.Create(SInvocationCounterExhausted);
  request.Result := nil;
  if Assigned(FOnCrypto) then
  begin
    request.Encrypt := True; request.Command := command; request.SecuritySuite := FSecuritySuite;
    request.SystemTitle := FSystemTitle; request.RecipientSystemTitle := FServerSystemTitle;
    request.Data := Result; FOnCrypto(Self, request);
    if request.Result <> nil then begin Result := request.Result; Exit; end;
  end;
  protectedCommand := TGXDLMS.GetGloMessage(command);
  key := FBlockCipherKey;
  if (Length(FDedicatedKey) <> 0) and (Ord(command) >= $C0) then
  begin protectedCommand := TCommand(Ord(command) + $10); key := FDedicatedKey; end;
  cipher := TGXCiphering.Create(FSystemTitle);
  try
    cipher.Security := FSecurity; cipher.SecuritySuite := FSecuritySuite;
    cipher.BlockCipherKey := key; cipher.AuthenticationKey := FAuthenticationKey;
    cipher.InvocationCounter := FInvocationCounter;
    Result := cipher.Encrypt(Ord(protectedCommand), FSystemTitle, Result);
  finally cipher.Free; end;
  if FUseGeneralProtection then
  begin
    b := TGXByteBuffer.Create(Result); encoded := TGXByteBuffer.Create;
    try
      b.GetUInt8; length_ := TGXCommon.GetObjectCount(b);
      if Length(FDedicatedKey) <> 0 then encoded.SetUInt8(Ord(TCommand.GeneralDedCiphering))
      else encoded.SetUInt8(Ord(TCommand.GeneralGloCiphering));
      TGXCommon.SetObjectCount(Length(FSystemTitle), encoded); encoded.SetArray(FSystemTitle);
      TGXCommon.SetObjectCount(length_, encoded); encoded.SetArray(b.SubArray(b.Position, length_));
      Result := encoded.ToArray;
    finally encoded.Free; b.Free; end;
  end;
end;

function TGXDLMSTranslator.XmlToBytes(const xml: string; ADataOnly: Boolean): TBytes;
var
{$IFDEF FPC}
  doc: TXMLDocument;
  stream: TStringStream;
{$ELSE}
  doc: IXMLDocument;
{$ENDIF}
  b: TGXByteBuffer;
  command, commandType, commandDepth, associationDepth: Integer;
  conformance: Integer;
  procedure WriteNode(node: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF}; depth: Integer);
  var name, text, key: string; tag: LongWord; pair: TPair<LongWord, string>;
      i, count, size, bitValue, contentStart, savedCommand: Integer; number: UInt64; data: TBytes;
      child: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF};
{$IFDEF FPC}
      utf8: UTF8String;
{$ENDIF}

    function ChildCount: Integer;
    var c: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF}; j: Integer;
    begin
      Result := 0;
{$IFDEF FPC}
      c := node.FirstChild;
      while c <> nil do begin if c.NodeType = ELEMENT_NODE then Inc(Result); c := c.NextSibling; end;
{$ELSE}
      for j := 0 to node.ChildNodes.Count - 1 do
        if node.ChildNodes[j].NodeType = ntElement then Inc(Result);
{$ENDIF}
    end;
    procedure WriteChildren;
    var c: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF}; j: Integer;
    begin
{$IFDEF FPC}
      c := node.FirstChild;
      while c <> nil do begin if c.NodeType = ELEMENT_NODE then WriteNode(c, depth + 1); c := c.NextSibling; end;
{$ELSE}
      for j := 0 to node.ChildNodes.Count - 1 do
        if node.ChildNodes[j].NodeType = ntElement then WriteNode(node.ChildNodes[j], depth + 1);
{$ENDIF}
    end;

    function HasChild(const sought: string): Boolean;
    var c: TTranslatorXmlNode; j: Integer; n: string;
    begin
      Result := False;
{$IFDEF FPC}
      c := node.FirstChild;
      while c <> nil do
      begin
        n := StringReplace(string(c.NodeName), '-', '', [rfReplaceAll]);
        if Pos(':', n) <> 0 then Delete(n, 1, Pos(':', n));
        if SameText(n, sought) then Exit(True);
        c := c.NextSibling;
      end;
{$ELSE}
      for j := 0 to node.ChildNodes.Count - 1 do
        if SameText(StringReplace(node.ChildNodes[j].LocalName, '-', '', [rfReplaceAll]), sought) then Exit(True);
{$ENDIF}
    end;

    function HasSibling(const sought: string): Boolean;
    var c: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF}; j: Integer; n: string;
    begin
      Result := False;
{$IFDEF FPC}
      c := node.ParentNode.FirstChild;
      while c <> nil do
      begin
        n := StringReplace(string(c.NodeName), '-', '', [rfReplaceAll]);
        if Pos(':', n) <> 0 then Delete(n, 1, Pos(':', n));
        if SameText(n, sought) then Exit(True);
        c := c.NextSibling;
      end;
{$ELSE}
      for j := 0 to node.ParentNode.ChildNodes.Count - 1 do
        if SameText(StringReplace(node.ParentNode.ChildNodes[j].LocalName, '-', '', [rfReplaceAll]), sought) then Exit(True);
{$ENDIF}
    end;
    procedure WrapContent(start, identifier: Integer);
    var bytes: TBytes;
    begin
      bytes := b.SubArray(start, b.Size - start);
      b.Size := start;
      b.SetUInt8(identifier);
      TGXCommon.SetObjectCount(Length(bytes), b);
      b.SetArray(bytes);
    end;

    function ReadNumber(const value: string): UInt64;
    begin
      if (FOutputType = TTranslatorOutputType.SimpleXml) and FHex then
        Result := StrToUInt64('$' + Trim(value))
      else if (Length(Trim(value)) > 0) and (Trim(value)[1] = '-') then
        Result := UInt64(StrToInt64(Trim(value)))
      else Result := StrToUInt64(Trim(value));
    end;

    procedure WriteCompact;
    var descriptionNode, contentsNode, c: TTranslatorXmlNode;
        descriptionBuffer, contentsBuffer: TGXByteBuffer;
        rows, cells: TStringList; rowIndex, cellIndex: Integer;
      function LocalName(n: TTranslatorXmlNode): string;
      begin
{$IFDEF FPC}
        Result := string(n.NodeName);
{$ELSE}
        Result := n.LocalName;
{$ENDIF}
        if Pos(':', Result) <> 0 then Delete(Result, 1, Pos(':', Result));
      end;
      function NodeText(n: TTranslatorXmlNode): string;
      begin
{$IFDEF FPC}
        Result := string(n.TextContent);
{$ELSE}
        Result := n.Text;
{$ENDIF}
      end;
      function FirstElement(n: TTranslatorXmlNode): TTranslatorXmlNode;
{$IFNDEF FPC}var j: Integer;{$ENDIF}
      begin
{$IFDEF FPC}
        Result := n.FirstChild;
        while (Result <> nil) and (Result.NodeType <> ELEMENT_NODE) do Result := Result.NextSibling;
{$ELSE}
        Result := nil;
        for j := 0 to n.ChildNodes.Count - 1 do
          if n.ChildNodes[j].NodeType = ntElement then Exit(n.ChildNodes[j]);
{$ENDIF}
      end;
      function NextElement(n: TTranslatorXmlNode): TTranslatorXmlNode;
      begin
        Result := n.NextSibling;
        while (Result <> nil) and (Result.NodeType <> {$IFDEF FPC}ELEMENT_NODE{$ELSE}ntElement{$ENDIF}) do Result := Result.NextSibling;
      end;
      function DataTag(n: TTranslatorXmlNode): Integer;
      var item: TPair<LongWord, string>; nname: string;
      begin
        nname := LocalName(n);
        Result := -1;
        for item in FTags do
          if (item.Key >= DATA_TYPE_OFFSET) and SameText(item.Value, nname) then Exit(item.Key - DATA_TYPE_OFFSET);
        raise EArgumentException.Create(SInvalidCompactArrayDescription + nname);
      end;
      procedure EncodeDescription(n: TTranslatorXmlNode; depth: Integer);
      var kind, count: Integer; element: TTranslatorXmlNode;
      begin
        if depth > 64 then raise EArgumentException.Create(SCompactArrayNestingIsTooDeep);
        kind := DataTag(n);
        descriptionBuffer.SetUInt8(kind);
        element := FirstElement(n);
        if kind = 2 then
        begin
          count := 0;
          while element <> nil do begin Inc(count); element := NextElement(element); end;
          TGXCommon.SetObjectCount(count, descriptionBuffer);
          element := FirstElement(n);
          while element <> nil do begin EncodeDescription(element, depth + 1); element := NextElement(element); end;
        end
        else if kind = 1 then
        begin
{$IFDEF FPC}
          if n.Attributes.GetNamedItem('Qty') = nil then raise EArgumentException.Create(SMissingCompactArrayQuantity);
          count := StrToInt(string(n.Attributes.GetNamedItem('Qty').NodeValue));
{$ELSE}
          count := StrToInt(n.Attributes['Qty']);
{$ENDIF}
          descriptionBuffer.SetUInt16(count);
          if element = nil then raise EArgumentException.Create(SMissingCompactArrayElementType);
          EncodeDescription(element, depth + 1);
        end;
      end;
      procedure EncodeCell(n: TTranslatorXmlNode; depth: Integer);
      var element: TTranslatorXmlNode; kind, count, j: Integer; text, escaped: string;
          bytes: TBytes; savedHex: Boolean; numberBuffer: TGXByteBuffer;
      begin
        if depth > 64 then raise EArgumentException.Create(SCompactArrayNestingIsTooDeep);
        kind := DataTag(n);
        if kind = 2 then
        begin
          element := FirstElement(n);
          while element <> nil do begin EncodeCell(element, depth + 1); element := NextElement(element); end;
        end
        else if kind = 1 then
        begin
{$IFDEF FPC}
          count := StrToInt(string(n.Attributes.GetNamedItem('Qty').NodeValue));
{$ELSE}
          count := StrToInt(n.Attributes['Qty']);
{$ENDIF}
          if FStandard = TStandard.Italy then TGXCommon.SetObjectCount(count, contentsBuffer);
          for j := 1 to count do EncodeCell(FirstElement(n), depth + 1);
        end
        else
        begin
          if cellIndex >= cells.Count then raise EArgumentException.Create(SIncompleteCompactArrayRow);
          text := cells[cellIndex]; Inc(cellIndex);
          if kind in [23, 24] then
          begin
            numberBuffer := TGXByteBuffer.Create;
            try
              if kind = 23 then numberBuffer.SetFloat(StrToFloat(text)) else numberBuffer.SetDouble(StrToFloat(text));
              contentsBuffer.SetArray(numberBuffer.ToArray);
            finally numberBuffer.Free; end;
          end
          else
          begin
            escaped := StringReplace(text, '&', '&amp;', [rfReplaceAll]);
            escaped := StringReplace(escaped, '<', '&lt;', [rfReplaceAll]);
            escaped := StringReplace(escaped, '"', '&quot;', [rfReplaceAll]);
            savedHex := FHex; FHex := False;
            try bytes := XmlToData('<' + LocalName(n) + ' Value="' + escaped + '" />');
            finally FHex := savedHex; end;
            contentsBuffer.SetArray(bytes, 1, Length(bytes) - 1);
          end;
        end;
      end;
    begin
      descriptionNode := nil; contentsNode := nil;
      c := FirstElement(node);
      while c <> nil do
      begin
        key := LowerCase(StringReplace(LocalName(c), '-', '', [rfReplaceAll]));
        if key = 'contentsdescription' then descriptionNode := c;
        if key = 'arraycontents' then contentsNode := c;
        c := NextElement(c);
      end;
      if (descriptionNode = nil) or (contentsNode = nil) then raise EArgumentException.Create(SInvalidCompactArrayXML);
      descriptionBuffer := TGXByteBuffer.Create;
      contentsBuffer := TGXByteBuffer.Create;
      rows := TStringList.Create;
      cells := TStringList.Create;
      try
        c := FirstElement(descriptionNode);
        count := 0;
        while c <> nil do begin Inc(count); c := NextElement(c); end;
        if count = 0 then raise EArgumentException.Create(SEmptyCompactArrayDescription);
        if count > 1 then begin descriptionBuffer.SetUInt8(2); TGXCommon.SetObjectCount(count, descriptionBuffer); end;
        c := FirstElement(descriptionNode);
        while c <> nil do begin EncodeDescription(c, 0); c := NextElement(c); end;
        b.SetArray(descriptionBuffer.ToArray);
        if FOutputType = TTranslatorOutputType.StandardXml then contentsBuffer.SetArray(HexToBytes(NodeText(contentsNode)))
        else
        begin
          rows.Text := Trim(NodeText(contentsNode));
          cells.Delimiter := ';'; cells.StrictDelimiter := True;
          for rowIndex := 0 to rows.Count - 1 do
          begin
            cells.DelimitedText := Trim(rows[rowIndex]); cellIndex := 0;
            c := FirstElement(descriptionNode);
            while c <> nil do begin EncodeCell(c, 0); c := NextElement(c); end;
            if cellIndex <> cells.Count then raise EArgumentException.Create(SUnexpectedCompactArrayColumns);
          end;
        end;
        TGXCommon.SetObjectCount(contentsBuffer.Size, b); b.SetArray(contentsBuffer.ToArray);
      finally cells.Free; rows.Free; contentsBuffer.Free; descriptionBuffer.Free; end;
    end;

    procedure WriteError;
    begin
      if FOutputType = TTranslatorOutputType.SimpleXml then
        b.SetUInt8(Ord(TTranslatorSimpleTags.ValueOfErrorCode(Trim(text))))
      else b.SetUInt8(Ord(TTranslatorStandardTags.ValueOfErrorCode(Trim(text))));
    end;
  begin
    if depth > 64 then raise EArgumentException.Create(SXMLNestingIsTooDeep);
{$IFDEF FPC}
    name := string(node.NodeName);
    if node.Attributes.GetNamedItem('Value') <> nil then
      text := string(node.Attributes.GetNamedItem('Value').NodeValue)
    else text := string(node.TextContent);
{$ELSE}
    name := node.LocalName;
    if node.HasAttribute('Value') then text := node.Attributes['Value']
    else text := node.Text;
{$ENDIF}
    i := Pos(':', name);
    if i <> 0 then Delete(name, 1, i);
    if (not ADataOnly) and SameText(name, 'UnknownCommand') then
    begin b.SetArray(HexToBytes(Trim(text))); Exit; end;
    if (not ADataOnly) and (command = 14) then
    begin
      key := LowerCase(StringReplace(name, '-', '', [rfReplaceAll]));
      if key = 'hardwareresource' then
      begin
        b.SetUInt8(1);
        if FOutputType = TTranslatorOutputType.SimpleXml then
          b.SetUInt8(TTranslatorSimpleTags.ValueOfHardwareResource(Trim(text)))
        else b.SetUInt8(TTranslatorStandardTags.ValueOfHardwareResource(Trim(text)));
        Exit;
      end;
    end;
    tag := $FFFFFFFF;
    for pair in FTags do
      if (pair.Key >= DATA_TYPE_OFFSET) and SameText(StringReplace(pair.Value, '-', '', [rfReplaceAll]), StringReplace(name, '-', '', [rfReplaceAll])) then
      begin tag := pair.Key - DATA_TYPE_OFFSET; Break; end;
    if (tag = $FFFFFFFF) or ((not ADataOnly) and ((depth = 0) or
      ((command in [15, 16, $C2, $D9, $DA, $DD, $DF]) and (depth = commandDepth + 1) and (tag = 25)))) then
    begin
      if ADataOnly then raise EArgumentException.Create(SUnknownDLMSDataTag + name);
      tag := $FFFFFFFF;
      for pair in FTags do
        if (pair.Key < DATA_TYPE_OFFSET) and SameText(StringReplace(pair.Value, '-', '', [rfReplaceAll]), StringReplace(name, '-', '', [rfReplaceAll])) then
        begin tag := pair.Key; Break; end;
      if (command in [15, 16, $C2, $D9, $DA, $DD, $DF]) and (depth = commandDepth + 1) and SameText(StringReplace(name, '-', '', [rfReplaceAll]), 'DateTime') then
        tag := Ord(TTranslatorTags.DateTime);
      if SameText(name, 'rlre') then tag := Ord(TCommand.ReleaseResponse);
      if SameText(name, 'rlrq') then tag := Ord(TCommand.ReleaseRequest);
      if SameText(name, 'aare') then tag := Ord(TCommand.Aare);
      if SameText(name, 'aarq') then tag := Ord(TCommand.Aarq);
      key := LowerCase(StringReplace(name, '-', '', [rfReplaceAll]));
      if key = 'exceptionresponse' then tag := $D8;
      if key = 'datanotificationconfirm' then tag := 16;
      if key = 'stateerror' then tag := Ord(TTranslatorTags.StateError);
      if (command = $C5) and (key = 'dataaccessresult') then tag := Ord(TTranslatorTags.DataAccessResult);
      if (command = 97) and (key = 'result') then tag := $A2;
      if key = 'userinformation' then tag := $AB;
      if key = 'callingauthenticationvalue' then tag := $AC;
      if key = 'respondingauthenticationvalue' then tag := $80;
      if key = 'ok' then tag := Ord(TTranslatorTags.Success);
      if FOutputType = TTranslatorOutputType.StandardXml then
      begin
        if name = 'variable-access-specification' then tag := Ord(TTranslatorTags.ListOfVariableAccessSpecification);
        if name = 'Variable-Access-Specification' then tag := Ord(TTranslatorTags.VariableAccessSpecification);
        if name = 'access-request-specification' then tag := Ord(TTranslatorTags.ListOfAccessRequestSpecification);
        if name = 'Access-Request-Specification' then tag := Ord(TTranslatorTags.AccessRequestSpecification);
        if name = 'access-response-specification' then tag := Ord(TTranslatorTags.ListOfAccessResponseSpecification);
        if name = 'Access-Response-Specification' then tag := Ord(TTranslatorTags.AccessResponseSpecification);
      end;
      if tag = $FFFFFFFF then raise EArgumentException.Create(SUnknownDLMSProtocolTag + name);
      if (tag in [$A1, $A2, $A3, $A4, $A6, $8A, $88, $8B, $89, $AC, $80, $AB]) or
        ((tag >= $BE00) and (tag <= $BE09)) or (tag = $A301) or (tag = $A302) then
      begin
        case tag of
          $AB:
          begin
            contentStart := b.Size;
            data := HexToBytes(Trim(text)); b.SetArray(data);
            WrapContent(contentStart, 4); WrapContent(contentStart, $BE);
          end;
          $A1:
          begin
            b.SetArray(HexToBytes('A1090607608574050801'));
            if SameText(Trim(text), 'LN') then b.SetUInt8(1)
            else if SameText(Trim(text), 'SN') then b.SetUInt8(2)
            else b.SetUInt8(ReadNumber(text));
          end;
          $A2:
          begin b.SetArray(HexToBytes('A2030201')); b.SetUInt8(ReadNumber(text)); end;
          $A3:
          begin contentStart := b.Size; WriteChildren; WrapContent(contentStart, $A3); end;
          $A301, $A302:
          begin b.SetUInt8((tag and $FF) or $A0); b.SetUInt8(3); b.SetUInt8(2); b.SetUInt8(1); b.SetUInt8(ReadNumber(text)); end;
          $8A, $88:
          begin b.SetUInt8(tag); b.SetArray(HexToBytes('020780')); end;
          $8B, $89:
          begin
            b.SetUInt8(tag); b.SetArray(HexToBytes('07608574050802'));
            key := LowerCase(Trim(text));
            if key = 'none' then b.SetUInt8(0) else if key = 'low' then b.SetUInt8(1)
            else if key = 'high' then b.SetUInt8(2) else if key = 'highmd5' then b.SetUInt8(3)
            else if key = 'highsha1' then b.SetUInt8(4) else if key = 'highgmac' then b.SetUInt8(5)
            else if key = 'highsha256' then b.SetUInt8(6) else if key = 'highecdsa' then b.SetUInt8(7)
            else b.SetUInt8(ReadNumber(text));
          end;
          $AC, $80, $A4, $A6:
          begin
            contentStart := b.Size;
            data := HexToBytes(Trim(text));
            if tag in [$AC, $80] then b.SetUInt8($80) else b.SetUInt8(4);
            TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
            if tag = $80 then WrapContent(contentStart, $AA) else WrapContent(contentStart, tag);
          end;
          $BE01, $BE06: b.SetUInt8(ReadNumber(text));
          $BE02, $BE04, $BE07: b.SetUInt16(ReadNumber(text));
          $BE03, $BE05:
          begin
            conformance := 0;
            if ChildCount = 0 then
            begin
              key := Trim(text);
              while key <> '' do
              begin
                i := Pos(' ', key); if i = 0 then i := Length(key) + 1;
                if Pos('-', Copy(key, 1, i - 1)) <> 0 then
                  conformance := conformance or Ord(TTranslatorStandardTags.ValueOfConformance(Copy(key, 1, i - 1)))
                else conformance := conformance or Ord(TTranslatorSimpleTags.ValueOfConformance(Copy(key, 1, i - 1)));
                Delete(key, 1, i);
              end;
            end
            else WriteChildren;
            b.SetArray(HexToBytes('5F1F0400'));
            TGXAPDU.SetConformanceToArray(conformance, b);
          end;
          $BE08:
          begin
{$IFDEF FPC}
            if node.Attributes.GetNamedItem('Name') <> nil then text := string(node.Attributes.GetNamedItem('Name').NodeValue);
{$ELSE}
            if node.HasAttribute('Name') then text := node.Attributes['Name'];
{$ENDIF}
            if FOutputType = TTranslatorOutputType.SimpleXml then conformance := conformance or Ord(TTranslatorSimpleTags.ValueOfConformance(Trim(text)))
            else conformance := conformance or Ord(TTranslatorStandardTags.ValueOfConformance(Trim(text)));
          end;
          else raise EArgumentException.Create(SUnsupportedAssociationElement + name);
        end;
        Exit;
      end;
      if tag < 256 then
      begin
        savedCommand := command;
        command := tag;
        commandDepth := depth;
        contentStart := b.Size;
        b.SetUInt8(tag);
        if (tag in [$21, $25, $26, $28, $2C, $2D, $C8..$CF, $D0..$D7]) and (ChildCount = 0) then
        begin
          data := HexToBytes(Trim(text)); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
          command := savedCommand;
          Exit;
        end;
        if tag in [96, 97] then associationDepth := depth;
        if tag in [5, 12, 13] then TGXCommon.SetObjectCount(ChildCount, b);
        if tag = 24 then b.SetUInt8(0);
        if tag = $C2 then b.SetUInt8($C1);
        if tag = 1 then begin b.SetUInt8(0); b.SetUInt8(0); b.SetUInt8(0); end;
        if tag = 8 then b.SetUInt8(0);
        if tag in [98, 99] then begin b.SetUInt8(3); b.SetUInt8($80); b.SetUInt8(1); end;
        WriteChildren;
        if tag in [96, 97] then
        begin
          data := b.SubArray(contentStart + 1, b.Size - contentStart - 1);
          b.Size := contentStart;
          b.SetUInt8(tag); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
          associationDepth := -1;
        end;
        if (tag in [1, 8]) and (associationDepth >= 0) then
        begin
          WrapContent(contentStart, 4);
          WrapContent(contentStart, $BE);
        end;
        command := savedCommand;
        Exit;
      end;
      if tag < $FF00 then
      begin
        if (command in [6, 24, $D9, $DA]) and ((tag and $FF) = 0) then
        begin WriteChildren; Exit; end;
        commandType := tag and $FF;
        contentStart := b.Size;
        b.SetUInt8(tag and $FF);
        if (tag and $FF = 2) and (command in [5, 6, 24]) then
        begin b.SetUInt16(ReadNumber(text)); Exit; end;
        WriteChildren;
        if (command = $C7) and (tag and $FF = 1) and (b.Size - contentStart = 3) then b.SetUInt8(0);
        Exit;
      end;
      case TTranslatorTags(tag) of
        TTranslatorTags.InvokeId, TTranslatorTags.AttributeId, TTranslatorTags.MethodId,
        TTranslatorTags.LastBlock, TTranslatorTags.Selector, TTranslatorTags.AccessSelector:
          b.SetUInt8(ReadNumber(text));
        TTranslatorTags.ClassId: b.SetUInt16(ReadNumber(text));
        TTranslatorTags.BlockNumber:
          if command = $E0 then b.SetUInt16(ReadNumber(text)) else b.SetUInt32(ReadNumber(text));
        TTranslatorTags.LongInvokeId: b.SetUInt32(ReadNumber(text));
        TTranslatorTags.TransactionId:
        begin
          number := StrToUInt64('$' + Trim(text));
          if number = 0 then b.SetUInt8(0)
          else begin b.SetUInt8(8); b.SetUInt64(number); end;
        end;
        TTranslatorTags.SystemTitle, TTranslatorTags.OriginatorSystemTitle,
        TTranslatorTags.RecipientSystemTitle, TTranslatorTags.OtherInformation,
        TTranslatorTags.Content, TTranslatorTags.Signature, TTranslatorTags.CipheredService,
        TTranslatorTags.CipheredContent:
        begin
          data := HexToBytes(Trim(text)); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
        end;
        TTranslatorTags.KeyInfo:
        begin b.SetUInt8(1); WriteChildren; end;
        TTranslatorTags.AgreedKey:
        begin b.SetUInt8(2); WriteChildren; end;
        TTranslatorTags.KeyParameters:
        begin b.SetUInt8(1); b.SetUInt8(ReadNumber(text)); end;
        TTranslatorTags.KeyCipheredData:
        begin data := HexToBytes(Trim(text)); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data); end;
        TTranslatorTags.BlockNumberAck: b.SetUInt16(ReadNumber(text));
        TTranslatorTags.BlockControl, TTranslatorTags.NetworkId: b.SetUInt8(ReadNumber(text));
        TTranslatorTags.BlockData:
        begin
          data := HexToBytes(Trim(text)); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
        end;
        TTranslatorTags.PhysicalDeviceAddress:
        begin
          data := HexToBytes(Trim(text)); TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
        end;
        TTranslatorTags.StateError:
        begin
          key := LowerCase(StringReplace(Trim(text), '-', '', [rfReplaceAll]));
          if key = 'servicenotallowed' then b.SetUInt8(1)
          else if key = 'serviceunknown' then b.SetUInt8(2)
          else raise EArgumentException.Create(SInvalidExceptionStateError);
        end;
        TTranslatorTags.ServiceError:
        begin
          if command = 14 then
          begin WriteChildren; Exit; end;
          key := LowerCase(StringReplace(Trim(text), '-', '', [rfReplaceAll]));
          if key = 'operationnotpossible' then b.SetUInt8(1)
          else if key = 'servicenotsupported' then b.SetUInt8(2)
          else if key = 'otherreason' then b.SetUInt8(3)
          else if key = 'pdutoolong' then b.SetUInt8(4)
          else if key = 'decipheringerror' then b.SetUInt8(5)
          else if key = 'invocationcountererror' then b.SetUInt8(6)
          else raise EArgumentException.Create(SInvalidExceptionServiceError);
        end;
        TTranslatorTags.Service: b.SetUInt8(ReadNumber(text));
        TTranslatorTags.DataAccessResult: WriteError;
        TTranslatorTags.InstanceId: b.SetArray(HexToBytes(Trim(text)));
        TTranslatorTags.AttributeDescriptor:
        begin
          WriteChildren;
          if command in [$C0, $C1] then
            if HasSibling('AccessSelection') then b.SetUInt8(1) else b.SetUInt8(0);
        end;
        TTranslatorTags.MethodDescriptor:
        begin
          WriteChildren;
          if (command = $C3) and (commandType = 1) then
            if HasSibling('MethodInvocationParameters') then b.SetUInt8(1) else b.SetUInt8(0);
        end;
        TTranslatorTags.AttributeDescriptorList, TTranslatorTags.ListOfData, TTranslatorTags.ValueList,
        TTranslatorTags.ListOfVariableAccessSpecification,
        TTranslatorTags.ListOfAccessRequestSpecification,
        TTranslatorTags.ListOfAccessResponseSpecification,
        TTranslatorTags.AccessRequestListOfData, TTranslatorTags.AccessResponseListOfData:
        begin TGXCommon.SetObjectCount(ChildCount, b); WriteChildren; end;
        TTranslatorTags.Data:
        begin if command in [12, $C4, $C7] then b.SetUInt8(0); WriteChildren; end;
        TTranslatorTags.DataAccessError:
        begin b.SetUInt8(1); WriteError; end;
        TTranslatorTags.Result:
        begin
          if ((command = $C4) and (commandType = 3)) or ((command = $C5) and (commandType in [4, 5])) then TGXCommon.SetObjectCount(ChildCount, b);
          if ChildCount = 0 then WriteError
          else WriteChildren;
        end;
        TTranslatorTags.RawData:
        begin
          if command = $C4 then b.SetUInt8(0);
          data := HexToBytes(Trim(text));
          TGXCommon.SetObjectCount(Length(data), b);
          b.SetArray(data);
        end;
        TTranslatorTags.DateTime:
        begin
          data := HexToBytes(Trim(text));
          TGXCommon.SetObjectCount(Length(data), b); b.SetArray(data);
        end;
        TTranslatorTags.Success: b.SetUInt8(0);
        TTranslatorTags.ResponseAllowed: ;
        TTranslatorTags.InitiateError:
        begin b.SetUInt8(1); WriteChildren; end;
        TTranslatorTags.Reason:
        begin
          if command = 98 then
          begin
            if FOutputType = TTranslatorOutputType.SimpleXml then
              b.SetUInt8(Ord(TTranslatorSimpleTags.ValueOfReleaseRequestReason(Trim(text))))
            else b.SetUInt8(Ord(TTranslatorStandardTags.ValueOfReleaseRequestReason(Trim(text))));
          end
          else if FOutputType = TTranslatorOutputType.SimpleXml then
            b.SetUInt8(Ord(TTranslatorSimpleTags.ValueOfReleaseResponseReason(Trim(text))))
          else b.SetUInt8(Ord(TTranslatorStandardTags.ValueOfReleaseResponseReason(Trim(text))));
        end;
        TTranslatorTags.AccessResponseBody:
        begin
          if HasChild('AccessRequestSpecification') then b.SetUInt8(1) else b.SetUInt8(0);
          WriteChildren;
        end;
        TTranslatorTags.ReturnParameters:
        begin b.SetUInt8(1); WriteChildren; end;
        TTranslatorTags.AccessSelection, TTranslatorTags.AccessParameters,
        TTranslatorTags.AttributeValue, TTranslatorTags.DataBlock, TTranslatorTags.PBlock,
        TTranslatorTags.AccessRequestBody,
        TTranslatorTags.AccessRequestSpecification, TTranslatorTags.AccessResponseSpecification,
        TTranslatorTags.MethodInvocationParameters,
        TTranslatorTags.Value, TTranslatorTags.AttributeDescriptorWithSelection,
        TTranslatorTags.SingleResponse, TTranslatorTags.VariableAccessSpecification,
        TTranslatorTags.Choice,
        TTranslatorTags.NotificationBody, TTranslatorTags.DataValue,
        TTranslatorTags.PduDlms, TTranslatorTags.PduCse: WriteChildren;
        else raise EArgumentException.Create(SUnsupportedDLMSProtocolTag + name);
      end;
      Exit;
    end;
    b.SetUInt8(tag);
    case tag of
      0: Exit;
      19: WriteCompact;
      1, 2:
      begin
        count := 0;
{$IFDEF FPC}
        child := node.FirstChild;
        while child <> nil do
        begin if child.NodeType = ELEMENT_NODE then Inc(count); child := child.NextSibling; end;
{$ELSE}
        for i := 0 to node.ChildNodes.Count - 1 do
          if node.ChildNodes[i].NodeType = ntElement then Inc(count);
{$ENDIF}
        TGXCommon.SetObjectCount(count, b);
{$IFDEF FPC}
        child := node.FirstChild;
        while child <> nil do
        begin
          if child.NodeType = ELEMENT_NODE then WriteNode(child, depth + 1);
          child := child.NextSibling;
        end;
{$ELSE}
        for i := 0 to node.ChildNodes.Count - 1 do
          if node.ChildNodes[i].NodeType = ntElement then WriteNode(node.ChildNodes[i], depth + 1);
{$ENDIF}
      end;
      3:
      begin
        if SameText(Trim(text), 'true') or (Trim(text) = '1') then b.SetUInt8(1)
        else if SameText(Trim(text), 'false') or (Trim(text) = '0') then b.SetUInt8(0)
        else raise EArgumentException.Create(SInvalidBoolean);
      end;
      4:
      begin
        text := Trim(text);
        TGXCommon.SetObjectCount(Length(text), b);
        bitValue := 0;
        for i := 1 to Length(text) do
        begin
          if not (text[i] in ['0', '1']) then raise EArgumentException.Create(SInvalidBitString);
          bitValue := bitValue or ((Ord(text[i]) - Ord('0')) shl (7 - ((i - 1) mod 8)));
          if (i mod 8 = 0) or (i = Length(text)) then
          begin b.SetUInt8(bitValue); bitValue := 0; end;
        end;
      end;
      9, 10, 12, 25, 26, 27:
      begin
        if (tag = 10) and not FShowStringAsHex then data := TEncoding.ASCII.GetBytes(text)
        else if tag = 12 then
        begin
          if FShowStringAsHex then data := HexToBytes(Trim(text))
          else
          begin
{$IFDEF FPC}
            if node.Attributes.GetNamedItem('Value') <> nil then
              utf8 := UTF8Encode(UnicodeString(node.Attributes.GetNamedItem('Value').NodeValue))
            else utf8 := UTF8Encode(UnicodeString(node.TextContent));
            SetLength(data, Length(utf8));
            if Length(utf8) <> 0 then Move(utf8[1], data[0], Length(utf8));
{$ELSE}
            data := TEncoding.UTF8.GetBytes(text);
{$ENDIF}
          end;
        end
        else data := HexToBytes(Trim(text));
        if tag in [9, 10, 12] then TGXCommon.SetObjectCount(Length(data), b)
        else begin
          if tag = 25 then size := 12 else if tag = 26 then size := 5 else size := 4;
          if Length(data) <> size then raise EArgumentException.Create(SInvalidDateTimeLength);
        end;
        b.SetArray(data);
      end;
      5, 6, 13, 15, 16, 17, 18, 20, 21, 22, 23, 24, 28, 29, 30, 31, 32, 33:
      begin
        case tag of
          13, 15, 17, 22, 28, 31: size := 1;
          16, 18, 29, 32: size := 2;
          5, 6, 23, 30, 33: size := 4;
          else size := 8;
        end;
        text := Trim(text);
        if ((FOutputType = TTranslatorOutputType.SimpleXml) and FHex) or (tag in [23, 24]) then
          number := StrToUInt64('$' + text)
        else if (Length(text) > 0) and (text[1] = '-') then number := UInt64(StrToInt64(text))
        else number := StrToUInt64(text);
        for i := size - 1 downto 0 do b.SetUInt8(Byte(number shr (i * 8)));
      end;
      else raise EArgumentException.Create(SUnsupportedDLMSDataTag + name);
    end;
  end;
begin
  associationDepth := -1;
  command := 0;
  commandType := 0;
  b := TGXByteBuffer.Create;
{$IFDEF FPC}
  doc := nil;
  if IsUtf8Xml(xml) then stream := TStringStream.Create(xml)
  else stream := TStringStream.Create(xml, TEncoding.UTF8);
{$ENDIF}
  try
{$IFDEF FPC}
    ReadXMLFile(doc, stream);
{$ELSE}
    doc := LoadXMLData(xml);
{$ENDIF}
    WriteNode(doc.DocumentElement, 0);
    Result := b.ToArray;
  finally
{$IFDEF FPC}
    doc.Free;
    stream.Free;
{$ENDIF}
    b.Free;
  end;
end;


class procedure TGXDLMSTranslator.GetLogicalAndPhysicalAddress(value: Integer;
  out logical, physical: Integer);
begin
  if value < 0 then raise EArgumentException.Create(SInvalidHDLCAddress);
  if value > $3FFF then begin logical := value shr 14; physical := value and $3FFF; end
  else begin logical := value shr 7; physical := value and $7F; end;
end;

class procedure TGXDLMSTranslator.GetHdlcAddressInfo(value: TGXByteBuffer;
  out target, source: Integer; out frameType: Byte);
var pos, j: Integer;
begin
  GetAddressInfo(TInterfaceType.HDLC, value, target, source);
  pos := value.Position + 3;
  for j := 1 to 2 do
    repeat
      if pos >= value.Size then raise EArgumentException.Create(SIncompleteHDLCAddress);
      Inc(pos);
    until (value.GetUInt8(pos - 1) and 1) <> 0;
  frameType := value.GetUInt8(pos);
end;

class procedure TGXDLMSTranslator.GetHdlcAddressInfo(value: TGXByteBuffer;
  out target, source: Integer);
var frame: Byte;
begin
  GetHdlcAddressInfo(value, target, source, frame);
end;

class procedure TGXDLMSTranslator.GetWrapperAddressInfo(value: TGXByteBuffer;
  out target, source: Integer);
begin
  GetAddressInfo(TInterfaceType.WRAPPER, value, target, source);
end;

class function TGXDLMSTranslator.ToHex(value: TBytes; addSpace: Boolean;
  index, count: Integer): string;
var b: TGXByteBuffer;
begin
  if (index < 0) or (count < 0) or (index > Length(value)) or
    (count > Length(value) - index) then raise EArgumentException.Create(SInvalidHexadecimalByteRange);
  b := TGXByteBuffer.Create(value);
  try Result := b.ToHex(addSpace, index, count); finally b.Free; end;
end;

function TGXDLMSTranslator.PduToXml(value: TBytes): string;
var b: TGXByteBuffer;
begin
  b := TGXByteBuffer.Create(value);
  try Result := PduToXml(b); finally b.Free; end;
end;

function TGXDLMSTranslator.PduToXml(const value: string): string;
begin
  Result := PduToXml(HexToBytes(value));
end;

function TGXDLMSTranslator.DataToXml(value: TBytes): string;
var b: TGXByteBuffer;
begin
  b := TGXByteBuffer.Create(value);
  try Result := DataToXml(b); finally b.Free; end;
end;

function TGXDLMSTranslator.DataToXml(const value: string): string;
begin
  Result := DataToXml(HexToBytes(value));
end;

function TGXDLMSTranslator.XmlToHexPdu(const xml: string): string;
begin
  Result := ToHex(XmlToPdu(xml), False);
end;

class function TGXDLMSTranslator.XmlToValue(const xml: string): TValue;
var translator: TGXDLMSTranslator; b: TGXByteBuffer; info: TGXDataInfo;
begin
  if Pos('<x:', xml) <> 0 then translator := TGXDLMSTranslator.Create(TTranslatorOutputType.StandardXml)
  else translator := TGXDLMSTranslator.Create;
  b := nil; info := TGXDataInfo.Create;
  try
    b := TGXByteBuffer.Create(translator.XmlToData(xml));
    Result := TGXCommon.GetData(b, info);
    if not info.Complete then raise EArgumentException.Create(SIncompleteDLMSXMLData);
  finally info.Free; b.Free; translator.Free; end;
end;

procedure TGXDLMSTranslator.AddKey(purpose: TGXTranslatorKeyPurpose;
  const systemTitle, privateDer, publicDer: TBytes);
var entry: TGXTranslatorKey;
begin
  if Length(systemTitle) <> 8 then raise EArgumentException.Create(SAKeySystemTitleMustContainEightOctets);
  entry.Purpose := purpose; entry.SystemTitle := Copy(systemTitle);
  if Length(privateDer) <> 0 then entry.Pair := TGXEcc.DecodePrivateKey(privateDer);
  if Length(publicDer) <> 0 then
  begin
    entry.Pair.PublicKey := TGXEcc.DecodePublicKey(publicDer);
    entry.Certificate := Copy(publicDer);
  end;
  if (Length(entry.Pair.PrivateKey) = 0) and (Length(entry.Pair.PublicKey) = 0) then
    raise EArgumentException.Create(SNoECKeyMaterialWasProvided);
  FKeys.Add(entry);
end;

procedure TGXDLMSTranslator.MessageToXml(msg: TGXDLMSTranslatorMessage);
var kind: TInterfaceType; parser: TGXDLMSTranslator; copy: TGXByteBuffer;
    pdu: TBytes; frame: Byte; start, count, limit, fieldEnd, tag: Integer;
  function BerLength: Integer;
  var n, i: Integer;
  begin
    Result := copy.GetUInt8;
    if Result < $80 then Exit;
    n := Result and $7F;
    if (n = 0) or (n > 4) or (n > copy.Available) then raise EArgumentException.Create(SInvalidAssociationTitle);
    Result := 0;
    for i := 1 to n do begin
      if Result > (MaxInt shr 8) then raise EArgumentException.Create(SInvalidAssociationTitle);
      Result := (Result shl 8) or copy.GetUInt8;
    end;
  end;
begin
  if msg = nil then raise EArgumentException.Create(SMissingTranslatorMessage);
  msg.Clear;
  if msg.Message = nil then begin msg.SetError('Missing message buffer.'); Exit; end;
  parser := TGXDLMSTranslator.Create(FOutputType); copy := TGXByteBuffer.Create(msg.Message.ToArray);
  try
    try
      kind := msg.InterfaceType;
      if kind = TInterfaceType.HDLC then kind := GetDlmsFraming(msg.Message);
      msg.InterfaceType := kind;
      GetAddressInfo(kind, msg.Message, msg.TargetAddress, msg.SourceAddress);
      start := msg.Message.Position; copy.Position := start;
      if kind = TInterfaceType.CoAP then pdu := nil else pdu := parser.GetPdu(copy, kind);
      if Length(pdu) <> 0 then msg.Command := TCommand(pdu[0]);
      if kind in [TInterfaceType.HDLC, TInterfaceType.HdlcWithModeE] then
      begin
        GetHdlcAddressInfo(msg.Message, msg.TargetAddress, msg.SourceAddress, frame);
        if Length(pdu) = 0 then msg.Command := TCommand(frame);
      end;
      if Length(pdu) <> 0 then
      begin
        copy.Clear; copy.SetArray(pdu); copy.GetUInt8;
        if msg.Command in [TCommand.Aarq, TCommand.Aare] then
        begin
          limit := BerLength; limit := copy.Position + limit;
          if limit > copy.Size then raise EArgumentException.Create(SInvalidAssociationTitle);
          while copy.Position < limit do
          begin
            tag := copy.GetUInt8; count := BerLength; fieldEnd := copy.Position + count;
            if (fieldEnd < copy.Position) or (fieldEnd > limit) then raise EArgumentException.Create(SInvalidAssociationTitle);
            if ((msg.Command = TCommand.Aarq) and (tag = $A6)) or
               ((msg.Command = TCommand.Aare) and (tag = $A4)) then
            begin
              if copy.GetUInt8 <> 4 then raise EArgumentException.Create(SInvalidAssociationTitle);
              count := BerLength;
              if copy.Position + count <> fieldEnd then raise EArgumentException.Create(SInvalidAssociationTitle);
              msg.SystemTitle := copy.SubArray(copy.Position, count);
            end;
            copy.Position := fieldEnd;
          end;
        end
        else if msg.Command in [TCommand.GeneralGloCiphering, TCommand.GeneralDedCiphering] then
        begin count := TGXCommon.GetObjectCount(copy); msg.SystemTitle := copy.SubArray(copy.Position, count); end
        else if msg.Command in [TCommand.GeneralSigning, TCommand.GeneralCiphering] then
        begin
          count := TGXCommon.GetObjectCount(copy); copy.Position := copy.Position + count;
          count := TGXCommon.GetObjectCount(copy); msg.SystemTitle := copy.SubArray(copy.Position, count);
        end;
      end;
      msg.Xml := MessageToXml(msg.Message, kind);
      msg.Command := FLastCommand;
      if FMultipleFrames or ((kind = TInterfaceType.CoAP) and FCoapMoreData) then msg.MoreData := TRequestTypes.rtFrame;
      if (Length(pdu) > 3) and (pdu[0] = Ord(TCommand.GetResponse)) and (pdu[1] = 2) and (pdu[3] = 0) then
        msg.MoreData := TRequestTypes(Ord(msg.MoreData) or Ord(TRequestTypes.rtDataBlock));
      if (Length(pdu) > 1) and (pdu[0] = Ord(TCommand.GeneralBlockTransfer)) and ((pdu[1] and $80) = 0) then
        msg.MoreData := TRequestTypes(Ord(msg.MoreData) or Ord(TRequestTypes.rtGBT));
      msg.DedicatedKey := FDedicatedKey;
    except on e: Exception do msg.SetError(e.Message); end;
  finally copy.Free; parser.Free; end;
end;

end.
