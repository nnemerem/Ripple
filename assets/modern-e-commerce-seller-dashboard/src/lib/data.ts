/* ------------------------------------------------------------------ */
/*  Data layer — deterministic (seeded) generators + live simulation  */
/* ------------------------------------------------------------------ */

export type TxnStatus = "successful" | "pending" | "failed";

export interface Txn {
  id: string;
  customer: string;
  email: string;
  product: string;
  method: string;
  amount: number;
  status: TxnStatus;
  at: number; // epoch ms
  isNew?: boolean;
}

export interface SeriesPoint {
  label: string;
  revenue: number;
  orders: number;
}

export interface Provider {
  name: string;
  share: number; // 0..1
  color: string;
  blurb: string;
}

/* ----------------------------- PRNG ------------------------------ */

function mulberry32(seed: number) {
  let a = seed;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/* --------------------------- Providers --------------------------- */

/** Local payment rails the store settles through */
export const PROVIDERS: Provider[] = [
  { name: "M-Pesa", share: 0.38, color: "#10B981", blurb: "Mobile money" },
  { name: "Paystack", share: 0.24, color: "#0D9488", blurb: "Cards & USSD" },
  { name: "Card", share: 0.18, color: "#334155", blurb: "Visa / Mastercard" },
  { name: "Bank Transfer", share: 0.12, color: "#94A3B8", blurb: "Direct debit" },
  { name: "Flutterwave", share: 0.08, color: "#F59E0B", blurb: "Cross-border" },
];

export const GROSS_VOLUME = 62480;

export const providerColor = (name: string) =>
  PROVIDERS.find((p) => p.name === name)?.color ?? "#64748B";

/* --------------------------- Customers --------------------------- */

const CUSTOMERS: Array<[string, string]> = [
  ["Amina Yusuf", "amina.yusuf@gmail.com"],
  ["David Otieno", "d.otieno@outlook.com"],
  ["Wanjiku Njoroge", "wanjiku.n@gmail.com"],
  ["Kwame Mensah", "kwame.mensah@yahoo.com"],
  ["Tunde Balogun", "tunde.balogun@gmail.com"],
  ["Zawadi Mwangi", "z.mwangi@icloud.com"],
  ["Nia Kamau", "nia.kamau@gmail.com"],
  ["Musa Keita", "musa.keita@gmail.com"],
  ["Fatima Al-Hassan", "fatima.alhassan@gmail.com"],
  ["Brian Kiprop", "b.kiprop@proton.me"],
  ["Achieng Odhiambo", "achieng.o@gmail.com"],
  ["Kofi Boateng", "kofi.boateng@gmail.com"],
  ["Selam Tesfaye", "selam.t@gmail.com"],
  ["Chidi Okafor", "chidi.okafor@yahoo.com"],
  ["Naliaka Wesonga", "naliaka.w@gmail.com"],
  ["Juma Hassan", "juma.hassan@gmail.com"],
  ["Grace Muthoni", "grace.muthoni@icloud.com"],
  ["Idris Sow", "idris.sow@gmail.com"],
  ["Neema Abdul", "neema.abdul@gmail.com"],
  ["Otis Nyanchama", "o.nyanchama@gmail.com"],
  ["Halima Dube", "halima.dube@yahoo.com"],
  ["Sipho Ndlovu", "sipho.n@gmail.com"],
  ["Rehema Juma", "rehema.juma@gmail.com"],
  ["Esi Appiah", "esi.appiah@outlook.com"],
];

const PRODUCTS = [
  "Kikoi throw blanket",
  "Maasai bead necklace",
  "Sisal market basket",
  "Kente cushion cover",
  "Cold-pressed avocado oil",
  "Shea butter jar · 500ml",
  "Ankara tote bag",
  "Olivewood serving bowl",
  "Swahili door mat",
  "Kitenge headwrap",
  "Arabica beans · 1kg",
  "Batik wall hanging",
  "Leather sandals",
  "Soapstone sculpture",
  "Woven lampshade",
  "Coastal spice box set",
];

/* ------------------------- Transactions -------------------------- */

let txnCounter = 90214;

function pickProvider(roll: number): string {
  let acc = 0;
  for (const p of PROVIDERS) {
    acc += p.share;
    if (roll <= acc) return p.name;
  }
  return PROVIDERS[0].name;
}

function pickStatus(roll: number): TxnStatus {
  if (roll < 0.78) return "successful";
  if (roll < 0.95) return "pending";
  return "failed";
}

export function genTransactions(count: number): Txn[] {
  const r = mulberry32(987654);
  const list: Txn[] = [];
  let t = Date.now() - 1000 * 60 * 11;
  for (let i = 0; i < count; i++) {
    t -= (0.35 + r() * 5) * 3_600_000;
    const c = CUSTOMERS[Math.floor(r() * CUSTOMERS.length)];
    list.push({
      id: `TXN-${txnCounter--}`,
      customer: c[0],
      email: c[1],
      product: PRODUCTS[Math.floor(r() * PRODUCTS.length)],
      method: pickProvider(r()),
      amount: Math.round((12 + r() * r() * 740) * 100) / 100,
      status: pickStatus(r()),
      at: Math.round(t),
    });
  }
  return list;
}

/** Non-deterministic fresh transaction for the live feed */
export function makeLiveTxn(): Txn {
  const r = Math.random;
  const c = CUSTOMERS[Math.floor(r() * CUSTOMERS.length)];
  return {
    id: `TXN-${txnCounter--}`,
    customer: c[0],
    email: c[1],
    product: PRODUCTS[Math.floor(r() * PRODUCTS.length)],
    method: pickProvider(r()),
    amount: Math.round((12 + r() * r() * 740) * 100) / 100,
    status: pickStatus(r()),
    at: Date.now(),
    isNew: true,
  };
}

/* ---------------------------- Series ----------------------------- */

export function dailySeries(days: number): SeriesPoint[] {
  const r = mulberry32(days * 7919 + 13);
  const pts: SeriesPoint[] = [];
  const now = new Date();
  for (let i = days - 1; i >= 0; i--) {
    const d = new Date(now);
    d.setDate(now.getDate() - i);
    const dow = d.getDay();
    const weekend = dow === 0 || dow === 6 ? 1.32 : 1;
    const trend = 1 + (days - 1 - i) * 0.007;
    const noise = 0.7 + r() * 0.62;
    const revenue = Math.round(1150 * weekend * trend * noise);
    const orders = Math.max(9, Math.round(revenue / (33 + r() * 9)));
    pts.push({
      label: d.toLocaleDateString("en-US", { weekday: "short", day: "numeric" }),
      revenue,
      orders,
    });
  }
  return pts;
}

export function monthlySeries(): SeriesPoint[] {
  const r = mulberry32(4242);
  const pts: SeriesPoint[] = [];
  const now = new Date();
  for (let i = 11; i >= 0; i--) {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
    const m = d.getMonth();
    const seasonal = 0.9 + 0.14 * Math.sin((m / 12) * Math.PI * 2 + 0.8);
    const trend = 0.86 + ((11 - i) / 11) * 0.34;
    const noise = 0.9 + r() * 0.22;
    const revenue = Math.round(33500 * seasonal * trend * noise);
    pts.push({
      label: d.toLocaleDateString("en-US", { month: "short" }),
      revenue,
      orders: Math.round(revenue / 37),
    });
  }
  return pts;
}

/** Small sparkline datasets for KPI cards */
export function sparkPoints(seed: number, n = 14, base = 42, vol = 16, trend = 1.4): number[] {
  const r = mulberry32(seed);
  const out: number[] = [];
  let v = base;
  for (let i = 0; i < n; i++) {
    v = Math.max(6, v + (r() - 0.46) * vol + trend);
    out.push(v);
  }
  return out;
}

/* ------------------------- Notifications ------------------------- */

export interface Notice {
  tone: "emerald" | "amber" | "rose" | "zinc";
  title: string;
  body: string;
  time: string;
}

export const NOTIFICATIONS: Notice[] = [
  { tone: "emerald", title: "Payout processed", body: "$4,210.00 sent to M-Pesa ···· 8042", time: "12 min ago" },
  { tone: "amber", title: "Payout scheduled", body: "$12,847.05 settles Friday at 9:00 AM", time: "1 hr ago" },
  { tone: "rose", title: "Dispute opened", body: "TXN-90177 contested — respond within 5 days", time: "3 hrs ago" },
  { tone: "zinc", title: "New provider live", body: "Flutterwave settlement enabled for your store", time: "Yesterday" },
];

/* --------------------------- Formatting -------------------------- */

export const fmtMoney = (n: number, decimals = 2) =>
  new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  }).format(n);

