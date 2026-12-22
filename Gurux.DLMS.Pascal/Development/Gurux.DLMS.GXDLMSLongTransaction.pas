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

unit Gurux.DLMS.GXDLMSLongTransaction;

interface
uses SysUtils, TypInfo, Rtti, Variants, Generics.Collections,
Gurux.DLMS.Authentication, Gurux.DLMS.Priority,
Gurux.DLMS.ServiceClass, Gurux.DLMS.InterfaceType, Gurux.DLMS.GXHDLCSettings,
Gurux.DLMS.GXDLMS, Math,
Gurux.DLMS.DataType, Gurux.DLMS.RequestTypes,
Gurux.DLMS.GXDLMSObject, Gurux.DLMS.ObjectType, GXAPDU,
GXCommon, Gurux.DLMS.Command, Gurux.DLMS.GXDLMSException, Gurux.DLMS.ActionType,
Gurux.DLMS.AccessMode, Gurux.DLMS.MethodAccessMode, Gurux.DLMS.GXCiphering,
Gurux.DLMS.Security, HDLCInfo, Gurux.DLMS.AssociationResult,
Gurux.DLMS.SourceDiagnostic, Gurux.DLMS.GXDateTime, Gurux.DLMS.DateTimeSkips,
Gurux.DLMS.GXStandardObisCodeCollection, Gurux.DLMS.GXStandardObisCode,
Gurux.DLMS.Objects.GXDLMSProfileGeneric,
Gurux.DLMS.Objects.GXDLMSData,
GXObjectFactory, GXByteBuffer,
Gurux.DLMS.Objects.GXDLMSAssociationShortName,
Gurux.DLMS.Objects.GXDLMSAssociationLogicalName,
Gurux.DLMS.Conformance,
Gurux.DLMS.GXDLMSLNParameters, Gurux.DLMS.GXDLMSSNParameters,
Gurux.DLMS.GXSecure, GXDataInfo, Gurux.DLMS.ActionRequestType,
Gurux.DLMS.VariableAccessSpecification,
Gurux.DLMS.GXDLMSConverter, Gurux.DLMS.SetRequestType,
Gurux.DLMS.GetCommandType, Gurux.DLMS.GXDLMSCaptureObject,
Gurux.DLMS.GXReplyData,
  Gurux.DLMS.Compatibility;

type
  TGXDLMSLongTransaction = class
  protected
  public
  destructor Destroy; override;
  public
  SignResponse, SignedRequest: Boolean;
  // Executed command.
  Command: TCommand;

  // Targets.
  Targets: TArray<TValueEventArgs>;

  // Extra data from PDU.
  Data: TGXByteBuffer;

  // Constructor.
  constructor Create(ATargets: TArray<TValueEventArgs>; ACommand: TCommand; AData: TGXByteBuffer); overload;
  end;
implementation

destructor TGXDLMSLongTransaction.Destroy;
begin Data.Free; inherited; end;

constructor TGXDLMSLongTransaction.Create(ATargets: TArray<TValueEventArgs>; ACommand: TCommand; AData: TGXByteBuffer);
begin
  Targets := ATargets;
  Command := ACommand;
  Data := TGXByteBuffer.Create();
  Data.SetArray(AData.GetData(), AData.Position, AData.Size - AData.Position);
end;
end.
