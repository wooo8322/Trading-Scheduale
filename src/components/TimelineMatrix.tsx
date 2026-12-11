import React, { useState, useRef } from 'react';
import { Star } from 'lucide-react';
import { MarketRuntimeState, TimelineSegment, pad2 } from '../utils/timeEngine';

interface TimelineMatrixProps {
  states: MarketRuntimeState[];
  currentMinutesBjt: number;
  pinnedIds: string[];
  onTogglePin: (id: string) => void;
  onSelectBoard: (id: string) => void;
  onScrubMinute: (minute: number) => void;
  isLive: boolean;
}

interface HoveredSegInfo {
  boardName: string;
  seg: TimelineSegment;
  x: number;
  y: number;
}

const HOUR_TICKS = [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24];

function getSegmentClasses(kind: TimelineSegment['kind'], isActiveNow: boolean): string {
  if (kind === 'open') {
    return isActiveNow
      ? 'bg-emerald-500 text-white ring-1 ring-emerald-300/60 dark:ring-emerald-300/50'
      : 'bg-emerald-600/75 hover:bg-emerald-500/90 text-emerald-50 dark:bg-emerald-600/65 dark:hover:bg-emerald-500/85';
  }
  if (kind === 'auction') {
    return isActiveNow
      ? 'bg-amber-500 text-slate-950 ring-1 ring-amber-200/70'
      : 'bg-amber-500/75 hover:bg-amber-500 text-slate-950 dark:bg-amber-500/65 dark:hover:bg-amber-500/90';
  }
  if (kind === 'extended') {
    return isActiveNow
      ? 'bg-sky-500 text-white ring-1 ring-sky-300/70'
      : 'bg-sky-600/65 hover:bg-sky-500/85 text-sky-50 dark:bg-sky-600/55 dark:hover:bg-sky-500/80';
  }
  // break
  return 'bg-slate-200 dark:bg-slate-900/95 border border-slate-300/80 dark:border-slate-700/80 text-slate-500 dark:text-slate-400';
}

