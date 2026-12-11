import React, { useMemo, useState } from 'react';
import { Calendar as CalendarIcon, ChevronLeft, ChevronRight, Play } from 'lucide-react';
import {
  CALENDAR_CATEGORY_LABELS,
  CalendarEventCategory,
  CalendarEventItem,
  formatEventDateHeader,
  getCalendarEventsForMonth,
} from '../data/calendarEvents';
import { pad2 } from '../utils/timeEngine';

interface FinancialCalendarProps {
  currentBjtYear: number;
  currentBjtMonth: number;
  currentBjtDay: number;
  onSimulateAtEvent: (weekday: number, minuteOfDay: number) => void;
}

const WEEKDAY_HEADERS = ['一', '二', '三', '四', '五', '六', '日'];

export const FinancialCalendar: React.FC<FinancialCalendarProps> = ({
  currentBjtYear,
  currentBjtMonth,
  currentBjtDay,
  onSimulateAtEvent,
}) => {
  const [viewYear, setViewYear] = useState<number>(currentBjtYear);
  const [viewMonth, setViewMonth] = useState<number>(currentBjtMonth);
  const [selectedDayStr, setSelectedDayStr] = useState<string | null>(null);
  const [categoryFilter, setCategoryFilter] = useState<CalendarEventCategory | 'all'>('all');
  const [highImpactOnly, setHighImpactOnly] = useState<boolean>(false);

  const todayStr = `${currentBjtYear}-${pad2(currentBjtMonth)}-${pad2(currentBjtDay)}`;

  const monthEvents = useMemo(
    () => getCalendarEventsForMonth(viewYear, viewMonth),
    [viewYear, viewMonth],
  );

  // Filtered list for feed
  const filteredEvents = useMemo(() => {
    return monthEvents.filter((ev) => {
      if (selectedDayStr && ev.bjtDateStr !== selectedDayStr) return false;
      if (categoryFilter !== 'all' && ev.category !== categoryFilter) return false;
      if (highImpactOnly && ev.impact !== 'high') return false;
      return true;
    });
  }, [monthEvents, selectedDayStr, categoryFilter, highImpactOnly]);

  // Group events by Beijing Time date string
  const groupedEvents = useMemo(() => {
    const map = new Map<string, CalendarEventItem[]>();
    for (const ev of filteredEvents) {
      const list = map.get(ev.bjtDateStr) ?? [];
      list.push(ev);
      map.set(ev.bjtDateStr, list);
    }
    return Array.from(map.entries());
  }, [filteredEvents]);

  // Calendar grid cells (Monday-first)
  const calendarCells = useMemo(() => {
    const firstDayDow = new Date(Date.UTC(viewYear, viewMonth - 1, 1)).getUTCDay(); // 0=Sun..6=Sat
    const leadingEmpty = (firstDayDow + 6) % 7; // Mon=0 .. Sun=6
    const daysInMonth = new Date(Date.UTC(viewYear, viewMonth, 0)).getUTCDate();

    const eventsByDay = new Map<string, CalendarEventItem[]>();
    for (const ev of monthEvents) {
      const list = eventsByDay.get(ev.bjtDateStr) ?? [];
      list.push(ev);
      eventsByDay.set(ev.bjtDateStr, list);
    }

    const cells: Array<{
      day: number | null;
      dateStr: string | null;
      events: CalendarEventItem[];
    }> = [];

    for (let i = 0; i < leadingEmpty; i++) {
      cells.push({ day: null, dateStr: null, events: [] });
    }
    for (let d = 1; d <= daysInMonth; d++) {
      const dateStr = `${viewYear}-${pad2(viewMonth)}-${pad2(d)}`;
      cells.push({
        day: d,
        dateStr,
        events: eventsByDay.get(dateStr) ?? [],
      });
    }
    while (cells.length % 7 !== 0) {
      cells.push({ day: null, dateStr: null, events: [] });
    }
    return cells;
  }, [viewYear, viewMonth, monthEvents]);

  const handlePrevMonth = () => {
    setSelectedDayStr(null);
    if (viewMonth === 1) {
      setViewYear((y) => y - 1);
      setViewMonth(12);
    } else {
      setViewMonth((m) => m - 1);
    }
  };

  const handleNextMonth = () => {
    setSelectedDayStr(null);
    if (viewMonth === 12) {
      setViewYear((y) => y + 1);
      setViewMonth(1);
    } else {
      setViewMonth((m) => m + 1);
    }
  };

  const handleResetMonth = () => {
    setViewYear(currentBjtYear);
    setViewMonth(currentBjtMonth);
    setSelectedDayStr(null);
  };

  return (
    <div className="space-y-6">
      {/* Header Banner */}
      <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] p-5 sm:p-6">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <h2 className="text-base sm:text-lg font-semibold text-slate-900 dark:text-slate-100 flex items-center gap-2">
              <CalendarIcon className="w-4 h-4 text-amber-500" />
              <span>全球金融日历与休市时间表（北京时间基准）</span>
            </h2>
            <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
              覆盖 FOMC/ECB/BOJ 央行议息、美国非农/CPI/PCE、中国 LPR/PMI、交易所交割日及中外节假日夜盘调整，点击“推演此时盘口”可直接对照开盘矩阵。
            </p>
          </div>

          <div className="flex items-center gap-2 text-xs font-mono text-slate-500 dark:text-slate-400">
            <span>本月日程：{monthEvents.length} 项</span>
          </div>
        </div>
      </section>

      {/* Main 2-Column Layout */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        {/* Left: Month Calendar Grid */}
        <section className="lg:col-span-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] overflow-hidden">
          <div className="px-5 py-4 border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-2">
            <div className="font-mono text-sm font-semibold text-slate-900 dark:text-slate-100">
              {viewYear}年 {pad2(viewMonth)}月
            </div>

            <div className="flex items-center gap-1.5">
              {(viewYear !== currentBjtYear || viewMonth !== currentBjtMonth || selectedDayStr) && (
                <button
                  type="button"
                  onClick={handleResetMonth}
                  className="px-2.5 py-1 rounded-md border border-slate-200 dark:border-slate-800 text-[11px] font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors whitespace-nowrap"
                >
                  回到本月
                </button>
              )}
              <button
                type="button"
                onClick={handlePrevMonth}
                aria-label="上个月"
                className="p-1.5 rounded-md border border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
              >
                <ChevronLeft className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={handleNextMonth}
                aria-label="下个月"
                className="p-1.5 rounded-md border border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
              >
                <ChevronRight className="w-4 h-4" />
              </button>
            </div>
          </div>

          <div className="p-4">
            {/* Weekday headers */}
            <div className="grid grid-cols-7 mb-2">
              {WEEKDAY_HEADERS.map((w) => (
                <div
                  key={w}
                  className="text-center text-[11px] font-medium text-slate-400 dark:text-slate-500 py-1"
                >
                  周{w}
                </div>
              ))}
            </div>

            {/* Day grid */}
            <div className="grid grid-cols-7 gap-1">
              {calendarCells.map((cell, idx) => {
                if (!cell.day || !cell.dateStr) {
                  return <div key={`empty-${idx}`} className="h-14 rounded-lg" />;
                }

                const isToday = cell.dateStr === todayStr;
                const isSelected = cell.dateStr === selectedDayStr;
                const hasHigh = cell.events.some((e) => e.impact === 'high');
                const hasHoliday = cell.events.some((e) => e.category === 'holiday-session');
                const hasOther = cell.events.length > 0 && !hasHigh && !hasHoliday;

                return (
                  <button
                    key={cell.dateStr}
                    type="button"
                    onClick={() =>
                      setSelectedDayStr((prev) =>
                        prev === cell.dateStr ? null : cell.dateStr,
                      )
                    }
                    className={`h-14 rounded-lg border text-left p-1.5 transition-colors flex flex-col justify-between ${
                      isSelected
                        ? 'border-amber-500 bg-amber-500/10 dark:bg-amber-500/15'
                        : isToday
                        ? 'border-emerald-500/60 bg-emerald-500/5 dark:bg-emerald-500/10'
                        : 'border-transparent hover:border-slate-200 dark:hover:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800/40'
                    }`}
                  >
                    <div className="flex items-center justify-between w-full">
                      <span
                        className={`font-mono text-xs ${
                          isToday
                            ? 'font-bold text-emerald-600 dark:text-emerald-400'
                            : isSelected
                            ? 'font-bold text-amber-600 dark:text-amber-400'
                            : 'text-slate-700 dark:text-slate-200'
                        }`}
                      >
                        {cell.day}
                      </span>
                      {cell.events.length > 0 && (
                        <span className="font-mono text-[10px] text-slate-400 dark:text-slate-500">
                          {cell.events.length}
                        </span>
                      )}
                    </div>

                    {/* Event markers */}
                    <div className="flex items-center gap-1">
                      {hasHigh && (
                        <span className="inline-block w-1.5 h-1.5 rounded-xs bg-rose-500" title="高冲击宏观/央行" />
                      )}
                      {hasHoliday && (
                        <span className="inline-block w-1.5 h-1.5 rounded-xs bg-amber-500" title="休市/盘口调整" />
                      )}
                      {hasOther && (
                        <span className="inline-block w-1.5 h-1.5 rounded-xs bg-sky-500" title="常规日程" />
                      )}
                    </div>
                  </button>
                );
              })}
            </div>

            {/* Grid legend */}
            <div className="mt-4 pt-3 border-t border-slate-100 dark:border-slate-800 flex flex-wrap items-center gap-4 text-[11px] text-slate-500 dark:text-slate-400">
              <div className="flex items-center gap-1.5">
                <span className="inline-block w-2 h-2 rounded-xs bg-rose-500" />
                <span>高冲击事件</span>
              </div>
              <div className="flex items-center gap-1.5">
                <span className="inline-block w-2 h-2 rounded-xs bg-amber-500" />
                <span>休市 / 调整</span>
              </div>
              <div className="flex items-center gap-1.5">
                <span className="inline-block w-2 h-2 rounded-xs bg-sky-500" />
                <span>交割 / 常规</span>
              </div>
            </div>
          </div>

          {/* DST Reference Note */}
          <div className="px-5 py-3.5 border-t border-slate-200 dark:border-slate-800 bg-slate-50/70 dark:bg-slate-900/40 text-[11px] text-slate-500 dark:text-slate-400 space-y-1">
            <div>美国重要数据 (08:30 ET)：冬令时 21:30 BJT / 夏令时 20:30 BJT</div>
            <div>美联储议息 (14:00 ET)：冬令时次日 03:00 BJT / 夏令时次日 02:00 BJT</div>
          </div>
        </section>

        {/* Right: Chronological Event List */}
        <section className="lg:col-span-7 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] overflow-hidden">
          {/* Toolbar */}
          <div className="px-5 py-4 border-b border-slate-200 dark:border-slate-800 flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-1 p-1 rounded-lg bg-slate-100 dark:bg-slate-900 border border-slate-200 dark:border-slate-800 overflow-x-auto max-w-full">
              {(Object.keys(CALENDAR_CATEGORY_LABELS) as (CalendarEventCategory | 'all')[]).map(
                (cat) => {
                  const active = categoryFilter === cat;
                  return (
                    <button
                      key={cat}
                      type="button"
                      onClick={() => setCategoryFilter(cat)}
                      className={`px-2.5 py-1 rounded-md text-xs font-medium transition-colors whitespace-nowrap shrink-0 ${
                        active
                          ? 'bg-white dark:bg-slate-800 text-slate-900 dark:text-slate-100 shadow-xs'
                          : 'text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-slate-200'
                      }`}
                    >
                      {CALENDAR_CATEGORY_LABELS[cat]}
                    </button>
                  );
                },
              )}
            </div>

            <div className="flex items-center gap-2 shrink-0">
              {selectedDayStr && (
                <button
                  type="button"
                  onClick={() => setSelectedDayStr(null)}
                  className="px-2.5 py-1.5 rounded-md border border-amber-500/40 text-xs text-amber-600 dark:text-amber-400 hover:bg-amber-500/10 transition-colors whitespace-nowrap"
                >
                  查看全月 ({selectedDayStr.slice(5)})
                </button>
              )}
              <button
                type="button"
                onClick={() => setHighImpactOnly((v) => !v)}
                className={`px-3 py-1.5 rounded-lg border text-xs font-medium transition-colors whitespace-nowrap ${
                  highImpactOnly
                    ? 'border-rose-500/50 bg-rose-500/10 text-rose-600 dark:text-rose-400'
                    : 'border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-50 dark:hover:bg-slate-800/60'
                }`}
              >
                仅看高冲击
              </button>
            </div>
          </div>

          {/* Events Feed */}
          {groupedEvents.length === 0 ? (
            <div className="py-16 px-6 text-center">
              <p className="text-sm font-medium text-slate-700 dark:text-slate-300">
                当前筛选条件下暂无安排日程
              </p>
              <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                可点击“查看全月”或切换事件分类浏览完整金融日历。
              </p>
            </div>
          ) : (
            <div className="divide-y divide-slate-200 dark:divide-slate-800">
              {groupedEvents.map(([dateStr, items]) => {
                const isToday = dateStr === todayStr;
                return (
                  <div key={dateStr} className="divide-y divide-slate-100 dark:divide-slate-800/70">
                    {/* Date subheader */}
                    <div className="px-5 py-2.5 bg-slate-50/80 dark:bg-slate-900/50 flex items-center justify-between gap-2">
                      <div className="flex items-center gap-2">
                        <span className="font-mono text-xs font-semibold text-slate-800 dark:text-slate-200">
                          {formatEventDateHeader(dateStr)}
                        </span>
                        <span className="font-mono text-[11px] text-slate-400">
                          {dateStr}
                        </span>
                      </div>
                      {isToday && (
                        <span className="text-[11px] font-semibold text-emerald-600 dark:text-emerald-400">
                          今日
                        </span>
                      )}
                    </div>

                    {/* Event items */}
                    {items.map((ev) => (
                      <div
                        key={ev.id}
                        className="px-5 py-4 flex flex-col sm:flex-row sm:items-start justify-between gap-4 hover:bg-slate-50/70 dark:hover:bg-slate-800/30 transition-colors"
                      >
                        <div className="flex items-start gap-4 min-w-0 flex-1">
                          {/* BJT + Local Time */}
                          <div className="w-24 shrink-0">
                            <div className="font-mono text-sm font-semibold text-slate-900 dark:text-slate-100">
                              {ev.bjtTimeStr}
                            </div>
                            <div className="font-mono text-[11px] text-slate-400 mt-0.5">
                              {ev.localTimeDesc}
                            </div>
                          </div>

                          {/* Title + unboxed metadata + affected markets */}
                          <div className="min-w-0 flex-1 space-y-1.5">
                            <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
                              <span
                                className={`inline-block w-2 h-2 rounded-xs shrink-0 ${
                                  ev.impact === 'high' ? 'bg-rose-500' : 'bg-amber-500'
                                }`}
                              />
                              <span
                                className={
                                  ev.impact === 'high'
                                    ? 'font-semibold text-rose-600 dark:text-rose-400'
                                    : 'font-medium text-amber-600 dark:text-amber-400'
                                }
                              >
                                {ev.impact === 'high' ? '高冲击' : '中冲击'}
                              </span>
                              <span aria-hidden="true">·</span>
                              <span>{ev.region}</span>
                              <span aria-hidden="true">·</span>
                              <span>{CALENDAR_CATEGORY_LABELS[ev.category]}</span>
                            </div>

                            <h3 className="text-sm font-semibold text-slate-900 dark:text-slate-100">
                              {ev.title}
                            </h3>

                            <p className="text-xs text-slate-600 dark:text-slate-400 leading-relaxed">
                              {ev.description}
                            </p>

                            <div className="text-[11px] text-slate-500 dark:text-slate-400 pt-0.5">
                              关联盘口：{ev.affectedMarkets.join(' · ')}
                            </div>
                          </div>
                        </div>

                        {/* Action: Simulate this exact moment in the market matrix */}
                        <div className="shrink-0 sm:pt-1">
                          <button
                            type="button"
                            onClick={() =>
                              onSimulateAtEvent(
                                ev.bjtWeekday,
                                ev.allDay ? 20 * 60 : ev.bjtMinuteOfDay,
                              )
                            }
                            className="px-3 py-1.5 rounded-lg border border-slate-200 dark:border-slate-700 hover:border-amber-500/60 hover:text-amber-600 dark:hover:text-amber-400 text-xs font-medium text-slate-700 dark:text-slate-200 transition-colors whitespace-nowrap inline-flex items-center gap-1.5"
                          >
                            <Play className="w-3 h-3" />
                            <span>推演此时盘口</span>
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>
                );
              })}
            </div>
          )}
        </section>
      </div>
    </div>
  );
};
