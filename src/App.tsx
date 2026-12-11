import React, { useEffect, useMemo, useState } from 'react';
import {
  Calendar,
  Check,
  ChevronRight,
  Clock,
  Copy,
  Download,
  LayoutGrid,
  Menu,
  Moon,
  Play,
  RotateCcw,
  Search,
  Star,
  Sun,
  Terminal,
  X,
} from 'lucide-react';
import {
  CATEGORY_LABELS,
  MARKET_BOARDS,
  MarketCategory,
} from './data/markets';
import {
  WEEKDAY_CN,
  buildSimulatedBjtUtcMs,
  evaluateMarketBoard,
  formatDuration,
  formatHMS,
  formatUtcOffsetLabel,
  getBjtDayBounds,
  getTimezoneOffsetMinutes,
  pad2,
} from './utils/timeEngine';
import { TimelineMatrix } from './components/TimelineMatrix';
import { MarketTable } from './components/MarketTable';
import { MarketDetailDrawer } from './components/MarketDetailDrawer';
import { FinancialCalendar } from './components/FinancialCalendar';
import { formatEventDateHeader, getUpcomingEvents } from './data/calendarEvents';

type StatusFilter = 'all' | 'open' | 'active-plus' | 'pinned';
type WorkspaceView = 'markets' | 'calendar';

const DEFAULT_PINNED = [
  'sge-gold',
  'shfe-precious-crude',
  'london-lbma-gold',
  'comex-gold-pit',
  'us-equities',
];

const QUICK_JUMPS = [
  { label: '09:00 亚洲早盘', minute: 9 * 60 },
  { label: '15:00 欧洲接力', minute: 15 * 60 },
  { label: '20:00 上海黄金夜盘', minute: 20 * 60 },
  { label: '21:00 国内期货夜盘', minute: 21 * 60 },
  { label: '22:30 美股开盘', minute: 22 * 60 + 30 },
  { label: '01:00 深夜重叠期', minute: 1 * 60 },
];

