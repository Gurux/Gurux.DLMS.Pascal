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

unit Gurux.DLMS.GXDLMSTranslatorStructure;

interface
uses SysUtils, Rtti, Generics.Collections, TranslatorOutputType,
Gurux.DLMS.DataType, Gurux.DLMS.Command,
  Gurux.DLMS.Compatibility;

type
TGXDLMSTranslatorStructure = class
  FOutputType: TTranslatorOutputType;
  FOmitNameSpace: BOOLEAN;
  FShowStringAsHex: BOOLEAN;
  FComments: BOOLEAN;
  FIgnoreSpaces: BOOLEAN;
  FShowNumericsAsHex: BOOLEAN;
  FOffset : WORD;
  FCommentLevel: Integer;
  sb: string;
  tags: TDictionary<LONGWORD, string>;

  // Append spaces.
  procedure AppendSpaces();
  procedure AppendEscapedLine(const tag, name, value: string);
  procedure AppendLine(str: string);overload;
  function GetTag(tag: LONGWORD): string;
  procedure AppendLine(tag: string; name: string; value: TValue);overload;
  procedure AppendLine(tag: LONGWORD; name: string; value: TValue);overload;

  procedure AppendLine(tag: LONGWORD; name: string; value: string);overload;
  procedure AppendLine(tag: string; name: string; value: string);overload;

public
  /// Appends a Unicode value using XML character references, preserving characters
  /// outside the active ANSI code page on Free Pascal and escaping XML delimiters.
  procedure AppendUnicodeLine(tag: LongWord; const value: UnicodeString);
  //Translator output type.
  property OutputType: TTranslatorOutputType read FOutputType write FOutputType;
  //Omit name space.
  property OmitNameSpace: BOOLEAN read FOmitNameSpace write FOmitNameSpace;
  //Offset.
  property Offset: WORD read FOffset write FOffset;
  //Show string as hex
  property ShowStringAsHex: BOOLEAN read FShowStringAsHex write FShowStringAsHex;
  //Are comments added.
  property Comments: BOOLEAN read FComments write FComments;
  //Are spaces ignored.
  property IgnoreSpaces: BOOLEAN read FIgnoreSpaces write FIgnoreSpaces;

  function GetDataType(tp: TDataType): string;

  constructor Create(tp: TTranslatorOutputType; omitNameSpace: BOOLEAN;
  numericsAshex: BOOLEAN; hex: BOOLEAN; comments: BOOLEAN; list: TDictionary<LONGWORD, string>);


  // Start comment section.
  procedure StartComment(comment: string);

  // End comment section.
  procedure EndComment();

  // Append comment.
  procedure AppendComment(comment: string);

  procedure Append(value: string); overload;

  procedure Append(tag: LONGWORD; start: BOOLEAN); overload;

  procedure AppendStartTag(tag: LONGWORD; name: string; value: string; plain: BOOLEAN); overload;

  procedure AppendStartTag(cmd: LONGWORD); overload;

  procedure AppendStartTag(cmd: TCommand; tp: LONGWORD); overload;

  procedure AppendEndTag(cmd: TCommand; tp: LONGWORD);overload;

  procedure AppendEndTag(tag: LONGWORD);overload;

  procedure AppendEndTag(tag: LONGWORD; plain: BOOLEAN); overload;

  procedure AppendEmptyTag(tag: LONGWORD); overload;

  procedure AppendEmptyTag(tag: string); overload;

  // Remove \r\n.
  procedure Trim();

  // Get XML Length.
  function GetXmlLength(): WORD;

  // Set XML Length.
  procedure SetXmlLength(value: WORD);

  // Convert integer to string.
  function IntegerToHex(value: Integer; desimals: WORD): string; overload;

  // Convert integer to string.
  function IntegerToHex(value: Integer; desimals: WORD; forceHex: BOOLEAN) : string; overload;

  // Convert integer to string.
  function IntegerToHex(value: UInt32; desimals: WORD; forceHex: BOOLEAN) : string; overload;

  // Convert integer to string.
  function IntegerToHex(value: UInt32): string; overload;

  /// Formats a signed 64-bit value without truncation; hexadecimal uses the requested width.
  function IntegerToHex(value: Int64; decimals: Word; forceHex: Boolean = False): string; overload;
  /// Formats an unsigned 64-bit value without truncation.
  function IntegerToHex(value: UInt64; decimals: Word; forceHex: Boolean = False): string; overload;
  function ToString: string; override;
