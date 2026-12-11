import { MarketBoard, SessionKind, SessionRule } from '../data/markets';

export interface ZonedDateParts {
  year: number;
  month: number;
  day: number;
  hour: number;
  minute: number;
  second: number;
  weekday: number; // 0 = Sun, 1 = Mon, ..., 6 = Sat
}

export interface TimelineSegment {
  ruleId: string;
  label: string;
  kind: SessionKind;
  startMinBjt: number; // 0..1440
  endMinBjt: number;   // 0..1440
  startUtcMs: number;
  endUtcMs: number;
  bjtRangeText: string;
  localRangeText: string;
  note?: string;
}

export interface MarketRuntimeState {
  board: MarketBoard;
  status: 'open' | 'auction' | 'extended' | 'break' | 'closed';
  statusLabel: string;
  activeSession: {
    rule: SessionRule;
    startUtcMs: number;
    endUtcMs: number;
    bjtRangeText: string;
    localRangeText: string;
    remainingMs: number;
    progressPct: number;
  } | null;
  nextSession: {
    rule: SessionRule;
    startUtcMs: number;
    endUtcMs: number;
    startsInMs: number;
    bjtRangeText: string;
    localRangeText: string;
  } | null;
  localTimeStr: string;
  localOffsetLabel: string;
  bjtSegmentsToday: TimelineSegment[];
}

const WEEKDAY_MAP: Record<string, number> = {
  Sun: 0,
  Mon: 1,
  Tue: 2,
  Wed: 3,
  Thu: 4,
  Fri: 5,
  Sat: 6,
};

export const WEEKDAY_CN = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

const dtfCache = new Map<string, Intl.DateTimeFormat>();

function getFormatter(timeZone: string): Intl.DateTimeFormat {
  let fmt = dtfCache.get(timeZone);
  if (!fmt) {
    fmt = new Intl.DateTimeFormat('en-US', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      weekday: 'short',
      hour12: false,
    });
    dtfCache.set(timeZone, fmt);
  }
  return fmt;
}

export function getZonedParts(utcMs: number, timeZone: string): ZonedDateParts {
  const parts = getFormatter(timeZone).formatToParts(new Date(utcMs));
  const map: Record<string, string> = {};
  for (const p of parts) {
    if (p.type !== 'literal') {
      map[p.type] = p.value;
    }
  }
  const rawHour = Number(map.hour);
  return {
    year: Number(map.year),
    month: Number(map.month),
    day: Number(map.day),
    hour: rawHour === 24 ? 0 : rawHour,
    minute: Number(map.minute),
    second: Number(map.second),
    weekday: WEEKDAY_MAP[map.weekday] ?? 0,
  };
}

export function getTimezoneOffsetMinutes(utcMs: number, timeZone: string): number {
  const p = getZonedParts(utcMs, timeZone);
  const asUtc = Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second);
  return Math.round((asUtc - utcMs) / 60000);
}

export function formatUtcOffsetLabel(offsetMinutes: number, timeZone: string): string {
  const sign = offsetMinutes >= 0 ? '+' : '-';
  const abs = Math.abs(offsetMinutes);
  const h = Math.floor(abs / 60);
  const m = abs % 60;
  const utcStr = m === 0 ? `UTC${sign}${h}` : `UTC${sign}${h}:${String(m).padStart(2, '0')}`;
  if (timeZone === 'America/New_York') {
    return offsetMinutes === -240 ? `美东夏令时 · EDT (${utcStr})` : `美东冬令时 · EST (${utcStr})`;
  }
  if (timeZone === 'Europe/London') {
    return offsetMinutes === 60 ? `伦敦夏令时 · BST (${utcStr})` : `伦敦冬令时 · GMT (${utcStr})`;
  }
  if (timeZone === 'Australia/Sydney') {
    return offsetMinutes === 660 ? `悉尼夏令时 · AEDT (${utcStr})` : `悉尼冬令时 · AEST (${utcStr})`;
  }
  if (timeZone === 'Asia/Shanghai') return `北京时间 (${utcStr})`;
  if (timeZone === 'Asia/Tokyo') return `东京时间 (${utcStr})`;
  if (timeZone === 'Asia/Singapore') return `新加坡时间 (${utcStr})`;
  return utcStr;
}

/**
 * Converts a calendar date + wall clock time in `timeZone` into exact UTC epoch milliseconds.
 * Adds `dayOffset` calendar days safely via Date.UTC.
 */
export function localWallTimeToUtcMs(
  year: number,
  month: number,
  day: number,
  dayOffset: number,
  hour: number,
  minute: number,
  timeZone: string,
): number {
  // Initial guess treating wall time as UTC
  let guess = Date.UTC(year, month - 1, day + dayOffset, hour, minute, 0);
  // Two-pass convergence handles DST transitions accurately
  for (let i = 0; i < 2; i++) {
    const actual = getZonedParts(guess, timeZone);
    const actualAsUtc = Date.UTC(actual.year, actual.month - 1, actual.day, actual.hour, actual.minute, 0);
    const targetAsUtc = Date.UTC(year, month - 1, day + dayOffset, hour, minute, 0);
    const diff = targetAsUtc - actualAsUtc;
    if (diff === 0) break;
    guess += diff;
  }
  return guess;
}

