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

/// Converts Gurux protocol identifiers, object names and OBIS descriptions.
unit Gurux.DLMS.GXDLMSConverter;

interface

uses TypInfo, GXCommon, Generics.Collections, Rtti, SysUtils, Gurux.DLMS.GXDateTime,
Gurux.DLMS.GXDate, Gurux.DLMS.GXTime, Gurux.DLMS.DataType,
Gurux.DLMS.GXStandardObisCodeCollection, Gurux.DLMS.ObjectType, Gurux.DLMS.GXStandardObisCode,
Gurux.DLMS.GXDLMSObject, Gurux.DLMS.Authentication,
Gurux.DLMS.AssociationResult, Gurux.DLMS.SourceDiagnostic,
Gurux.DLMS.Security,
  Gurux.DLMS.Compatibility;

type
  //DLMS Converter is used to get string value for enumeration types.
  TGXDLMSConverter = class

  // Collection of standard OBIS codes.
  codes: TGXStandardObisCodeCollection;

  // Convert DLMS data type to pascal data type.
  class function GetDataType(ADataType : TDataType): PTypeInfo;static;
  class function GetDLMSDataType(AValue : TValue): TDataType ;static;

  // Read standard OBIS code information from the file.
  // codes: Collection of standard OBIS codes.
  procedure ReadStandardObisInfo(codes: TGXStandardObisCodeCollection);
  function GetCode(value: String): String;
  // Update standard OBIS codes description and type if defined.
  // target:  COSEM object.
  procedure UpdateOBISCodeInformation(target: TGXDLMSObject); overload;
   // Update standard OBIS codes descriptions and type if defined.
  // targets: Collection of COSEM objects to update.
  procedure UpdateOBISCodeInformation(targets: TGXDLMSObjectCollection);overload;

  procedure UpdateOBISCodeInfo(codes: TGXStandardObisCodeCollection; it: TGXDLMSObject);

public
  destructor Destroy; override;
  constructor Create;
  // Get OBIS code description.
  // logicalName: Logical name (OBIS code).
  // return: Array of descriptions that match given OBIS code.
  function GetDescription(logicalName: String): TList<String>;overload;
  // Get OBIS code description.
  // logicalName: Logical name (OBIS code).
  // description: Description filter.
  // return: Array of descriptions that match given OBIS code.
  function GetDescription(logicalName: String; description: String): TList<String>;overload;

  // Get OBIS code description.
  // logicalName: Logical name (OBIS code).
  // type: Object type.
  // return: Array of descriptions that match given OBIS code.
  function GetDescription(logicalName: String; ot: TObjectType): TList<String>;overload;

  // Get OBIS code description.
  // logicalName: Logical name (OBIS code).
  // type: Object type.
  // description: Description filter.
  // return: Array of descriptions that match given OBIS code.
  function GetDescription(logicalName: String; ot: TObjectType; description: String): TList<String>;overload;

  //Convert object type enum value to string.
  class function ToString(AObjectType : TObjectType) : String;overload;
  //Convert authentication enum value to string.
  class function ToString(value: TAuthentication): string;overload;
  //Convert Association result enum value to string.
  class function ToString(value: TAssociationResult): string;overload;
  //Convert source diagnostic result enum value to string.
  class function ToString(value: TSourceDiagnostic): string;overload;
  //Convert security enum value to string.
  class function ToString(value: TSecurity): string;overload;

  //Convert string to Object type.
  class function ValueOfObjectType(const value: string): TObjectType;

end;

implementation
constructor TGXDLMSConverter.Create;
begin
  inherited;
  codes := TGXStandardObisCodeCollection.Create();
end;

destructor TGXDLMSConverter.Destroy;
begin
  FreeAndNil(codes);
  inherited;
end;

