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

unit Gurux.DLMS.GXDLMSException;

interface
uses SysUtils, Gurux.DLMS.AssociationResult,
Gurux.DLMS.SourceDiagnostic,
Gurux.DLMS.StateError,
Gurux.DLMS.Enums.ExceptionServiceError,
GXCommon;

type
TGXDLMSException = class(Exception)
  FErrorCode : Integer;
  Diagnostic: TSourceDiagnostic;
  Result: TAssociationResult;
  constructor Create(ErrorCode: Integer);overload;
  constructor Create(AResult : TAssociationResult; ADiagnostic : TSourceDiagnostic);overload;
  class function GetDescription(ErrorCode : Integer) : String; static;
  class function GetResult(AResult : TAssociationResult) : String; static;
  class function GetDiagnostic(diagnostic : TSourceDiagnostic) : String; static;

  property ErrorCode : Integer read FErrorCode;
end;

implementation

resourcestring
  SInvalidAssociationResult = 'Invalid AssociationResult value';

constructor TGXDLMSException.Create(ErrorCode: Integer);
begin
  Create(GetDescription(ErrorCode));
  FErrorCode := ErrorCode;
end;

// Constructor for AARE error.
constructor TGXDLMSException.Create(AResult : TAssociationResult; ADiagnostic : TSourceDiagnostic);
begin
  Diagnostic := ADiagnostic;
  Result := AResult;
  inherited Create('Connection is ' + GetResult(result) + sLineBreak + GetDiagnostic(diagnostic));
end;

class function TGXDLMSException.GetDescription(ErrorCode : Integer) : String;
begin
  Result := TGXCommon.GetDescription(ErrorCode);
end;

class function TGXDLMSException.GetResult(AResult : TAssociationResult) : String;
var
str : String;
begin
  if AResult = TAssociationResult.PermanentRejected then
    str := 'Permanently rejected'
  else if AResult = TAssociationResult.TransientRejected then
    str := 'Transient rejected'
  else
{$IFDEF FPC}
    raise Exception.Create(SInvalidAssociationResult);
{$ELSE}
    Exception.RaiseOuterException(Exception.Create(SInvalidAssociationResult));
{$ENDIF}

  Result := str;
end;

class function TGXDLMSException.GetDiagnostic(diagnostic : TSourceDiagnostic) : String;
begin
  case diagnostic of
    TSourceDiagnostic.NoReasonGiven : Result := 'No reason is given.';
    TSourceDiagnostic.ApplicationContextNameNotSupported : Result := 'The application context name is not supported.';
    TSourceDiagnostic.AuthenticationMechanismNameNotRecognised : Result := 'The authentication mechanism name is not recognized.';
    TSourceDiagnostic.AuthenticationMechanismNameReguired : Result := 'Authentication mechanism name is required.';
    TSourceDiagnostic.AuthenticationFailure : Result := 'Authentication failure.';
    TSourceDiagnostic.AuthenticationRequired : Result := 'Authentication is required.';
  end;
end;

end.
