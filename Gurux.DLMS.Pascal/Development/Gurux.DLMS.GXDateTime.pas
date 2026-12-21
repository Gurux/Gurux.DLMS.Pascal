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

/// COSEM calendar values, deviations and local-time conversion for Delphi/FPC.
unit Gurux.DLMS.GXDateTime;

interface

uses DateUtils,
SysUtils,
Generics.Collections,
Gurux.DLMS.DateTimeSkips,
Gurux.DLMS.Enums.DateTimeExtraInfo,
Gurux.DLMS.ClockStatus,
Math, Gurux.DLMS.Compatibility;

type
  TGXDateTime = class
  private
    FValue : TDateTime;
    FDoW: Byte;
    FSkip : TDateTimeSkipsSet;
    FExtra : TDateTimeExtraInfo;
    FStatus : TClockStatus;
    FTimeZone : Integer;
    FAlreadyReversed: Boolean;
    function GetLocalTime : TDateTime;
  public
    procedure ReverseTZ;
    //Minimum date time value.
    class function MinDateTime : TDateTime; static;

    // Convert date time to Epoch time.
    class function ToUnixTime(date: TGXDateTime): Int64; static;
    // Get date time from Epoch time.
    class function FromUnixTime(value: Int64): TDateTime; static;

    // Convert date time to high resolution time.
    class function ToHighResolutionTime(date: TGXDateTime): Int64; static;
    // Get date time from high resolution clock time.
    class function FromHighResolutionTime(value: Int64): TDateTime; static;

    constructor Create(AValue: TDateTime = -1); overload;
    constructor Create(year: Integer; month: Integer; day: Integer; hour: Integer; minute: Integer; second: Integer; millisecond: Integer; dow: Integer); overload;

    /// Converts the meter wall time and deviation to the host's local wall time.
    // National schedule selectors are wire values, not ISO weekdays.
    property DateSelector: Byte read FDoW write FDoW;
    property LocalTime: TDateTime read GetLocalTime;
    //Get meter time.
    property Time: TDateTime read FValue write FValue;
    // Skip selected date time fields.
    property Skip: TDateTimeSkipsSet read FSkip write FSkip;

    // Date time extra information.
    property Extra: TDateTimeExtraInfo read FExtra write FExtra;

    //Status of the clock.
    property Status: TClockStatus read FStatus write FStatus;
    //Used time zone. In default it's not used.
    property TimeZone: Integer read FTimeZone write FTimeZone;

    function ToString: string; override;

    /// Returns the host's standard deviation in minutes west of UTC.
    /// Windows and Linux conversions use the timestamp's daylight-saving rules.
    class function GetTimeZone():Integer;
  end;

implementation

{$WARN SYMBOL_PLATFORM OFF}

{$IFNDEF FPC}
uses WinAPI.Windows;
{$ELSE}
{$IFDEF MSWINDOWS}
uses Windows;
{$ELSE}
{$IFDEF LINUX}
uses BaseUnix, CTypes;
{$ENDIF}
{$ENDIF}
{$ENDIF}

{$IFDEF FPC}
resourcestring
  STimeZoneConversionFailed = 'The local time zone conversion failed.';

{$IFDEF MSWINDOWS}
// FPC 3.2.2's Windows unit does not declare this kernel32 entry point.
function GXToUniversal(TimeZoneInformation: Pointer; constref LocalTime: TSystemTime;
  out UniversalTime: TSystemTime): LongBool; stdcall;
  external 'kernel32' name 'TzSpecificLocalTimeToSystemTime';
{$ENDIF}

{$IFDEF LINUX}
{$PUSH}
{$PACKRECORDS C}
type
  // Linux libc struct tm. CTypes supplies ABI-correct integer/pointer sizes.
  TGXLocalTime = record
    Second, Minute, Hour, Day, Month, Year: cint;
    WeekDay, YearDay, IsDst: cint;
    GmtOffset: clong;
    Zone: PAnsiChar;
  end;
{$POP}

function GXLocalTime(constref Seconds: time_t; out Value: TGXLocalTime): Pointer;
  cdecl; external 'c' name 'localtime_r';
function GXMakeTime(var Value: TGXLocalTime): time_t;
  cdecl; external 'c' name 'mktime';

