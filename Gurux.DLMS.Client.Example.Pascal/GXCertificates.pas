unit GXCertificates;

interface

uses GXProgram;

procedure GenerateCertificates(Reader: TGXProgram; const LogicalName: string);

implementation

uses SysUtils, Rtti, GXByteBuffer, GXCommon, Gurux.DLMS.DataType,
  Gurux.DLMS.Authentication, Gurux.DLMS.SecuritySuite,
  Gurux.DLMS.Objects.GXDLMSSecuritySetup, Gurux.DLMS.Compatibility
  {$IFDEF MSWINDOWS}, GXCertificateService{$ENDIF};

procedure GenerateCertificates(Reader: TGXProgram; const LogicalName: string);
{$IFDEF MSWINDOWS}
var
  Requests: TMeterRequests;
  Setup: TGXDLMSSecuritySetup;
  Certs: TCertificateList;
  I, Mode: Integer;
  Param: TGXByteBuffer;
  Exported: TBytes;

  procedure Octets(const Bytes: TBytes);
  begin
    Param.SetUInt8(9);
    TGXCommon.SetObjectCount(Length(Bytes), Param);
    Param.SetArray(Bytes);
  end;

{$ENDIF}
begin
  {$IFDEF MSWINDOWS}
  if Reader.Client.Authentication < TAuthentication.atLow then
    raise Exception.Create('Certificate provisioning requires authentication.');
  Setup := TGXDLMSSecuritySetup.Create(LogicalName);
  Param := TGXByteBuffer.Create;
  try
    Setup.Version := 1;
    for I := 3 to 5 do Reader.Read(Setup, I);
    if (Setup.SecuritySuite <> TSecuritySuite.Suite1) or
       (Length(Setup.ClientSystemTitle) <> 8) or (Length(Setup.ServerSystemTitle) <> 8) then
      raise Exception.Create('Expected Suite 1 and two system titles.');
    if CompareMem(@Setup.ClientSystemTitle[0], @Setup.ServerSystemTitle[0], 8) then
      raise Exception.Create('Client and server titles must differ.');
    for I := 0 to 1 do
      Reader.Method(Setup, 4, TValue.From<TBytes>(TBytes.Create(22, I)), TDataType.dtEnum);
    for I := 0 to 1 do
      Requests[I] := Reader.Method(Setup, 5, TValue.From<TBytes>(TBytes.Create(22, I)), TDataType.dtEnum).AsType<TBytes>();
    IssueCertificates(TGXCommon.ToHexString(Setup.ClientSystemTitle, False, 0, 8),
      TGXCommon.ToHexString(Setup.ServerSystemTitle, False, 0, 8), Requests, Certs);
    for I := 0 to 3 do
    begin
      Param.Clear;
      Octets(Certs[I].Der);
      Reader.Method(Setup, 6, TValue.From<TBytes>(Param.ToArray), TDataType.dtOctetString);
    end;
    for Mode := 0 to 1 do
      for I := 0 to 3 do
      begin
        Param.Clear;
        if Mode = 0 then
        begin
          // Entity, usage and system title.
          Param.SetArray(TBytes.Create(2, 2, 22, 0, 2, 3, 22, Ord(I < 2), 22, I mod 2));
          if I < 2 then Octets(Setup.ClientSystemTitle) else Octets(Setup.ServerSystemTitle);
        end
        else
        begin
          Param.SetArray(TBytes.Create(2, 2, 22, 1, 2, 2));
          Octets(Certs[I].Serial);
          Octets(Certs[I].Issuer);
        end;
        Exported := Reader.Method(Setup, 7, TValue.From<TBytes>(Param.ToArray), TDataType.dtStructure).AsType<TBytes>();
        if (Length(Exported) <> Length(Certs[I].Der)) or
           not CompareMem(@Exported[0], @Certs[I].Der[0], Length(Exported)) then
          raise Exception.Create('Exported certificate mismatch.');
      end;
    WriteLn('Four certificates imported and verified.');
  finally
    Param.Free;
    Setup.Free;
  end;
  {$ELSE}
  raise Exception.Create('Certificate generation requires Windows.');
  {$ENDIF}
end;

end.
