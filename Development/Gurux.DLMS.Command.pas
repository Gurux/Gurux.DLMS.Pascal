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

unit Gurux.DLMS.Command;

interface
type
// DLMS command enumeration.
  TCommand = (
    // No command to execute.
    None = 0,
    // Initiate request.
    InitiateRequest = $1,
    // Initiate response.
    InitiateResponse = $8,
    // Read request.
    ReadRequest = $5,
    // Read response.
    ReadResponse = $C,
    // Write request.
    WriteRequest = $6,
    // Write response.
    WriteResponse = $D,
    // Get request.
    GetRequest = $C0,
    // Get response.
    GetResponse = $C4,
    // Set request.
    SetRequest = $C1,
    // Set response.
    SetResponse = $C5,
    // Action request.
    MethodRequest = $C3,
    // Action response.
    MethodResponse = $C7,
    // HDLC Disconnect Mode.
    DisconnectMode = $1f,
    // HDLC Unacceptable Frame.
    UnacceptableFrame = $97,
    // HDLC SNRM request.
    Snrm = $93,
    // HDLC UA request.
    Ua = $73,
    // AARQ request.
    Aarq = $60,
    // AARE request.
    Aare = $61,
    // Disconnect request for HDLC framing.
    DisconnectRequest = $53,
    // Release request.
    ReleaseRequest = $62,
    // Release response.
    ReleaseResponse = $63,
    // Confirmed Service Error.
    ConfirmedServiceError = $0E,
    // Exception Response.
    ExceptionResponse = $D8,
    // General Block Transfer.
    GeneralBlockTransfer = $E0,
    // Access Request.
    AccessRequest = $D9,
    // Access Response.
    AccessResponse = $DA,
    // Data Notification request.
    DataNotification = $0F,
    /// Acknowledges a data notification, preserving the full long invoke identifier.
    DataNotificationConfirm = $10,
    // Glo get request.
    GloGetRequest = $C8,
    // Glo get response.
    GloGetResponse = $CC,
    // Glo set request.
    GloSetRequest = $C9,
    // Glo set response.
    GloSetResponse = $CD,
    // Glo event notification request.
    GloEventNotificationRequest = $CA,
    // Glo method request.
    GloMethodRequest = $CB,
    // Glo method response.
    GloMethodResponse = $CF,
    // Glo Initiate request.
    GloInitiateRequest = $21,
    // Glo read request.
    GloReadRequest = 37,
    // Glo write request.
    GloWriteRequest = 38,
    // Glo Initiate response.
    GloInitiateResponse = $28,
    // Glo read response.
    GloReadResponse = 44,
    // Glo write response.
    GloWriteResponse = 45,
    // General GLO ciphering.
    GeneralGloCiphering = $DB,
    // General DED ciphering.
    GeneralDedCiphering = $DC,
    // General ciphering.
    GeneralCiphering = $DD,
    // General signing.
    GeneralSigning = $DF,
    // Information Report request.
    InformationReport = $18,
    // Event Notification request.
    EventNotification = $C2,
    // Ded initiate request.
    DedInitiateRequest = 65,
    // Ded read request.
    DedReadRequest = 69,
    // Ded write request.
    DedWriteRequest = 70,
    // Ded initiate response.
    DedInitiateResponse = 72,
    // Ded read response.
    DedReadResponse = 76,
    // Ded write response.
    DedWriteResponse = 77,
    // Ded confirmed service error.
    DedConfirmedServiceError = 78,
    // Ded confirmed write request.
    DedUnconfirmedWriteRequest = 86,
    // Ded information report request.
    DedInformationReportRequest = 88,
    // Ded get request.
    DedGetRequest = $D0,
    // Ded get response.
    DedGetResponse = $D4,
    // Ded set request.
    DedSetRequest = $D1,
    // Ded set response.
    DedSetResponse = $D5,
    // Ded event notification request.
    DedEventNotificationRequest = $D2,
    // Ded method request.
    DedMethodRequest = $D3,
    // Ded method response.
    DedMethodResponse = $D7,
    // Request message from client to gateway.
    GatewayRequest = $E6,
    // Response message from gateway to client.
    GatewayResponse = $E7,
    /// PLC discover request.
    DiscoverRequest = $1D,
    /// PLC discover report.
    DiscoverReport = $1E,
    /// PLC register request.
    RegisterRequest = $1C,
    /// PLC ping request.
    PingRequest = $19,
    /// PLC ping response.
    PingResponse = $1A,
    /// PLC repeat call request.
    RepeatCallRequest = $1F
    );
implementation

end.
