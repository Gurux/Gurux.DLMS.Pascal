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

unit GXXmlWriter;

interface
uses Generics.Collections,
{$IFDEF FPC}
DOM, XMLWrite,
{$ELSE}
XMLDoc,
xmldom,
XMLIntf,
msxmldom,
{$ENDIF}
SysUtils;

type
/// Owns its document and element stack. Instances are not thread safe.
TGXXmlWriter = class
{$IFDEF FPC}
  FElements: TList<TDOMNode>;
{$ELSE}
  FElements: TList<IXMLNode>;
{$ENDIF}
  FDOC: TXMLDocument;
public
  /// Deep-copies one unmodelled XML field into the current element.
  procedure CopyField(Node: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF});
  /// Write retained fields on the appropriate side of the typed properties.
  procedure WriteFields(Source: TGXXmlWriter; AccessFields: Boolean);
  /// Creates an empty document; caller frees the writer.
  constructor Create;
  /// Opens a nested element, or the document root when the stack is empty.
  procedure WriteStartElement(AName: string);
  procedure WriteScalar(const Text: string; DataType: Integer);
  /// Adds escaped text below the current open element.
  procedure WriteElementString(AName: string; AValue: string); overload;
  /// Adds a decimal integer below the current open element.
  procedure WriteElementString(AName: string; AValue: integer); overload;
  /// Closes the most recently opened element.
  procedure WriteEndElement();
  /// Saves synchronously as XML; RTL file-system errors propagate.
  procedure Save(APath: string);
  /// Releases the document, nodes and element stack.
  destructor Destroy; override;
end;
implementation

constructor TGXXmlWriter.Create;
begin
{$IFDEF FPC}
  inherited Create;
  FDOC := TXMLDocument.Create;
  FElements := TList<TDOMNode>.Create;
{$ELSE}
  FDOC := TXMLDocument.Create(Nil);
  FDOC.Options := FDOC.Options + [doNodeAutoIndent];
  FDOC.Active := true;
  FDOC.Encoding := 'UTF-8';
  FElements := TList<IXMLNode>.Create;
{$ENDIF}
end;

procedure TGXXmlWriter.CopyField(Node: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF});
begin
{$IFDEF FPC}
  FElements.Last.AppendChild(FDOC.ImportNode(Node, True));
{$ELSE}
  FElements.Last.ChildNodes.Add(Node.CloneNode(True));
{$ENDIF}
end;

procedure TGXXmlWriter.WriteFields(Source: TGXXmlWriter; AccessFields: Boolean);
var
  Node: {$IFDEF FPC}TDOMNode{$ELSE}IXMLNode{$ENDIF};
  Name: string;
begin
  if Source = nil then Exit;
  Node := Source.FDOC.DocumentElement.FirstChild;
  while Node <> nil do
  begin
    Name := Node.NodeName;
    if ((Name = 'Access') or (Name = 'Access3') or (Name = 'MethodAccess') or
        (Name = 'MethodAccess3')) = AccessFields then CopyField(Node);
    Node := Node.NextSibling;
  end;
end;

procedure TGXXmlWriter.WriteScalar(const Text: string; DataType: Integer);
begin
  WriteStartElement('Value');
{$IFDEF FPC}
  TDOMElement(FElements.Last).SetAttribute('Type', IntToStr(DataType));
  FElements.Last.AppendChild(FDOC.CreateTextNode(Text));
{$ELSE}
  FElements.Last.Attributes['Type'] := IntToStr(DataType);
  FElements.Last.Text := Text;
{$ENDIF}
  WriteEndElement();
end;

procedure TGXXmlWriter.WriteStartElement(AName: string);
{$IFDEF FPC}
var
  Node: TDOMNode;
{$ENDIF}
begin
{$IFDEF FPC}
  Node := FDOC.CreateElement(AName);
  if FElements.Count = 0 then
    FDOC.AppendChild(Node)
  else
    FElements[FElements.Count - 1].AppendChild(Node);
  FElements.Add(Node);
{$ELSE}
  if FElements.Count = 0 then
  begin
    FDOC.DocumentElement := FDOC.CreateElement(AName, '');
    FElements.Add(FDOC.DocumentElement)
  end
  else
    FElements.Add(FElements[FElements.Count - 1].AddChild(AName));
{$ENDIF}
end;

procedure TGXXmlWriter.WriteElementString(AName: string; AValue: string);
{$IFDEF FPC}
var
  Node: TDOMNode;
{$ENDIF}
begin
{$IFDEF FPC}
  Node := FDOC.CreateElement(AName);
  Node.AppendChild(FDOC.CreateTextNode(AValue));
  FElements[FElements.Count - 1].AppendChild(Node);
{$ELSE}
  FElements[FElements.Count - 1].AddChild(AName).Text := AValue;
{$ENDIF}
end;

procedure TGXXmlWriter.WriteElementString(AName: string; AValue: Integer);
begin
  WriteElementString(AName, IntToStr(AValue));
end;

procedure TGXXmlWriter.WriteEndElement();
begin
  FElements.Delete(FElements.Count - 1);
end;

procedure TGXXmlWriter.Save(APath: string);
begin
{$IFDEF FPC}
  WriteXMLFile(FDOC, APath);
{$ELSE}
  FDOC.SaveToFile(APath);
  FDOC.Active := False;
{$ENDIF}
end;

destructor TGXXmlWriter.Destroy;
begin
  inherited;
  FDOC.Free;
  FElements.Clear;
  FElements.Free;
end;
end.
