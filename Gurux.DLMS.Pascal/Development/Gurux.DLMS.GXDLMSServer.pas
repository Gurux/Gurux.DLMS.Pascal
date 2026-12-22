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

unit Gurux.DLMS.GXDLMSServer;

interface
uses SysUtils, {$IFNDEF FPC}System.TimeSpan,{$ENDIF} TypInfo, Rtti, Variants, Generics.Collections,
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
Gurux.DLMS.SerialnumberCounter,
Gurux.DLMS.GXDLMSGateway,
Gurux.DLMS.ConnectionState,
Gurux.DLMS.SetCommandType,
DateUtils,
Gurux.DLMS.ErrorCode,
Gurux.DLMS.AccessServiceCommandType,
Gurux.DLMS.GXDLMSAccessItem,
Gurux.DLMS.GXDLMSLongTransaction,
Gurux.DLMS.GXServerReply,
Gurux.DLMS.GXDLMSExceptionResponse,
Gurux.DLMS.Objects.GXDLMSHdlcSetup,
Gurux.DLMS.Objects.GXDLMSTcpUdpSetup,
Gurux.DLMS.GXDLMSConfirmedServiceError,
Gurux.DLMS.GXDLMSConnectionEventArgs,
Gurux.DLMS.Enums.ExceptionStateError,
Gurux.DLMS.Enums.ExceptionServiceError,
Gurux.DLMS.ConfirmedServiceError,
Gurux.DLMS.ServiceError,
Gurux.DLMS.LNCommandHandler,
Gurux.DLMS.SNCommandHandler,
Gurux.DLMS.GXDLMSServerNotifier,
Gurux.DLMS.Service,
Gurux.DLMS.Initiate,
Gurux.DLMS.Enums.AcseServiceProvider,
  Gurux.DLMS.Compatibility;

type
  // GXDLMSServer
  TGXDLMSServer = class abstract (TGXDLMSServerNotifier)
  private
    FExecuted: TDictionary<TGXDLMSObject, Int64>;
    function AddPduToFrame(cmd: TCommand;frame: BYTE; data: TGXByteBuffer): TBytes;
    function ReportExceptionResponse(ex: TGXDLMSExceptionResponse): TBytes;
    function ReportError(cmd: TCommand; error: TErrorCode):TBytes;
    // Handle received command.
    function HandleCommand(cmd: TCommand; data: TGXByteBuffer; sr: TGXServerReply; cipheredCommand: TCommand): TBytes;
    // Generates disconnect request.
    procedure GenerateDisconnectRequest();
    //Parse SNRM Request. If server do not accept client empty byte array is returned.
    procedure HandleSnrmRequest(data: TGXByteBuffer);

    // Handles release request.
    procedure HandleReleaseRequest(data: TGXByteBuffer; connectionInfo: TGXDLMSConnectionEventArgs);

    //Parse AARQ request that client send and returns AARE request.
    procedure HandleAarqRequest(data: TGXByteBuffer; connectionInfo: TGXDLMSConnectionEventArgs);
    function HandleGeneralBlockTransfer(data: TGXByteBuffer; sr: TGXServerReply; cipheredCommand: TCommand): Boolean;
    function GetItems: TGXDLMSObjectCollection;
  protected
    function HandleService(cmd: TCommand; data: TGXByteBuffer; reply: TGXByteBuffer; cipheredCommand: TCommand): Boolean; virtual;
  protected
    //Server settings.
    FSettings: TGXDLMSSettings;
    FInfo : TGXReplyData;
    // Received data.
    FReceivedData : TGXByteBuffer;
    // Reply data.
    FReplyData: TGXByteBuffer;
    FSignedBlocks: TBytes;
    FSignedOffset, FSignedNumber: Integer;
    FDataReceived: TDateTime;
    FInitialized: Boolean;
    FTransaction: TGXDLMSLongTransaction;

    procedure NextSignedBlock(Ack: TGXByteBuffer);
    function GetTransaction(): TGXDLMSLongTransaction;override;

    procedure SetTransaction(AValue: TGXDLMSLongTransaction);override;

  public

    // HDLC settings.
    Hdlc: TGXDLMSHdlcSetup;

    // Wrapper settings.
    Wrapper: TGXDLMSTcpUdpSetup;

    destructor Destroy; override;

    //Constructor.
    constructor Create();overload;
    constructor Create(ALogicalNameReferencing: BOOLEAN; AType: TInterfaceType); overload;

    /// Run due jobs synchronously at NowUtc. Serialize with HandleRequest.
    /// Return True with the delay until the next job, or False with zero delay if idle.
    function Run(const NowUtc: TDateTime; out Delay: TTimeSpan): Boolean;
    procedure Reset(AConnected: Boolean);
    // Handles client request.
    procedure HandleRequest(sr: TGXServerReply);
    function GetAssignedAssociation(): TGXDLMSAssociationLogicalName;
    procedure SetAssignedAssociation(AValue: TGXDLMSAssociationLogicalName);
    property Items: TGXDLMSObjectCollection read GetItems;
    function GetConformance(): TConformance;
    procedure SetConformance(AValue: TConformance);
    ///  Initialize server.
    /// This must call after server objects are set.
    /// manually: If true, server handle objects and all data are updated manually.
    procedure Initialize(manually: Boolean);

    // Update short names.
    procedure UpdateShortNames(force: Boolean);
    procedure UpdateSecuritySettings(systemTitle: TBytes);

    // Generate confirmed service error.
    class function GenerateConfirmedServiceError(service: TConfirmedServiceError; error: TServiceError; code: BYTE): TBytes;
  end;

implementation

uses Gurux.DLMS.Enums.ApplicationContextName,
Gurux.DLMS.AssociationStatus,
Gurux.DLMS.Objects.GXDLMSSecuritySetup,
Gurux.DLMS.SecurityPolicy,
Gurux.DLMS.Objects.GXCosemValue,
Gurux.DLMS.Objects.GXDLMSActivityCalendar,
Gurux.DLMS.Objects.GXDLMSActionSchedule,
Gurux.DLMS.Objects.GXDLMSAutoConnect,
Gurux.DLMS.Objects.GXDLMSPushSetup,
Gurux.DLMS.Objects.GXDLMSSpecialDaysTable,
Gurux.DLMS.Objects.GXDLMSScriptTable,
Gurux.DLMS.Objects.GXDLMSScript,
Gurux.DLMS.GXDLMSScriptAction,
Gurux.DLMS.GXDLMSScriptActionType,
Gurux.DLMS.GXDLMSSpecialDay,
Gurux.DLMS.GXDLMSSeasonProfile,
Gurux.DLMS.GXDLMSWeekProfile,
Gurux.DLMS.GXDLMSDayProfile,
Gurux.DLMS.GXDLMSDayProfileAction,
Gurux.DLMS.Enums.DateTimeExtraInfo,
Gurux.DLMS.SecuritySuite;

// Compare only the COSEM fields present in the schedule.
function ScheduleCompare(S: TGXDateTime; Stamp: TDateTime; DateOnly, TimeOnly: Boolean): Integer;
var
  Day: Integer;
begin
  Result := 0;
  if not TimeOnly then
  begin
    if not S.Skip.Contains(dkYear) then Result := Integer(YearOf(S.Time)) - YearOf(Stamp);
    if (Result = 0) and not S.Skip.Contains(dkMonth) then Result := Integer(MonthOf(S.Time)) - MonthOf(Stamp);
    if (Result = 0) and not S.Skip.Contains(dkDay) then
    begin
      Day := DayOf(S.Time);
      case S.Extra of
        TDateTimeExtraInfo.LastDay: Day := DaysInMonth(Stamp);
        TDateTimeExtraInfo.LastDay2: Day := DaysInMonth(Stamp) - 1;
      end;
      Result := Day - DayOf(Stamp);
    end;
  end;
  if DateOnly then Exit;
  if (Result = 0) and not S.Skip.Contains(dkHour) then Result := Integer(HourOf(S.Time)) - HourOf(Stamp);
  if (Result = 0) and not S.Skip.Contains(dkMinute) then Result := Integer(MinuteOf(S.Time)) - MinuteOf(Stamp);
  if (Result = 0) and not S.Skip.Contains(dkSecond) then Result := Integer(SecondOf(S.Time)) - SecondOf(Stamp);
end;

// Jump over mismatching fields. A skipped year can require a leap-year search.
function NextOccurrence(S: TGXDateTime; Epoch: Int64; TimeOnly: Boolean): Int64;
var
  T: TDateTime;
  Candidate, Limit: Int64;
