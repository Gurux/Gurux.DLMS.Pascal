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

unit Gurux.DLMS.InterfaceType;

interface

type
  TInterfaceType = (
  //General interface type is used for meters that support
  // IEC 62056-46 Data link layer using HDLC protocol.
  HDLC,
  // Network interface type is used for meters that support
  // IEC 62056-47 COSEM transport layers for IPv4 networks.
  WRAPPER,
  //Plain PDU is returned.
  PDU,
  // IEC 62056-7-3 Wireless M-Bus profile is used.
  WirelessMBus,
  // IEC 62056-21 E-Mode is used to initialize communication before moving to HDLC protocol.
  HdlcWithModeE,
  // PLC Logical link control (LLC) profile is used with IEC 61334-4-32 connectionless LLC sublayer.
  // Blue Book: 10.4.4.3.3 The connectionless LLC sublayer.
  Plc,
  // PLC Logical link control (LLC) profile is used with HDLC.
  // Blue Book: 10.4.4.3.4 The HDLC based LLC sublayer.
  PlcHdlc,
  // LowPower Wide Area Networks (LPWAN) profile is used.
  LPWAN,
  // Wi-SUN FAN mesh network is used.
  WiSUN,
  // OFDM PLC PRIME is defined in IEC 62056-8-4.
  PlcPrime,
  /// Wired M-Bus long-frame transport with DLMS service access points.
  WiredMBus,
  /// SMS transport with destination/source application-port octets.
  SMS,
  /// PRIME data-concentrator wrapper transport.
  PrimeDcWrapper,
  /// RFC 7252 CoAP datagrams carrying a DLMS application payload.
  CoAP
  );

implementation

end.