function GXToLocal(Value: TDateTime): TDateTime;
var
  Seconds: time_t;
  Local: TGXLocalTime;
begin
  Seconds := DateTimeToUnix(Value, True);
  if GXLocalTime(Seconds, Local) = nil then
    raise EConvertError.Create(STimeZoneConversionFailed);
  Result := EncodeDateTime(Local.Year + 1900, Local.Month + 1, Local.Day,
    Local.Hour, Local.Minute, Local.Second, MilliSecondOf(Value));
end;

procedure GXLocalOffset(Value: TDateTime; out Bias: Integer; out IsDst: Boolean);
var
  Year, Month, Day, Hour, Minute, Second, Millisecond: Word;
  Local: TGXLocalTime;
  Seconds: time_t;
begin
  DecodeDateTime(Value, Year, Month, Day, Hour, Minute, Second, Millisecond);
  FillChar(Local, SizeOf(Local), 0);
  Local.Year := Year - 1900;
  Local.Month := Month - 1;
  Local.Day := Day;
  Local.Hour := Hour;
  Local.Minute := Minute;
  Local.Second := Second;
  Local.IsDst := -1;
  Seconds := GXMakeTime(Local);
  if GXLocalTime(Seconds, Local) = nil then
    raise EConvertError.Create(STimeZoneConversionFailed);
  Bias := -(Local.GmtOffset div 60);
  IsDst := Local.IsDst > 0;
end;

function GXStandardBias: Integer;
var
  JanuaryBias, JulyBias: Integer;
  JanuaryDst, JulyDst: Boolean;
  Year: Word;
begin
  // Select a non-DST date in either hemisphere without changing RTL globals.
  Year := YearOf(Now);
  GXLocalOffset(EncodeDate(Year, 1, 15), JanuaryBias, JanuaryDst);
  GXLocalOffset(EncodeDate(Year, 7, 15), JulyBias, JulyDst);
  if not JanuaryDst then Result := JanuaryBias
  else if not JulyDst then Result := JulyBias
  else Result := Max(JanuaryBias, JulyBias);
end;
{$ENDIF}
{$ENDIF}

function TGXDateTime.GetLocalTime : TDateTime;
var
  UTC_TIME: TDateTime;
{$IFDEF FPC}
{$IFDEF MSWINDOWS}
  UtcFields, LocalFields: TSystemTime;
{$ENDIF}
{$ENDIF}
begin
  UTC_TIME := IncMinute(FValue, FTimeZone);
{$IFDEF FPC}
{$IFDEF MSWINDOWS}
  DateTimeToSystemTime(UTC_TIME, UtcFields);
  if not SystemTimeToTzSpecificLocalTime(nil, UtcFields, LocalFields) then
    raise EConvertError.Create(STimeZoneConversionFailed);
  Result := SystemTimeToDateTime(LocalFields);
{$ELSE}
{$IFDEF LINUX}
  Result := GXToLocal(UTC_TIME);
{$ELSE}
  Result := UniversalTimeToLocal(UTC_TIME);
{$ENDIF}
{$ENDIF}
{$ELSE}
  Result := TTimeZone.Local.ToLocalTime(UTC_TIME);
{$ENDIF}
end;

class function TGXDateTime.MinDateTime : TDateTime;
begin
  Result := EncodeDate(1900, 01, 01); //01 Jan 1900 has a days value of 2.
end;

class function TGXDateTime.GetTimeZone():Integer;
{$IFDEF MSWINDOWS}
var
  TZ: TTimeZoneInformation;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  GetTimeZoneInformation(TZ);
  Result := TZ.Bias;
{$ELSE}
{$IFDEF FPC}
{$IFDEF LINUX}
  Result := GXStandardBias;
{$ELSE}
  Result := GetLocalTimeOffset;
{$ENDIF}
{$ELSE}
  Result := GetLocalTimeOffset;
{$ENDIF}
{$ENDIF}
end;

procedure TGXDateTime.ReverseTZ;
begin
  if FAlreadyReversed then
    Exit;
  FTimeZone := -FTimeZone;
  FAlreadyReversed := True;
end;