begin
  Result := High(Int64);
  Candidate := Epoch + 1;
  Limit := DateTimeToUnix(EncodeDate(9999, 12, 31), True) + 86399;
  // A recurring February 29 can be eight years away across a century.
  if TimeOnly or S.Skip.Contains(dkYear) then
    Limit := Min(Limit, Epoch + Int64(8 * 366 * 86400));
  while Candidate <= Limit do
  begin
    T := UnixToDateTime(Candidate, True);
    if not TimeOnly and not S.Skip.Contains(dkYear) and (YearOf(T) > YearOf(S.Time)) then Exit;
    if ScheduleCompare(S, T, True, TimeOnly) <> 0 then
      Candidate := (Candidate div 86400 + 1) * 86400
    else if not S.Skip.Contains(dkHour) and (HourOf(T) <> HourOf(S.Time)) then
      Candidate := (Candidate div 3600 + 1) * 3600
    else if not S.Skip.Contains(dkMinute) and (MinuteOf(T) <> MinuteOf(S.Time)) then
      Candidate := (Candidate div 60 + 1) * 60
    else if not S.Skip.Contains(dkSecond) and (SecondOf(T) <> SecondOf(S.Time)) then
      Inc(Candidate, (60 + Integer(SecondOf(S.Time)) - SecondOf(T)) mod 60)
    else
    begin
      Result := Candidate;
      Exit;
    end;
  end;
end;

function TGXDLMSServer.Run(const NowUtc: TDateTime; out Delay: TTimeSpan): Boolean;
var
  Stamp: TDateTime;
  Epoch, Deadline: Int64;
  Obj: TGXDLMSObject;
  Profile: TGXDLMSProfileGeneric;
  Schedule: TGXDLMSActionSchedule;
  Start: TGXDateTime;
  Window: TPair<TGXDateTime, TGXDateTime>;
  Period, Timeout: Integer;
  Remaining: Int64;

  procedure Consider(Value: Int64);
  begin
    if (Value > Epoch) and (Value < Deadline) then Deadline := Value;
  end;

  function FirstExecution(Target: TGXDLMSObject): Boolean;
  var Last: Int64;
  begin
    Result := not FExecuted.TryGetValue(Target, Last) or (Last < Epoch);
    if Result then FExecuted.AddOrSetValue(Target, Epoch);
  end;

  procedure Capture(P: TGXDLMSProfileGeneric);
  var
    Row: TGXValueArray;
    I: Integer;
    Args: TArray<TValueEventArgs>;
    Column: TGXDLMSCaptureObject;
  begin
    SetLength(Row, P.CaptureObjects.Count);
    SetLength(Args, 1);
    for I := 0 to High(Row) do
    begin
      Column := P.CaptureObjects[I];
      if Column.Target = nil then Exit;
      Args[0] := TValueEventArgs.Create(FSettings, Column.Target, Column.AttributeIndex, 0, TValue.Empty);
      try
        PreRead(Args);
        if not Args[0].Handled and (Ord(Args[0].Error) = 0) then
          Args[0].Value := Column.Target.GetValue(Args[0]);
        PostRead(Args);
        if Ord(Args[0].Error) <> 0 then Exit;
        Row[I] := Args[0].Value;
        if Column.DataIndex > 0 then
        begin
          if not Row[I].IsArray or (Row[I].GetArrayLength < Column.DataIndex) then Exit;
          Row[I] := Row[I].GetArrayElement(Column.DataIndex - 1);
        end;
      finally
        Args[0].Free;
      end;
    end;
    P.AddRow(TGXCosemValue.Typed(TDataType.dtStructure, TValue.From<TGXValueArray>(Row)));
  end;

  function CopyTime(Source: TGXDateTime): TGXDateTime;
  begin
    Result := nil;
    if Source = nil then Exit;
    Result := TGXDateTime.Create(Source.Time);
    Result.Skip := Source.Skip;
    Result.Extra := Source.Extra;
    Result.Status := Source.Status;
    Result.TimeZone := Source.TimeZone;
  end;

  // Active and passive tables own independent entries after activation.
  procedure ActivatePassive(C: TGXDLMSActivityCalendar);
  var
    Season: TGXDLMSSeasonProfile;
    Week: TGXDLMSWeekProfile;
    Day, NewDay: TGXDLMSDayProfile;
    Entry, NewEntry: TGXDLMSDayProfileAction;
  begin
    C.CalendarNameActive := C.CalendarNamePassive;
    C.SeasonProfileActive.Clear;
    C.WeekProfileTableActive.Clear;
    C.DayProfileTableActive.Clear;
    for Season in C.SeasonProfilePassive do
      C.SeasonProfileActive.Add(TGXDLMSSeasonProfile.Create(Season.Name,
        CopyTime(Season.Start), Season.WeekName));
    for Week in C.WeekProfileTablePassive do
      C.WeekProfileTableActive.Add(TGXDLMSWeekProfile.Create(Week.Name,
        Week.Monday, Week.Tuesday, Week.Wednesday, Week.Thursday,
        Week.Friday, Week.Saturday, Week.Sunday));
    for Day in C.DayProfileTablePassive do
    begin
      NewDay := TGXDLMSDayProfile.Create;
      C.DayProfileTableActive.Add(NewDay);
      NewDay.DayId := Day.DayId;
      for Entry in Day.DaySchedules do
      begin
        NewEntry := TGXDLMSDayProfileAction.Create;
        NewDay.DaySchedules.Add(NewEntry);
        NewEntry.StartTime := CopyTime(Entry.StartTime);
        NewEntry.ScriptLogicalName := Entry.ScriptLogicalName;
        NewEntry.ScriptSelector := Entry.ScriptSelector;
      end;
    end;
  end;

  function PushAllowed(Push: TGXDLMSPushSetup): Boolean;
  var W: TPair<TGXDateTime, TGXDateTime>;
  begin
    Result := True;
    for W in Push.CommunicationWindow do
      if Assigned(W.Key) and Assigned(W.Value) and
        (ScheduleCompare(W.Key, Stamp, False, False) <= 0) and
        (ScheduleCompare(W.Value, Stamp, False, False) > 0) then Exit;
    Result := Push.CommunicationWindow.Count = 0;
  end;

  function Dispatch(Target: TGXDLMSObject; Index: Integer; IsAction: Boolean; const Parameter: TValue): Boolean;
  var
    Args: TArray<TValueEventArgs>;
    E: TValueEventArgs;
  begin
    Result := False;
    if Target = nil then Exit;
    Result := True;
    if (Target is TGXDLMSPushSetup) and not PushAllowed(TGXDLMSPushSetup(Target)) then Exit;
    SetLength(Args, 1);
    E := TValueEventArgs.Create(FSettings, Target, Index, 0, TValue.Empty);
    Args[0] := E;
    try
      E.Action := IsAction;
      if IsAction then
      begin
        E.Parameters := Parameter;
        PreAction(Args);
        if E.Handled or (Ord(E.Error) <> 0) then Exit(Ord(E.Error) = 0);
        if (Target is TGXDLMSProfileGeneric) and (Index = 2) then
          Capture(TGXDLMSProfileGeneric(Target))
        else if (Target is TGXDLMSActivityCalendar) and (Index = 1) then
          ActivatePassive(TGXDLMSActivityCalendar(Target))
        else
          Target.Invoke(E);
        PostAction(Args);
      end
      else
      begin
        E.Value := Parameter;
        PreWrite(Args);
        if E.Handled or (Ord(E.Error) <> 0) then Exit(Ord(E.Error) = 0);
        Target.SetValue(E);
        PostWrite(Args);
      end;
      Result := Ord(E.Error) = 0;
    finally
      E.Free;
    end;
  end;

  procedure RunScript(const Name: string; Selector: Word);
  var
    Table: TGXDLMSObject;
    Script: TGXDLMSScript;
    A: TGXDLMSScriptAction;
  begin
    Table := Items.FindByLN(TObjectType.otScriptTable, Name);
    if Table is TGXDLMSScriptTable then
      for Script in TGXDLMSScriptTable(Table).Scripts do
        if Script.ID = Selector then
          for A in Script.Actions do
            if not Dispatch(Items.FindByLN(A.ObjectType, A.LogicalName), A.Index,
              A.&Type = TGXDLMSScriptActionType.Execute, A.Parameter) then Break;
  end;

  function ActiveDay(C: TGXDLMSActivityCalendar): Integer;
  var
    Item: TGXDLMSObject;
    Special: TGXDLMSSpecialDay;
    Season, Active: TGXDLMSSeasonProfile;
    Week: TGXDLMSWeekProfile;
  begin
    Result := -1;
    for Item in Items do
      if Item is TGXDLMSSpecialDaysTable then
        for Special in TGXDLMSSpecialDaysTable(Item).Entries do
          if Assigned(Special.Date) and (ScheduleCompare(Special.Date, Stamp, True, False) = 0) then
          begin
            Result := Special.DayId;
            Exit;
          end;
    if C.SeasonProfileActive.Count = 0 then Exit;
    Active := C.SeasonProfileActive.Last;
    for Season in C.SeasonProfileActive do
      if Assigned(Season.Start) and (ScheduleCompare(Season.Start, Stamp, True, False) <= 0) then
        Active := Season;
    for Week in C.WeekProfileTableActive do
      if Week.Name = Active.WeekName then
      begin
        case DayOfTheWeek(Stamp) of
          1: Result := Week.Monday;
          2: Result := Week.Tuesday;
          3: Result := Week.Wednesday;
          4: Result := Week.Thursday;
          5: Result := Week.Friday;
          6: Result := Week.Saturday;
          7: Result := Week.Sunday;
        end;
        Exit;
      end;
  end;

  procedure RunCalendar(C: TGXDLMSActivityCalendar);
  var
    Id: Integer;
    Day: TGXDLMSDayProfile;
    A: TGXDLMSDayProfileAction;
  begin
    if Assigned(C.Time) and (C.Time.Time <> TGXDateTime.MinDateTime) and
      not (C.Time.Skip.Contains(dkYear) and C.Time.Skip.Contains(dkMonth) and
        C.Time.Skip.Contains(dkDay) and C.Time.Skip.Contains(dkHour) and
        C.Time.Skip.Contains(dkMinute) and C.Time.Skip.Contains(dkSecond)) then
    begin
      Consider(NextOccurrence(C.Time, Epoch, False));
      if ScheduleCompare(C.Time, Stamp, False, False) = 0 then
        Dispatch(C, 1, True, TValue.Empty);
    end;
    Id := ActiveDay(C);
    for Day in C.DayProfileTableActive do
      for A in Day.DaySchedules do
        if Assigned(A.StartTime) then
        begin
          Consider(NextOccurrence(A.StartTime, Epoch, True));
          if (Day.DayId = Id) and (ScheduleCompare(A.StartTime, Stamp, False, True) = 0) then
            RunScript(A.ScriptLogicalName, A.ScriptSelector);
        end;
  end;