export const fmtNum = (n: number) => Math.round(n).toLocaleString("en-US");

export const fmtCompact = (n: number) =>
  new Intl.NumberFormat("en-US", { notation: "compact", maximumFractionDigits: 1 }).format(n);

export function formatTxnTime(ts: number): string {
  const d = new Date(ts);
  const now = new Date();
  const time = d.toLocaleTimeString("en-US", { hour: "2-digit", minute: "2-digit", hour12: false });
  if (d.toDateString() === now.toDateString()) return `Today, ${time}`;
  const yest = new Date(now.getTime() - 86_400_000);
  if (yest.toDateString() === d.toDateString()) return `Yesterday, ${time}`;
  return `${d.toLocaleDateString("en-US", { weekday: "short", month: "short", day: "numeric" })} · ${time}`;
}

/* ----------------------------- SVG math -------------------------- */

/** Catmull-Rom → cubic bezier smoothing */
export function smoothPath(pts: Array<[number, number]>): string {
  if (pts.length < 2) return "";
  let d = `M ${pts[0][0].toFixed(2)},${pts[0][1].toFixed(2)}`;
  for (let i = 0; i < pts.length - 1; i++) {
    const p0 = pts[Math.max(0, i - 1)];
    const p1 = pts[i];
    const p2 = pts[i + 1];
    const p3 = pts[Math.min(pts.length - 1, i + 2)];
    const c1x = p1[0] + (p2[0] - p0[0]) / 6;
    const c1y = p1[1] + (p2[1] - p0[1]) / 6;
    const c2x = p2[0] - (p3[0] - p1[0]) / 6;
    const c2y = p2[1] - (p3[1] - p1[1]) / 6;
    d += ` C ${c1x.toFixed(2)},${c1y.toFixed(2)} ${c2x.toFixed(2)},${c2y.toFixed(2)} ${p2[0].toFixed(2)},${p2[1].toFixed(2)}`;
  }
  return d;
}