class function TGXDLMSConverter.ValueOfObjectType(const value: string): TObjectType;
begin
  if value = 'GXDLMSActionSchedule' Then
    Result := TObjectType.otACTIONSCHEDULE
  else if value = 'GXDLMSActivityCalendar' Then
    Result := TObjectType.otACTIVITYCALENDAR
  else if value = 'GXDLMSAssociationLogicalName' Then
    Result := TObjectType.otASSOCIATIONLOGICALNAME
  else if value = 'GXDLMSAssociationShortName' Then
    Result := TObjectType.otASSOCIATIONSHORTNAME
  else if value = 'GXDLMSAutoAnswer' Then
    Result := TObjectType.otAUTOANSWER
  else if value = 'GXDLMSAutoConnect' Then
    Result := TObjectType.otAUTOCONNECT
  else if value = 'GXDLMSClock' Then
    Result := TObjectType.otCLOCK
  else if value = 'GXDLMSData' Then
    Result := TObjectType.otDATA
  else if value = 'GXDLMSDemandRegister' Then
    Result := TObjectType.otDEMANDREGISTER
  else if value = 'GXDLMSMacAddressSetup' Then
    Result := TObjectType.otMACADDRESSSETUP
  else if value = 'GXDLMSExtendedRegister' Then
    Result := TObjectType.otEXTENDEDREGISTER
  else if value = 'GXDLMSGprsSetup' Then
    Result := TObjectType.otGPRSSETUP
  else if value = 'GXDLMSSecuritySetup' Then
    Result := TObjectType.otSECURITYSETUP
  else if value = 'GXDLMSIecHdlcSetup' Then
    Result := TObjectType.otIECHDLCSETUP
  else if value = 'GXDLMSIecLocalPortSetup' Then
    Result := TObjectType.otIECLOCALPORTSETUP
  else if value = 'GXDLMSIECTWISTEDPAIRSETUP' Then
    Result := TObjectType.otIECTWISTEDPAIRSETUP
  else if value = 'GXDLMSIp4Setup' Then
    Result := TObjectType.otIP4SETUP
  else if value = 'GXDLMSIp6Setup' Then
    Result := TObjectType.otIp6Setup
  else if value = 'GXDLMSMBusSlavePortSetup' Then
    Result := TObjectType.otMBUSSLAVEPORTSETUP
  else if value = 'GXDLMSImageTransfer' Then
    Result := TObjectType.otIMAGETRANSFER
  else if value = 'GXDLMSDisconnectControl' Then
    Result := TObjectType.otDISCONNECTCONTROL
  else if value = 'GXDLMSLimiter' Then
    Result := TObjectType.otLIMITER
  else if value = 'GXDLMSMBusClient' Then
    Result := TObjectType.otMBUSCLIENT
  else if value = 'GXDLMSModemConfiguration' Then
    Result := TObjectType.otMODEMCONFIGURATION
  else if value = 'GXDLMSPppSetup' Then
    Result := TObjectType.otPPPSETUP
  else if value = 'GXDLMSProfileGeneric' Then
    Result := TObjectType.otPROFILEGENERIC
  else if value = 'GXDLMSRegister' Then
    Result := TObjectType.otREGISTER
  else if value = 'GXDLMSRegisterActivation' Then
    Result := TObjectType.otREGISTERACTIVATION
  else if value = 'GXDLMSRegisterMonitor' Then
    Result := TObjectType.otREGISTERMONITOR
  else if value = 'GXDLMSRegisterTable' Then
    Result := TObjectType.otREGISTERTABLE
  else if value = 'GXDLMSSapAssignment' Then
    Result := TObjectType.otSAPASSIGNMENT
  else if value = 'GXDLMSSchedule' Then
    Result := TObjectType.otSCHEDULE
  else if value = 'GXDLMSScriptTable' Then
    Result := TObjectType.otSCRIPTTABLE
  else if (value = 'GXDLMSSmtpSetup') or (value = 'GXDLMSSMTPSetup') then
    Result := TObjectType.otSmtpSetup
  else if value = 'GXDLMSSpecialDaysTable' Then
    Result := TObjectType.otSPECIALDAYSTABLE
  else if value = 'GXDLMSStatusMapping' Then
    Result := TObjectType.otSTATUSMAPPING
  else if value = 'GXDLMSTcpUdpSetup' Then
    Result := TObjectType.otTCPUDPSETUP
  else if value = 'GXDLMSUtilityTables' Then
    Result := TObjectType.otUtilityTables
  else if value = 'GXDLMSMBusMasterPortSetup' Then
    Result := TObjectType.otMBUSMASTERPORTSETUP
  else if value = 'GXDLMSMessageHandler' Then
    Result := TObjectType.otMESSAGEHANDLER
  else if value = 'GXDLMSPushSetup' Then
    Result := TObjectType.otPUSHSETUP
  else if value = 'GXDLMSAccount' Then
    Result := TObjectType.otACCOUNT
  else if value = 'GXDLMSCredit' Then
    Result := TObjectType.otCREDIT
  else if value = 'GXDLMSCharge' Then
    Result := TObjectType.otCHARGE
  else if value = 'GXDLMSParameterMonitor' Then
    Result := TObjectType.otPARAMETERMONITOR
  else if value = 'GXDLMSTokenGateway' Then
    Result := TObjectType.otTOKENGATEWAY
  else if value = 'GXDLMSGSMDiagnostic' Then
    Result := TObjectType.otGSMDIAGNOSTIC
  else if value = 'GXDLMSCompactData' Then
    Result := TObjectType.otCOMPACTDATA
  else if value = 'GXDLMSArbitrator' then
    Result := TObjectType.otArbitrator
  else if value = 'GXDLMSArrayManager' then
    Result := TObjectType.otArrayManager
  else if value = 'GXDLMSAttestation' then
    Result := TObjectType.otAttestation
  else if value = 'GXDLMSCommunicationPortProtection' then
    Result := TObjectType.otCommunicationPortProtection
  else if value = 'GXDLMSDataProtection' then
    Result := TObjectType.otDataProtection
  else if value = 'GXDLMSFunctionControl' then
    Result := TObjectType.otFunctionControl
  else if value = 'GXDLMSG3Plc6LoWPan' then
    Result := TObjectType.otG3Plc6LoWPan
  else if value = 'GXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup' then
    Result := TObjectType.otG3PlcHybrid6LoWPANAdaptationLayerSetup
  else if value = 'GXDLMSG3PlcHybridRfMacLayerCounters' then
    Result := TObjectType.otG3PlcHybridRfMacLayerCounters
  else if value = 'GXDLMSG3PlcHybridRfMacSetup' then
    Result := TObjectType.otG3PlcHybridRfMacSetup
  else if value = 'GXDLMSG3PlcMacLayerCounters' then
    Result := TObjectType.otG3PlcMacLayerCounters
  else if value = 'GXDLMSG3PlcMacSetup' then
    Result := TObjectType.otG3PlcMacSetup
  else if value = 'GXDLMSHsplcCpasSetup' then
    Result := TObjectType.otHsplcCpasSetup
  else if value = 'GXDLMSHsplcHdlcSsasSetup' then
    Result := TObjectType.otHsplcHdlcSsasSetup
  else if value = 'GXDLMSHsplcIpSsasSetup' then
    Result := TObjectType.otHsplcIpSsasSetup
  else if value = 'GXDLMSHsplcMacSetup' then
    Result := TObjectType.otHsplcMacSetup
  else if value = 'GXDLMSIecTwistedPairSetup' then
    Result := TObjectType.otIecTwistedPairSetup
  else if (value = 'GXDLMSIec61334432LlcSetup') or (value = 'GXDLMSIec61334_4_32LlcSetup') then
    Result := TObjectType.otIec61334_4_32LlcSetup
  else if value = 'GXDLMSIEC6205541Attributes' then
    Result := TObjectType.otIEC6205541Attributes
  else if value = 'GXDLMSIec8802LlcType1Setup' then
    Result := TObjectType.otIec8802LlcType1Setup
  else if value = 'GXDLMSIec8802LlcType2Setup' then
    Result := TObjectType.otIec8802LlcType2Setup
  else if value = 'GXDLMSIec8802LlcType3Setup' then
    Result := TObjectType.otIec8802LlcType3Setup
  else if value = 'GXDLMSIsoIec14908Diagnostic' then
    Result := TObjectType.otIsoIec14908Diagnostic
  else if value = 'GXDLMSIsoIec14908Identification' then
    Result := TObjectType.otIsoIec14908Identification
  else if value = 'GXDLMSIsoIec14908ProtocolSetup' then
    Result := TObjectType.otIsoIec14908ProtocolSetup
  else if value = 'GXDLMSIsoIec14908Status' then
    Result := TObjectType.otIsoIec14908Status
  else if value = 'GXDLMSLoRaWanDiagnostic' then
    Result := TObjectType.otLoRaWanDiagnostic
  else if value = 'GXDLMSLoRaWanSetup' then
    Result := TObjectType.otLoRaWanSetup
  else if value = 'GXDLMSLteMonitoring' then
    Result := TObjectType.otLteMonitoring
  else if value = 'GXDLMSMBusDiagnostic' then
    Result := TObjectType.otMBusDiagnostic
  else if value = 'GXDLMSMBusPortSetup' then
    Result := TObjectType.otMBusPortSetup
  else if value = 'GXDLMSMeasurementDataMonitoring' then
    Result := TObjectType.otMeasurementDataMonitoring
  else if value = 'GXDLMSMplDiagnostic' then
    Result := TObjectType.otMplDiagnostic
  else if value = 'GXDLMSNtpSetup' then
    Result := TObjectType.otNtpSetup
  else if value = 'GXDLMSRplDiagnostic' then
    Result := TObjectType.otRplDiagnostic
  else if value = 'GXDLMSSchcLpwanDiagnostic' then
    Result := TObjectType.otSchcLpwanDiagnostic
  else if value = 'GXDLMSSchcLpwanSetup' then
    Result := TObjectType.otSchcLpwanSetup
  else if value = 'GXDLMSSensorManager' then
    Result := TObjectType.otSensorManager
  else if value = 'GXDLMSSFSKActiveInitiator' then
    Result := TObjectType.otSFSKActiveInitiator
  else if value = 'GXDLMSSFSKMacCounters' then
    Result := TObjectType.otSFSKMacCounters
  else if value = 'GXDLMSSFSKMacSynchronizationTimeouts' then
    Result := TObjectType.otSFSKMacSynchronizationTimeouts
  else if value = 'GXDLMSSFSKPhyMacSetUp' then
    Result := TObjectType.otSFSKPhyMacSetUp
  else if value = 'GXDLMSSFSKReportingSystemList' then
    Result := TObjectType.otSFSKReportingSystemList
  else if value = 'GXDLMSWirelessModeQchannel' then
    Result := TObjectType.otWirelessModeQchannel
  else if value = 'GXDLMSWiSunDiagnostic' then
    Result := TObjectType.otWiSunDiagnostic
  else if value = 'GXDLMSWiSunSetup' then
    Result := TObjectType.otWiSunSetup
  else if value = 'GXDLMSZigBeeNetworkControl' then
    Result := TObjectType.otZigBeeNetworkControl
  else if value = 'GXDLMSZigBeeSasApsFragmentation' then
    Result := TObjectType.otZigBeeSasApsFragmentation
  else if value = 'GXDLMSZigBeeSasJoin' then
    Result := TObjectType.otZigBeeSasJoin
  else if value = 'GXDLMSZigBeeSasStartup' then
    Result := TObjectType.otZigBeeSasStartup
  else if value = 'GXDLMSZigBeeTunnelSetup' then
    Result := TObjectType.otZigBeeTunnelSetup
  else if value = 'GXDLMSTariffPlan' then
    Result := TObjectType.otTariffPlan
  else if value = 'GXDLMSCoAPDiagnostic' then
    Result := TObjectType.otCoAPDiagnostic
  else if value = 'GXDLMSCoAPSetup' then
    Result := TObjectType.otCoAPSetup
  else if value = 'GXDLMSHdlcSetup' then
    Result := TObjectType.otIecHdlcSetup
  else if value = 'GXDLMSLlcSscsSetup' then
    Result := TObjectType.otLlcSscsSetup
  else if value = 'GXDLMSPrimeNbOfdmPlcApplicationsIdentification' then
    Result := TObjectType.otPrimeNbOfdmPlcApplicationsIdentification
  else if value = 'GXDLMSPrimeNbOfdmPlcMacCounters' then
    Result := TObjectType.otPrimeNbOfdmPlcMacCounters
  else if value = 'GXDLMSPrimeNbOfdmPlcMacFunctionalParameters' then
    Result := TObjectType.otPrimeNbOfdmPlcMacFunctionalParameters
  else if value = 'GXDLMSPrimeNbOfdmPlcMacNetworkAdministrationData' then
    Result := TObjectType.otPrimeNbOfdmPlcMacNetworkAdministrationData
  else if value = 'GXDLMSPrimeNbOfdmPlcMacSetup' then
    Result := TObjectType.otPrimeNbOfdmPlcMacSetup
  else if value = 'GXDLMSPrimeNbOfdmPlcPhysicalLayerCounters' then
    Result := TObjectType.otPrimeNbOfdmPlcPhysicalLayerCounters
  else
    raise Exception.CreateFmt('Enum %s not found', [value]);