begin
  Deadline := High(Int64);
  Epoch := DateTimeToUnix(NowUtc, True);
  Stamp := UnixToDateTime(Epoch, True);
  for Obj in Items do
    if Obj is TGXDLMSProfileGeneric then
    begin
      Profile := TGXDLMSProfileGeneric(Obj);
      Period := Profile.CapturePeriod;
      if Period > 0 then
      begin
        Consider(Epoch + Period - (Epoch mod Period));
        if Epoch mod Period = 0 then Dispatch(Profile, 2, True, TValue.Empty);
      end;
    end;
  for Obj in Items do
    if Obj is TGXDLMSActionSchedule then
    begin
      Schedule := TGXDLMSActionSchedule(Obj);
      for Start in Schedule.ExecutionTime do
        if Assigned(Start) then
        begin
          Consider(NextOccurrence(Start, Epoch, False));
          if (ScheduleCompare(Start, Stamp, False, False) = 0) and FirstExecution(Obj) then
            RunScript(Schedule.ExecutedScriptLogicalName, Schedule.ExecutedScriptSelector);
        end;
    end;
  for Obj in Items do
    if Obj is TGXDLMSActivityCalendar then RunCalendar(TGXDLMSActivityCalendar(Obj));
  for Obj in Items do
    if Obj is TGXDLMSAutoConnect then
      for Window in TGXDLMSAutoConnect(Obj).CallingWindow do
        if Assigned(Window.Key) and Assigned(Window.Value) then
        begin
          Consider(NextOccurrence(Window.Key, Epoch, False));
          if (ScheduleCompare(Window.Key, Stamp, False, False) <= 0) and
            (ScheduleCompare(Window.Value, Stamp, False, False) >= 0) and FirstExecution(Obj) then
            Dispatch(Obj, 1, True, TValue.Empty);
        end;
  if ((Ord(FSettings.Connected) and Ord(TConnectionState.csDlms)) <> 0) and (FDataReceived <> 0) then
  begin
    Timeout := 0;
    if TGXDLMS.UseHdlc(FSettings.InterfaceType) and Assigned(Hdlc) then
      Timeout := Hdlc.InactivityTimeout
    else if (FSettings.InterfaceType = TInterfaceType.WRAPPER) and Assigned(Wrapper) then
      Timeout := Wrapper.InactivityTimeout;
    if Timeout > 0 then
    begin
      Remaining := DateTimeToUnix(FDataReceived, False) + Timeout - Epoch;
      if Remaining > 0 then Consider(Epoch + Remaining)
      else
      begin
        Disconnected(nil);
        Reset(False);
      end;
    end;
  end;
  Result := Deadline <> High(Int64);
  if Result then
    Delay := TTimeSpan.FromMilliseconds((Deadline - Epoch) * 1000 - MilliSecondOf(NowUtc))
  else
    Delay := TTimeSpan.Zero;
end;


function TGXDLMSServer.HandleService(cmd: TCommand; data: TGXByteBuffer; reply: TGXByteBuffer; cipheredCommand: TCommand): Boolean;
begin Result := False; end;

destructor TGXDLMSServer.Destroy;
begin
 FExecuted.Free;
 FInfo.Free; FReplyData.Free; FReceivedData.Free; FTransaction.Free; FSettings.Free;
 inherited;
end;

constructor TGXDLMSServer.Create();
begin
  Create(TRUE, TInterfaceType.HDLC);
end;

constructor TGXDLMSServer.Create(ALogicalNameReferencing: BOOLEAN; AType: TInterfaceType);
begin
    FExecuted := TDictionary<TGXDLMSObject, Int64>.Create;
    FSettings := TGXDLMSSettings.Create(True, AType);
    FInfo := TGXReplyData.Create();
    FReplyData := TGXByteBuffer.Create();
    FReceivedData := TGXByteBuffer.Create();
    FSettings.Plc.Reset();
    FSettings.Objects.Parent := Self;
    FSettings.ServerAddress := 1;
    FSettings.ClientAddress := 16;
    FSettings.UseLogicalNameReferencing := ALogicalNameReferencing;
    Reset(false);
    if AType = TInterfaceType.Plc Then
      FSettings.MaxServerPDUSize := 134;
    FSettings.Cipher := TGXCiphering.Create(TEncoding.ASCII.GetBytes('ABCDEFGH'));
end;

function TGXDLMSServer.AddPduToFrame(cmd: TCommand;frame: BYTE; data: TGXByteBuffer): TBytes;
begin
  case FSettings.InterfaceType of
  TInterfaceType.WRAPPER:
    Result := TGXDLMS.GetWrapperFrame(FSettings, cmd, data);
  TInterfaceType.HDLC, TInterfaceType.HdlcWithModeE:
    Result := TGXDLMS.GetHdlcFrame(FSettings, frame, data);
  TInterfaceType.Plc, TInterfaceType.PlcHdlc:
    Result := TGXDLMS.GetMacFrame(FSettings, frame, 0, data);
  TInterfaceType.PDU:
    Result := data.ToArray();
  else
   raise Exception.Create('Unknown interface type.');
  end;
end;

function TGXDLMSServer.HandleGeneralBlockTransfer(data: TGXByteBuffer; sr: TGXServerReply; cipheredCommand: TCommand): Boolean;
var
  bc: byte;
  windowSize, bn, blockNumber, blockNumberAck: UInt16;
  len: Integer;
  igonoreAck: BOOLEAN;
