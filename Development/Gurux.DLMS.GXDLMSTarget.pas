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

unit Gurux.DLMS.GXDLMSTarget;

interface
uses Rtti, SysUtils, Generics.Collections, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDateTime,
  Gurux.DLMS.Compatibility;

type
  //Used currency.
  TGXDLMSTarget = class
   private
    {
     Target COSEM object.
     }
    FTarget: TGXDLMSObject;

    {
     Attribute Index of COSEM object.
     }
    FAttributeIndex: Integer;

    {
     Data index of COSEM object. All targets don't use this.
     }
    FDataIndex: Integer;

    {
     Data value of COSEM object. All targets don't use this.
     }
    FValue: TValue;


   public
  {
     Target COSEM object.
     }
    property Target: TGXDLMSObject read FTarget write FTarget;

    {
     Attribute Index of COSEM object.
     }
    property AttributeIndex: Integer read FAttributeIndex write FAttributeIndex;

    {
     Data index of COSEM object. All targets don't use this.
     }
    property DataIndex: Integer read FDataIndex write FDataIndex;

    {
     Data value of COSEM object. All targets don't use this.
     }
    property Value: TValue read FValue write FValue;

    constructor Create; overload;

    procedure Clear;
    destructor Destroy; override;
   end;
implementation

constructor TGXDLMSTarget.Create;
begin
  Clear;
end;

procedure TGXDLMSTarget.Clear;
begin
  if (FTarget <> Nil) and (FTarget.Parent = Nil) THen
    FreeAndNil(FTarget);
  Target := Nil;
  AttributeIndex := 0;
  DataIndex := 0;
  FValue := Nil;
end;

destructor TGXDLMSTarget.Destroy;
begin
  Clear;
  inherited;
end;

end.
