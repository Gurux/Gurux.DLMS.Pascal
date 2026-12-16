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

/// Bounded, resumable Image Transfer storage with application-owned verify/activate hooks.
unit Gurux.DLMS.ImageStorage;
interface
uses SysUtils, Classes, Gurux.DLMS.ImageTransferStatus;
type
 TImageHook = function(const FileName: string; Size: UInt32): Boolean;
 TGXImageStorage = class
 private
  FFileName,FStateFile: string;
  FId,FReceived: TBytes;
  FSize,FBlockSize,FLimit: UInt32;
  FStatus: TImageTransferStatus;
  procedure Save;
 public
  VerifyHook,ActivateHook: TImageHook;
  constructor Create(const Directory: string; BlockSize,Limit: UInt32);
  procedure Initiate(const Id: TBytes; Size: UInt32);
  procedure WriteBlock(Number: UInt32; const Data: TBytes);
  function FirstMissing: UInt32;
  function Bitmap: string;
  function Verify: Boolean;
  function Activate: Boolean;
  property Size: UInt32 read FSize;
  property Identifier: TBytes read FId;
  property Status: TImageTransferStatus read FStatus;
 end;
implementation
uses Math, GXByteBuffer, Gurux.DLMS.Storage;
constructor TGXImageStorage.Create(const Directory: string; BlockSize,Limit: UInt32);
var Stream: TFileStream; Bytes: TBytes; B: TGXByteBuffer; N: Integer;
begin
 inherited Create;
 if (BlockSize=0) or (BlockSize>65535) or (Limit=0) or ((UInt64(Limit)+BlockSize-1) div BlockSize>65536) then raise EArgumentException.Create('Image storage bounds');
 FBlockSize:=BlockSize; FLimit:=Limit;
 if not ForceDirectories(Directory) then raise Exception.Create('Cannot create firmware directory');
 FFileName:=IncludeTrailingPathDelimiter(Directory)+'image.bin'; FStateFile:=IncludeTrailingPathDelimiter(Directory)+'transfer.bin';
 if FileExists(FStateFile) then begin
  Stream:=TFileStream.Create(FStateFile,fmOpenRead);
  try if (Stream.Size<21) or (Stream.Size>66000) then raise Exception.Create('Invalid image checkpoint');
   SetLength(Bytes,Stream.Size); Stream.ReadBuffer(Bytes[0],Length(Bytes)); finally Stream.Free; end;
  B:=TGXByteBuffer.Create(Bytes);
  try
   if B.GetUInt32<>$4758494D then raise Exception.Create('Image checkpoint magic');
   if B.GetUInt32<>BlockSize then raise Exception.Create('Image block size changed');
   FSize:=B.GetUInt32; if (FSize=0) or (FSize>FLimit) then raise Exception.Create('Image checkpoint size');
   N:=B.GetUInt16; if N>256 then raise Exception.Create('Image identifier bounds'); SetLength(FId,N); B.Get(FId);
   FStatus:=TImageTransferStatus(B.GetUInt8); N:=B.GetUInt32;
   if (N<>Integer((UInt64(FSize)+FBlockSize-1) div FBlockSize)) or (N>B.Available) then raise Exception.Create('Image bitmap size');
   SetLength(FReceived,N); B.Get(FReceived); if B.Available<>0 then raise Exception.Create('Image trailing state');
   Stream:=TFileStream.Create(FFileName,fmOpenRead); try if Stream.Size<>FSize then raise Exception.Create('Image staging file size'); finally Stream.Free; end;
  finally B.Free; end;
 end;
end;
procedure TGXImageStorage.Save;
var B: TGXByteBuffer;
begin
 B:=TGXByteBuffer.Create;
 try B.SetUInt32($4758494D); B.SetUInt32(FBlockSize); B.SetUInt32(FSize); B.SetUInt16(Length(FId)); B.SetArray(FId);
  B.SetUInt8(Ord(FStatus)); B.SetUInt32(Length(FReceived)); B.SetArray(FReceived); AtomicWrite(FStateFile,B.ToArray);
 finally B.Free; end;
end;
procedure TGXImageStorage.Initiate(const Id: TBytes; Size: UInt32);
var Stream: TFileStream;
begin
 if (Length(Id)=0) or (Length(Id)>256) or (Size=0) or (Size>FLimit) then raise EArgumentException.Create('Image initiation bounds');
 if (Size=FSize) and (Length(Id)=Length(FId)) and CompareMem(Pointer(Id),Pointer(FId),Length(Id)) then Exit;
 FId:=Copy(Id); FSize:=Size; SetLength(FReceived,(UInt64(Size)+FBlockSize-1) div FBlockSize); FillChar(FReceived[0],Length(FReceived),0);
 Stream:=TFileStream.Create(FFileName,fmCreate); try Stream.Size:=Size; FlushStateStream(Stream); finally Stream.Free; end;
 FStatus:=TImageTransferStatus.TransferInitiated; Save;
end;
procedure TGXImageStorage.WriteBlock(Number: UInt32; const Data: TBytes);
var Stream: TFileStream; Count: UInt32; Old: TBytes;
begin
 if (FSize=0) or (Number>=UInt32(Length(FReceived))) then raise EArgumentException.Create('Image block index');
 Count:=Min(FBlockSize,FSize-Number*FBlockSize);
 if Length(Data)<>Count then raise EArgumentException.Create('Image block length');
 Stream:=TFileStream.Create(FFileName,fmOpenReadWrite);
 try
  Stream.Position:=UInt64(Number)*FBlockSize;
  if FReceived[Number]<>0 then begin
   SetLength(Old,Count); Stream.ReadBuffer(Old[0],Count);
   if not CompareMem(Pointer(Old),Pointer(Data),Count) then raise EArgumentException.Create('Duplicate image block differs'); Exit;
  end;
  Stream.WriteBuffer(Data[0],Count); FlushStateStream(Stream);
 finally Stream.Free; end;
 FReceived[Number]:=1; FStatus:=TImageTransferStatus.TransferInitiated; Save;
end;
function TGXImageStorage.FirstMissing: UInt32;
begin Result:=0; while (Result<UInt32(Length(FReceived))) and (FReceived[Result]<>0) do Inc(Result); end;
function TGXImageStorage.Bitmap: string;
var I: Integer;
begin SetLength(Result,Length(FReceived)); for I:=0 to High(FReceived) do if FReceived[I]=0 then Result[I+1]:='0' else Result[I+1]:='1'; end;
function TGXImageStorage.Verify: Boolean;
begin
 Result:=(FSize<>0) and (FirstMissing=UInt32(Length(FReceived))) and Assigned(VerifyHook);
 if Result then Result:=VerifyHook(ExpandFileName(FFileName),FSize);
 if Result then FStatus:=TImageTransferStatus.VerificationSuccessful else FStatus:=TImageTransferStatus.VerificationFailed;
 Save;
end;
function TGXImageStorage.Activate: Boolean;
begin
 Result:=(FStatus=TImageTransferStatus.VerificationSuccessful) and Assigned(ActivateHook);
 if Result then Result:=ActivateHook(ExpandFileName(FFileName),FSize);
 if Result then FStatus:=TImageTransferStatus.ActivationSuccessful else FStatus:=TImageTransferStatus.ActivationFailed;
 Save;
end;
end.