begin
  blockNumber := 0;
  blockNumberAck := 0;
  if Not sr.IsStreaming Then
  begin
      //BlockControl
      bc := data.GetUInt8();
      //Block number.
      blockNumber := data.GetUInt16();
      //Block number acknowledged.
      blockNumberAck := data.GetUInt16();
      len := TGXCommon.GetObjectCount(data);
      if len > data.Available Then
      begin
          FReplyData.SetArray(TGXDLMSServer.GenerateConfirmedServiceError(TConfirmedServiceError.InitiateError,
          TServiceError.Service, BYTE(TService.Unsupported)));
      end;
  end;
  if FTransaction <> Nil Then
  begin
    if (FTransaction.command = TCommand.GetRequest) or (FTransaction.command = TCommand.MethodResponse) Then
    begin
      // Get request for next data block
      if sr.Count = 0 Then
      begin
          FSettings.BlockNumberAck := FSettings.BlockNumberAck + 1;
          sr.Count := (bc and $3F);
      end;
      TGXDLMSLNCommandHandler.GetRequestNextDataBlock(FSettings, Self, 0, data, FReplyData, Nil, true, cipheredCommand);
      if sr.Count <> 0 Then
      begin
          sr.Count := sr.Count - 1;
      end;
      if FTransaction = Nil Then
      begin
          sr.Count := 0;
      end;
      //Save server GBT window size to settings because sr is lost.
      if FSettings.IsServer Then
        FSettings.Count := sr.Count;

    end
    else
    begin
      FTransaction.data.SetArray(data);
      //Send ACK.
      igonoreAck := ((bc and $40) <> 0) and ((blockNumberAck * WindowSize) + 1 > blockNumber);
      windowSize := FSettings.GBTWindowSize;
      bn := FSettings.BlockIndex;
      if (bc and $80) <> 0 Then
      begin
        HandleCommand(FTransaction.command, FTransaction.data, sr, cipheredCommand);
        FreeAndNil(FTransaction);
        igonoreAck := false;
        windowSize := 1;
      end;
      if igonoreAck Then
      begin
          Result := False;
          Exit;
      end;
      FReplyData.SetUInt8(BYTE(TCommand.GeneralBlockTransfer));
      FReplyData.SetUInt8($80 + windowSize);
      FSettings.BlockIndex := FSettings.BlockIndex + 1;
      FReplyData.SetUInt16(bn);
      FReplyData.SetUInt16(blockNumber);
      FReplyData.SetUInt8(0);
    end;
  end
  else
  begin
    FTransaction := TGXDLMSLongTransaction.Create(Nil, TCommand(data.GetUInt8()), data);
    FReplyData.SetUInt8(BYTE(TCommand.GeneralBlockTransfer));
    FReplyData.SetUInt8($80 + FSettings.GBTWindowSize);
    FReplyData.SetUInt16(blockNumber);
    FReplyData.SetUInt16(1 + blockNumberAck);
    FReplyData.SetUInt8(0);
  end;
  Result := True;
end;

function TGXDLMSServer.ReportExceptionResponse(ex: TGXDLMSExceptionResponse): TBytes;
var
  bb: TGXByteBuffer;
  ln: TGXDLMSLNParameters;
  sn: TGXDLMSSNParameters;
begin
    bb := TGXByteBuffer.Create();
    bb.SetUInt8(BYTE(TExceptionStateError.ServiceNotAllowed));
    bb.SetUInt8(BYTE(ex.FExceptionServiceError));
    if (ex.FExceptionServiceError = TExceptionServiceError.InvocationCounterError) Then
    begin
      FReplyData.SetUInt32(UInt32(FSettings.ExpectedInvocationCounter));
    end;
    if FSettings.UseLogicalNameReferencing Then
    begin
        ln := TGXDLMSLNParameters.Create(FSettings, 0, TCommand.ExceptionResponse, 1, bb, Nil, $FF, FInfo.CipheredCommand);
        try
          TGXDLMS.GetLNPdu(ln, FReplyData);
        finally
          FreeAndNil(ln);
        end;
    end
    else
    begin
        sn := TGXDLMSSNParameters.Create(FSettings, TCommand.ExceptionResponse, 1, 0, Nil, bb);
        try
        TGXDLMS.GetSNPdu(sn, FReplyData);
        finally
          FreeAndNil(sn);
        end;
    end;
    Result := AddPduToFrame(TCommand.ExceptionResponse, 0, FReplyData);
end;

function TGXDLMSServer.ReportError(cmd: TCommand; error: TErrorCode):TBytes;
begin
 FReplyData.Clear;
 if FSettings.InterfaceType=TInterfaceType.HDLC then FReplyData.SetArray(GXCommon.LLCReplyBytes);
 FReplyData.SetArray(TBytes.Create($D8,1,1));
 Result:=AddPduToFrame(TCommand.ExceptionResponse,0,FReplyData);
end;

function TGXDLMSServer.GetItems: TGXDLMSObjectCollection;
begin
  Result := FSettings.Objects;
end;

procedure TGXDLMSServer.Reset(AConnected: Boolean);
var Counter: UInt32;
begin
  FSignedBlocks := nil;
  FSettings.ProtocolVersion := '';
  // Reset Ephemeral keys.
  FSettings.EphemeralBlockCipherKey := Nil;
  FSettings.EphemeralBroadcastBlockCipherKey := Nil;
  FSettings.EphemeralAuthenticationKey := Nil;
  FSettings.EphemeralKek := Nil;
  FreeAndNil(FTransaction);
  FSettings.BlockIndex := 1;
  FSettings.Count := 0;
  FSettings.Index := 0;
  FSettings.Connected := TConnectionState.csNone;
  FReplyData.Clear();
  FReceivedData.Clear();
  FSettings.Password := Nil;
  if Not AConnected Then
  begin
    FInfo.Clear();
    FSettings.ServerAddress := 0;
    FSettings.ClientAddress := 0;
  end;
  FSettings.Authentication := TAuthentication.atNone;
  if FSettings.Cipher <> Nil Then
  begin
    if Not AConnected Then
      begin
        Counter:=FSettings.Cipher.InvocationCounter;
        FSettings.Cipher.Reset(); FSettings.Cipher.InvocationCounter:=Counter;
      end
    else
      FSettings.Cipher.Security := TSecurity.None;
  end;
  FDataReceived := 0;
end;

// Handles client request.
procedure TGXDLMSServer.HandleRequest(sr: TGXServerReply);
var
  item: TGXDLMSObject;
  first: BOOLEAN;
  elapsed: Integer;
