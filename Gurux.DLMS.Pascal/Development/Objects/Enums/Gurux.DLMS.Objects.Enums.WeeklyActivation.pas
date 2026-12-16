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

unit Gurux.DLMS.Objects.Enums.WeeklyActivation;

interface

type
  /// Recurring holiday masks for the Italian tariff plan (UNI/TS 11291-11-2:2017, Table I.4).
  TWeeklyActivation = type Word;

const
  waNone = TWeeklyActivation(0);
  waJanuary1 = TWeeklyActivation(1 shl 0);
  waJanuary6 = TWeeklyActivation(1 shl 1);
  waEasterMonday = TWeeklyActivation(1 shl 2);
  waApril25 = TWeeklyActivation(1 shl 3);
  waMay1 = TWeeklyActivation(1 shl 4);
  waJune2 = TWeeklyActivation(1 shl 5);
  waAugust15 = TWeeklyActivation(1 shl 6);
  waNovember1 = TWeeklyActivation(1 shl 7);
  waDecember8 = TWeeklyActivation(1 shl 8);
  waDecember25 = TWeeklyActivation(1 shl 9);
  waDecember26 = TWeeklyActivation(1 shl 10);

implementation

end.