end;

class function TGXDLMSConverter.ToString(AObjectType : TObjectType) : String;
begin
  case AObjectType of
    otActionSchedule: Result := 'GXDLMSActionSchedule';
    otActivityCalendar: Result := 'GXDLMSActivityCalendar';
    otAssociationLogicalName: Result := 'GXDLMSAssociationLogicalName';
    otAssociationShortName: Result := 'GXDLMSAssociationShortName';
    otAutoAnswer: Result := 'GXDLMSAutoAnswer';
    otAutoConnect: Result := 'GXDLMSAutoConnect';
    otClock: Result := 'GXDLMSClock';
    otData: Result := 'GXDLMSData';
    otDemandRegister: Result := 'GXDLMSDemandRegister';
    otMacAddressSetup: Result := 'GXDLMSMacAddressSetup';
    otNtpSetup: Result := 'GXDLMSNtpSetup';
    otExtendedRegister: Result := 'GXDLMSExtendedRegister';
    otGprsSetup: Result := 'GXDLMSGprsSetup';
    otIecHdlcSetup: Result := 'GXDLMSIecHdlcSetup';
    otIecLocalPortSetup: Result := 'GXDLMSIecLocalPortSetup';
    otIecTwistedPairSetup: Result := 'GXDLMSIecTwistedPairSetup';
    otIp4Setup: Result := 'GXDLMSIp4Setup';
    otIp6Setup: Result := 'GXDLMSIp6Setup';
    otMBusSlavePortSetup: Result := 'GXDLMSMBusSlavePortSetup';
    otModemConfiguration: Result := 'GXDLMSModemConfiguration';
    otNone: Result := 'GXDLMSNone';
    otPushSetup: Result := 'GXDLMSPushSetup';
    otPppSetup: Result := 'GXDLMSPppSetup';
    otProfileGeneric: Result := 'GXDLMSProfileGeneric';
    otRegister: Result := 'GXDLMSRegister';
    otRegisterActivation: Result := 'GXDLMSRegisterActivation';
    otRegisterMonitor: Result := 'GXDLMSRegisterMonitor';
    otDisconnectControl: Result := 'GXDLMSDisconnectControl';
    otLimiter: Result := 'GXDLMSLimiter';
    otMBusClient: Result := 'GXDLMSMBusClient';
    otMessageHandler: Result := 'GXDLMSMessageHandler';
    otParameterMonitor: Result := 'GXDLMSParameterMonitor';
    otWirelessModeQchannel: Result := 'GXDLMSWirelessModeQchannel';
    otMBusMasterPortSetup: Result := 'GXDLMSMBusMasterPortSetup';
    otRegisterTable: Result := 'GXDLMSRegisterTable';
    otZigBeeSasJoin: Result := 'GXDLMSZigBeeSasJoin';
    otZigBeeSasStartup: Result := 'GXDLMSZigBeeSasStartup';
    otSapAssignment: Result := 'GXDLMSSapAssignment';
    otImageTransfer: Result := 'GXDLMSImageTransfer';
    otSchedule: Result := 'GXDLMSSchedule';
    otScriptTable: Result := 'GXDLMSScriptTable';
    otSmtpSetup: Result := 'GXDLMSSmtpSetup';
    otSpecialDaysTable: Result := 'GXDLMSSpecialDaysTable';
    otStatusMapping: Result := 'GXDLMSStatusMapping';
    otSecuritySetup: Result := 'GXDLMSSecuritySetup';
    otTcpUdpSetup: Result := 'GXDLMSTcpUdpSetup';
    otZigBeeSasApsFragmentation: Result := 'GXDLMSZigBeeSasApsFragmentation';
    otUtilityTables: Result := 'GXDLMSUtilityTables';
    otAccount: Result := 'GXDLMSAccount';
    otCredit: Result := 'GXDLMSCredit';
    otCharge: Result := 'GXDLMSCharge';
    otTokenGateway: Result := 'GXDLMSTokenGateway';
    otGSMDiagnostic: Result := 'GXDLMSGSMDiagnostic';
    otArbitrator: Result := 'GXDLMSArbitrator';
    otArrayManager: Result := 'GXDLMSArrayManager';
    otAttestation: Result := 'GXDLMSAttestation';
    otCommunicationPortProtection: Result := 'GXDLMSCommunicationPortProtection';
    otDataProtection: Result := 'GXDLMSDataProtection';
    otFunctionControl: Result := 'GXDLMSFunctionControl';
    otG3Plc6LoWPan: Result := 'GXDLMSG3Plc6LoWPan';
    otG3PlcHybrid6LoWPANAdaptationLayerSetup: Result := 'GXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup';
    otG3PlcHybridRfMacLayerCounters: Result := 'GXDLMSG3PlcHybridRfMacLayerCounters';
    otG3PlcHybridRfMacSetup: Result := 'GXDLMSG3PlcHybridRfMacSetup';
    otG3PlcMacLayerCounters: Result := 'GXDLMSG3PlcMacLayerCounters';
    otG3PlcMacSetup: Result := 'GXDLMSG3PlcMacSetup';
    otHsplcCpasSetup: Result := 'GXDLMSHsplcCpasSetup';
    otHsplcHdlcSsasSetup: Result := 'GXDLMSHsplcHdlcSsasSetup';
    otHsplcIpSsasSetup: Result := 'GXDLMSHsplcIpSsasSetup';
    otHsplcMacSetup: Result := 'GXDLMSHsplcMacSetup';
    otIec61334_4_32LlcSetup: Result := 'GXDLMSIec61334432LlcSetup';
    otIEC6205541Attributes: Result := 'GXDLMSIEC6205541Attributes';
    otIec8802LlcType1Setup: Result := 'GXDLMSIec8802LlcType1Setup';
    otIec8802LlcType2Setup: Result := 'GXDLMSIec8802LlcType2Setup';
    otIec8802LlcType3Setup: Result := 'GXDLMSIec8802LlcType3Setup';
    otIsoIec14908Diagnostic: Result := 'GXDLMSIsoIec14908Diagnostic';
    otIsoIec14908Identification: Result := 'GXDLMSIsoIec14908Identification';
    otIsoIec14908ProtocolSetup: Result := 'GXDLMSIsoIec14908ProtocolSetup';
    otIsoIec14908Status: Result := 'GXDLMSIsoIec14908Status';
    otLoRaWanDiagnostic: Result := 'GXDLMSLoRaWanDiagnostic';
    otLoRaWanSetup: Result := 'GXDLMSLoRaWanSetup';
    otLteMonitoring: Result := 'GXDLMSLteMonitoring';
    otMBusDiagnostic: Result := 'GXDLMSMBusDiagnostic';
    otMBusPortSetup: Result := 'GXDLMSMBusPortSetup';
    otMeasurementDataMonitoring: Result := 'GXDLMSMeasurementDataMonitoring';
    otMplDiagnostic: Result := 'GXDLMSMplDiagnostic';
    otRplDiagnostic: Result := 'GXDLMSRplDiagnostic';
    otSchcLpwanDiagnostic: Result := 'GXDLMSSchcLpwanDiagnostic';
    otSchcLpwanSetup: Result := 'GXDLMSSchcLpwanSetup';
    otSensorManager: Result := 'GXDLMSSensorManager';
    otSFSKActiveInitiator: Result := 'GXDLMSSFSKActiveInitiator';
    otSFSKMacCounters: Result := 'GXDLMSSFSKMacCounters';
    otSFSKMacSynchronizationTimeouts: Result := 'GXDLMSSFSKMacSynchronizationTimeouts';
    otSFSKPhyMacSetUp: Result := 'GXDLMSSFSKPhyMacSetUp';
    otSFSKReportingSystemList: Result := 'GXDLMSSFSKReportingSystemList';
    otWiSunDiagnostic: Result := 'GXDLMSWiSunDiagnostic';
    otWiSunSetup: Result := 'GXDLMSWiSunSetup';
    otZigBeeNetworkControl: Result := 'GXDLMSZigBeeNetworkControl';
    otZigBeeTunnelSetup: Result := 'GXDLMSZigBeeTunnelSetup';
    otTariffPlan: Result := 'GXDLMSTariffPlan';
    otCoAPDiagnostic: Result := 'GXDLMSCoAPDiagnostic';
    otCoAPSetup: Result := 'GXDLMSCoAPSetup';
    otCompactData: Result := 'GXDLMSCompactData';
    otLlcSscsSetup: Result := 'GXDLMSLlcSscsSetup';
    otPrimeNbOfdmPlcApplicationsIdentification: Result := 'GXDLMSPrimeNbOfdmPlcApplicationsIdentification';
    otPrimeNbOfdmPlcMacCounters: Result := 'GXDLMSPrimeNbOfdmPlcMacCounters';
    otPrimeNbOfdmPlcMacFunctionalParameters: Result := 'GXDLMSPrimeNbOfdmPlcMacFunctionalParameters';
    otPrimeNbOfdmPlcMacNetworkAdministrationData: Result := 'GXDLMSPrimeNbOfdmPlcMacNetworkAdministrationData';
    otPrimeNbOfdmPlcMacSetup: Result := 'GXDLMSPrimeNbOfdmPlcMacSetup';
    otPrimeNbOfdmPlcPhysicalLayerCounters: Result := 'GXDLMSPrimeNbOfdmPlcPhysicalLayerCounters';
    else
      Result := 'Manufacturer specific';
  end;