export function pad2(n: number): string {
  return String(Math.floor(n)).padStart(2, '0');
}

export function formatHM(parts: ZonedDateParts): string {
  return `${pad2(parts.hour)}:${pad2(parts.minute)}`;
}

export function formatHMS(parts: ZonedDateParts): string {
  return `${pad2(parts.hour)}:${pad2(parts.minute)}:${pad2(parts.second)}`;
}

export function formatDuration(ms: number): string {
  const totalSec = Math.max(0, Math.floor(ms / 1000));
  const days = Math.floor(totalSec / 86400);
  const hours = Math.floor((totalSec % 86400) / 3600);
  const minutes = Math.floor((totalSec % 3600) / 60);
  const seconds = totalSec % 60;
  if (days > 0) {
    return `${days}天 ${pad2(hours)}:${pad2(minutes)}:${pad2(seconds)}`;
  }
  return `${pad2(hours)}:${pad2(minutes)}:${pad2(seconds)}`;
}

function formatRangeInZone(startMs: number, endMs: number, timeZone: string): string {
  const s = getZonedParts(startMs, timeZone);
  const e = getZonedParts(endMs, timeZone);
  const sameDay = s.year === e.year && s.month === e.month && s.day === e.day;
  const sStr = `${pad2(s.hour)}:${pad2(s.minute)}`;
  const eStr = `${pad2(e.hour)}:${pad2(e.minute)}`;
  return sameDay ? `${sStr} - ${eStr}` : `${sStr} - 次日 ${eStr}`;
}

interface ConcreteOccurrence {
  rule: SessionRule;
  startUtcMs: number;
  endUtcMs: number;
}

function generateOccurrences(
  board: MarketBoard,
  referenceUtcMs: number,
  dayRange: [number, number] = [-2, 4],
): ConcreteOccurrence[] {
  const refLocal = getZonedParts(referenceUtcMs, board.timezone);
  const result: ConcreteOccurrence[] = [];

  for (let d = dayRange[0]; d <= dayRange[1]; d++) {
    // Determine weekday of (refLocal + d days) using noon to avoid DST edge cases
    const noonUtc = localWallTimeToUtcMs(
      refLocal.year,
      refLocal.month,
      refLocal.day,
      d,
      12,
      0,
      board.timezone,
    );
    const localDay = getZonedParts(noonUtc, board.timezone);

    for (const rule of board.sessions) {
      if (!rule.startDays.includes(localDay.weekday)) continue;

      const startMin = rule.startLocal[0] * 60 + rule.startLocal[1];
      const endMin = rule.endLocal[0] * 60 + rule.endLocal[1];
      const endDayOffset = endMin <= startMin ? 1 : 0;

      const startUtcMs = localWallTimeToUtcMs(
        localDay.year,
        localDay.month,
        localDay.day,
        0,
        rule.startLocal[0],
        rule.startLocal[1],
        board.timezone,
      );
      const endUtcMs = localWallTimeToUtcMs(
        localDay.year,
        localDay.month,
        localDay.day,
        endDayOffset,
        rule.endLocal[0],
        rule.endLocal[1],
        board.timezone,
      );

      result.push({ rule, startUtcMs, endUtcMs });
    }
  }

  result.sort((a, b) => a.startUtcMs - b.startUtcMs);
  return result;
}

const KIND_PRIORITY: Record<SessionKind, number> = {
  break: 4,      // e.g. XAUUSD daily 17:00-18:00 settlement pause overrides the 23h wrapper
  auction: 3,
  open: 2,
  extended: 1,
};

