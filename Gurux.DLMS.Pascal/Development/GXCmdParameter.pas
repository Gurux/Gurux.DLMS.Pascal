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

unit GXCmdParameter;

interface

//This class implements command line parameter.
//uses Generics.Collections;

type
TGXCmdParameter = class
  // Command line parameter tag
  FTag : Char;
  // Command line parameter value.
  FValue: String;
  // Parameter is missing.
  FMissing: Boolean;

public
  property Tag : Char read FTag write FTag;
  property Value : String read FValue write FValue;
  property Missing : Boolean read FMissing write FMissing;
 end;

implementation

end.
