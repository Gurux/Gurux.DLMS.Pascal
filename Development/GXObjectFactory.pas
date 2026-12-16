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

/// Creates concrete COSEM objects while retaining the unknown-class fallback.
unit GXObjectFactory;

interface

uses Gurux.DLMS.ObjectType, Gurux.DLMS.GXDLMSObject;

type
/// Creates caller-owned COSEM instances from unsigned interface class IDs.
TGXObjectFactory = class
    /// Unknown IDs retain the base-object fallback; caller frees the result.
    class function CreateObject(tp : WORD) : TGXDLMSObject;static;
end;
implementation

uses SysUtils,
Gurux.DLMS.Objects.GXDLMSData, Gurux.DLMS.Objects.GXDLMSRegister,
Gurux.DLMS.Objects.GXDLMSClock, Gurux.DLMS.Objects.GXDLMSRegisterMonitor,
Gurux.DLMS.Objects.GXDLMSActivityCalendar,
Gurux.DLMS.Objects.GXDLMSHdlcSetup,
Gurux.DLMS.Objects.GXDLMSIECLocalPortSetup,
Gurux.DLMS.Objects.GXDLMSSapAssignment,
Gurux.DLMS.Objects.GXDLMSSpecialDaysTable,
Gurux.DLMS.Objects.GXDLMSExtendedRegister,
Gurux.DLMS.Objects.GXDLMSActionSchedule,
Gurux.DLMS.Objects.GXDLMSDemandRegister,
Gurux.DLMS.Objects.GXDLMSIp4Setup,
Gurux.DLMS.Objects.GXDLMSIp6Setup,
Gurux.DLMS.Objects.GXDLMSPppSetup,
Gurux.DLMS.Objects.GXDLMSGprsSetup,
Gurux.DLMS.Objects.GXDLMSGSMDiagnostic,
Gurux.DLMS.Objects.GXDLMSTcpUdpSetup,
Gurux.DLMS.Objects.GXDLMSScriptTable,
Gurux.DLMS.Objects.GXDLMSAutoAnswer,
Gurux.DLMS.Objects.GXDLMSAutoConnect,
Gurux.DLMS.Objects.GXDLMSModemConfiguration,
Gurux.DLMS.Objects.GXDLMSMacAddressSetup,
Gurux.DLMS.Objects.GXDLMSImageTransfer,
Gurux.DLMS.Objects.GXDLMSLimiter,
Gurux.DLMS.Objects.GXDLMSMBusSlavePortSetup,
Gurux.DLMS.Objects.GXDLMSMBusClient,
Gurux.DLMS.Objects.GXDLMSDisconnectControl,
Gurux.DLMS.Objects.GXDLMSSecuritySetup,
Gurux.DLMS.Objects.GXDLMSRegisterActivation,
Gurux.DLMS.Objects.GXDLMSMBusMasterPortSetup,
Gurux.DLMS.Objects.GXDLMSPushSetup,
Gurux.DLMS.Objects.GXDLMSMessageHandler,
Gurux.DLMS.Objects.GXDLMSAssociationLogicalName,
Gurux.DLMS.Objects.GXDLMSAssociationShortName,
Gurux.DLMS.Objects.GXDLMSProfileGeneric,
Gurux.DLMS.Objects.GXDLMSAccount,
Gurux.DLMS.Objects.GXDLMSCredit,
Gurux.DLMS.Objects.GXDLMSCharge,
Gurux.DLMS.Objects.GXDLMSTokenGateway,
Gurux.DLMS.Objects.GXDLMSParameterMonitor,
Gurux.DLMS.Objects.GXDLMSCompactData,
Gurux.DLMS.Objects.GXDLMSUtilityTables,
Gurux.DLMS.Objects.GXDLMSLlcSscsSetup,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcPhysicalLayerCounters,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcMacSetup,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcMacFunctionalParameters,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcMacCounters,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcMacNetworkAdministrationData,
Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcApplicationsIdentification,
Gurux.DLMS.Objects.GXDLMSSchedule,
Gurux.DLMS.Objects.GXDLMSIecTwistedPairSetup,
Gurux.DLMS.Objects.GXDLMSCoAPDiagnostic,
Gurux.DLMS.Objects.GXDLMSCoAPSetup,
Gurux.DLMS.Objects.GXDLMSArbitrator,
Gurux.DLMS.Objects.GXDLMSArrayManager,
Gurux.DLMS.Objects.GXDLMSAttestation,
Gurux.DLMS.Objects.GXDLMSCommunicationPortProtection,
Gurux.DLMS.Objects.GXDLMSDataProtection,
Gurux.DLMS.Objects.GXDLMSFunctionControl,
Gurux.DLMS.Objects.GXDLMSG3Plc6LoWPan,
Gurux.DLMS.Objects.GXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup,
Gurux.DLMS.Objects.GXDLMSG3PlcHybridRfMacLayerCounters,
Gurux.DLMS.Objects.GXDLMSG3PlcHybridRfMacSetup,
Gurux.DLMS.Objects.GXDLMSG3PlcMacLayerCounters,
Gurux.DLMS.Objects.GXDLMSG3PlcMacSetup,
Gurux.DLMS.Objects.GXDLMSHsplcCpasSetup,
Gurux.DLMS.Objects.GXDLMSHsplcHdlcSsasSetup,
Gurux.DLMS.Objects.GXDLMSHsplcIpSsasSetup,
Gurux.DLMS.Objects.GXDLMSHsplcMacSetup,
Gurux.DLMS.Objects.GXDLMSIec61334432LlcSetup,
Gurux.DLMS.Objects.GXDLMSIEC6205541Attributes,
Gurux.DLMS.Objects.GXDLMSIec8802LlcType1Setup,
Gurux.DLMS.Objects.GXDLMSIec8802LlcType2Setup,
Gurux.DLMS.Objects.GXDLMSIec8802LlcType3Setup,
Gurux.DLMS.Objects.GXDLMSIsoIec14908Diagnostic,
Gurux.DLMS.Objects.GXDLMSIsoIec14908Identification,
Gurux.DLMS.Objects.GXDLMSIsoIec14908ProtocolSetup,
Gurux.DLMS.Objects.GXDLMSIsoIec14908Status,
Gurux.DLMS.Objects.GXDLMSLoRaWanDiagnostic,
Gurux.DLMS.Objects.GXDLMSLoRaWanSetup,
Gurux.DLMS.Objects.GXDLMSLteMonitoring,
Gurux.DLMS.Objects.GXDLMSMBusDiagnostic,
Gurux.DLMS.Objects.GXDLMSMBusPortSetup,
Gurux.DLMS.Objects.GXDLMSMeasurementDataMonitoring,
Gurux.DLMS.Objects.GXDLMSMplDiagnostic,
Gurux.DLMS.Objects.GXDLMSNtpSetup,
Gurux.DLMS.Objects.GXDLMSRegisterTable,
Gurux.DLMS.Objects.GXDLMSRplDiagnostic,
Gurux.DLMS.Objects.GXDLMSSchcLpwanDiagnostic,
Gurux.DLMS.Objects.GXDLMSSchcLpwanSetup,
Gurux.DLMS.Objects.GXDLMSSensorManager,
Gurux.DLMS.Objects.GXDLMSSFSKActiveInitiator,
Gurux.DLMS.Objects.GXDLMSSFSKMacCounters,
Gurux.DLMS.Objects.GXDLMSSFSKMacSynchronizationTimeouts,
Gurux.DLMS.Objects.GXDLMSSFSKPhyMacSetUp,
Gurux.DLMS.Objects.GXDLMSSFSKReportingSystemList,
Gurux.DLMS.Objects.GXDLMSSmtpSetup,
Gurux.DLMS.Objects.GXDLMSStatusMapping,
Gurux.DLMS.Objects.GXDLMSWirelessModeQchannel,
Gurux.DLMS.Objects.GXDLMSWiSunDiagnostic,
Gurux.DLMS.Objects.GXDLMSWiSunSetup,
Gurux.DLMS.Objects.GXDLMSZigBeeNetworkControl,
Gurux.DLMS.Objects.GXDLMSZigBeeSasApsFragmentation,
Gurux.DLMS.Objects.GXDLMSZigBeeSasJoin,
Gurux.DLMS.Objects.GXDLMSZigBeeSasStartup,
Gurux.DLMS.Objects.GXDLMSZigBeeTunnelSetup,
Gurux.DLMS.Objects.GXDLMSTariffPlan;

