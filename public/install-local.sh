#!/usr/bin/env bash
set -e

TARGET_DIR="${1:-beijing-market-dashboard}"
echo "==> 正在创建本地项目目录: $TARGET_DIR"
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"
mkdir -p src/data src/utils src/components public

cat << 'EOF_MARKET_CLOCK_FILE_END' > "package.json"
{
  "name": "react-example",
  "private": true,
  "version": "0.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite --port=3000 --host=0.0.0.0",
    "build": "vite build",
    "preview": "vite preview",
    "clean": "rm -rf dist server.js",
    "lint": "tsc --noEmit"
  },
  "dependencies": {
    "@google/genai": "^2.4.0",
    "@tailwindcss/vite": "^4.3.3",
    "@vitejs/plugin-react": "^6.1.1",
    "lucide-react": "^0.546.0",
    "react": "^19.0.1",
    "react-dom": "^19.0.1",
    "vite": "^8.3.0",
    "express": "^4.21.2",
    "dotenv": "^17.2.3",
    "motion": "^12.23.24"
  },
  "devDependencies": {
    "@types/node": "^22.14.0",
    "@types/react": "^19.3.0",
    "@types/react-dom": "^19.3.0",
    "autoprefixer": "^10.4.21",
    "esbuild": "^0.25.0",
    "tailwindcss": "^4.3.3",
    "tsx": "^4.21.0",
    "typescript": "^7.0.2",
    "@types/express": "^4.17.21"
  }
}
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "index.html"
<!doctype html>
<html lang="zh-CN" class="dark">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>盘口时序台 - 全球金融市场北京时间开盘仪表盘</title>
    <meta
      name="description"
      content="对应当前北京时间的全球金融盘口实时开盘状态仪表盘，精细至上海黄金夜盘、上期所贵金属/有色/黑色夜盘、A股、港股、伦敦金银及美股盘前盘后。"
    />
    <meta property="og:title" content="盘口时序台 - 全球金融市场北京时间开盘仪表盘" />
    <meta
      property="og:description"
      content="对应当前北京时间的全球金融盘口实时开盘状态仪表盘，精细至上海黄金夜盘、上期所夜盘、A股、港股、伦敦金银及美股盘前盘后。"
    />
    <meta property="og:type" content="website" />
    <meta name="twitter:card" content="summary_large_image" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap"
      rel="stylesheet"
    />
  </head>
  <body class="bg-slate-50 text-slate-900 dark:bg-[#0A0E17] dark:text-slate-100 antialiased selection:bg-amber-500/20 selection:text-amber-300">
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "tsconfig.json"
{
  "compilerOptions": {
    "target": "ES2022",
    "experimentalDecorators": true,
    "useDefineForClassFields": false,
    "module": "ESNext",
    "types": ["vite/client"],
    "lib": [
      "ES2022",
      "DOM",
      "DOM.Iterable"
    ],
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "isolatedModules": true,
    "moduleDetection": "force",
    "allowJs": true,
    "jsx": "react-jsx",
    "paths": {
      "@/*": [
        "./*"
      ]
    },
    "allowImportingTsExtensions": true,
    "noEmit": true
  },
  "exclude": ["dist"]
}
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "vite.config.ts"
import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import fs from 'fs';
import path from 'path';
import {defineConfig} from 'vite';

export default defineConfig(() => {
  return {
    plugins: [
      react(),
      tailwindcss(),
      // Copies src/assets into dist/ so root-relative URLs like
      // "/src/assets/images/..." (e.g. generate_image output) still resolve
      // in production builds. Do not remove.
      {
        name: 'copy-unbundled-src-assets',
        apply: 'build',
        closeBundle(error?: Error): void {
          if (error) {
            return;
          }
          const distDir = path.resolve(__dirname, 'dist');
          const srcAssets = path.resolve(__dirname, 'src/assets');
          const distAssets = path.resolve(distDir, 'src/assets');
          if (fs.existsSync(distDir) && fs.existsSync(srcAssets)) {
            fs.cpSync(srcAssets, distAssets, {recursive: true, force: true});
          }
        },
      },
    ],
    resolve: {
      alias: {
        '@': path.resolve(__dirname, '.'),
      },
    },
    server: {
      // HMR is disabled in AI Studio via DISABLE_HMR env var.
      // Do not modify—file watching is disabled to prevent flickering during agent edits.
      hmr: process.env.DISABLE_HMR !== 'true',
      // Disable file watching when DISABLE_HMR is true to save CPU during agent edits.
      watch: process.env.DISABLE_HMR === 'true' ? null : {},
    },
  };
});
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "metadata.json"
{
  "name": "盘口时序台 - 全球金融市场北京时间开盘仪表盘",
  "description": "对应当前北京时间的全球金融盘口实时开盘状态仪表盘，精细至上海黄金夜盘、上期所贵金属/有色/黑色夜盘、A股、港股、伦敦金银及美股盘前盘后。",
  "requestFramePermissions": [],
  "majorCapabilities": ["MAJOR_CAPABILITY_SERVER_SIDE_GEMINI_API"]
}
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/index.css"
@import "tailwindcss";
@custom-variant dark (&:where(.dark, .dark *));

@layer base {
  body {
    font-family: "Plus Jakarta Sans", -apple-system, BlinkMacSystemFont, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif;
  }

  .font-mono {
    font-family: "JetBrains Mono", ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-variant-numeric: tabular-nums;
  }
}

/* Custom subtle scrollbars for timeline & tables */
::-webkit-scrollbar {
  width: 6px;
  height: 6px;
}

::-webkit-scrollbar-track {
  background: transparent;
}

::-webkit-scrollbar-thumb {
  background: rgba(148, 163, 184, 0.25);
  border-radius: 3px;
}

::-webkit-scrollbar-thumb:hover {
  background: rgba(148, 163, 184, 0.45);
}
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/main.tsx"
import {createRoot} from 'react-dom/client';
import App from './App.tsx';
import './index.css';

createRoot(document.getElementById('root')!).render(<App />);
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/App.tsx"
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
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/data/markets.ts"
export type MarketCategory =
  | 'precious-futures'
  | 'cn-hk-equities'
  | 'us-eu-equities'
  | 'global-fx-gold';

export type SessionKind = 'open' | 'auction' | 'extended' | 'break';

export interface SessionRule {
  id: string;
  label: string;
  kind: SessionKind;
  /** Local start [hour, minute] in market.timezone */
  startLocal: [number, number];
  /** Local end [hour, minute] in market.timezone. If <= startLocal, crosses midnight. */
  endLocal: [number, number];
  /** Local weekday numbers (0=Sun, 1=Mon, ..., 6=Sat) on which this session starts */
  startDays: number[];
  note?: string;
}

export interface KeyMilestone {
  label: string;
  localTime: string;
  description: string;
}

