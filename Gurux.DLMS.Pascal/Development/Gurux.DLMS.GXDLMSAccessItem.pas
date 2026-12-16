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

unit Gurux.DLMS.GXDLMSAccessItem;
interface
uses Rtti,
Gurux.DLMS.ErrorCode,
Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.AccessServiceCommandType,
  Gurux.DLMS.Compatibility;

type
  TGXDLMSAccessItem = class
  private
    //COSEM target object.
    FTarget: TGXDLMSObject;

    //Executed command type.
    FCommand: TAccessServiceCommandType;

    //Attribute index.
    FIndex: BYTE;

    //Reply error code.
    FError: TErrorCode;

    //Reply value.
    FValue: TValue;
  public
    // Returns COSEM target object.
    function GetTarget(): TGXDLMSObject;
    //Set COSEM target object.
    procedure SetTarget(value: TGXDLMSObject);
    //Returns Executed command type.
    function GetCommand() : TAccessServiceCommandType;
    //Returns Attribute index.
    function GetIndex(): BYTE;
    //Set Attribute index.
    procedure SetIndex(value: BYTE);

    //Returns Reply error code.
    function GetError(): TErrorCode;
    // Set reply error code.
    procedure SetError(AError: TErrorCode);
    //Returns Reply value.
    function GetValue(): TValue;
    //Set Reply value
    procedure SetValue(AValue: TValue);

    // Constructor.
    //
    // ACommandType: Command to execute.
    // ATargetObject: COSEM target object.
    // AAttributeIndex: Attribute index.
    constructor Create(
      ACommandType: TAccessServiceCommandType;
      ATargetObject: TGXDLMSObject;
      AAttributeIndex: Integer);

  end;

implementation
  function TGXDLMSAccessItem.GetTarget(): TGXDLMSObject;
  begin
    Result := FTarget;
  end;

  procedure TGXDLMSAccessItem.SetTarget(value: TGXDLMSObject);
  begin
    FTarget := value;
  end;

  function TGXDLMSAccessItem.GetCommand() : TAccessServiceCommandType;
  begin
    Result := FCommand;
  end;

  //Returns Attribute index.
  function TGXDLMSAccessItem.GetIndex(): BYTE;
  begin
    Result := FIndex;
  end;

  //Set Attribute index.
  procedure TGXDLMSAccessItem.SetIndex(value: BYTE);
  begin
    FIndex := value;
  end;

  constructor TGXDLMSAccessItem.Create(
      ACommandType: TAccessServiceCommandType;
      ATargetObject: TGXDLMSObject;
      AAttributeIndex: Integer);
  begin
    FCommand := ACommandType;
    FTarget := ATargetObject;
    FIndex := BYTE(AAttributeIndex);
  end;

  function TGXDLMSAccessItem.GetError(): TErrorCode;
  begin
    Result := FError;
  end;

  // Set reply error code.
  procedure TGXDLMSAccessItem.SetError(AError: TErrorCode);
  begin
    FError := AError;
  end;

  //Returns Reply value.
  function TGXDLMSAccessItem.GetValue(): TValue;
  begin
    Result := FValue;
  end;

  //Set Reply value
  procedure TGXDLMSAccessItem.SetValue(AValue: TValue);
  begin
      FValue := AValue;
  end;
end.