begin
  sr.Reply := Nil;
  if Not sr.IsStreaming and ((sr.Data = Nil) or (Length(sr.Data) = 0)) Then
    Exit;

  if Not FInitialized Then
    raise Exception.Create('Server not Initialized.');

  try
    if not sr.IsStreaming Then
    begin
      FReceivedData.SetArray(sr.Data);
      first := (FSettings.ServerAddress = 0) and (FSettings.ClientAddress = 0);
      try
        TGXDLMS.GetData(FSettings, FReceivedData, FInfo, Nil);
      except
      on E: TGXDLMSExceptionResponse do
      begin
        FDataReceived := Now;
        FReceivedData.Size := 0;
        sr.Reply := ReportExceptionResponse(E);
        FInfo.Clear();
        Exit;
      end;
      on E: ESecurityError do begin FReceivedData.Clear; FInfo.Clear; sr.Reply:=nil; Exit; end;
      on E: Exception do
      begin
        FDataReceived := Now;
        FReceivedData.Size := 0;
        sr.Reply := ReportError(FInfo.Command, TErrorCode.ecHardwareFault);
        FInfo.Clear();
        Exit;
      end;
      end;
      //If all data is not received yet.
      if not FInfo.Complete Then
        Exit;

      FReceivedData.Clear();
      sr.Command := FInfo.Command;
      if (FInfo.Command = TCommand.DisconnectRequest) and (FSettings.Connected = TConnectionState.csNone) Then
      begin
        // Check is data send to this server.
        if IsTarget(FSettings.ServerAddress, FSettings.ClientAddress) Then
            sr.Reply := TGXDLMS.GetHdlcFrame(FSettings, BYTE(TCommand.DisconnectMode), FReplyData);
        FInfo.Clear();
        Exit;
      end;
      //If data is send using GW.
      if (FInfo.Gateway <> Nil) Then
      begin
        sr.Gateway := FInfo.Gateway;
        sr.Data := FInfo.Data.ToArray();
        FInfo.Command := TCommand.None;
        FInfo.Data.Clear();
        Exit;
      end;
      if ((first or (FInfo.Command = TCommand.Snrm) or
          ((FSettings.InterfaceType = TInterfaceType.WRAPPER) and (FInfo.Command = TCommand.Aarq))) and
          (FSettings.InterfaceType <> TInterfaceType.PDU)) Then
      begin
        // Check is data send to this server.
        if Not IsTarget(FSettings.ServerAddress, FSettings.ClientAddress) Then
        begin
          FInfo.Clear();
          FSettings.ClientAddress := 0;
          FSettings.ServerAddress := 0;
          Exit;
        end;
      end;

      //If client want next frame.
      if (Integer(FInfo.MoreData) and Integer(TRequestTypes.rtFrame)) = Integer(TRequestTypes.rtFrame) Then
      begin
        FDataReceived := Now;
        sr.Reply := TGXDLMS.GetHdlcFrame(FSettings, FSettings.ReceiverReady(), FReplyData);
        Exit;
      end;
      if FInfo.Complete and (FInfo.Command = TCommand.DataNotificationConfirm)
        and (FInfo.MoreData = TRequestTypes.rtNone) then
      begin
        for item in Items do
          if (item is TGXDLMSPushSetup) and TGXDLMSPushSetup(item).HandlePushConfirmation(FInfo) then Break;
        FInfo.Clear;
        Exit;
      end;
      //Update command if transaction and next frame is asked.
      if (FInfo.Command = TCommand.None) Then
      begin
        if FTransaction <> Nil Then
          FInfo.Command := FTransaction.Command
        else if (FReplyData.Size = 0) Then
        begin
          sr.Reply := TGXDLMS.GetHdlcFrame(FSettings, FSettings.KeepAlive(), FReplyData);
          Exit;
        end;
      end;
      //Check inactivity time out.
      if (Hdlc <> Nil) and (Hdlc.InactivityTimeout <> 0) Then
      begin
        if FInfo.Command <> TCommand.Snrm Then
        begin
            elapsed := MilliSecondsBetween(Now, FDataReceived);
            //If inactivity time out is elapsed.
            if elapsed >= Integer(Hdlc.InactivityTimeout) * 1000 Then
            begin
              Reset(false);
              Exit;
            end;
        end;
      end
      else if (Wrapper <> Nil) and (Wrapper.InactivityTimeout <> 0) Then
      begin
        if (FInfo.Command <> TCommand.Aarq) Then
        begin
          elapsed := MilliSecondsBetween(Now, FDataReceived);
          //If inactivity time out is elapsed.
          if elapsed >= Wrapper.InactivityTimeout Then
          begin
            Reset(False);
            Exit;
          end;
        end;
      end
      else
      begin
        if sr.Command <> TCommand.None Then
            FInfo.Command := sr.Command
        else
          //If GBT is streaming.
          FInfo.Command := TCommand.GeneralBlockTransfer;
      end;
    try
      sr.Reply := HandleCommand(FInfo.Command, FInfo.Data, sr, FInfo.CipheredCommand);
      FInfo.Clear();
    except on E: Exception do
      begin
        FReceivedData.Size := 0;
        if (FSettings.InterfaceType = TInterfaceType.HDLC) or (FSettings.InterfaceType = TInterfaceType.HdlcWithModeE) Then
          sr.Reply := TGXDLMS.GetHdlcFrame(FSettings, BYTE(TCommand.UnacceptableFrame), FReplyData);
        FInfo.Clear();
        FDataReceived := Now;
      end;
    on E: TGXDLMSConfirmedServiceError do
    begin
      FReplyData.Clear();
      FReplyData.SetArray(GenerateConfirmedServiceError(e.ConfirmedServiceError, e.ServiceError, e.ServiceErrorValue));
      FInfo.Clear();
      sr.Reply := AddPduToFrame(FInfo.Command, 0, FReplyData);
      end;
    end;
    end;
  except on E: Exception do
  if (FInfo.Command <> TCommand.None) Then
  begin
    sr.Reply := ReportError(FInfo.Command, TErrorCode.ecHardwareFault);
    FInfo.Clear();
  end
  else
  begin
      Reset(false);
      if FSettings.Connected = TConnectionState.csDlms Then
      begin
        FSettings.Connected := TConnectionState(Integer(FSettings.Connected) and not Integer(TConnectionState.csDlms));
        Disconnected(sr.ConnectionInfo);
      end;
  end;
      end;
  end;

class function TGXDLMSServer.GenerateConfirmedServiceError(service: TConfirmedServiceError ; error: TServiceError; code: BYTE): TBytes;
begin
  Result := TBytes.Create(BYTE(TCommand.ConfirmedServiceError), BYTE(service), BYTE(error), code);
end;

procedure TGXDLMSServer.NextSignedBlock(Ack: TGXByteBuffer);
var Received, Count: Integer; Last: Boolean;
begin
  Received := 0;
  if Ack <> nil then
  begin
    Ack.GetUInt8;
    Received := Ack.GetUInt16;
    if (Ack.GetUInt16 <> FSignedNumber) or (TGXCommon.GetObjectCount(Ack) <> 0) or (Ack.Available <> 0) then
      raise EArgumentException.Create('Invalid signed GBT acknowledgement');
  end;
  Count := Integer(FSettings.MaxPduSize) - 9;
  if (Count < 1) or (FSignedNumber >= $FFFF) then
    raise EArgumentException.Create('Invalid signed GBT size');
  Last := Count >= Length(FSignedBlocks) - FSignedOffset;
  if Last then Count := Length(FSignedBlocks) - FSignedOffset;
  Inc(FSignedNumber);
  FReplyData.Clear;
  FReplyData.SetUInt8(Ord(TCommand.GeneralBlockTransfer));
  if Last then FReplyData.SetUInt8($81) else FReplyData.SetUInt8(1);
  FReplyData.SetUInt16(FSignedNumber);
  FReplyData.SetUInt16(Received);
  TGXCommon.SetObjectCount(Count, FReplyData);
  FReplyData.SetArray(FSignedBlocks, FSignedOffset, Count);
  Inc(FSignedOffset, Count);
  if Last then FSignedBlocks := nil;
  if TGXDLMS.UseHdlc(FSettings.InterfaceType) then TGXDLMS.AddLLCBytes(FSettings, FReplyData);
end;

function TGXDLMSServer.HandleCommand(cmd: TCommand; data: TGXByteBuffer; sr: TGXServerReply; cipheredCommand: TCommand): TBytes;
var
  frame: BYTE;
  offset: Integer;