end;

implementation

uses Gurux.DLMS.GXDLMS, GXByteBuffer;

resourcestring
  SMissingXMLTag = 'Missing XML tag: ';
  SInvalidUnicodeSurrogate = 'Invalid Unicode surrogate.';

constructor TGXDLMSTranslatorStructure.Create(tp: TTranslatorOutputType; omitNameSpace: BOOLEAN;
  numericsAshex: BOOLEAN; hex: BOOLEAN; comments: BOOLEAN; list: TDictionary<LONGWORD, string>);
begin
   FOutputType := tp;
   FOmitNameSpace := omitNameSpace;
   FShowNumericsAsHex := numericsAshex;
   FShowStringAsHex := hex;
   FComments := comments;
   tags := list;
end;

function TGXDLMSTranslatorStructure.GetDataType(tp: TDataType): string;
begin
  Result := GetTag(DATA_TYPE_OFFSET + LONGWORD(tp));
end;

procedure TGXDLMSTranslatorStructure.AppendSpaces();
var
  pos: Integer;
begin
  if IgnoreSpaces Then
  sb := sb + ' '
  else
  begin
  for pos := 1 to offset do
    sb := sb + '  ';
  end;
end;

procedure TGXDLMSTranslatorStructure.AppendLine(str: string);
begin
  if IgnoreSpaces Then
  sb := sb + str
  else
  begin
  AppendSpaces();
  sb := sb + str + sLineBreak;
  end;
end;

function TGXDLMSTranslatorStructure.GetTag(tag: LONGWORD): string;
begin
  if not tags.ContainsKey(tag) then
    raise EArgumentException.Create(SMissingXMLTag + IntToHex(tag, 8));
  if (FOutputType = TTranslatorOutputType.SimpleXml) or (FOmitNameSpace) then
  Result := tags[tag]
  else
  Result := 'x:' + tags[tag];
end;

procedure TGXDLMSTranslatorStructure.AppendLine(tag: LONGWORD; name: string; value: TValue);
begin
  AppendLine(GetTag(tag), name, value);
end;

procedure TGXDLMSTranslatorStructure.AppendLine(tag: LONGWORD; name: string; value: string);
begin
  AppendLine(GetTag(tag), name, value);
end;

procedure TGXDLMSTranslatorStructure.AppendLine(tag: string; name: string; value: TValue);
var text: string;
begin
  if value.IsType<Boolean> then
  begin if value.AsType<Boolean> then text := 'true' else text := 'false'; end
  else if value.IsType<TBytes> then text := TGXByteBuffer.ToHexString(value.AsType<TBytes>)
  else text := value.ToString;
  AppendLine(tag, name, text);
end;

procedure TGXDLMSTranslatorStructure.AppendLine(tag: string; name: string; value: string);
begin
  value := StringReplace(value, '&', '&amp;', [rfReplaceAll]);
  value := StringReplace(value, '<', '&lt;', [rfReplaceAll]);
  value := StringReplace(value, '>', '&gt;', [rfReplaceAll]);
  if OutputType = TTranslatorOutputType.SimpleXml then
    value := StringReplace(value, '"', '&quot;', [rfReplaceAll]);
  AppendEscapedLine(tag, name, value);
end;

procedure TGXDLMSTranslatorStructure.AppendUnicodeLine(tag: LongWord;
  const value: UnicodeString);
