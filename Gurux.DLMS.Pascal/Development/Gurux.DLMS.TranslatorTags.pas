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

unit Gurux.DLMS.TranslatorTags;

interface

type
  TTranslatorTags = (
     Wrapper = $FF01,
      Hdlc,
      PduDlms,
      PduCse,
      TargetAddress,
      SourceAddress,
      ListOfVariableAccessSpecification,
      ListOfData,
      Success,
      DataAccessError,
      AttributeDescriptor,
      ClassId,
      InstanceId,
      AttributeId,
      MethodInvocationParameters,
      Selector,
      Parameter,
      LastBlock,
      BlockNumber,
      RawData,
      MethodDescriptor,
      MethodId,
      Result,
      ReturnParameters,
      AccessSelection,
      Value,
      AccessSelector,
      AccessParameters,
      AttributeDescriptorList,
      AttributeDescriptorWithSelection,
      ReadDataBlockAccess,
      WriteDataBlockAccess,
      Data,
      InvokeId,
      LongInvokeId,
      DateTime,
      Reason,
      VariableAccessSpecification,
      Choice,
      NotificationBody,
      DataValue,
      AccessRequestBody,
      ListOfAccessRequestSpecification,
      AccessRequestSpecification,
      AccessRequestListOfData,
      AccessResponseBody,
      ListOfAccessResponseSpecification,
      AccessResponseSpecification,
      AccessResponseListOfData,
      SingleResponse,
      Service,
      ServiceError,
      InitiateError,
      CipheredService,
      SystemTitle,
      DataBlock,
      TransactionId,
      OriginatorSystemTitle,
      RecipientSystemTitle,
      OtherInformation,
      KeyInfo,
      AgreedKey,
      KeyParameters,
      KeyCipheredData,
      CipheredContent,
      AttributeValue,
      CurrentTime,
      Time,
      MaxInfoRX,
      MaxInfoTX,
      WindowSizeRX,
      WindowSizeTX,
      ValueList,
      DataAccessResult,
      FrameType,
      BlockControl,
      BlockNumberAck,
      BlockData,
      ContentsDescription,
      ArrayContents,
      NetworkId,
      PhysicalDeviceAddress,
      ProtocolVersion,
      CalledAPTitle,
      CalledAPInvocationId,
      CalledAEInvocationId,
      CallingApInvocationId,
      CalledAEQualifier,
      ResponseAllowed,
      ExceptionResponse,
      StateError,
      /// Signed application content in a general-signing envelope.
      Content,
      /// Fixed-width IEEE P1363 ECDSA signature.
      Signature,
      /// An action-response block containing raw application data.
      PBlock
  );

implementation

end.
