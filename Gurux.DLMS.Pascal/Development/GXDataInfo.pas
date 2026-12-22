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

unit GXDataInfo;

interface
uses Gurux.DLMS.Standard, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSTranslatorStructure;

type
//This class is used in DLMS data parsing.
TGXDataInfo = class
private
  // Last array index.
  FIndex : Integer;
  // Items count in array.
  FCount: Integer;
  // Object data type.
  FType: TDataType;
  // Is data parsed to the end.
  FCompleate: Boolean;
  FXml: TGXDLMSTranslatorStructure;
  FStandard: TStandard;

public
  Depth: Integer;
  /// National compact-array decoding profile; Clear preserves this configuration.
  property Standard: TStandard read FStandard write FStandard;
  // Last array index.
  property Index: Integer read FIndex write FIndex;
  // Items count in array.
  property Count: Integer read FCount write FCount;
  // Object data type.
  property &Type: TDataType read FType write FType;
  property Complete: Boolean read FCompleate write FCompleate;

  property Xml: TGXDLMSTranslatorStructure read FXml write FXml;

  procedure Clear;
  //Constructor.
  Constructor Create;
  end;

implementation
  Constructor TGXDataInfo.Create;
  begin
    FIndex := 0;
    FCount := 0;
    FType := TDataType.dtNone;
    FCompleate := False;
    FXml := Nil;
  end;

  procedure TGXDataInfo.Clear;
  begin
    FIndex := 0;
    FCount := 0;
    FType := TDataType.dtNONE;
    FCompleate := true;
  end;
end.
