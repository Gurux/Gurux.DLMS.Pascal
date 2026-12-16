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

unit Gurux.DLMS.Objects.GXDLMSGprsSetup;

interface

uses GXCommon, SysUtils, Rtti, Generics.Collections,
Gurux.DLMS.ObjectType, Gurux.DLMS.DataType, Gurux.DLMS.GXDLMSObject,
GXByteBuffer,
  Gurux.DLMS.Compatibility;

type

TGXDLMSQosElement = class
  FPrecedence, FDelay, FReliability, FPeakThroughput, FMeanThroughput : Byte;

  property Precedence: byte read FPrecedence write FPrecedence;

  property Delay : byte read FDelay write FDelay;
  property Reliability : byte read FReliability write FReliability;
  property PeakThroughput : byte read FPeakThroughput write FPeakThroughput;
  property MeanThroughput : byte read FMeanThroughput write FMeanThroughput;

end;

TGXDLMSGprsSetup = class(TGXDLMSObject)
  FAPN: string;
  FPINCode : LongWord;
  FDefaultQualityOfService : TGXDLMSQosElement;
  FRequestedQualityOfService: TGXDLMSQosElement;

  destructor Destroy;override;
  constructor Create; overload;
  constructor Create(ln: string); overload;
  constructor Create(ln: string; sn: UInt16); overload;

  property APN: string read FAPN write FAPN;

  property PINCode: LongWord read FPINCode write FPINCode;

  property DefaultQualityOfService: TGXDLMSQosElement read FDefaultQualityOfService write FDefaultQualityOfService;

  property RequestedQualityOfService: TGXDLMSQosElement read FDefaultQualityOfService write FDefaultQualityOfService;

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

constructor TGXDLMSGprsSetup.Create;
begin
  Create('', 0);
end;

constructor TGXDLMSGprsSetup.Create(ln: string);
begin
  Create(ln, 0);
end;

constructor TGXDLMSGprsSetup.Create(ln: string; sn: UInt16);
begin
  inherited Create(TObjectType.otGprsSetup, ln, 0);
  FDefaultQualityOfService := TGXDLMSQosElement.Create();
  FRequestedQualityOfService := TGXDLMSQosElement.Create();
end;

destructor TGXDLMSGprsSetup.Destroy;
begin
  inherited;
  FreeAndNil(FDefaultQualityOfService);
  FreeAndNil(FRequestedQualityOfService);
end;

function TGXDLMSGprsSetup.GetValues() : TArray<TValue>;
begin
  Result := TArray<TValue>.Create(FLogicalName, FAPN, FPINCode,
                TValue.From<TGXValueArray>(TArray<TValue>.Create(TValue.From<TGXDLMSQosElement>(FDefaultQualityOfService),
                TValue.From<TGXDLMSQosElement>(FRequestedQualityOfService))));
end;

function TGXDLMSGprsSetup.GetAttributeIndexToRead(All: Boolean): TArray<Integer>;
var
  items : TList<Integer>;
begin
  items := TList<Integer>.Create;
  try
    //LN is static and read only once.
    if All or string.IsNullOrEmpty(LogicalName) then
      items.Add(1);
    //APN
    if All or Not IsRead(2) Then
      items.Add(2);
    //PINCode
    if All or Not IsRead(3) Then
      items.Add(3);
    //DefaultQualityOfService + RequestedQualityOfService
    if All or Not IsRead(4) Then
      items.Add(4);
    Result := items.ToArray;
  finally
    FreeAndNil(items);
  end;
end;

function TGXDLMSGprsSetup.GetAttributeCount: Integer;
begin
  Result := 4;
end;

function TGXDLMSGprsSetup.GetMethodCount: Integer;
begin
  Result := 0;
end;

function TGXDLMSGprsSetup.GetDataType(index: Integer): TDataType;
begin
 if (index = 1) then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 2 then
  begin
    Result := TDataType.dtOctetString;
  end
  else if index = 3 then
  begin
    Result := TDataType.dtUInt16;
  end
  else if index = 4 then
  begin
    Result := TDataType.dtArray;
  end
  else
  	raise Exception.Create('GetDataType failed. Invalid attribute index.');
end;

function TGXDLMSGprsSetup.GetValue(e: TValueEventArgs): TValue;
var
  data : TGXByteBuffer;
