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