var encoded: string; code, low: Cardinal; j: Integer;
begin
  encoded := ''; j := 1;
  while j <= Length(value) do
  begin
    code := Ord(value[j]); Inc(j);
    if (code >= $D800) and (code <= $DBFF) then
    begin
      if j > Length(value) then raise EArgumentException.Create(SInvalidUnicodeSurrogate);
      low := Ord(value[j]); Inc(j);
      if (low < $DC00) or (low > $DFFF) then raise EArgumentException.Create(SInvalidUnicodeSurrogate);
      code := $10000 + ((code - $D800) shl 10) + low - $DC00;
    end;
    if code = 38 then encoded := encoded + '&amp;'
    else if code = 60 then encoded := encoded + '&lt;'
    else if code = 62 then encoded := encoded + '&gt;'
    else if code = 34 then encoded := encoded + '&quot;'
    else if (code >= 32) and (code < 127) then encoded := encoded + Char(code)
    else encoded := encoded + '&#' + UIntToStr(code) + ';';
  end;
  AppendEscapedLine(GetTag(tag), '', encoded);
end;

procedure TGXDLMSTranslatorStructure.AppendEscapedLine(const tag, name, value: string);
begin
  AppendSpaces();
  sb := sb + '<';
  sb := sb + tag;
  if FOutputType = TranslatorOutputType.SimpleXml Then
  begin
    sb := sb + ' ';
    if name = '' Then
    sb := sb + 'Value'
    else
    sb := sb + name;
    sb := sb + '="';
  end
  else
  sb := sb + '>';
  sb := sb + value;
  if OutputType = TTranslatorOutputType.SimpleXml Then
  sb := sb + '" />'
  else
  begin
  sb := sb + '</';
  sb := sb + tag;
  sb := sb + '>';
  end;
  sb := sb + sLineBreak;
end;

// Start comment section.
procedure TGXDLMSTranslatorStructure.StartComment(comment: string);
begin
  if FComments Then
  begin
    AppendSpaces();
    if FCommentLevel = 0 then sb := sb + '<!--' else sb := sb + '# ';
    sb := sb + StringReplace(comment, '--', '- -', [rfReplaceAll]);
    sb := sb + sLineBreak;
    FOffset := FOffset + 1;
    Inc(FCommentLevel);
  end;
end;

// End comment section.
procedure TGXDLMSTranslatorStructure.EndComment();
begin
  if Comments Then
  begin
    FOffset := FOffset - 1;
    AppendSpaces();
    if FCommentLevel > 0 then Dec(FCommentLevel);
    if FCommentLevel = 0 then sb := sb + '-->' + sLineBreak;
  end;
end;


// Append comment.
procedure TGXDLMSTranslatorStructure.AppendComment(comment: string);
begin
  if FComments Then
  begin
    AppendSpaces();
    if FCommentLevel = 0 then sb := sb + '<!--' else sb := sb + '# ';
    sb := sb + StringReplace(comment, '--', '- -', [rfReplaceAll]);
    if FCommentLevel = 0 then sb := sb + '-->';
    sb := sb + sLineBreak;
  end;
end;

procedure TGXDLMSTranslatorStructure.Append(value: string);
begin
  sb := sb + (value);
end;

procedure TGXDLMSTranslatorStructure.Append(tag: LONGWORD; start: BOOLEAN);
begin
  if start Then
    sb := sb + ('<')
  else
    sb := sb + ('</');
  sb := sb + (GetTag(tag));
  sb := sb + ('>');
end;

procedure TGXDLMSTranslatorStructure.AppendStartTag(tag: LONGWORD; name: string; value: string; plain: BOOLEAN);
begin
  AppendSpaces();
  sb := sb + ('<');
  sb := sb + (GetTag(tag));
  if (FOutputType = TTranslatorOutputType.SimpleXml) and (name <> '') Then
  begin
  sb := sb + ' ' + name + '="' + value + '" >';
  end
  else
  begin
  sb := sb + ('>');
end;
  if plain = False Then
  begin
  sb := sb + sLineBreak;
end;
  FOffset := FOffset + 1;
end;

procedure TGXDLMSTranslatorStructure.AppendStartTag(cmd: LONGWORD);
begin
  AppendSpaces();
  sb := sb + '<';
  sb := sb + GetTag(cmd);
  sb := sb + '>' + sLineBreak;
  FOffset := FOffset + 1;