end;

// Get OBIS code description.
// logicalName: Logical name (OBIS code).
// return: Array of descriptions that match given OBIS code.
function TGXDLMSConverter.GetDescription(logicalName: String): TList<String>;
begin
  Result := GetDescription(logicalName, TObjectType.otNone);
end;

// Get OBIS code description.
// logicalName: Logical name (OBIS code).
// description: Description filter.
// return: Array of descriptions that match given OBIS code.
function TGXDLMSConverter.GetDescription(logicalName: String; description: String): TList<String>;
begin
  Result := GetDescription(logicalName, TObjectType.otNone, description);
end;

// Get OBIS code description.
// logicalName: Logical name (OBIS code).
// type: Object type.
// return: Array of descriptions that match given OBIS code.
function TGXDLMSConverter.GetDescription(logicalName: String; ot: TObjectType): TList<String>;
begin
  Result := GetDescription(logicalName, ot, '');
end;

// Get OBIS code description.
// logicalName: Logical name (OBIS code).
// type: Object type.
// description: Description filter.
// return: Array of descriptions that match given OBIS code.
function TGXDLMSConverter.GetDescription(logicalName: String; ot: TObjectType; description: String): TList<String>;
var
  all: Boolean;
  it: TGXStandardObisCode;
  tmp: TList<TGXStandardObisCode>;
