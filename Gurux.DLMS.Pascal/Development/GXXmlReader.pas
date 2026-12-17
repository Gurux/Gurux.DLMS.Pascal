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

unit GXXmlReader;

interface

uses Generics.Collections,
Classes,
{$IFDEF FPC}
DOM, XMLRead,
{$ELSE}
XMLDoc,
xmldom,
XMLIntf,
msxmldom,
{$ENDIF}
SysUtils;

type
/// Owns its XML document. Instances require external synchronization.
TGXXmlReader = class
  FIndex: Integer;
{$IFDEF FPC}
  FNode: TDOMNode;
  FDOC: TXMLDocument;
  class function GetNextNode(ANode: TDOMNode): TDOMNode;
{$ELSE}
  FNode: IXmlNode;
  FDOC: IXMLDocument;
  class function GetNextNode(ANode: IXmlNode): IXmlNode;
{$ENDIF}
  public
    /// Loads APath synchronously; caller frees the reader. RTL XML/I/O errors propagate.
    constructor Create(APath: string);
    /// Returns the current node name; call only while IsEOF is false.
    function GetName: string;
    function Attribute(const Name: string): string;
    /// True when the forward cursor has passed the document.
    function IsEOF: Boolean;
    /// True when the current node is an element.
    function IsStartElement: Boolean;
    /// Advances to the next node in document order without retaining prior nodes.
    procedure Read();
    /// Advances past the entire current element, including nested object references.
    procedure SkipElement();
    /// Reads the named current element as an integer; conversion errors propagate.
    function ReadElementContentAsInt(AName: string): Integer;
    /// Reads text from the named current element and advances past it.
    function ReadElementContentAsString(AName: string): string;
    /// Releases the owned document and its nodes.
    destructor Destroy; override;
end;
implementation

constructor TGXXmlReader.Create(APath: string);
begin
{$IFDEF FPC}
  inherited Create;
  ReadXMLFile(FDOC, APath);
  FNode := FDOC.DocumentElement;
{$ELSE}
  FDOC := NewXmlDocument;
  FDOC.Options := FDOC.Options + [doNodeAutoIndent];
  FDOC.LoadFromFile(APath);
  FDOC.Active := true;
  if FDOC.ChildNodes.Count <> 0 then
    FNode := FDOC.ChildNodes[1];
{$ENDIF}
end;

function TGXXmlReader.Attribute(const Name: string): string;
begin
  Result := '';
{$IFDEF FPC}
  if IsStartElement then Result := TDOMElement(FNode).GetAttribute(Name);
{$ELSE}
  if IsStartElement and FNode.HasAttribute(Name) then Result := FNode.Attributes[Name];
{$ENDIF}
end;

function TGXXmlReader.GetName: string;
begin
{$IFDEF FPC}
  Result := FNode.NodeName;
{$ELSE}
  Result := FNode.LocalName;
{$ENDIF}
end;

function TGXXmlReader.IsEOF: Boolean;
begin
  Result := FNode = Nil;
end;

function TGXXmlReader.IsStartElement: Boolean;
begin
{$IFDEF FPC}
  Result := (FNode <> nil) and (FNode.NodeType = ELEMENT_NODE);
{$ELSE}
  Result := FNode.NodeType = TNodeType.ntElement;
{$ENDIF}
end;

{$IFDEF FPC}
class function TGXXmlReader.GetNextNode(ANode: TDOMNode): TDOMNode;
begin
  Result := nil;
  while ANode <> nil do
  begin
    if ANode.NextSibling <> nil then
      Exit(ANode.NextSibling);
    ANode := ANode.ParentNode;
  end;
end;
{$ELSE}
class function TGXXmlReader.GetNextNode(ANode: IXmlNode): IXmlNode;
begin
  if ANode.ParentNode = Nil then
    Exit;
  if ANode.ParentNode.NextSibling() = Nil then
    Result := GetNextNode(ANode.ParentNode)
  else
    Result := ANode.ParentNode.NextSibling();
end;
{$ENDIF}

procedure TGXXmlReader.SkipElement();
begin
  if FNode = nil then Exit;
{$IFDEF FPC}
  FNode := GetNextNode(FNode);
{$ELSE}
  if FNode.NextSibling <> nil then FNode := FNode.NextSibling
  else FNode := GetNextNode(FNode);
{$ENDIF}
end;

procedure TGXXmlReader.Read();
begin
{$IFDEF FPC}
  if FNode = nil then Exit;
  if FNode.FirstChild <> nil then
    FNode := FNode.FirstChild
  else
    FNode := GetNextNode(FNode);
{$ELSE}
  if FNode.ChildNodes.Count <> 0 then
    FNode := FNode.ChildNodes[0]
  else
  begin
    if FNode.NextSibling() = Nil then
      FNode := GetNextNode(FNode)
    else
      FNode := FNode.NextSibling();
  end;
{$ENDIF}
end;

function TGXXmlReader.ReadElementContentAsInt(AName: string): Integer;
begin
  Result := StrToInt(ReadElementContentAsString(AName));
end;

function TGXXmlReader.ReadElementContentAsString(AName: string): string;
begin
{$IFDEF FPC}
  Result := '';
  if (FNode <> nil) and (FNode.NodeName = AName) then
  begin
    Result := FNode.TextContent;
    FNode := GetNextNode(FNode);
  end;
{$ELSE}
  if FNode.LocalName = AName then
  begin
    Result := FNode.Text;
    SkipElement();
  end;
{$ENDIF}
end;

destructor TGXXmlReader.Destroy;
begin
{$IFDEF FPC}
  FDOC.Free;
{$ENDIF}
  inherited;
end;

end.
