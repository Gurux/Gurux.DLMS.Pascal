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

/// Durable atomic state replacement; callers serialize concurrent state changes.
unit Gurux.DLMS.Storage;
interface
uses SysUtils, Classes;
procedure AtomicWrite(const FileName: string; const Data: TBytes);
procedure FlushStateStream(Stream: TFileStream);
implementation
uses {$IFDEF MSWINDOWS}Windows{$ELSE}BaseUnix,Unix{$ENDIF};
procedure FlushStateStream(Stream: TFileStream);
begin
 {$IFDEF MSWINDOWS}
 if not FlushFileBuffers(Stream.Handle) then RaiseLastOSError;
 {$ELSE}
 if fpFsync(Stream.Handle)<>0 then RaiseLastOSError;
 {$ENDIF}
end;
procedure AtomicWrite(const FileName: string; const Data: TBytes);
var Stream: TFileStream; Temp: string; {$IFNDEF MSWINDOWS}DirectoryHandle: Integer;{$ENDIF}
begin
 Temp:=FileName+'.tmp'; Stream:=TFileStream.Create(Temp,fmCreate);
 try
  if Length(Data)>0 then Stream.WriteBuffer(Data[0],Length(Data));
  FlushStateStream(Stream);
 finally Stream.Free; end;
 {$IFDEF MSWINDOWS}
 if not MoveFileEx(PChar(Temp),PChar(FileName),MOVEFILE_REPLACE_EXISTING or $8 {MOVEFILE_WRITE_THROUGH}) then RaiseLastOSError;
 {$ELSE}
 if not RenameFile(Temp,FileName) then RaiseLastOSError;
 DirectoryHandle:=fpOpen(PChar(ExtractFilePath(ExpandFileName(FileName))),O_RDONLY or O_DIRECTORY);
 if DirectoryHandle<0 then RaiseLastOSError;
 try if fpFsync(DirectoryHandle)<>0 then RaiseLastOSError; finally fpClose(DirectoryHandle); end;
 {$ENDIF}
end;
end.