begin
    if not (cmd in [TCommand.None, TCommand.GeneralBlockTransfer]) then FSignedBlocks := nil;
    frame := 0;
    if TGXDLMS.UseHdlc(FSettings.InterfaceType) and (FReplyData.Size <> 0) Then
    begin
      //Get next frame.
      frame := FSettings.NextSend(false);
    end;
    if HandleService(cmd,data,FReplyData,cipheredCommand) then
    begin
      if (cmd = TCommand.AccessRequest) and (FReplyData.Size = 0) then Exit(nil);
      Result := AddPduToFrame(cmd,frame,FReplyData);
      Exit;
    end;
    case cmd of
      TCommand.AccessRequest:
          TGXDLMSLNCommandHandler.HandleAccessRequest(FSettings, Self, data, FReplyData, Nil, cipheredCommand);
      TCommand.SetRequest:
          TGXDLMSLNCommandHandler.HandleSetRequest(FSettings, Self, data, FReplyData, Nil, cipheredCommand);
      TCommand.WriteRequest:
          TGXDLMSSNCommandHandler.HandleWriteRequest(FSettings, Self, data, FReplyData, Nil, cipheredCommand);
      TCommand.GetRequest:
          if data.Size <> 0 Then
              TGXDLMSLNCommandHandler.HandleGetRequest(FSettings, Self, data, FReplyData, Nil, cipheredCommand);
      TCommand.ReadRequest:
          TGXDLMSSNCommandHandler.HandleReadRequest(FSettings, Self, data, FReplyData, Nil, cipheredCommand);
      TCommand.MethodRequest:
          TGXDLMSLNCommandHandler.HandleMethodRequest(FSettings, Self, data, sr.ConnectionInfo, FReplyData, Nil, cipheredCommand);
      TCommand.Snrm:
      begin
          HandleSnrmRequest(data);
          frame := BYTE(TCommand.Ua);
          FSettings.Connected := TConnectionState.csHdlc;
          end;
      TCommand.Aarq:
          HandleAarqRequest(data, sr.ConnectionInfo);
      TCommand.ReleaseRequest:
      begin
          HandleReleaseRequest(data, sr.ConnectionInfo);
          FSettings.Connected := TConnectionState(Integer(FSettings.Connected) and Not Integer(TConnectionState.csDlms));
          Disconnected(sr.ConnectionInfo);
      end;
      TCommand.DisconnectRequest:
      begin
          GenerateDisconnectRequest();
          if FSettings.Connected > TConnectionState.csNone Then
          begin
              if (Integer(FSettings.Connected) and Integer(TConnectionState.csDlms)) <> 0 Then
                  Disconnected(sr.ConnectionInfo);
              FSettings.Connected := TConnectionState.csNone;
          end;
          frame := BYTE(TCommand.Ua);
      end;
      TCommand.GeneralBlockTransfer:
          if Length(FSignedBlocks) <> 0 then NextSignedBlock(data)
          else if Not HandleGeneralBlockTransfer(data, sr, FInfo.CipheredCommand) Then
          begin
            Result := Nil;
            Exit;
          end;
      TCommand.DiscoverRequest:
      begin
          FSettings.Plc.ParseDiscoverRequest(data);
          Result := FSettings.Plc.DiscoverReport(FSettings.Plc.SystemTitle, (FSettings.Plc.MacSourceAddress = $FFE) and (FSettings.Plc.MacDestinationAddress = $FFF));
          Exit;
      end;
      TCommand.RegisterRequest:
      begin
        FSettings.Plc.ParseRegisterRequest(data);
        Result := FSettings.Plc.DiscoverReport(FSettings.Plc.SystemTitle, false);
        Exit;
      end;
      TCommand.GeneralSigning:
          Exit;
      TCommand.PingRequest:
          Exit;
      TCommand.None:
          // Send the remaining HDLC information field after an RR acknowledgement.
          begin end;
      else
            raise Exception.Create('Invalid command.');
    end;
    if (cmd = TCommand.AccessRequest) and (FReplyData.Size = 0) then Exit(nil);
    if (cmd in [TCommand.GetRequest, TCommand.SetRequest, TCommand.MethodRequest, TCommand.AccessRequest])
      and ((Ord(FSettings.NegotiatedConformance) and Ord(TConformance.cfGeneralBlockTransfer)) <> 0) then
    begin
      if TGXDLMS.UseHdlc(FSettings.InterfaceType) then offset := 3 else offset := 0;
      if (FReplyData.Size > offset + FSettings.MaxPduSize) and
         (FReplyData.GetUInt8(offset) = Ord(TCommand.GeneralSigning)) then
      begin
        FSignedBlocks := FReplyData.SubArray(offset, FReplyData.Size - offset);
        FSignedOffset := 0;
        FSignedNumber := 0;
        NextSignedBlock(nil);
      end;
    end;
    Result := AddPduToFrame(cmd, frame, FReplyData);
    if (cmd = TCommand.DisconnectRequest) or
        ((FSettings.InterfaceType = TInterfaceType.WRAPPER) and (cmd = TCommand.ReleaseRequest)) Then
    begin
        Reset(False);
    end;
  end;

  procedure TGXDLMSServer.HandleAarqRequest(data: TGXByteBuffer; connectionInfo: TGXDLMSConnectionEventArgs);
  var
    error: TGXByteBuffer;
    result: TAssociationResult;
    name: Byte;
    ret: TValue;
    ln: TGXDLMSAssociationLogicalName;
  begin
    error := Nil;
    result := TAssociationResult.Accepted;
    FSettings.CtoSChallenge := Nil;
    if FSettings.Cipher <> Nil Then
    begin
      FSettings.Cipher.DedicatedKey := Nil;
    end;
    if Not FSettings.UseCustomChallenge Then
    begin
        fSettings.StoCChallenge := Nil;
    end;
    // Reset settings for wrapper and raw PDU.
    if (FSettings.InterfaceType = TInterfaceType.WRAPPER) or
        (FSettings.InterfaceType = TInterfaceType.PDU) Then
    begin
        Reset(true);
    end;
    name := 0;
    try
    begin
        ret := TGXAPDU.ParsePDU(FSettings, FSettings.Cipher, data, Nil);
        if (ret.IsType<TExceptionServiceError>()) Then
        begin
            if TGXDLMS.UseHdlc(FSettings.InterfaceType) Then
            begin
                FReplyData.SetArray(GXCommon.LLCReplyBytes);
            end;
            FReplyData.SetUInt8(BYTE(TCommand.ExceptionResponse));
            FReplyData.SetUInt8(BYTE(TExceptionStateError.ServiceNotAllowed));
            FReplyData.SetUInt8(BYTE(ret.AsType<TExceptionServiceError>()));
            if ret.AsType<TExceptionServiceError>() = TExceptionServiceError.InvocationCounterError Then
            begin
              FReplyData.SetUInt32(FSettings.ExpectedInvocationCounter);
            end;
            Exit;
        end;
        if Not (ret.IsType<TAcseServiceProvider>()) Then
        begin
            if (ret.IsType<TApplicationContextName>()) Then
            begin
                name := ret.AsType<Integer>();
                result := TAssociationResult.PermanentRejected;
                ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.ApplicationContextNameNotSupported);
            end
            else if FSettings.NegotiatedConformance = TConformance.cfNone Then
            begin
                result := TAssociationResult.PermanentRejected;
                ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.NoReasonGiven);
                error := TGXByteBuffer.Create();
                error.SetUInt8($E);
                error.SetUInt8(BYTE(TConfirmedServiceError.InitiateError));
                error.SetUInt8(BYTE(TServiceError.Initiate));
                error.SetUInt8(BYTE(TInitiate.IncompatibleConformance));
            end
            //If PDU is too low.
            else if FSettings.MaxPduSize < 64 Then
            begin
                result := TAssociationResult.PermanentRejected;
                ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.NoReasonGiven);
                error := TGXByteBuffer.Create();
                error.SetUInt8($E);
                error.SetUInt8(BYTE(TConfirmedServiceError.InitiateError));
                error.SetUInt8(BYTE(TServiceError.Initiate));
                error.SetUInt8(BYTE(TInitiate.PduSizeTooShort));
            end
            else if FSettings.DLMSVersion < 6 Then
            begin
              FSettings.DLMSVersion := 6;
              result := TAssociationResult.PermanentRejected;
              ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.NoReasonGiven);
              error := TGXByteBuffer.Create();
              error.SetUInt8($E);
              error.SetUInt8(BYTE(TConfirmedServiceError.InitiateError));
              error.SetUInt8(BYTE(TServiceError.Initiate));
              error.SetUInt8(BYTE(TInitiate.DlmsVersionTooLow));
            end
            else if ret.AsType<TSourceDiagnostic>() <> TSourceDiagnostic.None Then
            begin
              result := TAssociationResult.PermanentRejected;
              ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.ApplicationContextNameNotSupported);
              InvalidConnection(connectionInfo);
            end
            else
            begin
              ret := TValue.From<TSourceDiagnostic>(ValidateAuthentication(FSettings.Authentication, FSettings.Password));
              if ret.AsType<TSourceDiagnostic>() <> TSourceDiagnostic.None Then
              begin
                  result := TAssociationResult.PermanentRejected;
                  InvalidConnection(connectionInfo);
              end
              else if FSettings.Authentication > TAuthentication.atLow Then
              begin
                  FSettings.IsAuthenticationRequired := True;
                  // If High authentication is used.
                  result := TAssociationResult.Accepted;
                  ret := TValue.From<TSourceDiagnostic>(TSourceDiagnostic.AuthenticationRequired);
                  if FSettings.UseLogicalNameReferencing Then
                  begin
                      ln := TGXDLMSAssociationLogicalName(GetAssignedAssociation());
                      if ln = Nil Then
                      begin
                          ln := TGXDLMSAssociationLogicalName(Items.FindByLN(TObjectType.otAssociationLogicalName, '0.0.40.0.0.255'));
                          if ln = Nil Then
                          begin
                              ln := TGXDLMSAssociationLogicalName(FindObject(TObjectType.otAssociationLogicalName, 0, '0.0.40.0.0.255'));
                          end;
                      end;
                      if ln <> Nil Then
                      begin
                         ln.AssociationStatus := TAssociationStatus.AssociationPending;
                      end;
                  end;
              end
              else
              begin
                  if FSettings.UseLogicalNameReferencing Then
                  begin
                      ln := TGXDLMSAssociationLogicalName(GetAssignedAssociation());
                      if ln = Nil Then
                      begin
                          ln := TGXDLMSAssociationLogicalName(Items.FindByLN(TObjectType.otAssociationLogicalName, '0.0.40.0.0.255'));
                          if ln = Nil Then
                          begin
                              ln := TGXDLMSAssociationLogicalName(FindObject(TObjectType.otAssociationLogicalName, 0, '0.0.40.0.0.255'));
                          end;
                      end;
                      if ln <> Nil Then
                      begin
                          ln.AssociationStatus := TAssociationStatus.Associated;
                      end;
                  end;
                  Connected(connectionInfo);
                  FSettings.Connected := TConnectionState(Integer(FSettings.Connected) or Integer(TConnectionState.csDlms));
              end;
          end;
        end
        else if (result = TAssociationResult.Accepted) and (ret.AsType<Integer>() <> 0) Then
        begin
            result := TAssociationResult.PermanentRejected;
        end;
    end;
    except
    on e: TGXDLMSException do
    begin
        result := e.Result;
        ret := TValue.FromOrdinal(TypeInfo(TSourceDiagnostic), Ord(e.Diagnostic));
    end;
    end;
    if (FSettings.Authentication > TAuthentication.atLow) and Not FSettings.UseCustomChallenge Then
    begin
        // If High authentication is used.
        FSettings.StoCChallenge := TGXSecure.GenerateChallenge();
    end;
    if TGXDLMS.UseHdlc(FSettings.InterfaceType) Then
    begin
      FReplyData.SetArray(GXCommon.LLCReplyBytes);
    end;
    // Generate AARE packet.
    TGXAPDU.GenerateAARE(FSettings, FReplyData, result, ret, FSettings.Cipher, error, Nil);
  end;

  procedure TGXDLMSServer.HandleReleaseRequest(data: TGXByteBuffer; connectionInfo: TGXDLMSConnectionEventArgs);
  var
    tmp : TBytes;
  begin
    //Return error if connection is not established.
    if Integer(FSettings.Connected) and Integer(TConnectionState.csDlms) = 0 Then
    begin
        FReplyData.SetArray(GenerateConfirmedServiceError(TConfirmedServiceError.InitiateError,
                      TServiceError.Service, BYTE(TService.Unsupported)));
        Exit;
    end;
    if TGXDLMS.UseHdlc(FSettings.InterfaceType) Then
    begin
        FReplyData.SetArray(0, LLCReplyBytes);
    end;
    tmp := TGXAPDU.GetUserInformation(FSettings, FSettings.Cipher);
    if (FSettings.Gateway <> Nil) and (FSettings.Gateway.PhysicalDeviceAddress <> Nil) Then
    begin
      FReplyData.SetUInt8(BYTE(TCommand.GatewayResponse));
      FReplyData.SetUInt8(FSettings.Gateway.NetworkId);
      FReplyData.SetUInt8(Length(FSettings.Gateway.PhysicalDeviceAddress));
      FReplyData.SetArray(FSettings.Gateway.PhysicalDeviceAddress);
    end;
    FReplyData.SetUInt8($63);
    //Len.
    FReplyData.SetUInt8(Length(tmp) + 7);
    FReplyData.SetUInt8($80);
    FReplyData.SetUInt8($01);
    FReplyData.SetUInt8($00);
    FReplyData.SetUInt8($BE);
    FReplyData.SetUInt8(Length(tmp) + 2);
    FReplyData.SetUInt8(4);
    FReplyData.SetUInt8(Length(tmp));
    FReplyData.SetArray(tmp);
  end;

