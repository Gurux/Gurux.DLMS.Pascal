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

unit Gurux.DLMS.GXUnitCharge;

interface
uses SysUtils, Generics.Collections, Gurux.DLMS.GXChargePerUnitScaling,
Gurux.DLMS.GXCommodity, Gurux.DLMS.GXChargeTable;

type
  //Used currency.
  TGXUnitCharge = class
   private
   {Charge per unit scaling.}
    FChargePerUnitScaling: TGXChargePerUnitScaling;

    {Commodity.}
    FCommodity: TGXCommodity;

    {Charge tables.}
    FChargeTables: TObjectList<TGXChargeTable>;


   public
  {
     Charge per unit scaling.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSCharge
     }
    property ChargePerUnitScaling: TGXChargePerUnitScaling read FChargePerUnitScaling;

    {
     Commodity.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSCharge
     }
    property Commodity: TGXCommodity read FCommodity;

    {
     Charge tables.
     Online help:
     http://www.gurux.fi/Gurux.DLMS.Objects.GXDLMSCharge
     }
    property ChargeTables: TObjectList<TGXChargeTable> read FChargeTables;

    constructor Create; overload;
    destructor Destroy; override;
   end;
implementation

constructor TGXUnitCharge.Create;
begin
  FChargePerUnitScaling := TGXChargePerUnitScaling.Create();
  FCommodity := TGXCommodity.Create();
  FChargeTables := TObjectList<TGXChargeTable>.Create;
end;

destructor TGXUnitCharge.Destroy;
begin
  FreeAndNil(FChargePerUnitScaling);
  FreeAndNil(FCommodity);
  FreeAndNil(FChargeTables);
end;

end.