begin
  if codes.Count = 0 Then
    ReadStandardObisInfo(codes);

  Result := TList<String>.Create;
  try

    all := Length(logicalName) = 0;

    tmp := codes.Find(logicalName, ot);
    try
      for it in tmp do
      begin
          if Not description.IsEmpty and Not it.Description.ToLower().Contains(description.ToLower()) Then
            continue;
          if all Then
          begin
              Result.Add('A=' + it.OBIS[0] + ', B=' + it.OBIS[1]
                      + ', C=' + it.OBIS[2] + ', D=' + it.OBIS[3]
                      + ', E=' + it.OBIS[4] + ', F=' + it.OBIS[5]
                      + '\r\n' + it.Description);
          end
          else
            Result.Add(it.Description);
      end;
    finally
      FreeAndNil(tmp);
    end;

  except
    Result.Free;
    raise;
  end;

end;

function TGXDLMSConverter.GetCode(value: String): String;
var
  index: Integer;
begin
  index := value.IndexOfAny(['.', '-', ',']);
  if index <> -1 Then
    Result := value.Substring(0, index)
  else
    Result := value;
end;

procedure TGXDLMSConverter.UpdateOBISCodeInformation(target: TGXDLMSObject);
begin
  if codes.Count = 0 Then
    ReadStandardObisInfo(codes);

  UpdateOBISCodeInfo(codes, target);
