unit Gurux.DLMS.TGXxDLMSContextType;

interface

uses SysUtils, Gurux.DLMS.Conformance;

type

TGXxDLMSContextType = class
  FConformance : TConformance;
  FMaxReceivePduSize, FMaxSendPduSize : Word;

  FDlmsVersionNumber : byte;
  FQualityOfService : ShortInt;
  FCypheringInfo : TBytes;

 public
  constructor Create;
  property Conformance: TConformance read FConformance write FConformance;

  property MaxReceivePduSize: Word read FMaxReceivePduSize write FMaxReceivePduSize;

  property MaxSendPduSize: Word read FMaxSendPduSize write FMaxSendPduSize;

  property DlmsVersionNumber: byte read FDlmsVersionNumber write FDlmsVersionNumber;

  property QualityOfService: ShortInt read FQualityOfService write FQualityOfService;

  property CypheringInfo: TBytes read FCypheringInfo write FCypheringInfo;

end;

implementation
constructor TGXxDLMSContextType.Create;
begin inherited Create; FDlmsVersionNumber:=6; FMaxReceivePduSize:=1024; FMaxSendPduSize:=1024; end;


end.