end;

procedure TGXDLMSTranslatorStructure.AppendStartTag(cmd: TCommand; tp: LONGWORD);
begin
  AppendSpaces();
  sb := sb + '<';
  sb := sb + GetTag((LONGWORD(cmd) shl 8) or tp);
  sb := sb + '>' + sLineBreak;
  FOffset := FOffset + 1;
end;


procedure TGXDLMSTranslatorStructure.AppendEndTag(cmd: TCommand; tp: LONGWORD);
begin
  AppendEndTag((LONGWORD(cmd) shl 8) or tp);
end;

procedure TGXDLMSTranslatorStructure.AppendEndTag(tag: LONGWORD);
begin
  AppendEndTag(tag, false);
end;

procedure TGXDLMSTranslatorStructure.AppendEndTag(tag: LONGWORD; plain: BOOLEAN);
begin
  FOffset := FOffset - 1;
  if plain = False Then
  AppendSpaces();
  sb := sb + ('</');
  sb := sb + (GetTag(tag));
  sb := sb + '>' + sLineBreak;
end;

procedure TGXDLMSTranslatorStructure.AppendEmptyTag(tag: LONGWORD);
begin
  AppendEmptyTag(GetTag(tag));
end;

procedure TGXDLMSTranslatorStructure.AppendEmptyTag(tag: string);
begin
  AppendSpaces();
  sb := sb + ('<');
  sb := sb + (tag);
  sb := sb + '/>' + sLineBreak;
end;

procedure TGXDLMSTranslatorStructure.Trim();
begin
  SetLength(sb, Length(sb) - 2);
end;

function TGXDLMSTranslatorStructure.GetXmlLength(): WORD;
begin
  Result := sb.Length;
end;

procedure TGXDLMSTranslatorStructure.SetXmlLength(value: WORD);
begin
  SetLength(sb, value);
end;

function TGXDLMSTranslatorStructure.IntegerToHex(value: Integer; desimals: WORD): string;
begin
  Result := IntegerToHex(value, desimals, False);
end;

function TGXDLMSTranslatorStructure.IntegerToHex(value: Integer; desimals: WORD; forceHex: BOOLEAN): string;
begin
  if (FShowNumericsAsHex or forceHex) and (FOutputType = TTranslatorOutputType.SimpleXml) Then
  begin
    Result := IntToHex(value, desimals);
    if (value < 0) and (desimals <> 0) then
      Result := Copy(Result, Length(Result) - desimals + 1, desimals);
  end
  else
  Result := IntToStr(value);
end;

function TGXDLMSTranslatorStructure.IntegerToHex(value: UInt32; desimals: WORD; forceHex: BOOLEAN): string;
begin
  if (FShowNumericsAsHex or forceHex) and (FOutputType = TTranslatorOutputType.SimpleXml) Then
  Result := IntToHex(value, desimals)
  else
  Result := IntToStr(value);
end;

// Convert integer to string.
function TGXDLMSTranslatorStructure.IntegerToHex(value: UInt32): string;
begin
  if FShowNumericsAsHex and (FOutputType = TTranslatorOutputType.SimpleXml) Then
  Result := IntToHex(value, 16)
  else
  Result := IntToStr(value);
end;

function TGXDLMSTranslatorStructure.IntegerToHex(value: Int64; decimals: Word; forceHex: Boolean): string;
begin
  if (FShowNumericsAsHex or forceHex) and (FOutputType = TTranslatorOutputType.SimpleXml) then
    Result := IntToHex(value, decimals)
  else Result := IntToStr(value);
end;

function TGXDLMSTranslatorStructure.IntegerToHex(value: UInt64; decimals: Word; forceHex: Boolean): string;
begin
  if (FShowNumericsAsHex or forceHex) and (FOutputType = TTranslatorOutputType.SimpleXml) then
    Result := IntToHex(value, decimals)
  else Result := UIntToStr(value);
end;

function TGXDLMSTranslatorStructure.ToString: string;
begin
  Result := sb;
end;
end.