// Reserved for internal use.
class function TGXObjectFactory.CreateObject(tp : WORD) : TGXDLMSObject;
begin
  case TObjectType(tp) of
  TObjectType.otActionSchedule:
    Result := TGXDLMSActionSchedule.Create();
  TObjectType.otActivityCalendar:
    Result := TGXDLMSActivityCalendar.Create();
  TObjectType.otAssociationLogicalName:
    Result := TGXDLMSAssociationLogicalName.Create();
  TObjectType.otAssociationShortName :
    Result := TGXDLMSAssociationShortName.Create();
  TObjectType.otAutoAnswer :
      Result := TGXDLMSAutoAnswer.Create();
  TObjectType.otAutoConnect :
      Result := TGXDLMSAutoConnect.Create();
  TObjectType.otClock :
      Result := TGXDLMSClock.Create();
  TObjectType.otData :
      Result := TGXDLMSData.Create();
  TObjectType.otDemandRegister :
     Result := TGXDLMSDemandRegister.Create();
  TObjectType.otSecuritySetup :
     Result := TGXDLMSSecuritySetup.Create();
  TObjectType.otMacAddressSetup :
     Result := TGXDLMSMacAddressSetup.Create();
  TObjectType.otExtendedRegister :
      Result := TGXDLMSExtendedRegister.Create();
  TObjectType.otGprsSetup :
      Result := TGXDLMSGprsSetup.Create();
  TObjectType.otGSMDiagnostic :
      Result := TGXDLMSGSMDiagnostic.Create();
  TObjectType.otIecHdlcSetup :
      Result := TGXDLMSHdlcSetup.Create();
  TObjectType.otIecLocalPortSetup :
      Result := TGXDLMSIECLocalPortSetup.Create();
  TObjectType.otIecTwistedPairSetup :
    Result := TGXDLMSIecTwistedPairSetup.Create();
  TObjectType.otIp4Setup :
      Result := TGXDLMSIp4Setup.Create();
  TObjectType.otIp6Setup :
      Result := TGXDLMSIp6Setup.Create();
  TObjectType.otMBusSlavePortSetup :
      Result := TGXDLMSMBusSlavePortSetup.Create();
  TObjectType.otImageTransfer :
      Result := TGXDLMSImageTransfer.Create();
  TObjectType.otDisconnectControl :
      Result := TGXDLMSDisconnectControl.Create();
  TObjectType.otLimiter :
      Result := TGXDLMSLimiter.Create();
  TObjectType.otMBusClient :
      Result := TGXDLMSMBusClient.Create();
  TObjectType.otModemConfiguration :
      Result := TGXDLMSModemConfiguration.Create();
  TObjectType.otPppSetup :
      Result := TGXDLMSPppSetup.Create();
  TObjectType.otProfileGeneric:
    Result := TGXDLMSProfileGeneric.Create();
  TObjectType.otRegister :
      Result := TGXDLMSRegister.Create();
  TObjectType.otRegisterActivation :
      Result := TGXDLMSRegisterActivation.Create();
  TObjectType.otRegisterMonitor :
      Result := TGXDLMSRegisterMonitor.Create();
  TObjectType.otRegisterTable :
      Result := TGXDLMSRegisterTable.Create();
  TObjectType.otSapAssignment :
      Result := TGXDLMSSapAssignment.Create();
  TObjectType.otSchedule :
      Result := TGXDLMSSchedule.Create();
  TObjectType.otScriptTable :
      Result := TGXDLMSScriptTable.Create();
  TObjectType.otSmtpSetup :
      Result := TGXDLMSSmtpSetup.Create();
  TObjectType.otSpecialDaysTable :
      Result := TGXDLMSSpecialDaysTable.Create();
  TObjectType.otStatusMapping :
    Result := TGXDLMSStatusMapping.Create();
  TObjectType.otTcpUdpSetup:
    Result := TGXDLMSTcpUdpSetup.Create();
  TObjectType.otUtilityTables :
    Result := TGXDLMSUtilityTables.Create();
   TObjectType.otMBusMasterPortSetup :
     Result := TGXDLMSMBusMasterPortSetup.Create();
  TObjectType.otPushSetup:
    Result := TGXDLMSPushSetup.Create();
  TObjectType.otMessageHandler :
    Result := TGXDLMSMessageHandler.Create();
  TObjectType.otAccount :
    Result := TGXDLMSAccount.Create();
  TObjectType.otCredit :
    Result := TGXDLMSCredit.Create();
  TObjectType.otCharge :
     Result := TGXDLMSCharge.Create();
  TObjectType.otTokenGateway :
    Result := TGXDLMSTokenGateway.Create();
  TObjectType.otParameterMonitor :
    Result := TGXDLMSParameterMonitor.Create();
  TObjectType.otLlcSscsSetup:
    Result := TGXDLMSLlcSscsSetup.Create();
  TObjectType.otPrimeNbOfdmPlcPhysicalLayerCounters:
    Result := TGXDLMSPrimeNbOfdmPlcPhysicalLayerCounters.Create();
  TObjectType.otPrimeNbOfdmPlcMacSetup:
    Result := TGXDLMSPrimeNbOfdmPlcMacSetup.Create();
  TObjectType.otPrimeNbOfdmPlcMacFunctionalParameters:
    Result := TGXDLMSPrimeNbOfdmPlcMacFunctionalParameters.Create();
  TObjectType.otPrimeNbOfdmPlcMacCounters:
    Result := TGXDLMSPrimeNbOfdmPlcMacCounters.Create();
  TObjectType.otPrimeNbOfdmPlcMacNetworkAdministrationData:
    Result := TGXDLMSPrimeNbOfdmPlcMacNetworkAdministrationData.Create();
  TObjectType.otPrimeNbOfdmPlcApplicationsIdentification:
    Result := TGXDLMSPrimeNbOfdmPlcApplicationsIdentification.Create();
  TObjectType.otCoAPDiagnostic:
    Result := TGXDLMSCoAPDiagnostic.Create();
  TObjectType.otCoAPSetup:
    Result := TGXDLMSCoAPSetup.Create();
  TObjectType.otCompactData:
    Result := TGXDLMSCompactData.Create();
  TObjectType.otArbitrator:
    Result := TGXDLMSArbitrator.Create();
  TObjectType.otArrayManager:
    Result := TGXDLMSArrayManager.Create();
  TObjectType.otAttestation:
    Result := TGXDLMSAttestation.Create();
  TObjectType.otCommunicationPortProtection:
    Result := TGXDLMSCommunicationPortProtection.Create();
  TObjectType.otDataProtection:
    Result := TGXDLMSDataProtection.Create();
  TObjectType.otFunctionControl:
    Result := TGXDLMSFunctionControl.Create();
  TObjectType.otG3Plc6LoWPan:
    Result := TGXDLMSG3Plc6LoWPan.Create();
  TObjectType.otG3PlcHybrid6LoWPANAdaptationLayerSetup:
    Result := TGXDLMSG3PlcHybrid6LoWPANAdaptationLayerSetup.Create();
  TObjectType.otG3PlcHybridRfMacLayerCounters:
    Result := TGXDLMSG3PlcHybridRfMacLayerCounters.Create();
  TObjectType.otG3PlcHybridRfMacSetup:
    Result := TGXDLMSG3PlcHybridRfMacSetup.Create();
  TObjectType.otG3PlcMacLayerCounters:
    Result := TGXDLMSG3PlcMacLayerCounters.Create();
  TObjectType.otG3PlcMacSetup:
    Result := TGXDLMSG3PlcMacSetup.Create();
  TObjectType.otHsplcCpasSetup:
    Result := TGXDLMSHsplcCpasSetup.Create();
  TObjectType.otHsplcHdlcSsasSetup:
    Result := TGXDLMSHsplcHdlcSsasSetup.Create();
  TObjectType.otHsplcIpSsasSetup:
    Result := TGXDLMSHsplcIpSsasSetup.Create();
  TObjectType.otHsplcMacSetup:
    Result := TGXDLMSHsplcMacSetup.Create();
  TObjectType.otIec61334_4_32LlcSetup:
    Result := TGXDLMSIec61334432LlcSetup.Create();
  TObjectType.otIEC6205541Attributes:
    Result := TGXDLMSIEC6205541Attributes.Create();
  TObjectType.otIec8802LlcType1Setup:
    Result := TGXDLMSIec8802LlcType1Setup.Create();
  TObjectType.otIec8802LlcType2Setup:
    Result := TGXDLMSIec8802LlcType2Setup.Create();
  TObjectType.otIec8802LlcType3Setup:
    Result := TGXDLMSIec8802LlcType3Setup.Create();
  TObjectType.otIsoIec14908Diagnostic:
    Result := TGXDLMSIsoIec14908Diagnostic.Create();
  TObjectType.otIsoIec14908Identification:
    Result := TGXDLMSIsoIec14908Identification.Create();
  TObjectType.otIsoIec14908ProtocolSetup:
    Result := TGXDLMSIsoIec14908ProtocolSetup.Create();
  TObjectType.otIsoIec14908Status:
    Result := TGXDLMSIsoIec14908Status.Create();
  TObjectType.otLoRaWanDiagnostic:
    Result := TGXDLMSLoRaWanDiagnostic.Create();
  TObjectType.otLoRaWanSetup:
    Result := TGXDLMSLoRaWanSetup.Create();
  TObjectType.otLteMonitoring:
    Result := TGXDLMSLteMonitoring.Create();
  TObjectType.otMBusDiagnostic:
    Result := TGXDLMSMBusDiagnostic.Create();
  TObjectType.otMBusPortSetup:
    Result := TGXDLMSMBusPortSetup.Create();
  TObjectType.otMeasurementDataMonitoring:
    Result := TGXDLMSMeasurementDataMonitoring.Create();
  TObjectType.otMplDiagnostic:
    Result := TGXDLMSMplDiagnostic.Create();
  TObjectType.otNtpSetup:
    Result := TGXDLMSNtpSetup.Create();
  TObjectType.otRplDiagnostic:
    Result := TGXDLMSRplDiagnostic.Create();
  TObjectType.otSchcLpwanDiagnostic:
    Result := TGXDLMSSchcLpwanDiagnostic.Create();
  TObjectType.otSchcLpwanSetup:
    Result := TGXDLMSSchcLpwanSetup.Create();
  TObjectType.otSensorManager:
    Result := TGXDLMSSensorManager.Create();
  TObjectType.otSFSKActiveInitiator:
    Result := TGXDLMSSFSKActiveInitiator.Create();
  TObjectType.otSFSKMacCounters:
    Result := TGXDLMSSFSKMacCounters.Create();
  TObjectType.otSFSKMacSynchronizationTimeouts:
    Result := TGXDLMSSFSKMacSynchronizationTimeouts.Create();
  TObjectType.otSFSKPhyMacSetUp:
    Result := TGXDLMSSFSKPhyMacSetUp.Create();
  TObjectType.otSFSKReportingSystemList:
    Result := TGXDLMSSFSKReportingSystemList.Create();
  TObjectType.otWirelessModeQchannel:
    Result := TGXDLMSWirelessModeQchannel.Create();
  TObjectType.otWiSunDiagnostic:
    Result := TGXDLMSWiSunDiagnostic.Create();
  TObjectType.otWiSunSetup:
    Result := TGXDLMSWiSunSetup.Create();
  TObjectType.otZigBeeNetworkControl:
    Result := TGXDLMSZigBeeNetworkControl.Create();
  TObjectType.otZigBeeSasApsFragmentation:
    Result := TGXDLMSZigBeeSasApsFragmentation.Create();
  TObjectType.otZigBeeSasJoin:
    Result := TGXDLMSZigBeeSasJoin.Create();
  TObjectType.otZigBeeSasStartup:
    Result := TGXDLMSZigBeeSasStartup.Create();
  TObjectType.otZigBeeTunnelSetup:
    Result := TGXDLMSZigBeeTunnelSetup.Create();
  TObjectType.otTariffPlan:
    Result := TGXDLMSTariffPlan.Create();
  else
    Result := TGXDLMSObject.Create(TObjectType(tp));
  end;
end;

end.