end;


// Update standard OBIS codes descriptions and type if defined.
// targets: Collection of COSEM objects to update.
procedure TGXDLMSConverter.UpdateOBISCodeInformation(targets: TGXDLMSObjectCollection);
var
  it: TGXDLMSObject;
begin
  if codes.Count = 0 Then
    ReadStandardObisInfo(codes);

  for it in targets do
   UpdateOBISCodeInfo(codes, it);
end;

procedure TGXDLMSConverter.ReadStandardObisInfo(codes: TGXStandardObisCodeCollection);
var
  rows, items, obis: TArray<string>;
  it: String;
  code: TGXStandardObisCode;
begin
  rows := TGXCommon.GetResource('OBIS_CODES').Split([sLineBreak], TStringSplitOptions.ExcludeEmpty);
  for it in rows do
  begin
    items := string(it).Split([';']);
    obis := items[0].Split(['.']);
    code := TGXStandardObisCode.Create(obis, items[3] + '; ' + items[4] + '; ' +
        items[5] + '; ' + items[6] + '; ' + items[7], items[1], items[2]);
    codes.Add(code);
  end;
end;

procedure TGXDLMSConverter.UpdateOBISCodeInfo(codes: TGXStandardObisCodeCollection; it: TGXDLMSObject);
var
  code: TGXStandardObisCode;
  dt: TDataType;
  list: TObjectList<TGXStandardObisCode>;
