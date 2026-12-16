//
// --------------------------------------------------------------------------
//  Gurux Ltd
//
//
//
// Filename:        $HeadURL$
//
// Version:         $Revision$,
//                  $Date$
//                  $Author$
//
// Copyright (c) Gurux Ltd
//
//---------------------------------------------------------------------------
//
//  DESCRIPTION
//
// This file is a part of Gurux Device Framework.
//
// Gurux Device Framework is Open Source software; you can redistribute it
// and/or modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; version 2 of the License.
// Gurux Device Framework is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
// See the GNU General Public License for more details.
//
// This code is licensed under the GNU General Public License v2.
// Full text may be retrieved at http://www.gnu.org/licenses/gpl-2.0.txt
//---------------------------------------------------------------------------

unit GXSerialPort;

interface

uses Classes, SysUtils;

type
  TGXSerialPort = class
  private
    FStream: THandleStream;
    procedure Configure(Baud: Integer; Optical: Boolean);
    function ReadLine: AnsiString;
    procedure SignOn;
  public
    constructor Create(const Name: string; Optical: Boolean; Timeout: Integer);
    destructor Destroy; override;
    procedure Send(const Data: TBytes);
    function ReadFrame: TBytes;
  end;

implementation

{$IFDEF MSWINDOWS}
uses Windows;
{$ENDIF}

constructor TGXSerialPort.Create(const Name: string; Optical: Boolean; Timeout: Integer);
{$IFDEF MSWINDOWS}
var
  Port: THandle;
  Timeouts: TCommTimeouts;
{$ENDIF}
begin
  inherited Create;
  {$IFDEF MSWINDOWS}
  Port := CreateFile(PChar('\\.\' + Name), GENERIC_READ or GENERIC_WRITE, 0,
    nil, OPEN_EXISTING, 0, 0);
  if Port = INVALID_HANDLE_VALUE then RaiseLastOSError;
  FStream := THandleStream.Create(Port);
  FillChar(Timeouts, SizeOf(Timeouts), 0);
  Timeouts.ReadTotalTimeoutConstant := Timeout;
  Timeouts.WriteTotalTimeoutConstant := Timeout;
  if not SetCommTimeouts(Port, Timeouts) then RaiseLastOSError;
  if Optical then SignOn else Configure(9600, False);
  {$ELSE}
  raise Exception.Create('Serial ports require Windows.');
  {$ENDIF}
end;

destructor TGXSerialPort.Destroy;
begin
  if FStream <> nil then
  begin
    FileClose(FStream.Handle);
    FreeAndNil(FStream);
  end;
  inherited;
end;

procedure TGXSerialPort.Configure(Baud: Integer; Optical: Boolean);
{$IFDEF MSWINDOWS}
var
  Dcb: TDCB;
{$ENDIF}
begin
  {$IFDEF MSWINDOWS}
  FillChar(Dcb, SizeOf(Dcb), 0);
  Dcb.DCBlength := SizeOf(Dcb);
  if not GetCommState(FStream.Handle, Dcb) then RaiseLastOSError;
  Dcb.BaudRate := Baud;
  Dcb.StopBits := ONESTOPBIT;
  Dcb.Flags := 1;
  Dcb.ByteSize := 8;
  Dcb.Parity := NOPARITY;
  if Optical then
  begin
    Dcb.Flags := 3;
    Dcb.ByteSize := 7;
    Dcb.Parity := EVENPARITY;
  end;
  if not SetCommState(FStream.Handle, Dcb) then RaiseLastOSError;
  {$ENDIF}
end;

function TGXSerialPort.ReadLine: AnsiString;
var
  Ch: AnsiChar;
begin
  Result := '';
  repeat
    FStream.ReadBuffer(Ch, 1);
    Result := Result + Ch;
    if Length(Result) > 128 then raise Exception.Create('Invalid optical reply.');
  until Ch = #10;
end;

procedure TGXSerialPort.SignOn;
var
  Request, Reply: AnsiString;
  Code: AnsiChar;
begin
  Configure(300, True);
  Request := '/?!'#13#10;
  FStream.WriteBuffer(Request[1], Length(Request));
  Reply := ReadLine;
  if Reply = Request then Reply := ReadLine;
  if (Length(Reply) < 7) or (Reply[1] <> '/') or not (Reply[5] in ['0'..'6']) then
    raise Exception.Create('Invalid IEC identification response.');
  Code := Reply[5];
  Request := #6'2' + AnsiString(Code) + '2'#13#10;
  FStream.WriteBuffer(Request[1], Length(Request));
  Reply := ReadLine;
  if Reply <> Request then raise Exception.Create('Invalid IEC baud rate acknowledgement.');
  Sleep(300);
  Configure(300 shl (Ord(Code) - Ord('0')), False);
end;

procedure TGXSerialPort.Send(const Data: TBytes);
begin
  if Length(Data) <> 0 then FStream.WriteBuffer(Data[0], Length(Data));
end;

function TGXSerialPort.ReadFrame: TBytes;
var
  Size: Integer;
begin
  SetLength(Result, 3);
  FStream.ReadBuffer(Result[0], 3);
  if (Result[0] <> $7E) or ((Result[1] and $F0) <> $A0) then
    raise Exception.Create('Invalid HDLC frame header.');
  Size := ((Result[1] and 7) shl 8) + Result[2] + 2;
  if Size < 9 then raise Exception.Create('Invalid HDLC frame length.');
  SetLength(Result, Size);
  FStream.ReadBuffer(Result[3], Size - 3);
  if Result[Size - 1] <> $7E then raise Exception.Create('Missing HDLC end flag.');
end;

end.
