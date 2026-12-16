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

unit Gurux.DLMS.GXDLMSMonitoredValue;

interface

uses Gurux.DLMS.ObjectType, SysUtils;

type

TGXDLMSMonitoredValue = class
  private
  FObjectType : TObjectType;
  FLogicalName : string;
  FAttributeIndex : Integer;

  public
  property ObjectType: TObjectType read FObjectType write FObjectType;
  property LogicalName: string read FLogicalName write FLogicalName;
  property AttributeIndex: Integer read FAttributeIndex write FAttributeIndex;
  function ToString: string; override;
end;
implementation

function TGXDLMSMonitoredValue.ToString: string;
begin
  Result := Integer(FObjectType).ToString() + ' ' + FLogicalName + ' ' + IntToStr(FAttributeIndex);
end;
end.