constructor TGXDateTime.Create(AValue: TDateTime = -1);
var
{$IFDEF FPC}
{$IFDEF MSWINDOWS}
  LocalFields, UtcFields: TSystemTime;
{$ELSE}
  IsDst: Boolean;
{$ENDIF}
{$ELSE}
  TZ: TTimeZoneInformation;
{$ENDIF}
begin
  inherited Create;
  FStatus := TClockStatus.ctNone;
  FSkip.SetOnly(TDateTimeSkips.dkNone);

  if AValue < 0 then
    AValue := Now;

{$IFDEF FPC}
{$IFDEF MSWINDOWS}
  DateTimeToSystemTime(AValue, LocalFields);
  if not GXToUniversal(nil, LocalFields, UtcFields) then
    raise EConvertError.Create(STimeZoneConversionFailed);
  FTimeZone := Round((SystemTimeToDateTime(UtcFields) - AValue) * MinsPerDay);
  if FTimeZone <> GetTimeZone then
    FStatus := TClockStatus.ctDaylightSavingActive;
{$ELSE}
{$IFDEF LINUX}
  GXLocalOffset(AValue, FTimeZone, IsDst);
  if IsDst then
    FStatus := TClockStatus.ctDaylightSavingActive;
{$ELSE}
  FTimeZone := Round((LocalTimeToUniversal(AValue) - AValue) * MinsPerDay);
  if FTimeZone <> GetTimeZone then
    FStatus := TClockStatus.ctDaylightSavingActive;
{$ENDIF}
{$ENDIF}
{$ELSE}
  GetTimeZoneInformation(TZ);
  if TTimeZone.Local.IsDaylightTime(AValue) then
    begin
      FStatus := TClockStatus.ctDaylightSavingActive;
      FTimeZone := (TZ.Bias + TZ.DaylightBias);
    end
  else
    begin
      FStatus := TClockStatus.ctNone;
      FTimeZone := (TZ.Bias);
    end;
{$ENDIF}
  FValue := AValue;
end;

constructor TGXDateTime.Create(year: Integer; month: Integer; day: Integer; hour: Integer; minute: Integer; second: Integer; millisecond: Integer; dow: Integer);
begin
  Create;
  case year of
    0..65534: ;
    $FFFF:
    begin
      year := 1900;
      FSkip.Add(TDateTimeSkips.dkYear);
    end;
    else
      raise Exception.CreateFmt('Illegal year used for date. %d-%d-%d is not a valid date.',[Year,Month,Day]);
  end;

  if month = $FE Then
  begin
    FExtra := TDateTimeExtraInfo(Integer(FExtra) or Integer(TDateTimeExtraInfo.DstBegin));
    month := 1;
  end;
  if month = $FD Then
  begin
    FExtra := TDateTimeExtraInfo(Integer(FExtra) or Integer(TDateTimeExtraInfo.DstEnd));
    month := 1;
  end;

  case month of
    1..12: ;
    $FD: month := 1;
    $FE: month := 1;
    $FF:
    begin
      month := 1;
      FSkip.Add(TDateTimeSkips.dkMonth);
    end;
    else
      raise Exception.CreateFmt('Illegal month used for date. %d-%d-%d is not a valid date.',[Year,Month,Day]);
  end;

  if day = $FE Then
  begin
    FExtra := TDateTimeExtraInfo(Integer(FExtra) or Integer(TDateTimeExtraInfo.LastDay));
  end;
  if day = $FD Then
  begin
    FExtra := TDateTimeExtraInfo(Integer(FExtra) or Integer(TDateTimeExtraInfo.LastDay2));
  end;
  case day of
    1..31: ;
    $FD: day := DaysInMonth(EncodeDate(year, month, 1)) - 1;
    $FE: day := DaysInMonth(EncodeDate(year, month, 1));
    $FF:
    begin
      day := 1;
      FSkip.Add(TDateTimeSkips.dkDay);
    end;
    else
      raise Exception.CreateFmt('Illegal day used for date. %d-%d-%d is not a valid date.',[Year,Month,Day]);
  end;

  case hour of
    0..23: ;
    $FF:
    begin
      hour := 0;
      FSkip.Add(TDateTimeSkips.dkHour);
    end;
    else
      raise Exception.CreateFmt('Illegal hour used. %d is not a valid hour.',[Hour]);
  end;

  case minute of
    0..59: ;
    $FF:
    begin
      minute := 0;
      FSkip.Add(TDateTimeSkips.dkMinute);
    end;
    else
      raise Exception.CreateFmt('Illegal minute used. %d is not a valid minute.',[Minute]);
  end;

  case second of
    0..59: ;
    $FF:
    begin
      second := 0;
      FSkip.Add(TDateTimeSkips.dkSecond);
    end;
    else
      raise Exception.CreateFmt('Illegal second used. %d is not a valid second.',[Second]);
  end;

  case millisecond of
    0..99: ;
    $FF:
    begin
      millisecond := 0;
      FSkip.Add(TDateTimeSkips.dkMs);
    end;
    else
      raise Exception.CreateFmt('Illegal hundreths used. %d is not a valid hundreths value.',[millisecond*10]);
  end;

  case dow of
    1 .. 7, $DA, $DB, $DD: FDoW := dow; // valid
    $FF:
    begin
      FDoW := dow;
      FSkip.Add(TDateTimeSkips.dkDayOfWeek);
    end;
    else
      raise Exception.CreateFmt('Illegal day of week used. %d is not a valid date.',[DoW]);
  end;

  FValue := EncodeDateTime(year, month, day, hour, minute, second, millisecond);

  if (dow <> DayOfTheWeek(FValue)) and not (dow in [$FF, $DA, $DB, $DD]) then
    if not FSkip.Contains(TDateTimeSkips.dkYear) then
      raise Exception.CreateFmt('Illegal day of week used. %s is not the %d-th day of the week.',[self.toString, dow]);
