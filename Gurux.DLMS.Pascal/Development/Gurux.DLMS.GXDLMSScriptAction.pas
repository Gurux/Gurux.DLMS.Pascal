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

unit Gurux.DLMS.GXDLMSScriptAction;

interface

uses SysUtils, Rtti, Gurux.DLMS.GXDLMSScriptActionType, Gurux.DLMS.ObjectType,
Gurux.DLMS.DataType,
  Gurux.DLMS.Compatibility;

type

TGXDLMSScriptAction = class
  FType: TGXDLMSScriptActionType;
  FObjectType: TObjectType;
  FLogicalName: string;
  FIndex: Integer;
  FParameter: TValue;
  FParameterType: TDataType;

  public
    property &Type: TGXDLMSScriptActionType read FType write FType;
    property ObjectType: TObjectType read FObjectType write FObjectType;
    property LogicalName: string read FLogicalName write FLogicalName;
    property Index: Integer read FIndex write FIndex;
    property Parameter: TValue read FParameter write FParameter;

    property ParameterType: TDataType read FParameterType write FParameterType;
  end;

implementation

end.
