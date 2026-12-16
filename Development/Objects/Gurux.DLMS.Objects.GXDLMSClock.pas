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

unit Gurux.DLMS.Objects.GXDLMSClock;

interface

uses GXCommon, SysUtils, Rtti,
Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
Gurux.DLMS.GXDateTime, Gurux.DLMS.ClockStatus,
Gurux.DLMS.ClockBase,
  Gurux.DLMS.Compatibility;

type
TGXDLMSClock = class(TGXDLMSObject)
  private
  FTime: TGXDateTime;
  FTimeZone: Integer;
  FStatus: TClockStatus;
  FBegin: TGXDateTime;
  FEnd: TGXDateTime;
  FDeviation: Integer;
  FEnabled: Boolean;
  FClockBase: TClockBase;

  public
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;
  destructor Destroy; override;

  property Time: TGXDateTime read FTime write FTime;
  property TimeZone: Integer read FTimeZone write FTimeZone;
  property Status: TClockStatus read FStatus write FStatus;
  property &Begin: TGXDateTime read FBegin write FBegin;
  property &End: TGXDateTime read FEnd write FEnd;
  property Deviation: Integer read FDeviation write FDeviation;
  property Enabled: Boolean read FEnabled write FEnabled;
  property ClockBase: TClockBase read FClockBase write FClockBase;

  function GetValues() : TArray<TValue>;override;

  function GetAttributeIndexToRead(All: Boolean): TArray<Integer>;override;
  function GetAttributeCount: Integer;override;
  function GetMethodCount: Integer;override;
  function GetDataType(index: Integer): TDataType;override;
  function GetValue(e: TValueEventArgs): TValue;override;
  procedure SetValue(e: TValueEventArgs);override;
  function Invoke(e: TValueEventArgs): TBytes;override;
  function GetUIDataType(index : Integer) : TDataType;override;
end;

implementation

constructor TGXDLMSClock.Create;
begin
  Create('0.0.1.0.0.255', 0);
end;

constructor TGXDLMSClock.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSClock.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otClock, ln, sn);
  FTime:=TGXDateTime.Create(Now); FBegin:=TGXDateTime.Create(TGXDateTime.MinDateTime); FEnd:=TGXDateTime.Create(TGXDateTime.MinDateTime);
end;

destructor TGXDLMSClock.Destroy;
begin
  FreeAndNil(FTime);
  FreeAndNil(FBegin);
  FreeAndNil(FEnd);
  inherited;
end;

function TGXDLMSClock.GetUIDataType(index : Integer) : TDataType;
begin
  if index = 2 then
      Result := TDataType.dtDateTime
  else
    Result := inherited GetUIDataType(index);
end;

function TGXDLMSClock.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FTime, FTimeZone, Integer(FStatus),
            FBegin, FEnd, FDeviation, FEnabled, Integer(FClockBase));
end;

function TGXDLMSClock.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);

    //Time
    if All or CanRead(2) Then
      items.Add(2);

    //TimeZone
    if All or Not IsRead(3) Then
      items.Add(3);

    //Status
    if All or CanRead(4) Then
      items.Add(4);

    //Begin
    if All or Not IsRead(5) Then
      items.Add(5);

    //End
    if All or Not IsRead(6) Then
      items.Add(6);

    //Deviation
    if All or Not IsRead(7) Then
      items.Add(7);

    //Enabled
    if All or Not IsRead(8) Then
      items.Add(8);

    //ClockBase
    if All or Not IsRead(9) Then
        items.Add(9);

    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSClock.GetAttributeCount: Integer;
begin
  Result := 9;
end;

function TGXDLMSClock.GetMethodCount: Integer;
begin
  Result := 6;
end;

function TGXDLMSClock.GetDataType(index: Integer): TDataType;
begin
 case index of
    1: Result := TDataType.dtOctetString;
    2: Result := TDataType.dtOctetString;
    3: Result := TDataType.dtInt16;
    4: Result := TDataType.dtUInt8;
    5: Result := TDataType.dtOctetString;
    6: Result := TDataType.dtOctetString;
    7: Result := TDataType.dtInt8;
    8: Result := TDataType.dtBoolean;
    9: Result := TDataType.dtEnum;
    else raise Exception.Create('GetDataType failed. Invalid attribute index.');
  end;
end;

function TGXDLMSClock.GetValue(e: TValueEventArgs): TValue;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
    else if e.Index = 2 Then
  begin
    Result := FTime;
  end
  else if e.Index = 3 Then
  begin
    Result := FTimeZone;
  end
  else if e.Index = 4 Then
  begin
    Result := Integer(FStatus);
  end
  else if e.Index = 5 Then
  begin
    Result := FBegin;
  end
  else if e.Index = 6 Then
  begin
    Result := FEnd;
  end
  else if e.Index = 7 Then
  begin
    Result := FDeviation;
  end
  else if e.Index = 8 Then
  begin
    Result := FEnabled;
  end
  else if e.Index = 9 Then
  begin
    Result := Integer(FClockBase);
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSClock.SetValue(e: TValueEventArgs);
begin
  if e.Index = 1 then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    FreeAndNil(FTime);
    if e.Value.IsEmpty Then
      FTime := TGXDateTime.Create(TGXDateTime.MinDateTime)
    else
    begin
      if (e.Value.IsType<TBytes>()) Then
        e.Value := TGXCommon.ChangeType(e.Value.AsType<TBytes>(), TDataType.dtDateTime);
      FTime := e.Value.AsType<TGXDateTime>();
    end;
  end
  else if e.Index = 3 Then
  begin
    FTimeZone := e.Value.AsInteger;
  end
  else if e.Index = 4 Then
  begin
    FStatus := TClockStatus(e.Value.AsInteger);
  end
  else if e.Index = 5 Then
  begin
    FreeAndNil(FBegin);
    if e.Value.IsEmpty Then
      FBegin := TGXDateTime.Create(TGXDateTime.MinDateTime)
    else
    begin
      if (e.Value.IsType<TBytes>()) Then
        e.Value := TGXCommon.ChangeType(e.Value.AsType<TBytes>(), TDataType.dtDateTime);
      FBegin := e.Value.AsType<TGXDateTime>();
    end;
  end
  else if e.Index = 6 Then
  begin
    FreeAndNil(FEnd);
    if e.Value.IsEmpty Then
      FEnd := TGXDateTime.Create(TGXDateTime.MinDateTime)
    else
    begin
      if (e.Value.IsType<TBytes>()) Then
        e.Value := TGXCommon.ChangeType(e.Value.AsType<TBytes>(), TDataType.dtDateTime);
      FEnd := e.Value.AsType<TGXDateTime>();
    end;
  end
  else if e.Index = 7 Then
  begin
    FDeviation := e.Value.AsInteger;
  end
  else if e.Index = 8 Then
  begin
    FEnabled := e.Value.AsBoolean;
  end
  else if e.Index = 9 Then
  begin
    FClockBase := TClockBase(e.Value.AsInteger);
  end
  else
  begin
  raise Exception.Create('SetValue failed. Invalid attribute index.');
  end
end;

function TGXDLMSClock.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