begin
  list := codes.Find(it.LogicalName, it.ObjectType);
  try
    code := list[0];
    it.Description := code.Description;
    //If string is used
    if code.DataType.Contains('10') Then
      code.UIDataType := '10'
    //If date time is used.
    else if code.DataType.Contains('25') or code.DataType.Contains('26') Then
    begin
      code.UIDataType := '25';
      code.DataType := '25';
    end
    //Time stamps of the billing periods objects (first scheme if there are two)
    else if code.DataType.Contains('9') Then
    begin
      if TGXStandardObisCodeCollection.EqualsMask('0.0-64.96.7.10-14.255', it.LogicalName) or
        //Time stamps of the billing periods objects (second scheme)
        TGXStandardObisCodeCollection.EqualsMask('0.0-64.0.1.5.0-99,255', it.LogicalName) or
        //Time of power failure
        TGXStandardObisCodeCollection.EqualsMask('0.0-64.0.1.2.0-99,255', it.LogicalName) or
        //Time stamps of the billing periods objects (first scheme if there are two)
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.1.2.0-99,255', it.LogicalName) or
        //Time stamps of the billing periods objects (second scheme)
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.1.5.0-99,255', it.LogicalName) or
        //Time expired since last end of billing period
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.0.255', it.LogicalName) or
        //Time of last reset
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.6.255', it.LogicalName) or
        //Date of last reset
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.7.255', it.LogicalName) or
        //Time expired since last end of billing period (Second billing period scheme)
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.13.255', it.LogicalName) or
        //Time of last reset (Second billing period scheme)
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.14.255', it.LogicalName) or
        //Date of last reset (Second billing period scheme)
        TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.15.255', it.LogicalName) Then
          code.UIDataType := '25'
      //Local time
      else if TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.1.255', it.LogicalName) Then
        code.UIDataType := '27'
      //Local date
      else if TGXStandardObisCodeCollection.EqualsMask('1.0-64.0.9.2.255', it.LogicalName) Then
        code.UIDataType := '26'
      //Active firmware identifier
      else if TGXStandardObisCodeCollection.EqualsMask('1.0.0.2.0.255', it.LogicalName) Then
        code.UIDataType := '10';
    end;
    if (code.DataType <> '*') and (code.DataType <> string.Empty) and (Not code.DataType.Contains(',')) Then
    begin
      dt := TDataType(StrToInt(code.DataType));
      case it.ObjectType of
        TObjectType.otData,
        TObjectType.otRegister,
        TObjectType.otRegisterActivation,
        TObjectType.otExtendedRegister:
          it.SetDataType(2, dt)
      end;
    end;
    if Not code.UIDataType.IsEmpty Then
    begin
      dt := TDataType(StrToInt(code.UIDataType));
      case it.ObjectType of
        TObjectType.otData,
        TObjectType.otRegister,
        TObjectType.otRegisterActivation,
        TObjectType.otExtendedRegister:
          it.SetUIDataType(2, dt);
      end;
    end;
  finally
    FreeAndNil(list);
  end;
