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