/** Round a max value up to a "nice" axis ceiling (1 / 2 / 2.5 / 5 × 10ⁿ) */
export function niceCeil(v: number): number {
  const mag = 10 ** Math.floor(Math.log10(v));
  const n = v / mag;
  const nice = n <= 1 ? 1 : n <= 2 ? 2 : n <= 2.5 ? 2.5 : n <= 5 ? 5 : 10;
  return nice * mag;
}

/** Build smoothed line + area paths for a mini sparkline */
export function sparkPaths(values: number[], w = 100, h = 36, pad = 2.5) {
  const min = Math.min(...values);
  const max = Math.max(...values);
  const rng = max - min || 1;
  const pts: Array<[number, number]> = values.map((v, i) => [
    pad + (i * (w - pad * 2)) / (values.length - 1),
    pad + (1 - (v - min) / rng) * (h - pad * 2),
  ]);
  const line = smoothPath(pts);
  const area = `${line} L ${pts[pts.length - 1][0].toFixed(2)},${h} L ${pts[0][0].toFixed(2)},${h} Z`;
  return { line, area };
}

/* ----------------------------- Avatars --------------------------- */

const AVATAR_STYLES = [
  "bg-gradient-to-br from-emerald-500 to-teal-700",
  "bg-gradient-to-br from-teal-500 to-cyan-700",
  "bg-gradient-to-br from-zinc-600 to-zinc-800",
  "bg-gradient-to-br from-emerald-600 to-emerald-900",
  "bg-gradient-to-br from-amber-500 to-orange-600",
  "bg-gradient-to-br from-carbon-600 to-carbon-900",
];

export function avatarStyle(name: string): string {
  let h = 0;
  for (let i = 0; i < name.length; i++) h = (h * 31 + name.charCodeAt(i)) | 0;
  return AVATAR_STYLES[Math.abs(h) % AVATAR_STYLES.length];
}

export function initialsOf(name: string): string {
  return name
    .split(" ")
    .map((p) => p[0])
    .slice(0, 2)
    .join("")
    .toUpperCase();
}