end;

// Convert DLMS data type to pascal data type.
class function TGXDLMSConverter.GetDataType(ADataType : TDataType) : PTypeInfo;
begin
  Result := TGXCommon.GetDataType(ADataType);
end;

class function TGXDLMSConverter.GetDLMSDataType(AValue : TValue) : TDataType;
begin
  Result := TGXCommon.GetDLMSDataType(AValue);
end;

class function TGXDLMSConverter.ToString(value: TAuthentication): string;
begin
  case value of
  TAuthentication.atHigh:
    Result := 'High';
  TAuthentication.atHighGMac:
    Result := 'HighGMac';
  TAuthentication.atHighMd5:
    Result := 'HighMd5';
  TAuthentication.atHighSha1:
    Result := 'HighSha1';
  TAuthentication.atHighSha256:
    Result := 'HighSha256';
  TAuthentication.atLow:
    Result := 'Low';
  TAuthentication.atNone:
    Result := 'None';
  else
    Result := 'UNKNOWN';
  end;
end;

class function TGXDLMSConverter.ToString(value: TAssociationResult): string;
begin
  case value of
  TAssociationResult.Accepted: Result := 'Accepted';
  TAssociationResult.PermanentRejected: Result := 'PermanentRejected';
  TAssociationResult.TransientRejected: Result := 'TransientRejected';
  else Result := 'Unknown';
  end;
end;

//Convert source diagnostic result enum value to string.
class function TGXDLMSConverter.ToString(value: TSourceDiagnostic): string;
begin
  case value of
  TSourceDiagnostic.None:
    Result := 'None';
  TSourceDiagnostic.ApplicationContextNameNotSupported:
    Result := 'ApplicationContextNameNotSupported';
  TSourceDiagnostic.CallingApTitleNotRecognized:
    Result := 'CallingApTitleNotRecognized';
  TSourceDiagnostic.NoReasonGiven:
    Result := 'NoReasonGiven';
  TSourceDiagnostic.CallingApInvocationIdentifierNotRecognized:
    Result := 'CallingApInvocationIdentifierNotRecognized';
  TSourceDiagnostic.CallingAeQualifierNotRecognized:
    Result := 'CallingAeQualifierNotRecognized ';
  TSourceDiagnostic.CallingAeInvocationIdentifierNotRecognized:
    Result := 'CallingAeInvocationIdentifierNotRecognized';
  TSourceDiagnostic.CalledApTitleNotRecognized:
    Result := 'CalledApTitleNotRecognized';
  TSourceDiagnostic.CalledApInvocationIdentifierNotRecognized:
    Result := 'CalledApInvocationIdentifierNotRecognized';
  TSourceDiagnostic.CalledAeQualifierNotRecognized:
    Result := 'CalledAeQualifierNotRecognized';
  TSourceDiagnostic.CalledAeInvocationIdentifierNotRecognized:
    Result := 'CalledAeInvocationIdentifierNotRecognized';
  TSourceDiagnostic.AuthenticationMechanismNameNotRecognised:
    Result := 'AuthenticationMechanismNameNotRecognised';
  TSourceDiagnostic.AuthenticationMechanismNameReguired:
    Result := 'AuthenticationMechanismNameReguired';
  TSourceDiagnostic.AuthenticationFailure:
    Result := 'AuthenticationFailure';
  TSourceDiagnostic.AuthenticationRequired:
    Result := 'AuthenticationRequired';
  else
    Result := 'Unknown';
  end;
end;

//Convert security enum value to string.
class function TGXDLMSConverter.ToString(value: TSecurity): string;
begin
  case value of
    TSecurity.None:
      Result := 'None';
    TSecurity.Authentication:
      Result := 'Authentication';
    TSecurity.Encryption:
      Result := 'Encryption';
    TSecurity.AuthenticationEncryption:
      Result := 'AuthenticationEncryption';
    else
      Result := 'Invalid';
  end;
end;
end.
