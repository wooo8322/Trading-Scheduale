import React from 'react';
import { ChevronRight, Star } from 'lucide-react';
import { MarketRuntimeState, formatDuration } from '../utils/timeEngine';

interface MarketTableProps {
  states: MarketRuntimeState[];
  pinnedIds: string[];
  onTogglePin: (id: string) => void;
  onSelectBoard: (id: string) => void;
}

function getStatusTextClass(status: MarketRuntimeState['status']): string {
  switch (status) {
    case 'open':
      return 'text-emerald-600 dark:text-emerald-400 font-semibold';
    case 'auction':
      return 'text-amber-600 dark:text-amber-400 font-semibold';
    case 'extended':
      return 'text-sky-600 dark:text-sky-400 font-medium';
    case 'break':
      return 'text-slate-600 dark:text-slate-300 font-medium';
    default:
      return 'text-slate-400 dark:text-slate-500';
  }
}

function getStatusDotClass(status: MarketRuntimeState['status']): string {
  switch (status) {
    case 'open':
      return 'bg-emerald-500';
    case 'auction':
      return 'bg-amber-500';
    case 'extended':
      return 'bg-sky-500';
    case 'break':
      return 'bg-slate-400';
    default:
      return 'bg-slate-300 dark:bg-slate-700';
  }
}

export const MarketTable: React.FC<MarketTableProps> = ({
  states,
  pinnedIds,
  onTogglePin,
  onSelectBoard,
}) => {
  if (states.length === 0) {
    return (
      <div className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] py-14 px-6 text-center">
        <p className="text-sm font-medium text-slate-700 dark:text-slate-300">
          当前筛选条件下暂无匹配的交易盘口
        </p>
        <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
          可尝试切换状态筛选（如查看“全部盘口”）或清空搜索关键词。
        </p>
      </div>
    );
  }

  return (
    <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] overflow-hidden">
      <div className="px-5 py-4 border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900 dark:text-slate-100">
            盘口实时状态明细表
          </h2>
          <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
            点击任意一行查看该交易所完整竞价、日盘、午休、夜盘及定盘价时间节点
          </p>
        </div>
        <span className="text-xs font-mono text-slate-500 dark:text-slate-400 whitespace-nowrap">
          共 {states.length} 个盘口
        </span>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-left border-collapse min-w-[860px]">
          <thead>
            <tr className="border-b border-slate-200 dark:border-slate-800 bg-slate-50/70 dark:bg-slate-900/50 text-[12px] font-medium text-slate-500 dark:text-slate-400">
              <th className="py-3 pl-5 pr-3">盘口与核心品种</th>
              <th className="py-3 px-3">当前状态</th>
              <th className="py-3 px-3">对应北京时间窗口</th>
              <th className="py-3 px-3">交易所当地时间</th>
              <th className="py-3 px-3 text-right">倒计时 / 时段进度</th>
              <th className="py-3 pl-3 pr-5 text-right w-20">自选</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100 dark:divide-slate-800/80 text-sm">
            {states.map((st) => {
              const isPinned = pinnedIds.includes(st.board.id);
              const active = st.activeSession;
              const next = st.nextSession;

              return (
                <tr
                  key={st.board.id}
                  onClick={() => onSelectBoard(st.board.id)}
                  className="cursor-pointer hover:bg-slate-50 dark:hover:bg-slate-800/40 transition-colors"
                >
                  {/* Board & instruments (clean unboxed metadata with middle dot) */}
                  <td className="py-3.5 pl-5 pr-3">
                    <div className="font-medium text-slate-900 dark:text-slate-100 flex items-center gap-2">
                      <span>{st.board.name}</span>
                    </div>
                    <div className="text-xs text-slate-500 dark:text-slate-400 mt-0.5 truncate max-w-md">
                      {st.board.exchange} · {st.board.instruments}
                    </div>
                  </td>

                  {/* Status: explicit square indicator + text label */}
                  <td className="py-3.5 px-3 whitespace-nowrap">
                    <div className="flex items-center gap-2">
                      <span className={`inline-block w-2 h-2 rounded-xs shrink-0 ${getStatusDotClass(st.status)}`} />
                      <span className={`text-xs ${getStatusTextClass(st.status)}`}>
                        {st.statusLabel}
                      </span>
                    </div>
                  </td>

                  {/* Beijing time window */}
                  <td className="py-3.5 px-3 whitespace-nowrap">
                    {active ? (
                      <div>
                        <div className="font-mono text-xs text-slate-900 dark:text-slate-100">
                          {active.bjtRangeText}
                        </div>
                        <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                          当前时段：{active.rule.label}
                        </div>
                      </div>
                    ) : next ? (
                      <div>
                        <div className="font-mono text-xs text-slate-600 dark:text-slate-300">
                          下个：{next.bjtRangeText}
                        </div>
                        <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                          待开：{next.rule.label}
                        </div>
                      </div>
                    ) : (
                      <span className="text-xs text-slate-400">—</span>
                    )}
                  </td>

                  {/* Local exchange time */}
                  <td className="py-3.5 px-3 whitespace-nowrap">
                    <div className="font-mono text-xs text-slate-700 dark:text-slate-200">
                      {st.localTimeStr}
                    </div>
                    <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                      {st.localOffsetLabel}
                    </div>
                  </td>

                  {/* Countdown + progress */}
                  <td className="py-3.5 px-3 text-right whitespace-nowrap">
                    {active ? (
                      <div className="inline-flex flex-col items-end">
                        <span className="font-mono text-xs font-medium text-slate-900 dark:text-slate-100">
                          距结束 {formatDuration(active.remainingMs)}
                        </span>
                        <div className="w-24 h-1 bg-slate-200 dark:bg-slate-800 rounded-full overflow-hidden mt-1.5">
                          <div
                            style={{ width: `${active.progressPct}%` }}
                            className={`h-full ${
                              st.status === 'open'
                                ? 'bg-emerald-500'
                                : st.status === 'auction'
                                ? 'bg-amber-500'
                                : st.status === 'extended'
                                ? 'bg-sky-500'
                                : 'bg-slate-400'
                            }`}
                          />
                        </div>
                      </div>
                    ) : next ? (
                      <div className="font-mono text-xs text-slate-500 dark:text-slate-400">
                        距开盘 {formatDuration(next.startsInMs)}
                      </div>
                    ) : (
                      <span className="font-mono text-xs text-slate-400">—</span>
                    )}
                  </td>

                  {/* Pin & details */}
                  <td
                    className="py-3.5 pl-3 pr-5 text-right whitespace-nowrap"
                    onClick={(e) => e.stopPropagation()}
                  >
                    <div className="inline-flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() => onTogglePin(st.board.id)}
                        aria-label={isPinned ? '取消置顶' : '置顶自选'}
                        className={`p-1.5 rounded-md transition-colors ${
                          isPinned
                            ? 'text-amber-500 hover:bg-amber-500/10'
                            : 'text-slate-400 hover:text-slate-600 dark:hover:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800'
                        }`}
                      >
                        <Star className="w-4 h-4" fill={isPinned ? 'currentColor' : 'none'} />
                      </button>
                      <button
                        type="button"
                        onClick={() => onSelectBoard(st.board.id)}
                        aria-label="查看盘口详情"
                        className="p-1.5 rounded-md text-slate-400 hover:text-slate-700 dark:hover:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
                      >
                        <ChevronRight className="w-4 h-4" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </section>
  );
};
