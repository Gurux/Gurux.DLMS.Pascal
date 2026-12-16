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

unit Gurux.DLMS.Objects.GXDLMSPrimeNbOfdmPlcMacSetup;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
  Gurux.DLMS.Compatibility;

type
TGXDLMSPrimeNbOfdmPlcMacSetup = class(TGXDLMSObject)
  // PIB attribute 0x0010.
  FMacMinSwitchSearchTime: BYTE;

  // PIB attribute 0x0011.
  FMacMaxPromotionPdu: BYTE;

  // PIB attribute 0x0012.
  FMacPromotionPduTxPeriod: BYTE;

  // PIB attribute 0x0013.
  FMacBeaconsPerFrame: BYTE;

  // PIB attribute 0x0014.
  FMacScpMaxTxAttempts: BYTE;

  // PIB attribute 0x0015.
  FMacCtlReTxTimer: BYTE;

  // PIB attribute 0x0018.
  FMacMaxCtlReTx: BYTE;

  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  // PIB attribute 0x0010.
  property MacMinSwitchSearchTime: BYTE read FMacMinSwitchSearchTime write FMacMinSwitchSearchTime;

  // PIB attribute 0x0011.
  property MacMaxPromotionPdu: BYTE read FMacMaxPromotionPdu write FMacMaxPromotionPdu;

  // PIB attribute 0x0012.
  property MacPromotionPduTxPeriod: BYTE read FMacPromotionPduTxPeriod write FMacPromotionPduTxPeriod;

  // PIB attribute 0x0013.
  property MacBeaconsPerFrame: BYTE read FMacBeaconsPerFrame write FMacBeaconsPerFrame;

  // PIB attribute 0x0014.
  property MacScpMaxTxAttempts: BYTE read FMacScpMaxTxAttempts write FMacScpMaxTxAttempts;

  // PIB attribute 0x0015.
  property MacCtlReTxTimer: BYTE read FMacCtlReTxTimer write FMacCtlReTxTimer;

  // PIB attribute 0x0018.
  property MacMaxCtlReTx: BYTE read FMacMaxCtlReTx write FMacMaxCtlReTx;


  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
end;

implementation

constructor TGXDLMSPrimeNbOfdmPlcMacSetup.Create;
begin
  Create('0.0.28.2.0.255', 0);
end;

constructor TGXDLMSPrimeNbOfdmPlcMacSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSPrimeNbOfdmPlcMacSetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otPrimeNbOfdmPlcMacSetup, ln, sn);
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, MacMinSwitchSearchTime,
            MacMaxPromotionPdu, MacPromotionPduTxPeriod, MacBeaconsPerFrame,
            MacScpMaxTxAttempts, MacCtlReTxTimer, MacMaxCtlReTx);
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    // MacMinSwitchSearchTime
    if All or CanRead(2) then
      items.Add(2);
    // MacMaxPromotionPdu
    if All or CanRead(3) then
      items.Add(3);
    // MacPromotionPduTxPeriod
    if All or CanRead(4) then
      items.Add(4);
    // MacBeaconsPerFrame
    if All or CanRead(5) then
      items.Add(5);
    // MacScpMaxTxAttempts
    if All or CanRead(6) then
      items.Add(6);
    // MacCtlReTxTimer
    if All or CanRead(7) then
      items.Add(7);
    // MacMaxCtlReTx
    if All or CanRead(8) then
      items.Add(8);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetAttributeCount: Integer;
begin
  Result := 8;
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetDataType(index: Integer): TDataType;
begin
 case index of
  1: Result := TDataType.dtOctetString;
  2..8: Result := TDataType.dtUInt8;
  else
    raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.GetValue(e: TValueEventArgs): TValue;
begin
  case e.Index of
  1: Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  2: Result := FMacMinSwitchSearchTime;
  3: Result := FMacMaxPromotionPdu;
  4: Result := FMacPromotionPduTxPeriod;
  5: Result := FMacBeaconsPerFrame;
  6: Result := FMacScpMaxTxAttempts;
  7: Result := FMacCtlReTxTimer;
  8: Result := FMacMaxCtlReTx;
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
  end;
end;

procedure TGXDLMSPrimeNbOfdmPlcMacSetup.SetValue(e: TValueEventArgs);
begin
 case e.Index of
  1: FLogicalName := TGXCommon.ToLogicalName(e.Value);
  2: FMacMinSwitchSearchTime := e.Value.AsInteger;
  3: FMacMaxPromotionPdu := e.Value.AsInteger;
  4: FMacPromotionPduTxPeriod := e.Value.AsInteger;
  5: FMacBeaconsPerFrame := e.Value.AsInteger;
  6: FMacScpMaxTxAttempts := e.Value.AsInteger;
  7: FMacCtlReTxTimer := e.Value.AsInteger;
  8: FMacMaxCtlReTx := e.Value.AsInteger;
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
  end;
end;

function TGXDLMSPrimeNbOfdmPlcMacSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;
end.