export const TimelineMatrix: React.FC<TimelineMatrixProps> = ({
  states,
  currentMinutesBjt,
  pinnedIds,
  onTogglePin,
  onSelectBoard,
  onScrubMinute,
  isLive,
}) => {
  const [hovered, setHovered] = useState<HoveredSegInfo | null>(null);
  const trackHeaderRef = useRef<HTMLDivElement>(null);

  const cursorPct = Math.min(100, Math.max(0, (currentMinutesBjt / 1440) * 100));
  const curHour = Math.floor(currentMinutesBjt / 60) % 24;
  const curMin = Math.floor(currentMinutesBjt % 60);

  const handleTrackClick = (e: React.MouseEvent<HTMLDivElement>) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const ratio = Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width));
    const minute = Math.min(1439, Math.max(0, Math.round(ratio * 1440)));
    onScrubMinute(minute);
  };

  return (
    <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] overflow-hidden">
      <div className="flex flex-wrap items-center justify-between gap-4 px-5 py-4 border-b border-slate-200 dark:border-slate-800">
        <div>
          <h2 className="text-base font-semibold text-slate-900 dark:text-slate-100">
            24小时北京时间盘口对照轴
          </h2>
          <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
            点击任意时刻刻度可推演对应开盘状态，跨零点夜盘（如上海黄金 20:00–02:30）已按北京时间自动分段
          </p>
        </div>

        {/* Clean legend without pill capsules */}
        <div className="flex flex-wrap items-center gap-5 text-xs text-slate-600 dark:text-slate-400">
          <div className="flex items-center gap-2">
            <span className="inline-block w-3 h-2.5 rounded-xs bg-emerald-500" />
            <span>连续交易</span>
          </div>
          <div className="flex items-center gap-2">
            <span className="inline-block w-3 h-2.5 rounded-xs bg-amber-500" />
            <span>集合竞价</span>
          </div>
          <div className="flex items-center gap-2">
            <span className="inline-block w-3 h-2.5 rounded-xs bg-sky-500" />
            <span>盘前 / 盘后 / 尾盘</span>
          </div>
          <div className="flex items-center gap-2">
            <span className="inline-block w-3 h-2.5 rounded-xs bg-slate-200 dark:bg-slate-800 border border-slate-300 dark:border-slate-700" />
            <span>午休 / 结算停盘</span>
          </div>
        </div>
      </div>

      <div className="overflow-x-auto">
        <div className="min-w-[920px] relative">
          {/* Hour axis header (clickable to scrub time) */}
          <div className="flex border-b border-slate-200 dark:border-slate-800 bg-slate-50/70 dark:bg-slate-900/50">
            <div className="w-56 shrink-0 px-4 py-2.5 text-xs font-medium text-slate-500 dark:text-slate-400 border-r border-slate-200 dark:border-slate-800 flex items-center justify-between">
              <span>盘口 / 交易所</span>
              <span className="font-mono text-[11px] text-slate-400">BJT 00–24h</span>
            </div>

            <div
              ref={trackHeaderRef}
              onClick={handleTrackClick}
              title="点击时间轴跳转到指定北京时间"
              className="flex-1 relative h-9 cursor-pointer select-none"
            >
              {HOUR_TICKS.map((h) => {
                const leftPct = (h / 24) * 100;
                return (
                  <div
                    key={h}
                    style={{ left: `${leftPct}%` }}
                    className={`absolute top-0 bottom-0 flex items-center ${
                      h === 24 ? '-translate-x-full pr-1.5' : h === 0 ? 'pl-1.5' : '-translate-x-1/2'
                    }`}
                  >
                    <span className="font-mono text-[11px] text-slate-500 dark:text-slate-400">
                      {pad2(h)}:00
                    </span>
                  </div>
                );
              })}

              {/* Current time badge on axis */}
              <div
                style={{ left: `${cursorPct}%` }}
                className="absolute top-1 -translate-x-1/2 z-20 pointer-events-none"
              >
                <div
                  className={`px-1.5 py-0.5 rounded text-[11px] font-mono font-semibold whitespace-nowrap shadow-sm ${
                    isLive
                      ? 'bg-rose-600 text-white'
                      : 'bg-amber-500 text-slate-950'
                  }`}
                >
                  {pad2(curHour)}:{pad2(curMin)}
                </div>
              </div>
            </div>
          </div>

          {/* Rows */}
          <div className="divide-y divide-slate-100 dark:divide-slate-800/80 relative">
            {states.map((st) => {
              const isPinned = pinnedIds.includes(st.board.id);
              const isOpen = st.status === 'open';
              const isExtendedOrAuction = st.status === 'auction' || st.status === 'extended';

              // Layer non-breaks first, then breaks on top
              const orderedSegments = [...st.bjtSegmentsToday].sort((a, b) => {
                if (a.kind === 'break' && b.kind !== 'break') return 1;
                if (a.kind !== 'break' && b.kind === 'break') return -1;
                return a.startMinBjt - b.startMinBjt;
              });

              return (
                <div
                  key={st.board.id}
                  className={`flex items-stretch group transition-colors ${
                    isOpen
                      ? 'bg-emerald-50/30 dark:bg-emerald-950/10 hover:bg-emerald-50/60 dark:hover:bg-emerald-950/20'
                      : 'hover:bg-slate-50/80 dark:hover:bg-slate-800/35'
                  }`}
                >
                  {/* Left label cell */}
                  <div className="w-56 shrink-0 px-3 py-2.5 border-r border-slate-200 dark:border-slate-800 flex items-center justify-between gap-2">
                    <button
                      type="button"
                      onClick={() => onSelectBoard(st.board.id)}
                      className="text-left min-w-0 flex-1 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-amber-500 rounded"
                    >
                      <div className="flex items-center gap-1.5">
                        <span
                          className={`inline-block w-1.5 h-1.5 shrink-0 rounded-xs ${
                            isOpen
                              ? 'bg-emerald-500'
                              : isExtendedOrAuction
                              ? 'bg-amber-500'
                              : st.status === 'break'
                              ? 'bg-sky-400'
                              : 'bg-slate-300 dark:bg-slate-700'
                          }`}
                        />
                        <span className="text-xs font-medium text-slate-900 dark:text-slate-100 truncate group-hover:text-amber-600 dark:group-hover:text-amber-400 transition-colors">
                          {st.board.shortName}
                        </span>
                      </div>
                      <div className="text-[11px] text-slate-500 dark:text-slate-400 truncate pl-3 mt-0.5">
                        {st.statusLabel}
                      </div>
                    </button>

                    <button
                      type="button"
                      onClick={() => onTogglePin(st.board.id)}
                      aria-label={isPinned ? `取消置顶 ${st.board.shortName}` : `置顶 ${st.board.shortName}`}
                      className={`p-1.5 rounded transition-colors shrink-0 ${
                        isPinned
                          ? 'text-amber-500 hover:text-amber-400'
                          : 'text-slate-300 dark:text-slate-700 hover:text-slate-500 dark:hover:text-slate-400'
                      }`}
                    >
                      <Star className="w-3.5 h-3.5" fill={isPinned ? 'currentColor' : 'none'} />
                    </button>
                  </div>

                  {/* Right 24h track */}
                  <div
                    onClick={handleTrackClick}
                    className="flex-1 relative h-12 cursor-pointer"
                  >
                    {/* Grid lines every 2 hours */}
                    {HOUR_TICKS.slice(1, -1).map((h) => (
                      <div
                        key={h}
                        style={{ left: `${(h / 24) * 100}%` }}
                        className={`absolute top-0 bottom-0 w-px pointer-events-none ${
                          h === 20
                            ? 'bg-amber-500/25 dark:bg-amber-400/20'
                            : 'bg-slate-100 dark:bg-slate-800/70'
                        }`}
                      />
                    ))}

                    {/* Session bars */}
                    {orderedSegments.map((seg, idx) => {
                      const leftPct = (seg.startMinBjt / 1440) * 100;
                      const widthPct = Math.max(0.35, ((seg.endMinBjt - seg.startMinBjt) / 1440) * 100);
                      const isActiveNow =
                        currentMinutesBjt >= seg.startMinBjt && currentMinutesBjt < seg.endMinBjt;

                      return (
                        <div
                          key={`${seg.ruleId}-${idx}`}
                          style={{ left: `${leftPct}%`, width: `${widthPct}%` }}
                          onMouseEnter={(e) => {
                            const rect = e.currentTarget.getBoundingClientRect();
                            setHovered({
                              boardName: st.board.shortName,
                              seg,
                              x: rect.left + rect.width / 2,
                              y: rect.top,
                            });
                          }}
                          onMouseLeave={() => setHovered(null)}
                          onClick={(e) => {
                            e.stopPropagation();
                            onSelectBoard(st.board.id);
                          }}
                          className={`absolute top-2.5 bottom-2.5 rounded-sm transition-opacity flex items-center overflow-hidden px-1.5 ${getSegmentClasses(
                            seg.kind,
                            isActiveNow,
                          )} ${seg.kind === 'break' ? 'z-10' : 'z-[5]'}`}
                        >
                          {widthPct > 8.5 && (
                            <span className="text-[10px] font-medium whitespace-nowrap truncate">
                              {seg.label}
                            </span>
                          )}
                        </div>
                      );
                    })}

                    {/* Current Beijing Time vertical cursor line */}
                    <div
                      style={{ left: `${cursorPct}%` }}
                      className={`absolute top-0 bottom-0 w-0.5 z-20 pointer-events-none ${
                        isLive ? 'bg-rose-500' : 'bg-amber-400'
                      }`}
                    />
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Floating tooltip */}
      {hovered && (
        <div
          style={{
            left: Math.min(window.innerWidth - 260, Math.max(16, hovered.x - 120)),
            top: Math.max(16, hovered.y - 84),
          }}
          className="fixed z-50 w-60 rounded-lg border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 shadow-xl p-3 pointer-events-none"
        >
          <div className="text-xs font-semibold text-slate-900 dark:text-slate-100 truncate">
            {hovered.boardName} · {hovered.seg.label}
          </div>
          <div className="mt-1.5 space-y-0.5 font-mono text-[11px] text-slate-600 dark:text-slate-300">
            <div>北京时间：{hovered.seg.bjtRangeText}</div>
            <div>当地时间：{hovered.seg.localRangeText}</div>
          </div>
          {hovered.seg.note && (
            <div className="mt-1.5 text-[11px] text-slate-500 dark:text-slate-400 leading-snug">
              {hovered.seg.note}
            </div>
          )}
        </div>
      )}
    </section>
  );
};
