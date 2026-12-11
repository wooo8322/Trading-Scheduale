import React, { useEffect } from 'react';
import { X, Star, Clock } from 'lucide-react';
import { MarketRuntimeState, formatDuration, pad2 } from '../utils/timeEngine';

interface MarketDetailDrawerProps {
  state: MarketRuntimeState | null;
  isPinned: boolean;
  onTogglePin: (id: string) => void;
  onClose: () => void;
}

export const MarketDetailDrawer: React.FC<MarketDetailDrawerProps> = ({
  state,
  isPinned,
  onTogglePin,
  onClose,
}) => {
  useEffect(() => {
    if (!state) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [state, onClose]);

  if (!state) return null;

  const { board, activeSession, nextSession } = state;

  return (
    <div className="fixed inset-0 z-50 flex justify-end">
      <div
        onClick={onClose}
        className="fixed inset-0 bg-slate-950/50 backdrop-blur-[1px]"
      />
      <aside
        role="dialog"
        aria-label={board.name}
        className="relative z-10 w-full max-w-lg bg-white dark:bg-[#0F172A] border-l border-slate-200 dark:border-slate-800 h-full overflow-y-auto flex flex-col"
      >
        {/* Header */}
        <div className="px-6 py-5 border-b border-slate-200 dark:border-slate-800 flex items-start justify-between gap-4">
          <div className="min-w-0">
            <div className="text-xs text-slate-500 dark:text-slate-400">
              {board.exchange} · {board.region}
            </div>
            <h3 className="text-lg font-semibold text-slate-900 dark:text-slate-100 mt-1">
              {board.name}
            </h3>
            <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
              {board.instruments}
            </p>
          </div>
          <div className="flex items-center gap-1.5 shrink-0">
            <button
              type="button"
              onClick={() => onTogglePin(board.id)}
              className={`p-2 rounded-lg border transition-colors ${
                isPinned
                  ? 'border-amber-500/40 bg-amber-500/10 text-amber-500'
                  : 'border-slate-200 dark:border-slate-800 text-slate-500 hover:text-slate-900 dark:hover:text-slate-100'
              }`}
              aria-label={isPinned ? '取消自选置顶' : '加入自选置顶'}
            >
              <Star className="w-4 h-4" fill={isPinned ? 'currentColor' : 'none'} />
            </button>
            <button
              type="button"
              onClick={onClose}
              className="p-2 rounded-lg border border-slate-200 dark:border-slate-800 text-slate-500 hover:text-slate-900 dark:hover:text-slate-100 transition-colors"
              aria-label="关闭详情"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </div>

        {/* Body */}
        <div className="p-6 space-y-6 flex-1">
          {/* Current status summary */}
          <div className="rounded-lg border border-slate-200 dark:border-slate-800 bg-slate-50/70 dark:bg-slate-900/60 p-4">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs text-slate-500 dark:text-slate-400">当前实时状态</span>
              <span className="font-mono text-xs text-slate-600 dark:text-slate-300">
                当地时间 {state.localTimeStr}
              </span>
            </div>
            <div className="mt-2 text-base font-semibold text-slate-900 dark:text-slate-100">
              {state.statusLabel}
            </div>
            {activeSession ? (
              <div className="mt-2 flex flex-wrap items-center justify-between gap-2 text-xs font-mono text-slate-600 dark:text-slate-300">
                <span>北京时间：{activeSession.bjtRangeText}</span>
                <span>剩余 {formatDuration(activeSession.remainingMs)}</span>
              </div>
            ) : nextSession ? (
              <div className="mt-2 flex flex-wrap items-center justify-between gap-2 text-xs font-mono text-slate-600 dark:text-slate-300">
                <span>下一时段：{nextSession.rule.label} ({nextSession.bjtRangeText})</span>
                <span>距开盘 {formatDuration(nextSession.startsInMs)}</span>
              </div>
            ) : null}
          </div>

          {/* Exchange rule summary */}
          <div>
            <h4 className="text-xs font-semibold text-slate-700 dark:text-slate-300 mb-2">
              交易时段规则与跨日说明
            </h4>
            <p className="text-sm text-slate-600 dark:text-slate-400 leading-relaxed">
              {board.ruleSummary}
            </p>
            <div className="mt-2 text-xs text-slate-500 dark:text-slate-400">
              当前时区：{state.localOffsetLabel}
            </div>
          </div>

          {/* Today's Beijing Time mapped segments */}
          <div>
            <h4 className="text-xs font-semibold text-slate-700 dark:text-slate-300 mb-2.5 flex items-center gap-1.5">
              <Clock className="w-3.5 h-3.5 text-slate-400" />
              <span>当日北京时间映射分段</span>
            </h4>
            {state.bjtSegmentsToday.length === 0 ? (
              <div className="rounded-lg border border-slate-200 dark:border-slate-800 p-4 text-xs text-slate-500 dark:text-slate-400">
                该北京时间日期无交易时段安排（周末或休市日）。
              </div>
            ) : (
              <div className="divide-y divide-slate-100 dark:divide-slate-800 rounded-lg border border-slate-200 dark:border-slate-800 overflow-hidden">
                {state.bjtSegmentsToday.map((seg, i) => (
                  <div
                    key={`${seg.ruleId}-${i}`}
                    className="px-4 py-3 flex items-center justify-between gap-4 bg-white dark:bg-slate-900/40"
                  >
                    <div>
                      <div className="text-xs font-medium text-slate-900 dark:text-slate-100">
                        {seg.label}
                      </div>
                      {seg.note && (
                        <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                          {seg.note}
                        </div>
                      )}
                    </div>
                    <div className="text-right font-mono shrink-0">
                      <div className="text-xs text-slate-900 dark:text-slate-100">
                        {seg.bjtRangeText}
                      </div>
                      <div className="text-[11px] text-slate-500 dark:text-slate-400">
                        当地 {seg.localRangeText}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* Full rule table */}
          <div>
            <h4 className="text-xs font-semibold text-slate-700 dark:text-slate-300 mb-2.5">
              交易所标准时段模板（{board.timezoneLabel}）
            </h4>
            <div className="divide-y divide-slate-100 dark:divide-slate-800 rounded-lg border border-slate-200 dark:border-slate-800 overflow-hidden">
              {board.sessions.map((rule) => {
                const startStr = `${pad2(rule.startLocal[0])}:${pad2(rule.startLocal[1])}`;
                const endStr = `${pad2(rule.endLocal[0])}:${pad2(rule.endLocal[1])}`;
                const crosses =
                  rule.endLocal[0] * 60 + rule.endLocal[1] <=
                  rule.startLocal[0] * 60 + rule.startLocal[1];
                return (
                  <div
                    key={rule.id}
                    className="px-4 py-2.5 flex items-center justify-between gap-3 text-xs bg-white dark:bg-slate-900/40"
                  >
                    <span className="text-slate-700 dark:text-slate-200 font-medium">
                      {rule.label}
                    </span>
                    <span className="font-mono text-slate-600 dark:text-slate-300">
                      {startStr} - {crosses ? `次日 ${endStr}` : endStr}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Key milestones if available */}
          {board.milestones && board.milestones.length > 0 && (
            <div>
              <h4 className="text-xs font-semibold text-slate-700 dark:text-slate-300 mb-2.5">
                关键定价与流动性节点
              </h4>
              <div className="space-y-2">
                {board.milestones.map((m) => (
                  <div
                    key={m.label}
                    className="rounded-lg border border-slate-200 dark:border-slate-800 p-3 flex items-start justify-between gap-3"
                  >
                    <div>
                      <div className="text-xs font-medium text-slate-900 dark:text-slate-100">
                        {m.label}
                      </div>
                      <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                        {m.description}
                      </div>
                    </div>
                    <span className="font-mono text-xs text-amber-600 dark:text-amber-400 shrink-0">
                      {m.localTime}
                    </span>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </aside>
    </div>
  );
};