export interface MarketBoard {
  id: string;
  name: string;
  shortName: string;
  exchange: string;
  instruments: string;
  category: MarketCategory;
  region: string;
  timezone: string;
  timezoneLabel: string;
  isNightSessionHighlight?: boolean;
  priority: number;
  sessions: SessionRule[];
  milestones?: KeyMilestone[];
  ruleSummary: string;
}

export const CATEGORY_LABELS: Record<MarketCategory | 'all', string> = {
  all: '全部盘口',
  'precious-futures': '国内贵金属与期货',
  'cn-hk-equities': 'A股、港股与A50',
  'global-fx-gold': '国际金银与外汇',
  'us-eu-equities': '欧美股市盘口',
};

const MON_TO_FRI = [1, 2, 3, 4, 5];

export const MARKET_BOARDS: MarketBoard[] = [
  {
    id: 'sge-gold',
    name: '上海黄金交易所（现货 / 延期）',
    shortName: 'SGE 上海黄金',
    exchange: '上海黄金交易所 · SGE',
    instruments: 'Au99.99 / Au(T+D) / mAu(T+D) / Ag(T+D) / 上海金SHAU',
    category: 'precious-futures',
    region: '中国上海',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    isNightSessionHighlight: true,
    priority: 1,
    ruleSummary:
      '周一至周五日盘 09:00–11:30、13:30–15:30（比A股晚30分钟收盘）；夜盘 20:00–次日 02:30（周五夜盘持续至周六凌晨02:30，法定节假日前一工作日休市无夜盘）。',
    milestones: [
      { label: '早盘集中定价', localTime: '10:15', description: '上海金早盘基准价 (SHAU AM)' },
      { label: '午盘集中定价', localTime: '14:15', description: '上海金午盘基准价 (SHAU PM)' },
      { label: '上海黄金夜盘开启', localTime: '20:00', description: '衔接伦敦午后与美盘黄金开市' },
    ],
    sessions: [
      {
        id: 'sge-am-auction',
        label: '早盘集合竞价',
        kind: 'auction',
        startLocal: [8, 50],
        endLocal: [9, 0],
        startDays: MON_TO_FRI,
        note: '08:50-08:59 申报，08:59-09:00 撮合',
      },
      {
        id: 'sge-am',
        label: '早盘连续交易',
        kind: 'open',
        startLocal: [9, 0],
        endLocal: [11, 30],
        startDays: MON_TO_FRI,
        note: '10:15 上海金早盘基准价定盘',
      },
      {
        id: 'sge-noon-break',
        label: '午间休市',
        kind: 'break',
        startLocal: [11, 30],
        endLocal: [13, 30],
        startDays: MON_TO_FRI,
      },
      {
        id: 'sge-pm',
        label: '午盘连续交易',
        kind: 'open',
        startLocal: [13, 30],
        endLocal: [15, 30],
        startDays: MON_TO_FRI,
        note: '14:15 上海金午盘定盘；15:30 收盘',
      },
      {
        id: 'sge-night-auction',
        label: '夜盘集合竞价',
        kind: 'auction',
        startLocal: [19, 50],
        endLocal: [20, 0],
        startDays: MON_TO_FRI,
        note: '19:50-19:59 申报，19:59-20:00 撮合',
      },
      {
        id: 'sge-night',
        label: '上海黄金夜盘',
        kind: 'open',
        startLocal: [20, 0],
        endLocal: [2, 30],
        startDays: MON_TO_FRI,
        note: '核心夜盘窗口，持续至次日凌晨 02:30',
      },
    ],
  },
  {
    id: 'shfe-precious-crude',
    name: '上期所 / 上期能源 · 黄金/白银/原油夜盘',
    shortName: 'SHFE 沪金·沪银·原油',
    exchange: '上海期货交易所 · SHFE / INE',
    instruments: '沪金 AU / 沪银 AG / 原油 SC',
    category: 'precious-futures',
    region: '中国上海',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    isNightSessionHighlight: true,
    priority: 2,
    ruleSummary:
      '日盘 09:00–10:15、10:30–11:30、13:30–15:00（10:15–10:30 小节休市）；贵金属及原油夜盘 21:00–次日 02:30，比上金所夜盘晚1小时开市。',
    milestones: [
      { label: '日盘小节休市', localTime: '10:15', description: '10:15–10:30 暂停交易 15 分钟' },
      { label: '夜盘集合竞价', localTime: '20:55', description: '20:55–20:59 申报，20:59–21:00 撮合' },
      { label: '沪金/沪银夜盘', localTime: '21:00', description: '21:00–次日 02:30 连续交易' },
    ],
    sessions: [
      {
        id: 'shfe-au-day-auction',
        label: '日盘集合竞价',
        kind: 'auction',
        startLocal: [8, 55],
        endLocal: [9, 0],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-s1',
        label: '日盘第一节',
        kind: 'open',
        startLocal: [9, 0],
        endLocal: [10, 15],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-mini-break',
        label: '上午小节休市',
        kind: 'break',
        startLocal: [10, 15],
        endLocal: [10, 30],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-s2',
        label: '日盘第二节',
        kind: 'open',
        startLocal: [10, 30],
        endLocal: [11, 30],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-noon-break',
        label: '午间休市',
        kind: 'break',
        startLocal: [11, 30],
        endLocal: [13, 30],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-s3',
        label: '午盘交易',
        kind: 'open',
        startLocal: [13, 30],
        endLocal: [15, 0],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-night-auction',
        label: '夜盘集合竞价',
        kind: 'auction',
        startLocal: [20, 55],
        endLocal: [21, 0],
        startDays: MON_TO_FRI,
      },
      {
        id: 'shfe-au-night',
        label: '贵金属/原油夜盘',
        kind: 'open',
        startLocal: [21, 0],
        endLocal: [2, 30],
        startDays: MON_TO_FRI,
        note: '沪金/沪银/SC原油夜盘持续至次日 02:30',
      },
    ],
  },
  {
    id: 'shfe-base-metals',
    name: '上期所 · 有色金属夜盘（至01:00）',
    shortName: 'SHFE 有色金属',
    exchange: '上海期货交易所 · SHFE',
    instruments: '沪铜 CU / 沪铝 AL / 沪锌 ZN / 沪镍 NI / 沪锡 SN / 氧化铝 AO',
    category: 'precious-futures',
    region: '中国上海',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    priority: 3,
    ruleSummary:
      '日盘时段与沪金一致（09:00–15:00 含小休与午休）；有色金属板块夜盘时段为 21:00–次日 01:00，早于黄金白银夜盘 1.5 小时收盘。',
    sessions: [
      { id: 'bm-day-auc', label: '日盘集合竞价', kind: 'auction', startLocal: [8, 55], endLocal: [9, 0], startDays: MON_TO_FRI },
      { id: 'bm-s1', label: '日盘第一节', kind: 'open', startLocal: [9, 0], endLocal: [10, 15], startDays: MON_TO_FRI },
      { id: 'bm-mb', label: '上午小节休市', kind: 'break', startLocal: [10, 15], endLocal: [10, 30], startDays: MON_TO_FRI },
      { id: 'bm-s2', label: '日盘第二节', kind: 'open', startLocal: [10, 30], endLocal: [11, 30], startDays: MON_TO_FRI },
      { id: 'bm-nb', label: '午间休市', kind: 'break', startLocal: [11, 30], endLocal: [13, 30], startDays: MON_TO_FRI },
      { id: 'bm-s3', label: '午盘交易', kind: 'open', startLocal: [13, 30], endLocal: [15, 0], startDays: MON_TO_FRI },
      { id: 'bm-n-auc', label: '夜盘集合竞价', kind: 'auction', startLocal: [20, 55], endLocal: [21, 0], startDays: MON_TO_FRI },
      { id: 'bm-night', label: '有色夜盘', kind: 'open', startLocal: [21, 0], endLocal: [1, 0], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'cn-black-agri-night',
    name: '大商所 / 郑商所 / 上期所黑色系（至23:00）',
    shortName: '黑色/能化/农产品夜盘',
    exchange: 'DCE / CZCE / SHFE',
    instruments: '螺纹 RB / 铁矿 I / 焦煤 JM / 纯碱 SA / PTA / 豆粕 M / 棕榈油 P',
    category: 'precious-futures',
    region: '上海 / 大连 / 郑州',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    priority: 4,
    ruleSummary:
      '涵盖黑色系、化工及主力农产品品种，日盘 09:00–15:00；夜盘 21:00–23:00（当日 23:00 收盘，不跨零点）。',
    sessions: [
      { id: 'ba-day-auc', label: '日盘集合竞价', kind: 'auction', startLocal: [8, 55], endLocal: [9, 0], startDays: MON_TO_FRI },
      { id: 'ba-s1', label: '日盘第一节', kind: 'open', startLocal: [9, 0], endLocal: [10, 15], startDays: MON_TO_FRI },
      { id: 'ba-mb', label: '上午小节休市', kind: 'break', startLocal: [10, 15], endLocal: [10, 30], startDays: MON_TO_FRI },
      { id: 'ba-s2', label: '日盘第二节', kind: 'open', startLocal: [10, 30], endLocal: [11, 30], startDays: MON_TO_FRI },
      { id: 'ba-nb', label: '午间休市', kind: 'break', startLocal: [11, 30], endLocal: [13, 30], startDays: MON_TO_FRI },
      { id: 'ba-s3', label: '午盘交易', kind: 'open', startLocal: [13, 30], endLocal: [15, 0], startDays: MON_TO_FRI },
      { id: 'ba-n-auc', label: '夜盘集合竞价', kind: 'auction', startLocal: [20, 55], endLocal: [21, 0], startDays: MON_TO_FRI },
      { id: 'ba-night', label: '黑色/能化夜盘', kind: 'open', startLocal: [21, 0], endLocal: [23, 0], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'cffex-futures',
    name: '中金所 · 股指与国债期货',
    shortName: 'CFFEX 股指/国债',
    exchange: '中国金融期货交易所 · CFFEX',
    instruments: 'IF / IH / IC / IM 股指 · T / TF / TL 国债（国债至15:15）',
    category: 'precious-futures',
    region: '中国上海',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    priority: 5,
    ruleSummary: '无夜盘。早盘 09:30–11:30，午盘股指期货 13:00–15:00、国债期货延续至 15:15。',
    sessions: [
      { id: 'cffex-auc', label: '开盘集合竞价', kind: 'auction', startLocal: [9, 25], endLocal: [9, 30], startDays: MON_TO_FRI },
      { id: 'cffex-am', label: '早盘交易', kind: 'open', startLocal: [9, 30], endLocal: [11, 30], startDays: MON_TO_FRI },
      { id: 'cffex-break', label: '午间休市', kind: 'break', startLocal: [11, 30], endLocal: [13, 0], startDays: MON_TO_FRI },
      { id: 'cffex-pm', label: '午盘交易（股指）', kind: 'open', startLocal: [13, 0], endLocal: [15, 0], startDays: MON_TO_FRI },
      { id: 'cffex-bond', label: '国债期货尾盘', kind: 'extended', startLocal: [15, 0], endLocal: [15, 15], startDays: MON_TO_FRI, note: '15:00–15:15 仅国债期货交易' },
    ],
  },
  {
    id: 'cn-a-shares',
    name: 'A股市场（沪深京交易所）',
    shortName: 'A股 沪深京',
    exchange: 'SSE / SZSE / BSE',
    instruments: '上证指数 / 深证成指 / 创业板 / 科创50 / 北证50',
    category: 'cn-hk-equities',
    region: '上海 / 深圳 / 北京',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    priority: 6,
    ruleSummary: '09:15–09:25 集合竞价（09:20后不可撤单）；连续竞价 09:30–11:30 及 13:00–15:00（深市 14:57–15:00 收盘集合竞价）。',
    sessions: [
      { id: 'a-auc', label: '早盘集合竞价', kind: 'auction', startLocal: [9, 15], endLocal: [9, 30], startDays: MON_TO_FRI, note: '09:15-09:25 竞价，09:25-09:30 撮合静默期' },
      { id: 'a-am', label: '早盘连续竞价', kind: 'open', startLocal: [9, 30], endLocal: [11, 30], startDays: MON_TO_FRI },
      { id: 'a-break', label: '午间休市', kind: 'break', startLocal: [11, 30], endLocal: [13, 0], startDays: MON_TO_FRI },
      { id: 'a-pm', label: '午盘连续竞价', kind: 'open', startLocal: [13, 0], endLocal: [15, 0], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'hkex-equities',
    name: '香港交易所（港股主板 / 恒生）',
    shortName: '港股 HKEX',
    exchange: '香港交易所 · HKEX',
    instruments: '恒生指数 HSI / 恒生科技 HSTECH / 港股通',
    category: 'cn-hk-equities',
    region: '中国香港',
    timezone: 'Asia/Shanghai',
    timezoneLabel: '北京时间',
    priority: 7,
    ruleSummary: '09:00–09:30 开市前时段；早市 09:30–12:00；午休 12:00–13:00；午市 13:00–16:00；收市竞价 16:00–16:10。',
    sessions: [
      { id: 'hk-auc', label: '开市前竞价', kind: 'auction', startLocal: [9, 0], endLocal: [9, 30], startDays: MON_TO_FRI },
      { id: 'hk-am', label: '早市交易', kind: 'open', startLocal: [9, 30], endLocal: [12, 0], startDays: MON_TO_FRI },
      { id: 'hk-break', label: '午间休市', kind: 'break', startLocal: [12, 0], endLocal: [13, 0], startDays: MON_TO_FRI },
      { id: 'hk-pm', label: '午市交易', kind: 'open', startLocal: [13, 0], endLocal: [16, 0], startDays: MON_TO_FRI },
      { id: 'hk-close-auc', label: '收市竞价', kind: 'auction', startLocal: [16, 0], endLocal: [16, 10], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'sgx-a50',
    name: '新加坡富时中国 A50 指数期货',
    shortName: 'SGX 富时A50',
    exchange: '新加坡交易所 · SGX',
    instruments: 'FTSE China A50 Index Futures (CN)',
    category: 'cn-hk-equities',
    region: '新加坡',
    timezone: 'Asia/Singapore',
    timezoneLabel: '新加坡时间 (UTC+8)',
    isNightSessionHighlight: true,
    priority: 8,
    ruleSummary: '亚洲盘核心外盘对冲锚：T 日盘 09:00–16:35；T+1 夜盘 17:00–次日 05:15，几乎覆盖欧美全时段。',
    sessions: [
      { id: 'a50-day', label: 'T 日盘交易', kind: 'open', startLocal: [9, 0], endLocal: [16, 35], startDays: MON_TO_FRI },
      { id: 'a50-break', label: '日夜盘切换休市', kind: 'break', startLocal: [16, 35], endLocal: [17, 0], startDays: MON_TO_FRI },
      { id: 'a50-night', label: 'T+1 夜盘交易', kind: 'open', startLocal: [17, 0], endLocal: [5, 15], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'london-lbma-gold',
    name: '伦敦现货黄金 / LBMA 欧洲主力盘',
    shortName: '伦敦金 LBMA',
    exchange: 'LBMA 伦敦金银市场',
    instruments: 'XAU/USD 伦敦定盘时段 · 伦敦银 XAG/USD',
    category: 'global-fx-gold',
    region: '英国伦敦',
    timezone: 'Europe/London',
    timezoneLabel: '伦敦时间',
    isNightSessionHighlight: true,
    priority: 9,
    ruleSummary:
      '伦敦时间 08:00–16:30 为欧洲金属与外汇核心流动性窗口（夏令时对应北京时间 15:00–23:30，冬令时 16:00–次日 00:30），其中 10:30 与 15:00 为 LBMA 黄金定盘价。',
    milestones: [
      { label: 'LBMA 早盘定盘价', localTime: '10:30 London', description: '冬令时 18:30 BJT / 夏令时 17:30 BJT' },
      { label: 'LBMA 午盘定盘价', localTime: '15:00 London', description: '冬令时 23:00 BJT / 夏令时 22:00 BJT，全球最重要黄金基准价' },
    ],
    sessions: [
      { id: 'ldn-gold-main', label: '伦敦盘主力时段', kind: 'open', startLocal: [8, 0], endLocal: [16, 30], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'comex-gold-pit',
    name: '纽约 COMEX 黄金主力与欧美重叠盘',
    shortName: 'COMEX 纽约金主力',
    exchange: 'CME / COMEX 纽约商品交易所',
    instruments: 'COMEX Gold Futures (GC) · 纽约银 (SI)',
    category: 'global-fx-gold',
    region: '美国纽约',
    timezone: 'America/New_York',
    timezoneLabel: '美东时间',
    isNightSessionHighlight: true,
    priority: 10,
    ruleSummary:
      '美东 08:20–13:30 为 COMEX 黄金传统场内及期权定价主力窗口（冬令时 21:20–次日 02:30 BJT，夏令时 20:20–01:30 BJT），与上海黄金夜盘高度重叠。',
    milestones: [
      { label: 'COMEX 主力开市', localTime: '08:20 ET', description: '叠加美国宏观经济数据（非农/CPI）发布峰值' },
      { label: 'COMEX 收盘结算', localTime: '13:30 ET', description: '冬令时恰逢北京时间 02:30，与上海黄金夜盘同步收尾' },
    ],
    sessions: [
      { id: 'comex-pit', label: 'COMEX 黄金主力窗口', kind: 'open', startLocal: [8, 20], endLocal: [13, 30], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'xauusd-globex',
    name: '国际现货黄金 / COMEX 24小时电子盘',
    shortName: '国际现货金 XAUUSD',
    exchange: 'OTC Spot Gold / CME Globex',
    instruments: 'XAU/USD · XAG/USD · COMEX GC Globex',
    category: 'global-fx-gold',
    region: '全球电子盘',
    timezone: 'America/New_York',
    timezoneLabel: '美东基准',
    priority: 11,
    ruleSummary:
      '每周从美东周日 18:00 开市至周五 17:00 收市；周一至周四每日美东 17:00–18:00 停盘结算 1 小时（冬令时 06:00–07:00 BJT，夏令时 05:00–06:00 BJT）。',
    sessions: [
      {
        id: 'xau-sun',
        label: '亚洲早盘开市延续',
        kind: 'open',
        startLocal: [18, 0],
        endLocal: [17, 0],
        startDays: [0, 1, 2, 3],
        note: '23小时连续电子盘（至次日美东17:00结算）',
      },
      {
        id: 'xau-thu-fri',
        label: '周五收官电子盘',
        kind: 'open',
        startLocal: [18, 0],
        endLocal: [17, 0],
        startDays: [4],
        note: '周四18:00 ET 开盘至周五17:00 ET 周末休市',
      },
      {
        id: 'xau-settle',
        label: '每日结算停盘',
        kind: 'break',
        startLocal: [17, 0],
        endLocal: [18, 0],
        startDays: [1, 2, 3, 4],
        note: 'CME 每日 1 小时维护与结算休市',
      },
    ],
  },
  {
    id: 'us-equities',
    name: '美国股市（纽交所 / 纳斯达克）',
    shortName: '美股 NYSE / NASDAQ',
    exchange: 'NYSE / NASDAQ',
    instruments: '标普500 / 纳斯达克100 / 道琼斯 / 美股个股',
    category: 'us-eu-equities',
    region: '美国纽约',
    timezone: 'America/New_York',
    timezoneLabel: '美东时间',
    isNightSessionHighlight: true,
    priority: 12,
    ruleSummary:
      '常规盘美东 09:30–16:00（冬令时 22:30–次日 05:00 BJT，夏令时 21:30–次日 04:00 BJT）；含盘前 04:00–09:30 ET 及盘后 16:00–20:00 ET。',
    sessions: [
      { id: 'us-pre', label: '美股盘前交易', kind: 'extended', startLocal: [4, 0], endLocal: [9, 30], startDays: MON_TO_FRI },
      { id: 'us-reg', label: '美股常规盘', kind: 'open', startLocal: [9, 30], endLocal: [16, 0], startDays: MON_TO_FRI },
      { id: 'us-after', label: '美股盘后交易', kind: 'extended', startLocal: [16, 0], endLocal: [20, 0], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'eu-equities',
    name: '欧洲股市（伦敦富时 / 法兰克福 DAX）',
    shortName: '欧股 LSE / DAX',
    exchange: 'LSE / XETRA',
    instruments: 'FTSE 100 / DAX 40 / Euro Stoxx 50',
    category: 'us-eu-equities',
    region: '伦敦 / 法兰克福',
    timezone: 'Europe/London',
    timezoneLabel: '伦敦时间',
    priority: 13,
    ruleSummary: '伦敦时间 08:00–16:30（冬令时 16:00–次日 00:30 BJT，夏令时 15:00–23:30 BJT）。',
    sessions: [
      { id: 'eu-reg', label: '欧股常规交易', kind: 'open', startLocal: [8, 0], endLocal: [16, 30], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'jp-tse',
    name: '东京证券交易所（日经 225）',
    shortName: '日股 TSE',
    exchange: '东京证交所 · TSE',
    instruments: 'Nikkei 225 / TOPIX',
    category: 'us-eu-equities',
    region: '日本东京',
    timezone: 'Asia/Tokyo',
    timezoneLabel: '东京时间 (UTC+9)',
    priority: 14,
    ruleSummary: '2024年11月起延后半小时收盘：东京时间 09:00–11:30、12:30–15:30（北京时间 08:00–10:30、11:30–14:30）。',
    sessions: [
      { id: 'jp-am', label: '东京早盘', kind: 'open', startLocal: [9, 0], endLocal: [11, 30], startDays: MON_TO_FRI },
      { id: 'jp-break', label: '东京午休', kind: 'break', startLocal: [11, 30], endLocal: [12, 30], startDays: MON_TO_FRI },
      { id: 'jp-pm', label: '东京午盘', kind: 'open', startLocal: [12, 30], endLocal: [15, 30], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'fx-tokyo',
    name: '全球外汇 · 东京盘（亚洲汇率时段）',
    shortName: '外汇 东京盘',
    exchange: 'Tokyo FX Session',
    instruments: 'USD/JPY · EUR/JPY · AUD/USD · 离岸人民币 USD/CNH',
    category: 'global-fx-gold',
    region: '日本东京',
    timezone: 'Asia/Tokyo',
    timezoneLabel: '东京时间 (UTC+9)',
    priority: 15,
    ruleSummary: '东京时间 09:00–18:00（北京时间 08:00–17:00），亚洲时段外汇与日元交叉盘主要活跃期。',
    sessions: [
      { id: 'fx-tyo', label: '东京外汇时段', kind: 'open', startLocal: [9, 0], endLocal: [18, 0], startDays: MON_TO_FRI },
    ],
  },
  {
    id: 'fx-sydney',
    name: '全球外汇 · 悉尼盘（亚太早盘）',
    shortName: '外汇 悉尼盘',
    exchange: 'Sydney FX Session',
    instruments: 'AUD/USD · NZD/USD · 每日首个开市外汇中心',
    category: 'global-fx-gold',
    region: '澳大利亚悉尼',
    timezone: 'Australia/Sydney',
    timezoneLabel: '悉尼时间',
    priority: 16,
    ruleSummary: '悉尼时间 08:00–17:00（夏令时对应北京时间 05:00–14:00，冬令时 06:00–15:00）。',
    sessions: [
      { id: 'fx-syd', label: '悉尼外汇时段', kind: 'open', startLocal: [8, 0], endLocal: [17, 0], startDays: MON_TO_FRI },
    ],
  },
];
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/data/calendarEvents.ts"
import { localWallTimeToUtcMs, getZonedParts, pad2, WEEKDAY_CN } from '../utils/timeEngine';

export type CalendarEventCategory =
  | 'central-bank'
  | 'macro-data'
  | 'holiday-session'
  | 'expiry-fixing';

export type ImpactLevel = 'high' | 'medium';

export interface CalendarEventItem {
  id: string;
  title: string;
  region: string;
  category: CalendarEventCategory;
  impact: ImpactLevel;
  /** Exact UTC timestamp of the event start (or all-day start in BJT) */
  utcMs: number;
  allDay?: boolean;
  /** Formatted Beijing Time string e.g. '2026-12-18 11:00' */
  bjtDateStr: string;
  bjtTimeStr: string;
  bjtWeekday: number;
  bjtMinuteOfDay: number;
  localTimeDesc: string;
  affectedMarkets: string[];
  description: string;
}

export const CALENDAR_CATEGORY_LABELS: Record<CalendarEventCategory | 'all', string> = {
  all: '全部日程',
  'central-bank': '央行议息与利率',
  'macro-data': '重要宏观数据',
  'holiday-session': '休市与夜盘调整',
  'expiry-fixing': '交割与四巫日',
};

interface RawEventSpec {
  id: string;
  title: string;
  region: string;
  category: CalendarEventCategory;
  impact: ImpactLevel;
  year: number;
  month: number;
  day: number;
  hour: number;
  minute: number;
  timezone: string;
  tzShort: string;
  allDay?: boolean;
  affectedMarkets: string[];
  description: string;
}

function buildEvent(spec: RawEventSpec): CalendarEventItem {
  const utcMs = localWallTimeToUtcMs(
    spec.year,
    spec.month,
    spec.day,
    0,
    spec.hour,
    spec.minute,
    spec.timezone,
  );
  const bjt = getZonedParts(utcMs, 'Asia/Shanghai');
  const bjtDateStr = `${bjt.year}-${pad2(bjt.month)}-${pad2(bjt.day)}`;
  const bjtTimeStr = spec.allDay ? '全天休市/调整' : `${pad2(bjt.hour)}:${pad2(bjt.minute)}`;
  const localTimeDesc = spec.allDay
    ? `${spec.tzShort} 休市安排`
    : `${pad2(spec.hour)}:${pad2(spec.minute)} ${spec.tzShort}`;

  return {
    id: spec.id,
    title: spec.title,
    region: spec.region,
    category: spec.category,
    impact: spec.impact,
    utcMs,
    allDay: spec.allDay,
    bjtDateStr,
    bjtTimeStr,
    bjtWeekday: bjt.weekday,
    bjtMinuteOfDay: bjt.hour * 60 + bjt.minute,
    localTimeDesc,
    affectedMarkets: spec.affectedMarkets,
    description: spec.description,
  };
}

/** Finds the nth occurrence of a weekday (0=Sun..6=Sat) in a given month */
function getNthWeekdayOfMonth(year: number, month: number, weekday: number, nth: number): number {
  const firstDow = new Date(Date.UTC(year, month - 1, 1)).getUTCDay();
  const offset = (weekday - firstDow + 7) % 7;
  return 1 + offset + (nth - 1) * 7;
}

/** Finds the last weekday (Mon-Fri) of a month (for China official PMI on last day, or adjusted LPR) */
function getLastDayOfMonth(year: number, month: number): number {
  return new Date(Date.UTC(year, month, 0)).getUTCDate();
}

function getNextBusinessDay(year: number, month: number, day: number): [number, number, number] {
  const d = new Date(Date.UTC(year, month - 1, day));
  while (d.getUTCDay() === 0 || d.getUTCDay() === 6) {
    d.setUTCDate(d.getUTCDate() + 1);
  }
  return [d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()];
}

const VERIFIED_SPECS: RawEventSpec[] = [
  // === 2026年12月 ===
  {
    id: 'nfp-2026-12',
    title: '美国11月非农就业人数 (NFP) 与失业率',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 4,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'COMEX 纽约金主力', '美股盘前', '外汇盘'],
    description: '黄金、美元及美债波动最剧烈的月度就业报告，公布时刻恰好覆盖上海黄金夜盘开盘后半小时。',
  },
  {
    id: 'fomc-2026-12',
    title: '美联储 FOMC 利率决议与经济预测点阵图 (SEP)',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 9,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['国际现货黄金 XAUUSD', '美股常规盘尾盘', 'SGX 富时A50夜盘'],
    description: '美东14:00公布利率决议与点阵图，14:30主席新闻发布会；北京时间次日凌晨03:00，此时SGE/SHFE夜盘刚于02:30收盘。',
  },
  {
    id: 'cpi-2026-12',
    title: '美国11月 CPI 消费者物价指数',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 10,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', 'COMEX 纽约金主力', '美股盘前'],
    description: '紧随FOMC会议次日发布的核心通胀指标，冬令时北京时间21:30发布，与沪金夜盘、COMEX主力完全重合。',
  },
  {
    id: 'ecb-2026-12',
    title: '欧洲央行 (ECB) 利率决议与新闻发布会',
    region: '欧元区',
    category: 'central-bank',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 17,
    hour: 14,
    minute: 15,
    timezone: 'Europe/Berlin',
    tzShort: 'CET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', '欧股与伦敦金', '美股盘前'],
    description: '法兰克福时间14:15公布利率决议，14:45行长发布会；北京时间21:15正值国内商品期货夜盘开盘窗口。',
  },
  {
    id: 'boj-2026-12',
    title: '日本央行 (BOJ) 货币政策利率决议',
    region: '日本',
    category: 'central-bank',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 18,
    hour: 12,
    minute: 0,
    timezone: 'Asia/Tokyo',
    tzShort: 'JST',
    affectedMarkets: ['东京外汇盘 USD/JPY', '日股 TSE', 'A股与港股午盘', 'SGE 黄金'],
    description: '通常于东京午间11:30–12:00左右发布决议，直接冲击日元汇率、亚太股市及黄金避险买盘。',
  },
  {
    id: 'pce-gdp-2026-12',
    title: '美国11月核心 PCE 物价指数 & Q3 GDP 终值',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 23,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金/原油夜盘', 'COMEX 黄金', '美股盘前'],
    description: '美联储最青睐的通胀指标（PCE）与三季度GDP终值同日公布，北京时间21:30发布。',
  },
  {
    id: 'holiday-xmas-eve-2026',
    title: '平安夜欧美股市提前休市（LSE 12:30 / NYSE 13:00 收盘）',
    region: '欧美',
    category: 'holiday-session',
    impact: 'medium',
    year: 2026,
    month: 12,
    day: 24,
    hour: 12,
    minute: 30,
    timezone: 'Europe/London',
    tzShort: 'GMT',
    affectedMarkets: ['欧股 LSE (20:30 BJT收市)', '美股 NYSE (次日02:00 BJT收市)', 'SGE 黄金夜盘照常'],
    description: '伦敦证交所提前于北京时间20:30收市，美股提前于北京时间次日02:00收市，上海黄金夜盘照常交易。',
  },
  {
    id: 'holiday-xmas-2026',
    title: '圣诞节欧美金融市场全天休市（中国日夜盘正常开市）',
    region: '欧美',
    category: 'holiday-session',
    impact: 'high',
    year: 2026,
    month: 12,
    day: 25,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['美股/欧股/港股休市', 'COMEX/伦敦金休市', 'A股及SGE/SHFE照常开盘'],
    description: '欧美及香港市场因圣诞节全天休市，国际现货金停止报价；A股、上海黄金交易所及国内期货日夜盘照常交易。',
  },
  {
    id: 'holiday-uk-boxing-2026',
    title: '英国节礼日补休（伦敦证交所及LBMA定盘休市）',
    region: '英国',
    category: 'holiday-session',
    impact: 'medium',
    year: 2026,
    month: 12,
    day: 28,
    hour: 8,
    minute: 0,
    timezone: 'Europe/London',
    tzShort: 'GMT',
    allDay: true,
    affectedMarkets: ['伦敦证交所 LSE', 'LBMA 伦敦金银定盘', '港股/美股正常'],
    description: '12月26日周六节礼日顺延至周一补休，欧洲时段伦敦金定盘价暂停，美股及国内市场正常。',
  },

  // === 2027年 元旦与1月重点 ===
  {
    id: 'holiday-ny-cn-2027',
    title: '中国及全球元旦休市（1月1日至1月3日放假，12月31日夜盘留意交易所公告）',
    region: '全球',
    category: 'holiday-session',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 1,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股/港股', 'SGE 上海黄金', 'SHFE/DCE/CZCE', '美股/欧股'],
    description: '2027年1月1日（周五）至1月3日（周日）元旦休市不调休；按国内交易所惯例，假日前一工作日（12月31日晚）通常不进行夜盘交易。',
  },
  {
    id: 'nfp-2027-01',
    title: '美国12月非农就业人数 (NFP) 报告',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 8,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', 'COMEX 黄金', '美股盘前'],
    description: '2027年首份美国月度非农就业数据，北京时间21:30公布。',
  },
  {
    id: 'cpi-2027-01',
    title: '美国12月 CPI 消费者物价指数',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 13,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', 'COMEX 黄金', '美股盘前'],
    description: '美国年度收官通胀数据，直接影响1月底FOMC利率预期。',
  },
  {
    id: 'boj-2027-01',
    title: '日本央行 (BOJ) 利率决议与季度经济展望报告',
    region: '日本',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 22,
    hour: 12,
    minute: 0,
    timezone: 'Asia/Tokyo',
    tzShort: 'JST',
    affectedMarkets: ['东京外汇盘', '日股 TSE', '亚太贵金属早盘'],
    description: '包含季度通胀与GDP展望预测，对日元汇率及亚太资产定价影响显著。',
  },
  {
    id: 'fomc-2027-01',
    title: '美联储 2027年首次 FOMC 利率决议',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 27,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['国际现货黄金 XAUUSD', '美股常规盘尾盘', 'SGX 富时A50夜盘'],
    description: '北京时间次日凌晨03:00发布利率声明，03:30主席发布会。',
  },
  {
    id: 'gdp-pce-2027-01',
    title: '美国 Q4 GDP 初值 & 12月 PCE 物价指数',
    region: '美国',
    category: 'macro-data',
    impact: 'high',
    year: 2027,
    month: 1,
    day: 28,
    hour: 8,
    minute: 30,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', 'COMEX 黄金'],
    description: '美国四季度GDP初值与12月个人消费支出PCE同日公布（北京时间21:30）。',
  },

  // === 2027年 春节及全年央行、中国法定假期节点 ===
  {
    id: 'ecb-2027-02',
    title: '欧洲央行 (ECB) 利率决议',
    region: '欧元区',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 2,
    day: 4,
    hour: 14,
    minute: 15,
    timezone: 'Europe/Berlin',
    tzShort: 'CET',
    affectedMarkets: ['伦敦金', '欧股', '美股盘前', '国际现货黄金'],
    description: '恰逢中国农历春节前夜（2月4日晚间国内交易所通常暂停节前夜盘），关注海外黄金波动。',
  },
  {
    id: 'holiday-cny-2027',
    title: '2027年春节长假休市（2月5日除夕至2月13日初八，节前2月4日无夜盘）',
    region: '中国',
    category: 'holiday-session',
    impact: 'high',
    year: 2027,
    month: 2,
    day: 5,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股休市', 'SGE 上海黄金休市', '国内四大期交所休市', '港股部分休市'],
    description: '根据国务院2027年节假日安排，春节2月5日至13日放假9天；休市期间海外COMEX/伦敦金正常波动，注意节后开盘跳空风险。',
  },
  // 2027 FOMC 其余7次会议
  {
    id: 'fomc-2027-03',
    title: '美联储 FOMC 利率决议与经济预测点阵图 (SEP)',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 3,
    day: 17,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['国际现货黄金 XAUUSD', '美股尾盘', 'SGX 富时A50夜盘'],
    description: '美东已进入夏令时，决议公布对应北京时间次日凌晨02:00（恰处于SGE/SHFE夜盘收盘前30分钟内！）。',
  },
  {
    id: 'ecb-2027-03',
    title: '欧洲央行 (ECB) 利率决议',
    region: '欧元区',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 3,
    day: 18,
    hour: 14,
    minute: 15,
    timezone: 'Europe/Berlin',
    tzShort: 'CET',
    affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', '欧股/伦敦金'],
    description: '法兰克福尚未切换夏令时（欧盟3月最后一个周日切换），对应北京时间21:15。',
  },
  {
    id: 'boj-2027-03',
    title: '日本央行 (BOJ) 利率决议',
    region: '日本',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 3,
    day: 18,
    hour: 12,
    minute: 0,
    timezone: 'Asia/Tokyo',
    tzShort: 'JST',
    affectedMarkets: ['东京外汇盘', '日股 TSE', '亚太市场'],
    description: '与欧美央行同周议息的超级央行日。',
  },
  {
    id: 'holiday-qingming-2027',
    title: '清明节休市（4月3日至4月5日放假，4月2日晚通常无夜盘）',
    region: '中国',
    category: 'holiday-session',
    impact: 'medium',
    year: 2027,
    month: 4,
    day: 5,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股', 'SGE 上海黄金', '国内期货交易所'],
    description: '4月3日（周六）至5日（周一）放假共3天，节前周五晚间国内通常暂停夜盘交易。',
  },
  {
    id: 'fomc-2027-04',
    title: '美联储 FOMC 利率决议',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 4,
    day: 28,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘尾盘', 'SHFE 沪金夜盘尾盘', '美股尾盘'],
    description: '夏令时下北京时间次日凌晨02:00公布决议，正面冲击国内黄金夜盘最后30分钟！',
  },
  {
    id: 'holiday-labor-2027',
    title: '劳动节假期休市（5月1日至5月5日，4月30日晚无夜盘）',
    region: '中国',
    category: 'holiday-session',
    impact: 'high',
    year: 2027,
    month: 5,
    day: 1,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股', 'SGE 上海黄金', '国内期货交易所'],
    description: '5月1日至5日放假调休共5天，期间国际黄金及美股正常交易。',
  },
  {
    id: 'fomc-2027-06',
    title: '美联储 FOMC 利率决议与点阵图 (SEP)',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 6,
    day: 9,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘尾盘', 'SHFE 沪金夜盘尾盘', '美股尾盘'],
    description: '北京时间次日02:00公布决议与最新经济预期点阵图。',
  },
  {
    id: 'holiday-dragonboat-2027',
    title: '端午节休市（6月9日放假1天，6月8日晚无夜盘）',
    region: '中国',
    category: 'holiday-session',
    impact: 'medium',
    year: 2027,
    month: 6,
    day: 9,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股', 'SGE 上海黄金', '国内期货交易所'],
    description: '6月9日（周三）放假1天不调休，与同周美联储议息重叠。',
  },
  {
    id: 'fomc-2027-07',
    title: '美联储 FOMC 利率决议',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 7,
    day: 28,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘尾盘', 'SHFE 沪金夜盘尾盘', '美股尾盘'],
    description: '北京时间次日凌晨02:00发布利率决议。',
  },
  {
    id: 'fomc-2027-09',
    title: '美联储 FOMC 利率决议与点阵图 (SEP)',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 9,
    day: 15,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['SGE 上海黄金夜盘尾盘', '美股尾盘'],
    description: '北京时间次日02:00发布利率决议（注：9月15日为中国中秋节当天休市，国内夜盘暂停）。',
  },
  {
    id: 'holiday-midautumn-2027',
    title: '中秋节休市（9月15日放假1天）',
    region: '中国',
    category: 'holiday-session',
    impact: 'medium',
    year: 2027,
    month: 9,
    day: 15,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股', 'SGE 上海黄金', '国内期货交易所'],
    description: '9月15日（周三）中秋节休市1天，前一日晚间通常无夜盘。',
  },
  {
    id: 'holiday-national-2027',
    title: '国庆节长假休市（10月1日至10月7日放假调休）',
    region: '中国',
    category: 'holiday-session',
    impact: 'high',
    year: 2027,
    month: 10,
    day: 1,
    hour: 9,
    minute: 0,
    timezone: 'Asia/Shanghai',
    tzShort: 'BJT',
    allDay: true,
    affectedMarkets: ['A股休市', 'SGE 上海黄金休市', '国内期货交易所休市'],
    description: '10月1日（周五）至10月7日（周四）休市，9月30日晚无夜盘；假期间海外贵金属与美股照常交易。',
  },
  {
    id: 'fomc-2027-11',
    title: '美联储 FOMC 利率决议与点阵图 (SEP)',
    region: '美国',
    category: 'central-bank',
    impact: 'high',
    year: 2027,
    month: 11,
    day: 17,
    hour: 14,
    minute: 0,
    timezone: 'America/New_York',
    tzShort: 'ET',
    affectedMarkets: ['国际现货黄金 XAUUSD', '美股尾盘', 'SGX 富时A50夜盘'],
    description: '美国已切换冬令时，决议公布为北京时间次日凌晨03:00。',
  },
];

/**
 * Dynamically generates recurring high-signal calendar events for any month in 2026-2027
 * (China LPR 20th, China Official PMI month-end, A-share/COMEX/US Quadruple Witching 3rd Friday,
 * and US First-Friday NFP windows for months without explicit overrides).
 */
export function getCalendarEventsForMonth(year: number, month: number): CalendarEventItem[] {
  const items: CalendarEventItem[] = [];

  // 1. Verified explicit events matching target Beijing Time month
  for (const spec of VERIFIED_SPECS) {
    const ev = buildEvent(spec);
    const bjt = getZonedParts(ev.utcMs, 'Asia/Shanghai');
    if (bjt.year === year && bjt.month === month) {
      items.push(ev);
    }
  }

  // 2. China LPR (20th of month, next business day if weekend) at 09:00 BJT
  const [lprY, lprM, lprD] = getNextBusinessDay(year, month, 20);
  if (lprY === year && lprM === month) {
    items.push(
      buildEvent({
        id: `cn-lpr-${year}-${month}`,
        title: '中国贷款市场报价利率 (1年期/5年期 LPR)',
        region: '中国',
        category: 'central-bank',
        impact: 'high',
        year: lprY,
        month: lprM,
        day: lprD,
        hour: 9,
        minute: 0,
        timezone: 'Asia/Shanghai',
        tzShort: 'BJT',
        affectedMarkets: ['A股 沪深京', '国债期货 CFFEX', '港股', '离岸人民币'],
        description: '全国银行间同业拆借中心于每月20日（遇节假日顺延）09:00公布最新LPR报价，在A股集合竞价前落地。',
      }),
    );
  }

  // 3. China Official NBS Manufacturing PMI (last day of month at 09:30 BJT)
  const lastDay = getLastDayOfMonth(year, month);
  items.push(
    buildEvent({
      id: `cn-pmi-${year}-${month}`,
      title: '中国官方制造业 / 非制造业 PMI',
      region: '中国',
      category: 'macro-data',
      impact: 'medium',
      year,
      month,
      day: lastDay,
      hour: 9,
      minute: 30,
      timezone: 'Asia/Shanghai',
      tzShort: 'BJT',
      affectedMarkets: ['A股 沪深京', 'SHFE 铜/黑色商品', 'SGX 富时A50'],
      description: '国家统计局于每月最后一日09:30公布中国制造业与服务业景气指数，直接影响顺周期金属与A股早盘。',
    }),
  );

  // 4. 3rd Friday: China Index Futures Delivery + US Quadruple Witching (Mar/Jun/Sep/Dec)
  const thirdFriday = getNthWeekdayOfMonth(year, month, 5, 3);
  items.push(
    buildEvent({
      id: `cn-expiry-${year}-${month}`,
      title: '中金所股指期货 (IF/IH/IC/IM) 当月合约交割日',
      region: '中国',
      category: 'expiry-fixing',
      impact: 'medium',
      year,
      month,
      day: thirdFriday,
      hour: 13,
      minute: 0,
      timezone: 'Asia/Shanghai',
      tzShort: 'BJT',
      affectedMarkets: ['CFFEX 股指期货', 'A股 沪深300/中证500权重'],
      description: '每月第三个周五为A股股指期货交割日，下午13:00–15:00现货尾盘移仓与交割结算价波动需重点关注。',
    }),
  );

  if (month === 3 || month === 6 || month === 9 || month === 12) {
    items.push(
      buildEvent({
        id: `us-quad-witch-${year}-${month}`,
        title: '美股“四巫日” (Quadruple Witching 季度衍生品结算)',
        region: '美国',
        category: 'expiry-fixing',
        impact: 'high',
        year,
        month,
        day: thirdFriday,
        hour: 16,
        minute: 0,
        timezone: 'America/New_York',
        tzShort: 'ET',
        affectedMarkets: ['美股常规盘收盘', 'SGX 富时A50夜盘'],
        description: '季月第三个周五美股股指期货、股指期权、个股期货与个股期权同日到期，收盘前一小时成交量常显著放大。',
      }),
    );
  }

  // 5. US NFP default first Friday (08:30 ET) for months >= 2027-02 where not explicitly overridden
  const hasExplicitNfp = items.some((e) => e.id.startsWith('nfp-'));
  if (!hasExplicitNfp && (year > 2027 || (year === 2027 && month >= 2))) {
    const firstFriday = getNthWeekdayOfMonth(year, month, 5, 1);
    items.push(
      buildEvent({
        id: `nfp-auto-${year}-${month}`,
        title: '美国非农就业人数 (NFP) 与失业率（常规首周五窗口）',
        region: '美国',
        category: 'macro-data',
        impact: 'high',
        year,
        month,
        day: firstFriday,
        hour: 8,
        minute: 30,
        timezone: 'America/New_York',
        tzShort: 'ET',
        affectedMarkets: ['SGE 上海黄金夜盘', 'SHFE 沪金夜盘', 'COMEX 黄金', '美股盘前'],
        description: '美东每月第一个周五08:30发布（夏令时20:30 BJT / 冬令时21:30 BJT），直接冲击上海黄金夜盘。',
      }),
    );
  }

  items.sort((a, b) => a.utcMs - b.utcMs);
  return items;
}

export function getUpcomingEvents(fromUtcMs: number, limit = 6): CalendarEventItem[] {
  const bjt = getZonedParts(fromUtcMs, 'Asia/Shanghai');
  const m1 = getCalendarEventsForMonth(bjt.year, bjt.month);
  const nextMonth = bjt.month === 12 ? 1 : bjt.month + 1;
  const nextYear = bjt.month === 12 ? bjt.year + 1 : bjt.year;
  const m2 = getCalendarEventsForMonth(nextYear, nextMonth);

  const combined = [...m1, ...m2].sort((a, b) => a.utcMs - b.utcMs);
  // Include today's earlier events or upcoming events within the window
  const startOfTodayBjt = localWallTimeToUtcMs(
    bjt.year,
    bjt.month,
    bjt.day,
    0,
    0,
    0,
    'Asia/Shanghai',
  );
  return combined.filter((ev) => ev.utcMs >= startOfTodayBjt).slice(0, limit);
}

export function formatEventDateHeader(bjtDateStr: string): string {
  const [y, m, d] = bjtDateStr.split('-').map(Number);
  const utc = localWallTimeToUtcMs(y, m, d, 0, 12, 0, 'Asia/Shanghai');
  const p = getZonedParts(utc, 'Asia/Shanghai');
  return `${p.month}月${p.day}日 ${WEEKDAY_CN[p.weekday]}`;
}
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/utils/timeEngine.ts"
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
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/components/TimelineMatrix.tsx"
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
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/components/MarketTable.tsx"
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
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/components/MarketDetailDrawer.tsx"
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
EOF_MARKET_CLOCK_FILE_END

cat << 'EOF_MARKET_CLOCK_FILE_END' > "src/components/FinancialCalendar.tsx"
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
EOF_MARKET_CLOCK_FILE_END

echo "==> 正在安装依赖 (npm install)..."
npm install

echo "==> 启动本地开发服务器: http://localhost:3000"
npm run dev