export default function App() {
  // Real-time ticker (1s)
  const [realNowMs, setRealNowMs] = useState<number>(() => Date.now());
  useEffect(() => {
    const id = window.setInterval(() => {
      setRealNowMs(Date.now());
    }, 1000);
    return () => window.clearInterval(id);
  }, []);

  // Theme state (default dark, synced to html.dark)
  const [theme, setTheme] = useState<'dark' | 'light'>(() => {
    const saved = localStorage.getItem('mkt-clock-theme');
    return saved === 'light' ? 'light' : 'dark';
  });

  useEffect(() => {
    const root = document.documentElement;
    if (theme === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
    localStorage.setItem('mkt-clock-theme', theme);
  }, [theme]);

  // Pinned watchlist
  const [pinnedIds, setPinnedIds] = useState<string[]>(() => {
    try {
      const raw = localStorage.getItem('mkt-clock-pinned');
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch {
      // ignore storage errors
    }
    return DEFAULT_PINNED;
  });

  useEffect(() => {
    try {
      localStorage.setItem('mkt-clock-pinned', JSON.stringify(pinnedIds));
    } catch {
      // ignore storage errors
    }
  }, [pinnedIds]);

  const handleTogglePin = (id: string) => {
    setPinnedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id],
    );
  };

  // Live vs Simulated Beijing Time
  const [isLive, setIsLive] = useState<boolean>(true);
  const [simWeekday, setSimWeekday] = useState<number>(() => {
    return getBjtDayBounds(Date.now()).bjtParts.weekday;
  });
  const [simMinute, setSimMinute] = useState<number>(() => {
    const p = getBjtDayBounds(Date.now()).bjtParts;
    return p.hour * 60 + p.minute;
  });

  // Filters & navigation
  const [activeView, setActiveView] = useState<WorkspaceView>('markets');
  const [selectedCategory, setSelectedCategory] = useState<MarketCategory | 'all'>('all');
  const [statusFilter, setStatusFilter] = useState<StatusFilter>('all');
  const [searchQuery, setSearchQuery] = useState<string>('');
  const [selectedBoardId, setSelectedBoardId] = useState<string | null>(null);
  const [mobileMenuOpen, setMobileMenuOpen] = useState<boolean>(false);
  const [exportModalOpen, setExportModalOpen] = useState<boolean>(false);
  const [copiedCmd, setCopiedCmd] = useState<boolean>(false);

  const effectiveUtcMs = useMemo(() => {
    if (isLive) return realNowMs;
    return buildSimulatedBjtUtcMs(realNowMs, simWeekday, simMinute);
  }, [isLive, realNowMs, simWeekday, simMinute]);

  const { bjtParts, dayStartUtcMs, dayEndUtcMs, minutesSinceMidnight } = useMemo(
    () => getBjtDayBounds(effectiveUtcMs),
    [effectiveUtcMs],
  );

  // Evaluate all market boards
  const allStates = useMemo(() => {
    return MARKET_BOARDS.map((board) =>
      evaluateMarketBoard(board, effectiveUtcMs, dayStartUtcMs, dayEndUtcMs),
    );
  }, [effectiveUtcMs, dayStartUtcMs, dayEndUtcMs]);

  // Sort states: pinned first, then priority
  const sortedStates = useMemo(() => {
    return [...allStates].sort((a, b) => {
      const aPin = pinnedIds.includes(a.board.id) ? 0 : 1;
      const bPin = pinnedIds.includes(b.board.id) ? 0 : 1;
      if (aPin !== bPin) return aPin - bPin;
      return a.board.priority - b.board.priority;
    });
  }, [allStates, pinnedIds]);

  // Filtered states for timeline & table
  const filteredStates = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return sortedStates.filter((st) => {
      if (selectedCategory !== 'all' && st.board.category !== selectedCategory) {
        return false;
      }
      if (statusFilter === 'open' && st.status !== 'open') {
        return false;
      }
      if (
        statusFilter === 'active-plus' &&
        st.status !== 'open' &&
        st.status !== 'auction' &&
        st.status !== 'extended'
      ) {
        return false;
      }
      if (statusFilter === 'pinned' && !pinnedIds.includes(st.board.id)) {
        return false;
      }
      if (q) {
        const hay = `${st.board.name} ${st.board.shortName} ${st.board.exchange} ${st.board.instruments} ${st.statusLabel}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });
  }, [sortedStates, selectedCategory, statusFilter, pinnedIds, searchQuery]);

  // Active boards right now (across all boards, ignoring category filter for the global focal strip)
  const activeBoardsNow = useMemo(() => {
    return sortedStates.filter(
      (st) => st.status === 'open' || st.status === 'auction' || st.status === 'extended',
    );
  }, [sortedStates]);

  const openCount = useMemo(
    () => allStates.filter((s) => s.status === 'open').length,
    [allStates],
  );
  const transitionCount = useMemo(
    () =>
      allStates.filter((s) => s.status === 'auction' || s.status === 'extended').length,
    [allStates],
  );

  const sgeState = allStates.find((s) => s.board.id === 'sge-gold');
  const shfeGoldState = allStates.find((s) => s.board.id === 'shfe-precious-crude');

  const usDstLabel = useMemo(
    () =>
      formatUtcOffsetLabel(
        getTimezoneOffsetMinutes(effectiveUtcMs, 'America/New_York'),
        'America/New_York',
      ),
    [effectiveUtcMs],
  );
  const ukDstLabel = useMemo(
    () =>
      formatUtcOffsetLabel(
        getTimezoneOffsetMinutes(effectiveUtcMs, 'Europe/London'),
        'Europe/London',
      ),
    [effectiveUtcMs],
  );

  const handleJumpToTime = (minute: number, weekday?: number) => {
    const targetDay =
      weekday !== undefined
        ? weekday
        : isLive
        ? bjtParts.weekday
        : simWeekday;
    setSimWeekday(targetDay);
    setSimMinute(minute);
    setIsLive(false);
  };

  const handleResetLive = () => {
    const nowBjt = getBjtDayBounds(Date.now()).bjtParts;
    setSimWeekday(nowBjt.weekday);
    setSimMinute(nowBjt.hour * 60 + nowBjt.minute);
    setIsLive(true);
  };

  const selectedState = useMemo(
    () => allStates.find((s) => s.board.id === selectedBoardId) ?? null,
    [allStates, selectedBoardId],
  );

  const pinnedStates = useMemo(
    () => allStates.filter((s) => pinnedIds.includes(s.board.id)),
    [allStates, pinnedIds],
  );

  const upcomingEvents = useMemo(
    () => getUpcomingEvents(realNowMs, 3),
    [realNowMs],
  );

  const handleSimulateFromCalendar = (weekday: number, minuteOfDay: number) => {
    handleJumpToTime(minuteOfDay, weekday);
    setActiveView('markets');
  };

  const sidebarContent = (
    <div className="flex flex-col h-full">
      {/* Brand zone (single clean title) */}
      <div className="px-5 h-16 flex items-center justify-between border-b border-slate-200 dark:border-slate-800 shrink-0">
        <span className="text-base font-bold tracking-tight text-slate-900 dark:text-slate-100 whitespace-nowrap">
          盘口时序台
        </span>
        <button
          type="button"
          onClick={() => setMobileMenuOpen(false)}
          className="lg:hidden p-1.5 rounded-md text-slate-500 hover:text-slate-900 dark:hover:text-slate-100"
          aria-label="关闭侧边栏"
        >
          <X className="w-4 h-4" />
        </button>
      </div>

      {/* Primary View Switcher */}
      <div className="px-4 pt-4 pb-2 space-y-1">
        <div className="px-2.5 pb-1.5 text-[11px] font-medium text-slate-400 dark:text-slate-500">
          功能视图
        </div>
        <button
          type="button"
          onClick={() => {
            setActiveView('markets');
            setMobileMenuOpen(false);
          }}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-xs font-medium transition-colors whitespace-nowrap ${
            activeView === 'markets'
              ? 'bg-amber-500 text-slate-950 font-semibold'
              : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800/70'
          }`}
        >
          <LayoutGrid className="w-3.5 h-3.5 shrink-0" />
          <span>盘口开盘矩阵</span>
        </button>
        <button
          type="button"
          onClick={() => {
            setActiveView('calendar');
            setMobileMenuOpen(false);
          }}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-xs font-medium transition-colors whitespace-nowrap ${
            activeView === 'calendar'
              ? 'bg-amber-500 text-slate-950 font-semibold'
              : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800/70'
          }`}
        >
          <Calendar className="w-3.5 h-3.5 shrink-0" />
          <span>金融日历与休市</span>
        </button>
      </div>

      {/* Category navigation */}
      <div className="p-4 pt-2 space-y-1 border-t border-slate-100 dark:border-slate-800/70">
        <div className="px-2.5 pb-1.5 text-[11px] font-medium text-slate-400 dark:text-slate-500">
          市场维度分类
        </div>
        {(Object.keys(CATEGORY_LABELS) as (MarketCategory | 'all')[]).map((cat) => {
          const isActive = activeView === 'markets' && selectedCategory === cat;
          const count =
            cat === 'all'
              ? MARKET_BOARDS.length
              : MARKET_BOARDS.filter((b) => b.category === cat).length;
          return (
            <button
              key={cat}
              type="button"
              onClick={() => {
                setSelectedCategory(cat);
                setActiveView('markets');
                setMobileMenuOpen(false);
              }}
              className={`w-full flex items-center justify-between px-3 py-2 rounded-lg text-xs font-medium transition-colors whitespace-nowrap ${
                isActive
                  ? 'bg-slate-900 text-white dark:bg-slate-100 dark:text-slate-950'
                  : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800/70'
              }`}
            >
              <span className="truncate">{CATEGORY_LABELS[cat]}</span>
              <span
                className={`font-mono text-[11px] ${
                  isActive
                    ? 'text-slate-300 dark:text-slate-600'
                    : 'text-slate-400 dark:text-slate-500'
                }`}
              >
                {count}
              </span>
            </button>
          );
        })}
      </div>

      {/* Pinned watchlist */}
      <div className="px-4 py-3 border-t border-slate-200 dark:border-slate-800 flex-1 overflow-y-auto">
        <div className="px-2.5 pb-2 flex items-center justify-between text-[11px] font-medium text-slate-400 dark:text-slate-500">
          <span>自选关注盘口</span>
          <span className="font-mono">{pinnedStates.length}</span>
        </div>
        {pinnedStates.length === 0 ? (
          <div className="px-2.5 py-3 text-xs text-slate-500 dark:text-slate-400">
            点击盘口旁星标即可置顶常用交易时段。
          </div>
        ) : (
          <div className="space-y-1">
            {pinnedStates.map((st) => (
              <button
                key={st.board.id}
                type="button"
                onClick={() => {
                  setSelectedBoardId(st.board.id);
                  setMobileMenuOpen(false);
                }}
                className="w-full text-left px-2.5 py-2 rounded-lg hover:bg-slate-100 dark:hover:bg-slate-800/70 transition-colors"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="text-xs font-medium text-slate-800 dark:text-slate-200 truncate">
                    {st.board.shortName}
                  </span>
                  <span
                    className={`inline-block w-1.5 h-1.5 rounded-xs shrink-0 ${
                      st.status === 'open'
                        ? 'bg-emerald-500'
                        : st.status === 'auction'
                        ? 'bg-amber-500'
                        : st.status === 'extended'
                        ? 'bg-sky-500'
                        : 'bg-slate-300 dark:bg-slate-700'
                    }`}
                  />
                </div>
                <div className="text-[11px] text-slate-500 dark:text-slate-400 truncate mt-0.5">
                  {st.statusLabel}
                </div>
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Bottom theme & DST reference */}
      <div className="p-4 border-t border-slate-200 dark:border-slate-800 space-y-3 shrink-0">
        <div className="text-[11px] text-slate-500 dark:text-slate-400 space-y-1">
          <div>{usDstLabel}</div>
          <div>{ukDstLabel}</div>
        </div>
        <button
          type="button"
          onClick={() => setTheme((t) => (t === 'dark' ? 'light' : 'dark'))}
          className="w-full flex items-center justify-between px-3 py-2 rounded-lg border border-slate-200 dark:border-slate-800 text-xs font-medium text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800/70 transition-colors whitespace-nowrap"
        >
          <span>{theme === 'dark' ? '切换浅色界面' : '切换深色终端'}</span>
          {theme === 'dark' ? <Sun className="w-3.5 h-3.5" /> : <Moon className="w-3.5 h-3.5" />}
        </button>
        <button
          type="button"
          onClick={() => {
            setExportModalOpen(true);
            setMobileMenuOpen(false);
          }}
          className="w-full flex items-center justify-between px-3 py-2 rounded-lg bg-slate-900 text-white dark:bg-slate-800 dark:text-slate-100 hover:bg-slate-800 dark:hover:bg-slate-700 text-xs font-medium transition-colors whitespace-nowrap"
        >
          <span>下载离线版 / 本地部署</span>
          <Download className="w-3.5 h-3.5" />
        </button>
      </div>
    </div>
  );

  return (
    <div className="min-h-screen flex bg-slate-50 dark:bg-[#0A0E17] text-slate-900 dark:text-slate-100">
      {/* Desktop Sidebar */}
      <aside className="hidden lg:block w-64 shrink-0 border-r border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0F172A] sticky top-0 h-screen">
        {sidebarContent}
      </aside>

      {/* Mobile Sidebar Drawer */}
      {mobileMenuOpen && (
        <div className="fixed inset-0 z-50 lg:hidden flex">
          <div
            onClick={() => setMobileMenuOpen(false)}
            className="fixed inset-0 bg-slate-950/60"
          />
          <aside className="relative z-10 w-64 bg-white dark:bg-[#0F172A] border-r border-slate-200 dark:border-slate-800 h-full">
            {sidebarContent}
          </aside>
        </div>
      )}

      {/* Main Content */}
      <div className="flex-1 min-w-0 flex flex-col">
        {/* Top Header */}
        <header className="h-16 px-4 sm:px-6 border-b border-slate-200 dark:border-slate-800 bg-white/80 dark:bg-[#0F172A]/80 backdrop-blur-sm sticky top-0 z-30 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setMobileMenuOpen(true)}
              className="lg:hidden p-2 rounded-lg border border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-300"
              aria-label="打开菜单"
            >
              <Menu className="w-4 h-4" />
            </button>
            <h1 className="text-sm sm:text-base font-semibold text-slate-900 dark:text-slate-100 truncate">
              {activeView === 'calendar'
                ? '金融日历与休市安排 · 北京时间对照'
                : '全球盘口开盘监控 · 北京时间对照'}
            </h1>
          </div>

          <div className="flex items-center gap-3 shrink-0">
            {activeView === 'markets' && (
              <div className="relative hidden sm:block">
                <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="搜索黄金、夜盘、A50、美股..."
                  className="w-56 md:w-64 pl-8 pr-3 py-1.5 text-xs rounded-lg border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-slate-100 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-amber-500/50"
                />
              </div>
            )}

            <button
              type="button"
              onClick={() =>
                setActiveView((v) => (v === 'markets' ? 'calendar' : 'markets'))
              }
              className="px-3 py-2 rounded-lg border border-slate-200 dark:border-slate-700 text-xs font-medium text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors whitespace-nowrap shrink-0 inline-flex items-center gap-1.5"
            >
              {activeView === 'markets' ? (
                <>
                  <Calendar className="w-3.5 h-3.5 text-amber-500" />
                  <span>金融日历</span>
                </>
              ) : (
                <>
                  <LayoutGrid className="w-3.5 h-3.5 text-amber-500" />
                  <span>返回盘口矩阵</span>
                </>
              )}
            </button>

            {isLive ? (
              <button
                type="button"
                onClick={() => {
                  handleJumpToTime(20 * 60);
                  setActiveView('markets');
                }}
                className="hidden sm:inline-flex px-3.5 py-2 rounded-lg text-xs font-medium bg-amber-500 hover:bg-amber-400 text-slate-950 transition-colors whitespace-nowrap shrink-0"
              >
                预览 20:00 上海黄金夜盘
              </button>
            ) : (
              <button
                type="button"
                onClick={handleResetLive}
                className="px-3.5 py-2 rounded-lg text-xs font-medium bg-emerald-600 hover:bg-emerald-500 text-white transition-colors whitespace-nowrap shrink-0 inline-flex items-center gap-1.5"
              >
                <RotateCcw className="w-3.5 h-3.5" />
                <span>恢复实时北京时间</span>
              </button>
            )}
          </div>
        </header>

        {/* Main Workspace Viewport */}
        <main className="flex-1 p-4 sm:p-6 space-y-6 max-w-[1440px] w-full mx-auto">
          {activeView === 'calendar' ? (
            <FinancialCalendar
              currentBjtYear={bjtParts.year}
              currentBjtMonth={bjtParts.month}
              currentBjtDay={bjtParts.day}
              onSimulateAtEvent={handleSimulateFromCalendar}
            />
          ) : (
            <>
              {/* Mobile search input */}
              <div className="sm:hidden relative">
                <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="搜索黄金、夜盘、A50、美股..."
                  className="w-full pl-8 pr-3 py-2 text-xs rounded-lg border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 text-slate-900 dark:text-slate-100 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-amber-500/50"
                />
              </div>

          {/* Top Control & Master Clock Panel */}
          <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] p-5 sm:p-6">
            <div className="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
              {/* Left: Master Beijing Clock + Time-Travel Controls */}
              <div className="xl:col-span-7 space-y-4">
                <div className="flex flex-wrap items-baseline justify-between gap-4">
                  <div>
                    <div className="text-xs text-slate-500 dark:text-slate-400 flex items-center gap-2">
                      <Clock className="w-3.5 h-3.5 text-amber-500" />
                      <span>
                        {isLive ? '当前北京时间 (UTC+8 · 实时)' : '北京时间时段推演模式'}
                      </span>
                    </div>
                    <div className="mt-1.5 flex flex-wrap items-baseline gap-3">
                      <span className="font-mono text-3xl sm:text-4xl font-bold tracking-tight text-slate-900 dark:text-slate-50">
                        {formatHMS(bjtParts)}
                      </span>
                      <span className="font-mono text-sm text-slate-500 dark:text-slate-400">
                        {bjtParts.year}-{pad2(bjtParts.month)}-{pad2(bjtParts.day)}{' '}
                        {WEEKDAY_CN[bjtParts.weekday]}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Time scrubber & Weekday selector */}
                <div className="pt-3 border-t border-slate-100 dark:border-slate-800 space-y-3">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="text-xs font-medium text-slate-600 dark:text-slate-300">
                      推演星期与时刻
                    </span>
                    <div className="flex flex-wrap items-center gap-1">
                      {[1, 2, 3, 4, 5, 6, 0].map((wd) => {
                        const activeWd = bjtParts.weekday === wd;
                        return (
                          <button
                            key={wd}
                            type="button"
                            onClick={() => {
                              const min = isLive
                                ? bjtParts.hour * 60 + bjtParts.minute
                                : simMinute;
                              handleJumpToTime(min, wd);
                            }}
                            className={`px-2 py-1 rounded text-[11px] font-medium transition-colors whitespace-nowrap ${
                              activeWd
                                ? 'bg-slate-900 text-white dark:bg-slate-100 dark:text-slate-950'
                                : 'text-slate-500 dark:text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800'
                            }`}
                          >
                            {WEEKDAY_CN[wd]}
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  <div className="flex items-center gap-3">
                    <input
                      type="range"
                      min={0}
                      max={1439}
                      value={Math.floor(minutesSinceMidnight)}
                      onChange={(e) => handleJumpToTime(Number(e.target.value))}
                      aria-label="推演北京时间滑块"
                      className="w-full accent-amber-500 cursor-pointer h-1.5 bg-slate-200 dark:bg-slate-800 rounded-lg"
                    />
                    <span className="font-mono text-xs text-slate-600 dark:text-slate-300 w-12 text-right shrink-0">
                      {pad2(bjtParts.hour)}:{pad2(bjtParts.minute)}
                    </span>
                  </div>

                  {/* Quick Jump Presets */}
                  <div className="flex flex-wrap items-center gap-1.5">
                    {QUICK_JUMPS.map((preset) => (
                      <button
                        key={preset.label}
                        type="button"
                        onClick={() => handleJumpToTime(preset.minute)}
                        className="px-2.5 py-1 rounded-md border border-slate-200 dark:border-slate-800 text-[11px] font-medium text-slate-600 dark:text-slate-300 hover:border-amber-500/50 hover:text-amber-600 dark:hover:text-amber-400 transition-colors whitespace-nowrap"
                      >
                        {preset.label}
                      </button>
                    ))}
                  </div>
                </div>
              </div>

              {/* Right: Key Quantitative Market Focus */}
              <div className="xl:col-span-5 grid grid-cols-1 sm:grid-cols-3 xl:grid-cols-1 gap-3 xl:border-l xl:border-slate-200 xl:dark:border-slate-800 xl:pl-6">
                <div className="flex items-center justify-between py-2 border-b border-slate-100 dark:border-slate-800/80">
                  <div>
                    <div className="text-xs text-slate-500 dark:text-slate-400">正在连续交易</div>
                    <div className="text-xs text-slate-400 dark:text-slate-500 mt-0.5">
                      竞价 / 盘前盘后另计 {transitionCount} 个
                    </div>
                  </div>
                  <div className="font-mono text-2xl font-bold text-emerald-600 dark:text-emerald-400">
                    {openCount}
                  </div>
                </div>

                {/* SGE Shanghai Gold Night Session Anchor */}
                <button
                  type="button"
                  onClick={() => setSelectedBoardId('sge-gold')}
                  className="text-left py-2 border-b border-slate-100 dark:border-slate-800/80 hover:bg-slate-50 dark:hover:bg-slate-800/40 rounded px-2 -mx-2 transition-colors"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-xs font-medium text-slate-800 dark:text-slate-200">
                      上金所 · 上海黄金 (SGE)
                    </span>
                    <span
                      className={`text-xs font-medium ${
                        sgeState?.status === 'open'
                          ? 'text-emerald-600 dark:text-emerald-400'
                          : sgeState?.status === 'auction'
                          ? 'text-amber-600 dark:text-amber-400'
                          : 'text-slate-500 dark:text-slate-400'
                      }`}
                    >
                      {sgeState?.statusLabel}
                    </span>
                  </div>
                  <div className="mt-1 font-mono text-[11px] text-slate-500 dark:text-slate-400 flex items-center justify-between gap-2">
                    <span>夜盘窗口 20:00–次日02:30</span>
                    <span>
                      {sgeState?.activeSession
                        ? `剩 ${formatDuration(sgeState.activeSession.remainingMs)}`
                        : sgeState?.nextSession
                        ? `距${sgeState.nextSession.rule.label} ${formatDuration(
                            sgeState.nextSession.startsInMs,
                          )}`
                        : '休市'}
                    </span>
                  </div>
                </button>

                {/* SHFE Gold/Silver/Crude Night Session Anchor */}
                <button
                  type="button"
                  onClick={() => setSelectedBoardId('shfe-precious-crude')}
                  className="text-left py-2 hover:bg-slate-50 dark:hover:bg-slate-800/40 rounded px-2 -mx-2 transition-colors"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-xs font-medium text-slate-800 dark:text-slate-200">
                      上期所 · 沪金/沪银/原油夜盘
                    </span>
                    <span
                      className={`text-xs font-medium ${
                        shfeGoldState?.status === 'open'
                          ? 'text-emerald-600 dark:text-emerald-400'
                          : shfeGoldState?.status === 'auction'
                          ? 'text-amber-600 dark:text-amber-400'
                          : 'text-slate-500 dark:text-slate-400'
                      }`}
                    >
                      {shfeGoldState?.statusLabel}
                    </span>
                  </div>
                  <div className="mt-1 font-mono text-[11px] text-slate-500 dark:text-slate-400 flex items-center justify-between gap-2">
                    <span>夜盘窗口 21:00–次日02:30</span>
                    <span>
                      {shfeGoldState?.activeSession
                        ? `剩 ${formatDuration(shfeGoldState.activeSession.remainingMs)}`
                        : shfeGoldState?.nextSession
                        ? `距${shfeGoldState.nextSession.rule.label} ${formatDuration(
                            shfeGoldState.nextSession.startsInMs,
                          )}`
                        : '休市'}
                    </span>
                  </div>
                </button>
              </div>
            </div>
          </section>

          {/* Active Boards Right Now Strip */}
          <section className="space-y-3">
            <div className="flex items-center justify-between gap-4">
              <h2 className="text-sm font-semibold text-slate-900 dark:text-slate-100">
                当前时刻正在开盘的盘口（{activeBoardsNow.length}）
              </h2>
              <span className="text-xs text-slate-500 dark:text-slate-400">
                含连续交易、集合竞价与美股盘前盘后 · 点击卡片查看详细时段
              </span>
            </div>

            {activeBoardsNow.length === 0 ? (
              <div className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] p-6 flex flex-wrap items-center justify-between gap-4">
                <div>
                  <div className="text-sm font-medium text-slate-800 dark:text-slate-200">
                    当前时刻全球主要交易盘口均处于休市阶段
                  </div>
                  <div className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                    周六凌晨 05:15 后至周一清晨全球股票与商品交易所进入周末休市，可点击右侧按钮推演交易时段。
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => handleJumpToTime(20 * 60, 1)}
                  className="px-3.5 py-2 rounded-lg text-xs font-medium bg-amber-500 hover:bg-amber-400 text-slate-950 transition-colors whitespace-nowrap"
                >
                  查看周一 20:00 上海黄金夜盘
                </button>
              </div>
            ) : (
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3">
                {activeBoardsNow.map((st) => {
                  const isPinned = pinnedIds.includes(st.board.id);
                  const active = st.activeSession!;
                  return (
                    <div
                      key={st.board.id}
                      onClick={() => setSelectedBoardId(st.board.id)}
                      className="cursor-pointer rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] hover:border-slate-300 dark:hover:border-slate-700 p-4 transition-colors flex flex-col justify-between"
                    >
                      <div>
                        <div className="flex items-start justify-between gap-2">
                          <div className="min-w-0">
                            <div className="text-xs text-slate-500 dark:text-slate-400 truncate">
                              {st.board.exchange}
                            </div>
                            <div className="text-sm font-semibold text-slate-900 dark:text-slate-100 truncate mt-0.5">
                              {st.board.shortName}
                            </div>
                          </div>
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              handleTogglePin(st.board.id);
                            }}
                            aria-label={isPinned ? '取消自选' : '加入自选'}
                            className={`p-1 rounded transition-colors shrink-0 ${
                              isPinned
                                ? 'text-amber-500'
                                : 'text-slate-300 dark:text-slate-700 hover:text-slate-500'
                            }`}
                          >
                            <Star className="w-3.5 h-3.5" fill={isPinned ? 'currentColor' : 'none'} />
                          </button>
                        </div>

                        <div className="mt-2.5 flex items-center gap-2 text-xs">
                          <span
                            className={`inline-block w-2 h-2 rounded-xs shrink-0 ${
                              st.status === 'open'
                                ? 'bg-emerald-500'
                                : st.status === 'auction'
                                ? 'bg-amber-500'
                                : 'bg-sky-500'
                            }`}
                          />
                          <span
                            className={
                              st.status === 'open'
                                ? 'font-semibold text-emerald-600 dark:text-emerald-400'
                                : st.status === 'auction'
                                ? 'font-semibold text-amber-600 dark:text-amber-400'
                                : 'font-medium text-sky-600 dark:text-sky-400'
                            }
                          >
                            {st.statusLabel}
                          </span>
                        </div>
                      </div>

                      <div className="mt-3 pt-2.5 border-t border-slate-100 dark:border-slate-800/80 flex items-center justify-between gap-2 font-mono text-[11px] text-slate-500 dark:text-slate-400">
                        <span>{active.bjtRangeText}</span>
                        <span className="text-slate-800 dark:text-slate-200 font-medium">
                          剩 {formatDuration(active.remainingMs)}
                        </span>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </section>

          {/* Upcoming Financial Calendar Strip */}
          <section className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#111827] overflow-hidden">
            <div className="px-5 py-3.5 border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-4">
              <div className="flex items-center gap-2">
                <Calendar className="w-4 h-4 text-amber-500" />
                <h2 className="text-sm font-semibold text-slate-900 dark:text-slate-100">
                  近期重点金融日历（北京时间）
                </h2>
              </div>
              <button
                type="button"
                onClick={() => setActiveView('calendar')}
                className="text-xs font-medium text-amber-600 dark:text-amber-400 hover:underline inline-flex items-center gap-1 whitespace-nowrap"
              >
                <span>查看完整金融日历</span>
                <ChevronRight className="w-3.5 h-3.5" />
              </button>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-3 divide-y md:divide-y-0 md:divide-x divide-slate-100 dark:divide-slate-800">
              {upcomingEvents.map((ev) => (
                <div
                  key={ev.id}
                  className="p-4 flex flex-col justify-between gap-3 hover:bg-slate-50/70 dark:hover:bg-slate-800/30 transition-colors"
                >
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between gap-2 text-xs">
                      <span className="font-mono font-semibold text-slate-800 dark:text-slate-200">
                        {formatEventDateHeader(ev.bjtDateStr)} · {ev.bjtTimeStr}
                      </span>
                      <span
                        className={`text-[11px] font-medium ${
                          ev.impact === 'high'
                            ? 'text-rose-600 dark:text-rose-400'
                            : 'text-amber-600 dark:text-amber-400'
                        }`}
                      >
                        {ev.impact === 'high' ? '高冲击' : '中冲击'}
                      </span>
                    </div>
                    <div className="text-xs font-semibold text-slate-900 dark:text-slate-100 leading-snug">
                      {ev.title}
                    </div>
                    <div className="text-[11px] text-slate-500 dark:text-slate-400 truncate">
                      关联：{ev.affectedMarkets.join(' · ')}
                    </div>
                  </div>
                  <div className="flex items-center justify-between gap-2 pt-1">
                    <span className="font-mono text-[11px] text-slate-400">
                      {ev.localTimeDesc}
                    </span>
                    <button
                      type="button"
                      onClick={() =>
                        handleSimulateFromCalendar(
                          ev.bjtWeekday,
                          ev.allDay ? 20 * 60 : ev.bjtMinuteOfDay,
                        )
                      }
                      className="px-2.5 py-1 rounded border border-slate-200 dark:border-slate-700 text-[11px] font-medium text-slate-700 dark:text-slate-200 hover:border-amber-500/60 hover:text-amber-600 dark:hover:text-amber-400 transition-colors whitespace-nowrap inline-flex items-center gap-1"
                    >
                      <Play className="w-2.5 h-2.5" />
                      <span>推演此时盘口</span>
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>

          {/* Filter Toolbar */}
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-1 p-1 rounded-lg bg-slate-200/70 dark:bg-slate-900 border border-slate-200 dark:border-slate-800 overflow-x-auto max-w-full">
              {(
                [
                  { id: 'all', label: '全部盘口' },
                  { id: 'open', label: '仅看连续交易' },
                  { id: 'active-plus', label: '含竞价与盘前盘后' },
                  { id: 'pinned', label: '仅看自选置顶' },
                ] as const
              ).map((tab) => {
                const active = statusFilter === tab.id;
                return (
                  <button
                    key={tab.id}
                    type="button"
                    onClick={() => setStatusFilter(tab.id)}
                    className={`px-3 py-1.5 rounded-md text-xs font-medium transition-colors whitespace-nowrap shrink-0 ${
                      active
                        ? 'bg-white dark:bg-slate-800 text-slate-900 dark:text-slate-100 shadow-xs'
                        : 'text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-slate-200'
                    }`}
                  >
                    {tab.label}
                  </button>
                );
              })}
            </div>

            <div className="text-xs text-slate-500 dark:text-slate-400">
              当前分类：{CATEGORY_LABELS[selectedCategory]} · 显示 {filteredStates.length} 个盘口
            </div>
          </div>

          {/* 24-Hour Beijing Timeline Chart */}
          <TimelineMatrix
            states={filteredStates}
            currentMinutesBjt={minutesSinceMidnight}
            pinnedIds={pinnedIds}
            onTogglePin={handleTogglePin}
            onSelectBoard={setSelectedBoardId}
            onScrubMinute={(min) => handleJumpToTime(min)}
            isLive={isLive}
          />

          {/* Detailed Status Table */}
          <MarketTable
            states={filteredStates}
            pinnedIds={pinnedIds}
            onTogglePin={handleTogglePin}
            onSelectBoard={setSelectedBoardId}
          />
            </>
          )}
        </main>
      </div>

      {/* Slide-over Board Detail Drawer */}
      <MarketDetailDrawer
        state={selectedState}
        isPinned={selectedState ? pinnedIds.includes(selectedState.board.id) : false}
        onTogglePin={handleTogglePin}
        onClose={() => setSelectedBoardId(null)}
      />

      {/* Local Export / Offline Download Modal */}
      {exportModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div
            onClick={() => setExportModalOpen(false)}
            className="fixed inset-0 bg-slate-950/60 backdrop-blur-[1px]"
          />
          <div
            role="dialog"
            aria-label="导出与本地运行"
            className="relative z-10 w-full max-w-lg rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0F172A] shadow-2xl overflow-hidden"
          >
            <div className="px-6 py-4 border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-4">
              <h3 className="text-base font-semibold text-slate-900 dark:text-slate-100">
                下载离线版或一键部署到本地
              </h3>
              <button
                type="button"
                onClick={() => setExportModalOpen(false)}
                className="p-1.5 rounded-lg text-slate-500 hover:text-slate-900 dark:hover:text-slate-100"
                aria-label="关闭弹窗"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="p-6 space-y-5">
              {/* Option 1: Single HTML file */}
              <div className="rounded-lg border border-slate-200 dark:border-slate-800 p-4 space-y-3">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <div className="text-sm font-semibold text-slate-900 dark:text-slate-100">
                      方式一：单文件离线版（推荐 · 双击即用）
                    </div>
                    <p className="text-xs text-slate-500 dark:text-slate-400 mt-1 leading-relaxed">
                      完整打包所有盘口引擎、24小时时间轴与金融日历，下载后双击即可在 Windows / macOS 浏览器本地运行，无需安装 Node.js。
                    </p>
                  </div>
                </div>
                <a
                  href="/beijing-market-dashboard.html"
                  download="盘口时序台-离线版.html"
                  className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 text-xs font-semibold transition-colors whitespace-nowrap"
                >
                  <Download className="w-3.5 h-3.5" />
                  <span>下载离线单文件 (.html)</span>
                </a>
              </div>

              {/* Option 2: 1-command source deployment */}
              <div className="rounded-lg border border-slate-200 dark:border-slate-800 p-4 space-y-3">
                <div>
                  <div className="text-sm font-semibold text-slate-900 dark:text-slate-100 flex items-center gap-1.5">
                    <Terminal className="w-4 h-4 text-slate-400" />
                    <span>方式二：一条指令恢复完整源码并本地启动</span>
                  </div>
                  <p className="text-xs text-slate-500 dark:text-slate-400 mt-1 leading-relaxed">
                    下载自解压安装脚本后，在本地终端执行下方指令即可自动生成完整 React + Vite 源码目录并启动在 <span className="font-mono">localhost:3000</span>。
                  </p>
                </div>

                <div className="flex flex-wrap items-center gap-2">
                  <a
                    href="/install-local.sh"
                    download="install-market-clock.sh"
                    className="inline-flex items-center gap-2 px-3.5 py-2 rounded-lg border border-slate-200 dark:border-slate-700 hover:bg-slate-50 dark:hover:bg-slate-800 text-xs font-medium text-slate-800 dark:text-slate-200 transition-colors whitespace-nowrap"
                  >
                    <Download className="w-3.5 h-3.5" />
                    <span>下载源码脚本 (.sh)</span>
                  </a>

                  <button
                    type="button"
                    onClick={() => {
                      navigator.clipboard?.writeText('bash ~/Downloads/install-market-clock.sh');
                      setCopiedCmd(true);
                      window.setTimeout(() => setCopiedCmd(false), 2000);
                    }}
                    className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-slate-200 dark:border-slate-700 hover:bg-slate-50 dark:hover:bg-slate-800 text-xs font-medium text-slate-700 dark:text-slate-300 transition-colors whitespace-nowrap"
                  >
                    {copiedCmd ? (
                      <>
                        <Check className="w-3.5 h-3.5 text-emerald-500" />
                        <span>已复制指令</span>
                      </>
                    ) : (
                      <>
                        <Copy className="w-3.5 h-3.5" />
                        <span>复制启动指令</span>
                      </>
                    )}
                  </button>
                </div>

                <div className="rounded-md bg-slate-950 text-slate-200 px-3 py-2 font-mono text-xs overflow-x-auto">
                  bash ~/Downloads/install-market-clock.sh
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