export function evaluateMarketBoard(
  board: MarketBoard,
  targetUtcMs: number,
  bjtDayStartUtcMs: number,
  bjtDayEndUtcMs: number,
): MarketRuntimeState {
  const occurrences = generateOccurrences(board, targetUtcMs, [-2, 4]);

  // 1. Find active session(s) at targetUtcMs; highest KIND_PRIORITY wins
  const activeMatches = occurrences.filter(
    (occ) => targetUtcMs >= occ.startUtcMs && targetUtcMs < occ.endUtcMs,
  );
  activeMatches.sort((a, b) => KIND_PRIORITY[b.rule.kind] - KIND_PRIORITY[a.rule.kind]);
  const active = activeMatches[0] ?? null;

  // 2. Find next upcoming trading session ('open' or 'auction' or 'extended', skip 'break' as next target unless nothing else)
  const upcomingTrade = occurrences.find(
    (occ) => occ.startUtcMs > targetUtcMs && occ.rule.kind !== 'break',
  ) ?? null;

  // 3. Build Beijing Time 24-hour timeline segments for [bjtDayStartUtcMs, bjtDayEndUtcMs]
  // Note: break segments are clipped out or rendered with higher z-index so they cleanly show pauses
  const rawSegments: TimelineSegment[] = [];
  for (const occ of occurrences) {
    const clipStart = Math.max(occ.startUtcMs, bjtDayStartUtcMs);
    const clipEnd = Math.min(occ.endUtcMs, bjtDayEndUtcMs);
    if (clipEnd <= clipStart) continue;

    const startMinBjt = (clipStart - bjtDayStartUtcMs) / 60000;
    const endMinBjt = (clipEnd - bjtDayStartUtcMs) / 60000;

    rawSegments.push({
      ruleId: occ.rule.id,
      label: occ.rule.label,
      kind: occ.rule.kind,
      startMinBjt,
      endMinBjt,
      startUtcMs: occ.startUtcMs,
      endUtcMs: occ.endUtcMs,
      bjtRangeText: formatRangeInZone(occ.startUtcMs, occ.endUtcMs, 'Asia/Shanghai'),
      localRangeText: formatRangeInZone(occ.startUtcMs, occ.endUtcMs, board.timezone),
      note: occ.rule.note,
    });
  }

  let status: MarketRuntimeState['status'] = 'closed';
  let statusLabel = '已休市';

  if (active) {
    status = active.rule.kind;
    if (active.rule.kind === 'open') {
      statusLabel = `${active.rule.label} · 交易中`;
    } else if (active.rule.kind === 'auction') {
      statusLabel = `${active.rule.label}`;
    } else if (active.rule.kind === 'extended') {
      statusLabel = `${active.rule.label}`;
    } else {
      statusLabel = `${active.rule.label}`;
    }
  }

  const localParts = getZonedParts(targetUtcMs, board.timezone);
  const localOffsetMin = getTimezoneOffsetMinutes(targetUtcMs, board.timezone);

  return {
    board,
    status,
    statusLabel,
    activeSession: active
      ? {
          rule: active.rule,
          startUtcMs: active.startUtcMs,
          endUtcMs: active.endUtcMs,
          bjtRangeText: formatRangeInZone(active.startUtcMs, active.endUtcMs, 'Asia/Shanghai'),
          localRangeText: formatRangeInZone(active.startUtcMs, active.endUtcMs, board.timezone),
          remainingMs: active.endUtcMs - targetUtcMs,
          progressPct: Math.min(
            100,
            Math.max(
              0,
              ((targetUtcMs - active.startUtcMs) / (active.endUtcMs - active.startUtcMs)) * 100,
            ),
          ),
        }
      : null,
    nextSession: upcomingTrade
      ? {
          rule: upcomingTrade.rule,
          startUtcMs: upcomingTrade.startUtcMs,
          endUtcMs: upcomingTrade.endUtcMs,
          startsInMs: upcomingTrade.startUtcMs - targetUtcMs,
          bjtRangeText: formatRangeInZone(upcomingTrade.startUtcMs, upcomingTrade.endUtcMs, 'Asia/Shanghai'),
          localRangeText: formatRangeInZone(upcomingTrade.startUtcMs, upcomingTrade.endUtcMs, board.timezone),
        }
      : null,
    localTimeStr: `${formatHM(localParts)} (${WEEKDAY_CN[localParts.weekday]})`,
    localOffsetLabel: formatUtcOffsetLabel(localOffsetMin, board.timezone),
    bjtSegmentsToday: rawSegments,
  };
}

export function getBjtDayBounds(targetUtcMs: number): {
  bjtParts: ZonedDateParts;
  dayStartUtcMs: number;
  dayEndUtcMs: number;
  minutesSinceMidnight: number;
} {
  const bjtParts = getZonedParts(targetUtcMs, 'Asia/Shanghai');
  const dayStartUtcMs = localWallTimeToUtcMs(
    bjtParts.year,
    bjtParts.month,
    bjtParts.day,
    0,
    0,
    0,
    'Asia/Shanghai',
  );
  const dayEndUtcMs = dayStartUtcMs + 86400000;
  const minutesSinceMidnight =
    bjtParts.hour * 60 + bjtParts.minute + bjtParts.second / 60;
  return { bjtParts, dayStartUtcMs, dayEndUtcMs, minutesSinceMidnight };
}

/**
 * Given a reference real-time UTC ms, shifts the Beijing Time to a custom weekday offset + minutes of day
 * for interactive time-travel simulation.
 */
export function buildSimulatedBjtUtcMs(
  baseRealUtcMs: number,
  targetWeekday: number, // 0..6
  minutesOfDay: number,  // 0..1439
): number {
  const bjtNow = getZonedParts(baseRealUtcMs, 'Asia/Shanghai');
  let dayDelta = targetWeekday - bjtNow.weekday;
  if (dayDelta < -3) dayDelta += 7;
  if (dayDelta > 3) dayDelta -= 7;
  const hour = Math.floor(minutesOfDay / 60);
  const minute = minutesOfDay % 60;
  return localWallTimeToUtcMs(
    bjtNow.year,
    bjtNow.month,
    bjtNow.day,
    dayDelta,
    hour,
    minute,
    'Asia/Shanghai',
  );
}
