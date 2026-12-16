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

unit Gurux.DLMS.GXDLMSTranslatorMessage;

interface

uses SysUtils, GXByteBuffer, Gurux.DLMS.InterfaceType, Gurux.DLMS.Command,
  Gurux.DLMS.RequestTypes;

type
  /// Input and decoded metadata for one translation. Message is borrowed and is
  /// never freed by this object. Error details are owned; callers free the message.
  /// Instances are synchronous and require external synchronization.
  TGXDLMSTranslatorMessage = class
  private
    FException: Exception;
  public
    /// Borrowed frame buffer; translation advances its Position past one frame.
    Message: TGXByteBuffer;
    /// XML produced by the most recent translation.
    Xml: string;
    /// Application command, or HDLC control command when no application payload exists.
    Command: TCommand;
    /// Source system title decoded from a protected envelope or association.
    SystemTitle: TBytes;
    /// Dedicated key decoded from association negotiation, when present.
    DedicatedKey: TBytes;
    /// Explicit transport; HDLC also enables automatic framing detection.
    InterfaceType: TInterfaceType;
    /// Decoded source address, or zero when the transport has no address field.
    SourceAddress: Integer;
    /// Decoded destination address, or zero when the transport has no address field.
    TargetAddress: Integer;
    /// Flags indicating pending HDLC frames, application blocks or GBT blocks.
    MoreData: TRequestTypes;
    /// Last translation error, owned by this message; do not free it separately.
    property Exception: Exception read FException;
    /// Initializes borrowed input and transport; nil input may be assigned later.
    constructor Create(AValue: TGXByteBuffer = nil; AType: TInterfaceType = TInterfaceType.HDLC);
    /// Clears decoded metadata and error, retaining the borrowed input and its Position.
    procedure Clear;
    /// Replaces the owned error with a copy of its text, or clears it for empty text.
    procedure SetError(const AMessage: string);
    /// Releases the owned error without freeing the borrowed input buffer.
    destructor Destroy; override;
  end;

implementation

constructor TGXDLMSTranslatorMessage.Create(AValue: TGXByteBuffer; AType: TInterfaceType);
begin
  inherited Create;
  Message := AValue; InterfaceType := AType;
end;

procedure TGXDLMSTranslatorMessage.SetError(const AMessage: string);
begin
  FreeAndNil(FException);
  if AMessage <> '' then FException := SysUtils.Exception.Create(AMessage);
end;

procedure TGXDLMSTranslatorMessage.Clear;
begin
  Xml := ''; Command := TCommand.None; SystemTitle := nil; DedicatedKey := nil;
  SourceAddress := 0; TargetAddress := 0; MoreData := TRequestTypes.rtNone;
  SetError('');
end;

destructor TGXDLMSTranslatorMessage.Destroy;
begin
  FreeAndNil(FException); inherited;
end;

end.