begin
  if e.Index = 1 then
  begin
    Result := TValue.From<TBytes>(TGXDLMSObject.GetLogicalName(FLogicalName));
  end
  else if e.Index = 2 then
  begin
    Result := TValue.From<TBytes>(TEncoding.ASCII.GetBytes(FAPN));
  end
  else if e.Index = 3 then
  begin
    Result := FPINCode;
  end
  else if e.Index = 4 then
  begin
    data := TGXByteBuffer.Create;
    try
      data.SetUInt8(Integer(TDataType.dtStructure));
      //Add count
      data.SetUInt8(2);
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(5);
      if FDefaultQualityOfService <> Nil Then
      begin
        TGXCommon.SetData(data, TDataType.dtUInt8, DefaultQualityOfService.Precedence);
        TGXCommon.SetData(data, TDataType.dtUInt8, DefaultQualityOfService.Delay);
        TGXCommon.SetData(data, TDataType.dtUInt8, DefaultQualityOfService.Reliability);
        TGXCommon.SetData(data, TDataType.dtUInt8, DefaultQualityOfService.PeakThroughput);
        TGXCommon.SetData(data, TDataType.dtUInt8, DefaultQualityOfService.MeanThroughput);
      end
      else
      begin
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
      end;
      data.SetUInt8(Integer(TDataType.dtStructure));
      data.SetUInt8(5);
      if FRequestedQualityOfService <> Nil Then
      begin
        TGXCommon.SetData(data, TDataType.dtUInt8, RequestedQualityOfService.Precedence);
        TGXCommon.SetData(data, TDataType.dtUInt8, RequestedQualityOfService.Delay);
        TGXCommon.SetData(data, TDataType.dtUInt8, RequestedQualityOfService.Reliability);
        TGXCommon.SetData(data, TDataType.dtUInt8, RequestedQualityOfService.PeakThroughput);
        TGXCommon.SetData(data, TDataType.dtUInt8, RequestedQualityOfService.MeanThroughput);
      end
      else
      begin
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
        TGXCommon.SetData(data, TDataType.dtUInt8, 0);
      end;
      Result := TValue.From<TBytes>(data.ToArray());
    finally
      data.Free;
    end;
  end
  else
    raise Exception.Create('GetValue failed. Invalid attribute index.');
end;

procedure TGXDLMSGprsSetup.SetValue(e: TValueEventArgs);
begin
  if (e.Index = 1) then
  begin
    FLogicalName := TGXCommon.ToLogicalName(e.Value);
  end
  else if e.Index = 2 Then
  begin
    if (e.Value.IsType<string>()) Then
      FAPN := e.Value.ToString()
    else
      FAPN := TEncoding.ASCII.GetString(e.Value.AsType<TBytes>());
  end
  else if e.Index = 3 Then
  begin
    FPINCode := e.Value.AsInteger;
  end
  else if e.Index = 4 Then
  begin
    DefaultQualityOfService.Precedence := 0;
    FDefaultQualityOfService.Delay := 0;
    FDefaultQualityOfService.Reliability := 0;
    FDefaultQualityOfService.PeakThroughput := 0;
    FDefaultQualityOfService.MeanThroughput := 0;
    RequestedQualityOfService.Precedence := 0;
    FRequestedQualityOfService.Delay := 0;
    FRequestedQualityOfService.Reliability := 0;
    FRequestedQualityOfService.PeakThroughput := 0;
    FRequestedQualityOfService.MeanThroughput := 0;
    if Not e.Value.IsEmpty Then
    begin
      DefaultQualityOfService.Precedence := e.Value.GetArrayElement(0).AsType<TValue>().GetArrayElement(0).AsType<TValue>().AsInteger;
      DefaultQualityOfService.Delay := e.Value.GetArrayElement(0).AsType<TValue>().GetArrayElement(1).AsType<TValue>().AsInteger;
      DefaultQualityOfService.Reliability := e.Value.GetArrayElement(0).AsType<TValue>().GetArrayElement(2).AsType<TValue>().AsInteger;
      DefaultQualityOfService.PeakThroughput := e.Value.GetArrayElement(0).AsType<TValue>().GetArrayElement(3).AsType<TValue>().AsInteger;
      DefaultQualityOfService.MeanThroughput := e.Value.GetArrayElement(0).AsType<TValue>().GetArrayElement(4).AsType<TValue>().AsInteger;
      RequestedQualityOfService.Precedence := e.Value.GetArrayElement(1).AsType<TValue>().GetArrayElement(0).AsType<TValue>().AsInteger;
      RequestedQualityOfService.Delay := e.Value.GetArrayElement(1).AsType<TValue>().GetArrayElement(1).AsType<TValue>().AsInteger;
      RequestedQualityOfService.Reliability := e.Value.GetArrayElement(1).AsType<TValue>().GetArrayElement(2).AsType<TValue>().AsInteger;
      RequestedQualityOfService.PeakThroughput := e.Value.GetArrayElement(1).AsType<TValue>().GetArrayElement(3).AsType<TValue>().AsInteger;
      RequestedQualityOfService.MeanThroughput := e.Value.GetArrayElement(1).AsType<TValue>().GetArrayElement(4).AsType<TValue>().AsInteger;
    end;
  end
  else
    raise Exception.Create('SetValue failed. Invalid attribute index.');
end;

function TGXDLMSGprsSetup.Invoke(e: TValueEventArgs): TBytes;
begin
  raise Exception.Create('Invoke failed. Invalid attribute index.');
end;

end.