procedure TGXDLMSServer.HandleSnrmRequest(data: TGXByteBuffer);
begin
  FSettings.Hdlc.MaxInfoTX:=128; FSettings.Hdlc.MaxInfoRX:=128;
  FSettings.Hdlc.WindowSizeTX:=1; FSettings.Hdlc.WindowSizeRX:=1;
  TGXDLMS.ParseSnrmUaResponse(data, FSettings);
  Reset(true);
  if Hdlc <> Nil Then
  begin
    //If client wants send larger HDLC frames what meter accepts.
    if FSettings.Hdlc.MaxInfoTX > Hdlc.MaximumInfoLengthReceive Then
        FSettings.Hdlc.MaxInfoTX := Hdlc.MaximumInfoLengthReceive;
    //If client wants receive larger HDLC frames what meter accepts.
    if FSettings.Hdlc.MaxInfoRX > Hdlc.MaximumInfoLengthTransmit Then
        FSettings.Hdlc.MaxInfoRX := Hdlc.MaximumInfoLengthTransmit;
    //If client asks higher window size what meter accepts.
    if FSettings.Hdlc.WindowSizeTX > Hdlc.WindowSizeReceive Then
        FSettings.Hdlc.WindowSizeTX := Hdlc.WindowSizeReceive;
    //If client asks higher window size what meter accepts.
    if FSettings.Hdlc.WindowSizeRX > Hdlc.WindowSizeTransmit Then
        FSettings.Hdlc.WindowSizeRX := Hdlc.WindowSizeTransmit;
  end;
  FReplyData.SetUInt8($81); // FromatID
  FReplyData.SetUInt8($80); // GroupID
  FReplyData.SetUInt8(0); // Length
  FReplyData.SetUInt8(BYTE(HDLCInfo.MaxInfoTX));
  TGXDLMS.AppendHdlcParameter(FReplyData, FSettings.Hdlc.MaxInfoTX);
  FReplyData.SetUInt8(BYTE(HDLCInfo.MaxInfoRX));
  TGXDLMS.AppendHdlcParameter(FReplyData, FSettings.Hdlc.MaxInfoRX);
  FReplyData.SetUInt8(BYTE(HDLCInfo.WindowSizeTX));
  FReplyData.SetUInt8(4);
  FReplyData.SetUInt32(FSettings.Hdlc.WindowSizeTX);
  FReplyData.SetUInt8(BYTE(HDLCInfo.WindowSizeRX));
  FReplyData.SetUInt8(4);
  FReplyData.SetUInt32(FSettings.Hdlc.WindowSizeRX);
  FReplyData.SetUInt8(2, (FReplyData.Size - 3));
end;

procedure TGXDLMSServer.GenerateDisconnectRequest();
begin
  //Return error if connection is not established.
  if (Integer(FSettings.Connected) and Integer(TConnectionState.csHdlc)) = 0 Then
  begin
      FReplyData.SetArray(GenerateConfirmedServiceError(TConfirmedServiceError.InitiateError,
                    TServiceError.Service, BYTE(TService.Unsupported)));
      Exit;
  end;

  FReplyData.SetUInt8($81); // FromatID
  FReplyData.SetUInt8($80); // GroupID
  FReplyData.SetUInt8(0); // Length

  FReplyData.SetUInt8(BYTE(HDLCInfo.MaxInfoTX));
  TGXDLMS.AppendHdlcParameter(FReplyData, FSettings.Hdlc.MaxInfoTX);

  FReplyData.SetUInt8(BYTE(HDLCInfo.MaxInfoRX));
  TGXDLMS.AppendHdlcParameter(FReplyData, FSettings.Hdlc.MaxInfoRX);

  FReplyData.SetUInt8(BYTE(HDLCInfo.WindowSizeTX));
  FReplyData.SetUInt8(4);
  FReplyData.SetUInt32(FSettings.Hdlc.WindowSizeTX);

  FReplyData.SetUInt8(BYTE(HDLCInfo.WindowSizeRX));
  FReplyData.SetUInt8(4);
  FReplyData.SetUInt32(BYTE(FSettings.Hdlc.WindowSizeRX));
  FReplyData.SetUInt8(2, FReplyData.Position - 3); // Length.
end;

function TGXDLMSServer.GetAssignedAssociation(): TGXDLMSAssociationLogicalName;
begin
  Result := TGXDLMSAssociationLogicalName(FSettings.GetAssignedAssociation);
end;

procedure TGXDLMSServer.UpdateSecuritySettings(systemTitle: TBytes);
var
  ln: TGXDLMSAssociationLogicalName;
  ss: TGXDLMSSecuritySetup;
  st: TBytes;
