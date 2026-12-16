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

unit Gurux.DLMS.GXDLMSExceptionResponse;

interface
uses SysUtils,
Rtti,
Gurux.DLMS.AssociationResult,
Gurux.DLMS.SourceDiagnostic,
Gurux.DLMS.ServiceError,
Gurux.DLMS.StateError,
GXCommon,
Gurux.DLMS.Enums.ExceptionStateError,
Gurux.DLMS.Enums.ExceptionServiceError,
  Gurux.DLMS.Compatibility;

type
TGXDLMSExceptionResponse = class(Exception)
  FExceptionStateError : TExceptionStateError;
  FExceptionServiceError : TExceptionServiceError;
  FValue : TValue;
  class function GetServiceError(ErrorCode : TExceptionServiceError; value: TValue) : String;static;
  class function GetStateError(ErrorCode : TExceptionStateError) : String;static;

public
  constructor Create(error: TExceptionStateError; tp: TExceptionServiceError; value: TValue);
end;

implementation

constructor TGXDLMSExceptionResponse.Create(error: TExceptionStateError; tp: TExceptionServiceError; value: TValue);
begin
  inherited Create(GetStateError(error) + ' ' + GetServiceError(tp, value));
  FExceptionStateError := error;
  FExceptionServiceError := tp;
  FValue := value;
end;

class function TGXDLMSExceptionResponse.GetServiceError(ErrorCode : TExceptionServiceError; value: TValue) : String;
begin
 case ErrorCode of
  OperationNotPossible : Result:= 'Operation not possible';
  ServiceNotSupported : Result:= 'Service not supported';
  PduTooLong : Result:= 'PDU is too long';
  DecipheringError : Result:= 'Deciphering failed';
  InvocationCounterError : Result:= 'Invocation counter is invalid. Expected value is ' + value.ToString();
  end;
end;

class function TGXDLMSExceptionResponse.GetStateError(ErrorCode : TExceptionStateError) : String;
begin
  case ErrorCode of
  ServiceNotAllowed : Result:= 'Service not allowed';
  ServiceUnknown : Result:= 'Service unknown';
  end;
end;
end.

