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

unit Gurux.DLMS.GXDLMSDayProfile;

interface

uses Generics.Collections, Classes, SysUtils, GXCommon, Gurux.DLMS.GXDLMSDayProfileAction;

type

TGXDLMSDayProfile = class
  FDayId : Integer;
  FDaySchedules : TObjectList<TGXDLMSDayProfileAction>;

  Destructor Destroy; override;
  Constructor Create;overload;

  property DayId: Integer read FDayId write FDayId;
  property DaySchedules: TObjectList<TGXDLMSDayProfileAction> read FDaySchedules;
  function ToString: string; override;
end;

implementation

constructor TGXDLMSDayProfile.Create;
begin
  FDaySchedules := TObjectList<TGXDLMSDayProfileAction>.Create();
end;

destructor TGXDLMSDayProfile.Destroy;
begin
  inherited;
  FreeAndNil(FDaySchedules);
end;

function TGXDLMSDayProfile.ToString : String;
var
  sb : TStringBuilder;
  it : TGXDLMSDayProfileAction;
begin
  sb := TStringBuilder.Create();
  try
    sb.Append(IntToStr(DayId));
    for it in FDaySchedules do
    begin
      sb.Append(' ');
      sb.Append(it.ToString());
    end;
    Result := sb.ToString();
  finally
    sb.Free;
  end;
end;

end.