begin
    ln := TGXDLMSAssociationLogicalName(GetAssignedAssociation());
    if ln <> Nil Then
    begin
        // Update security settings.
        if (ln.SecuritySetupReference <> '') and
           ((ln.ApplicationContextName.ContextId = TApplicationContextName.LogicalNameWithCiphering) or
           (ln.AuthenticationMechanismName.MechanismId = TAuthentication.atHighGMAC) or
           (ln.AuthenticationMechanismName.MechanismId = TAuthentication.atHighECDSA)) Then
        begin
            ss := TGXDLMSSecuritySetup(ln.ObjectList.FindByLN(TObjectType.otSecuritySetup, ln.SecuritySetupReference));
            if ss <> Nil Then
            begin
                FSettings.Cipher.SecurityPolicy := ss.SecurityPolicy;
                if ss.Guek <> Nil Then
                begin
                  FSettings.Cipher.BlockCipherKey := ss.Guek;
                  //EphemeralBlockCipherKey := ss.Guek;
                end;
                if ss.Gbek <> Nil Then
                begin
                  //FSettings.Cipher.BroadcastBlockCipherKey := ss.Gbek;
                  //EphemeralBroadcastBlockCipherKey = ss.Gbek;
                end;
                if ss.Gak <> Nil Then
                begin
                  FSettings.Cipher.AuthenticationKey := ss.Gak;
                  //EphemeralAuthenticationKey := ss.Gak;
                end;
                if ss.Kek <> Nil Then
                begin
                 // FSettings.Kek := ss.Kek;
                end;
                // Update certificates for pre-established connections.
                if systemTitle = Nil Then
                begin
                    st := ss.ClientSystemTitle;
                end
                else
                begin
                    st := systemTitle;
                end;
                if st <> Nil Then
                begin
                {
                    GXx509Certificate cert = ss.ServerCertificates.FindBySystemTitle(st, KeyUsage.DigitalSignature);
                    if (cert != null)
                    begin
                        Cipher.SigningKeyPair = new KeyValuePair<GXPublicKey, GXPrivateKey>(cert.PublicKey, ss.SigningKey.Value.Value);
                    end;
                    cert = ss.ServerCertificates.FindBySystemTitle(st, KeyUsage.KeyAgreement);
                    if (cert != null && ss.KeyAgreementKey != null)
                    begin
                        Cipher.KeyAgreementKeyPair = new KeyValuePair<GXPublicKey, GXPrivateKey>(cert.PublicKey, ss.KeyAgreementKey.Value.Value);
                    end;
                }
                    FSettings.SourceSystemTitle := st;
                end;
                FSettings.Cipher.SecuritySuite := ss.SecuritySuite;
                FSettings.Cipher.SystemTitle := ss.ServerSystemTitle;
                // Find Invocation counter and use it if it exists.
                {
                String ln = "0.0.43.1." + ss.LogicalName.Split(new char[] begin '.' end;)[4] + ".255";
                FSettings.InvocationCounter := TGXDLMSData(Objects.FindByLN(ObjectType.Data, ln));
                if (FSettings.InvocationCounter <> Nil) and (FSettings.InvocationCounter.Value = Nil) Then
                begin
                    if (FSettings.InvocationCounter.GetDataType(2) == DataType.None)
                    begin
                        FSettings.InvocationCounter.SetDataType(2, DataType.UInt32);
                    end;
                    FSettings.InvocationCounter.Value := 0;
                end;
                }
            end
            else
            begin
              ln.ApplicationContextName.ContextId := TApplicationContextName.LogicalName;
            end;
        end
        else
        begin
            // Update server system title if security setup is set.
            ss := TGXDLMSSecuritySetup(ln.ObjectList.FindByLN(TObjectType.otSecuritySetup,
                ln.SecuritySetupReference));
            if ss <> Nil Then
            begin
                FSettings.Cipher.SystemTitle := ss.ServerSystemTitle;
            end;
        end;
    end;
end;

procedure TGXDLMSServer.SetAssignedAssociation(AValue: TGXDLMSAssociationLogicalName);
var
  ln: TGXDLMSAssociationLogicalName;
begin
  if GetAssignedAssociation() <> Nil Then
  begin
    ln := TGXDLMSAssociationLogicalName(GetAssignedAssociation());
    ln.AssociationStatus := TAssociationStatus.NonAssociated;
    ln.XDLMSContextInfo.CypheringInfo := Nil;
    if (FSettings.Cipher <> Nil) then
    begin
      //FSettings.InvocationCounter := Nil;
      FSettings.Cipher.SecurityPolicy := TSecurityPolicy.spNothing;
      FSettings.EphemeralBlockCipherKey := Nil;
      FSettings.EphemeralBroadcastBlockCipherKey := Nil;
      FSettings.EphemeralAuthenticationKey := Nil;
      FSettings.Cipher.SecuritySuite := TSecuritySuite.Suite0;
      //FSettings.Cipher.Signing := TSigning.None;
    end;
  end;
  FSettings.SetAssignedAssociation(AValue);
  if GetAssignedAssociation() <> Nil Then
  begin
    ln := TGXDLMSAssociationLogicalName(GetAssignedAssociation());
    FSettings.ProposedConformance := ln.XDLMSContextInfo.Conformance;
    FSettings.MaxServerPDUSize := ln.XDLMSContextInfo.MaxReceivePduSize;
    FSettings.Authentication := ln.AuthenticationMechanismName.MechanismId;
    UpdateSecuritySettings(Nil);
  end;
end;

function TGXDLMSServer.GetConformance(): TConformance;
begin
  Result := FSettings.ProposedConformance;
end;
procedure TGXDLMSServer.SetConformance(AValue: TConformance);
begin
  FSettings.ProposedConformance := AValue;
end;

///  Initialize server.
/// This must call after server objects are set.
/// manually: If true, server handle objects and all data are updated manually.
procedure TGXDLMSServer.Initialize(manually: Boolean);
var
  pos: Integer;
  it : TGXDLMSObject;
  ln: TGXDLMSAssociationLogicalName;
  associationObject: TGXDLMSObject;
  sn: TGXDLMSAssociationShortName;
begin
  associationObject := Nil;
  FInitialized := true;
  if manually Then
  begin
      Exit;
  end;
  for pos := 0 to Items.Count - 1 do
  begin
      it := Items[pos];
      if FSettings.UseLogicalNameReferencing and ((it.LogicalName = '')) Then
      begin
          raise Exception.Create('Invalid Logical Name.');
      end;
      if (it is TGXDLMSAssociationShortName) and Not FSettings.UseLogicalNameReferencing Then
      begin
          if TGXDLMSAssociationShortName(it).ObjectList.Count = 0 Then
          begin
              TGXDLMSAssociationShortName(it).ObjectList.AddRange(Items);
          end;
          associationObject := it;
      end
      else if (it is TGXDLMSAssociationLogicalName) and FSettings.UseLogicalNameReferencing Then
      begin
          ln := TGXDLMSAssociationLogicalName(it);
          if ln.ObjectList.Count = 0 Then
          begin
              ln.ObjectList.AddRange(Items);
          end;
          associationObject := it;
          if FSettings.ProposedConformance <> TConformance.cfNone Then
          begin
              ln.XDLMSContextInfo.Conformance := FSettings.ProposedConformance;
          end;
      end;
  end;
  if associationObject = Nil Then
  begin
      if FSettings.UseLogicalNameReferencing Then
      begin
          ln := TGXDLMSAssociationLogicalName.Create();
          ln.XDLMSContextInfo.MaxReceivePduSize := FSettings.MaxServerPDUSize;
          ln.XDLMSContextInfo.MaxSendPduSize := FSettings.MaxServerPDUSize;
          ln.XDLMSContextInfo.Conformance := FSettings.ProposedConformance;
          ln.ClientSAP := 16;
          ln.ObjectList.AddRange(Items);
          Items.Add(ln);
      end
      else
      begin
        sn := TGXDLMSAssociationShortName.Create();
        sn.ObjectList.AddRange(Items);
        Items.Add(sn);
      end;
  end;
  //Arrange items by Short Name.
  UpdateShortNames(false);
end;

// Update short names.
procedure TGXDLMSServer.UpdateShortNames(force: Boolean);
var
  sn, offset, count: Integer;
  it: TGXDLMSObject;
begin
    //Arrange items by Short Name.
    sn := $A0;
    if Not FSettings.UseLogicalNameReferencing Then
    begin
        for it in Items do
        begin
            if (Not ((it is TGXDLMSAssociationShortName) or (it is TGXDLMSAssociationLogicalName))) Then
            begin
                //Generate Short Name if not given.
                if force or (it.ShortName = 0) Then
                begin
                    it.ShortName := sn;
                    //Add method index addresses.
                    TGXDLMS.GetActionInfo(it.ObjectType, @offset, @count);
                    if count <> 0 Then
                    begin
                        sn := sn + offset + (8 * count);
                    end
                    else //If there are no methods.
                    begin
                        //Add attribute index addresses.
                        sn := sn +  8 * it.GetAttributeCount();
                    end;
                end
                else
                begin
                    sn := it.ShortName;
                end;
            end;
        end;
    end;
end;

function TGXDLMSServer.GetTransaction(): TGXDLMSLongTransaction;
begin
   Result := FTransaction;
end;

procedure TGXDLMSServer.SetTransaction(AValue: TGXDLMSLongTransaction);
begin
  FTransaction := AValue;
end;

end.