end;

function TGXDateTime.ToString: string;
var
  format: TList<string>;
  formatSettings : TFormatSettings;
begin
{$IFDEF MSWINDOWS}
  if FSkip.IsEmpty = False then
  begin
    formatSettings := TFormatSettings.Create();
    format := TList<string>.Create();
    try
      format.AddRange(formatSettings.ShortDateFormat.Split([formatSettings.DateSeparator]));

      if FSkip.Contains(TDateTimeSkips.dkYear) then
        format.Remove('yyyy');
      if FSkip.Contains(TDateTimeSkips.dkMonth) then
        format.Remove('M');
      if FSkip.Contains(TDateTimeSkips.dkDay) then
        format.Remove('d');

        formatSettings.LongDateFormat := string.Join(formatSettings.DateSeparator, format.ToArray());
        formatSettings.ShortDateFormat := formatSettings.LongDateFormat;

        format.Clear;
        format.AddRange(formatSettings.LongTimeFormat.Split([formatSettings.TimeSeparator]));
        if FSkip.Contains(TDateTimeSkips.dkHour) then
          format.Remove('H');
        if FSkip.Contains(TDateTimeSkips.dkMinute) then
          format.Remove('mm');
        if FSkip.Contains(TDateTimeSkips.dkSecond) then
          format.Remove('ss');

        formatSettings.LongTimeFormat := string.Join(formatSettings.TimeSeparator, format.ToArray());
          formatSettings.ShortTimeFormat := formatSettings.LongTimeFormat;
      if (formatSettings.ShortDateFormat = '') and (formatSettings.ShortTimeFormat = '') then
        Result := ''
      else
        Result := DateTimeToStr(LocalTime, formatSettings);
    finally
      FreeAndNil(format);
    end;

  end
  else
    Result := DateTimeToStr(LocalTime);
{$ELSE}
  Result := DateTimeToStr(LocalTime);
{$ENDIF}
end;

class function TGXDateTime.ToUnixTime(date: TGXDateTime): Int64;
begin
  Result := DateTimeToUnix(date.FValue);
end;

class function TGXDateTime.FromUnixTime(value: Int64): TDateTime;
begin
  Result := UnixToDateTime(value);
end;

class function TGXDateTime.ToHighResolutionTime(date: TGXDateTime): Int64;
begin
  Result := DateTimeToUnix(date.FValue) * 1000 + MilliSecondOf(date.FValue);
end;

class function TGXDateTime.FromHighResolutionTime(value: Int64): TDateTime;
begin
  Result := UnixToDateTime(Floor(value / 1000));
  IncMilliSecond(Result, value Mod 1000);
end;

end.
