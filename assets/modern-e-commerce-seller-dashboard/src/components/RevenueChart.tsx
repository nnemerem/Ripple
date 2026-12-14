import { useEffect, useMemo, useRef, useState } from "react";
import type { MouseEvent as ReactMouseEvent } from "react";
import { motion } from "framer-motion";
import { TrendingDown, TrendingUp } from "lucide-react";
import CountUp from "./CountUp";
import {
  dailySeries,
  fmtCompact,
  fmtMoney,
  fmtNum,
  monthlySeries,
  niceCeil,
  smoothPath,
} from "../lib/data";
import { cn } from "../utils/cn";

type RangeId = "7D" | "30D" | "12M";
type Metric = "revenue" | "orders";

const RANGES: Array<{ id: RangeId; label: string; caption: string }> = [
  { id: "7D", label: "7D", caption: "Last 7 days" },
  { id: "30D", label: "30D", caption: "Last 30 days" },
  { id: "12M", label: "12M", caption: "Last 12 months" },
];

const METRICS: Array<{ id: Metric; label: string }> = [
  { id: "revenue", label: "Revenue" },
  { id: "orders", label: "Orders" },
];

/** Measure the chart container with a ResizeObserver */
function useWidth() {
  const ref = useRef<HTMLDivElement | null>(null);
  const [w, setW] = useState(0);
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const ro = new ResizeObserver((entries) => setW(entries[0].contentRect.width));
    ro.observe(el);
    return () => ro.disconnect();
  }, []);
  return [ref, w] as const;
}

const H = 300;
const PAD_L = 48;
const PAD_R = 14;
const PAD_T = 16;
const PAD_B = 30;

export default function RevenueChart() {
  const [range, setRange] = useState<RangeId>("30D");
  const [metric, setMetric] = useState<Metric>("revenue");
  const [hover, setHover] = useState<number | null>(null);
  const [wrapRef, w] = useWidth();

  const series = useMemo(
    () => (range === "12M" ? monthlySeries() : dailySeries(range === "7D" ? 7 : 30)),
    [range]
  );
  const caption = RANGES.find((r) => r.id === range)?.caption ?? "";

  const values = useMemo(
    () => series.map((s) => (metric === "revenue" ? s.revenue : s.orders)),
    [series, metric]
  );
  const total = useMemo(() => values.reduce((a, b) => a + b, 0), [values]);

  const q = Math.max(2, Math.floor(values.length / 4));
  const head = values.slice(0, q).reduce((a, b) => a + b, 0) / q;
  const tail = values.slice(-q).reduce((a, b) => a + b, 0) / q;
  const delta = head > 0 ? ((tail - head) / head) * 100 : 0;

  const innerW = Math.max(10, w - PAD_L - PAD_R);
  const innerH = H - PAD_T - PAD_B;
  const n = values.length;
  const maxV = Math.max(...values, 1);
  const yMax = niceCeil(maxV * 1.12);
  const base = PAD_T + innerH;

  const X = (i: number) => PAD_L + (innerW * i) / Math.max(1, n - 1);
  const Y = (v: number) => PAD_T + (1 - v / yMax) * innerH;

  const lineD = useMemo(() => {
    if (w < 20) return "";
    return smoothPath(values.map((v, i) => [X(i), Y(v)] as [number, number]));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [values, innerW, yMax, w]);

  const areaD = lineD ? `${lineD} L ${X(n - 1).toFixed(2)},${base} L ${X(0).toFixed(2)},${base} Z` : "";

  const ticks = [0, 1, 2, 3].map((i) => (yMax * i) / 3);
  const xTicks = useMemo(() => {
    const k = Math.min(5, n - 1);
    const set = new Set<number>();
    for (let i = 0; i <= k; i++) set.add(Math.round((i * (n - 1)) / k));
    return [...set];
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [n]);

  const handleMove = (e: ReactMouseEvent<SVGSVGElement>) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const px = e.clientX - rect.left;
    const step = innerW / Math.max(1, n - 1);
    const idx = Math.min(n - 1, Math.max(0, Math.round((px - PAD_L) / step)));
    setHover(idx);
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.55, delay: 0.34, ease: [0.22, 1, 0.36, 1] }}
      className="flex h-full flex-col rounded-2xl border border-zinc-200/70 bg-white p-5 shadow-[0_1px_2px_rgba(16,24,40,0.05)] sm:p-6"
    >
      {/* Header */}
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h3 className="font-display text-[15px] font-semibold text-zinc-900">Revenue overview</h3>
          <p className="mt-0.5 text-xs text-zinc-500">{caption} · all payment providers</p>
        </div>
        <div className="text-right">
          <CountUp
            value={total}
            format={metric === "revenue" ? (v) => fmtMoney(v, 0) : fmtNum}
            className="font-display text-[26px] font-bold tracking-tight text-zinc-900 tnum"
          />
          <div className="mt-1 flex justify-end">
            <span
              className={cn(
                "inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-[11px] font-bold",
                delta >= 0 ? "bg-emerald-50 text-emerald-700" : "bg-rose-50 text-rose-600"
              )}
            >
              {delta >= 0 ? <TrendingUp className="h-3 w-3" /> : <TrendingDown className="h-3 w-3" />}
              {Math.abs(delta).toFixed(1)}%
              <span className="font-medium text-zinc-400">prev period</span>
            </span>
          </div>
        </div>
      </div>

      {/* Controls */}
      <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
        <div className="flex rounded-xl bg-zinc-100 p-1">
          {METRICS.map((m) => (
            <button
              key={m.id}
              onClick={() => setMetric(m.id)}
              className={cn(
                "relative rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-colors",
                metric === m.id ? "text-white" : "text-zinc-500 hover:text-zinc-700"
              )}
            >
              {metric === m.id && (
                <motion.span
                  layoutId="metric-pill"
                  className="absolute inset-0 rounded-lg bg-carbon-900"
                  transition={{ type: "spring", stiffness: 420, damping: 34 }}
                />
              )}
              <span className="relative z-10">{m.label}</span>
            </button>
          ))}
        </div>
        <div className="flex gap-1 rounded-xl border border-zinc-200 p-1">
          {RANGES.map((r) => (
            <button
              key={r.id}
              onClick={() => setRange(r.id)}
              className={cn(
                "relative rounded-lg px-3 py-1.5 text-xs font-semibold transition-colors",
                range === r.id ? "text-white" : "text-zinc-500 hover:text-zinc-700"
              )}
            >
              {range === r.id && (
                <motion.span
                  layoutId="range-pill"
                  className="absolute inset-0 rounded-lg bg-emerald-500 shadow-[0_2px_10px_rgba(16,185,129,0.4)]"
                  transition={{ type: "spring", stiffness: 420, damping: 34 }}
                />
              )}
              <span className="relative z-10">{r.label}</span>
            </button>
          ))}
        </div>
      </div>

      {/* Chart */}
      <div ref={wrapRef} className="relative mt-4 flex-1">
        {w > 20 && (
          <svg
            width={w}
            height={H}
            onMouseMove={handleMove}
            onMouseLeave={() => setHover(null)}
            className="block touch-none select-none"
          >
            <defs>
              <linearGradient id="rev-grad" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stopColor="#10B981" stopOpacity="0.18" />
                <stop offset="100%" stopColor="#10B981" stopOpacity="0" />
              </linearGradient>
            </defs>

            {/* Gridlines + Y labels */}
            {ticks.map((t, i) => (
              <g key={i}>
                <line
                  x1={PAD_L}
                  x2={w - PAD_R}
                  y1={Y(t)}
                  y2={Y(t)}
                  stroke={i === 0 ? "#E7E7EB" : "#F3F3F5"}
                  strokeWidth={1}
                />
                <text x={PAD_L - 10} y={Y(t) + 3.5} textAnchor="end" fontSize={10.5} fill="#A1A1AA">
                  {metric === "revenue" ? `$${fmtCompact(t)}` : fmtCompact(t)}
                </text>
              </g>
            ))}

            {/* X labels */}
            {xTicks.map((i) => (
              <text key={i} x={X(i)} y={H - 8} textAnchor="middle" fontSize={10.5} fill="#A1A1AA">
                {series[i].label}
              </text>
            ))}

            {/* Area + line */}
            {areaD && (
              <motion.path
                key={`area-${range}-${metric}`}
                d={areaD}
                fill="url(#rev-grad)"
                initial={{ opacity: 0 }}
                animate={{ opacity: 1 }}
                transition={{ duration: 0.8, delay: 0.3 }}
              />
            )}
            {lineD && (
              <motion.path
                key={`line-${range}-${metric}`}
                d={lineD}
                fill="none"
                stroke="#059669"
                strokeWidth={2.5}
                strokeLinecap="round"
                initial={{ pathLength: 0 }}
                animate={{ pathLength: 1 }}
                transition={{ duration: 1.1, ease: [0.22, 1, 0.36, 1] }}
              />
            )}

            {/* Idle state: pulsing last point */}
            {hover === null && lineD && (
              <g>
                <circle
                  cx={X(n - 1)}
                  cy={Y(values[n - 1])}
                  r={6}
                  fill="rgba(16,185,129,0.35)"
                  className="sonar"
                />
                <circle
                  cx={X(n - 1)}
                  cy={Y(values[n - 1])}
                  r={4.5}
                  fill="#fff"
                  stroke="#059669"
                  strokeWidth={2.5}
                />
              </g>
            )}

            {/* Hover crosshair */}
            {hover !== null && (
              <g>
                <line
                  x1={X(hover)}
                  x2={X(hover)}
                  y1={PAD_T - 2}
                  y2={base}
                  stroke="#D9D9DE"
                  strokeDasharray="3 3"
                />
                <circle cx={X(hover)} cy={Y(values[hover])} r={9} fill="rgba(16,185,129,0.12)" />
                <circle
                  cx={X(hover)}
                  cy={Y(values[hover])}
                  r={4.5}
                  fill="#fff"
                  stroke="#059669"
                  strokeWidth={2.5}
                />
              </g>
            )}
          </svg>
        )}

        {/* Tooltip */}
        {hover !== null && w > 20 && (
          <div
            className="pointer-events-none absolute z-10 -translate-x-1/2 -translate-y-full rounded-xl border border-zinc-200/80 bg-white/95 px-3.5 py-2.5 shadow-[0_12px_28px_-10px_rgba(16,24,40,0.3)] backdrop-blur"
            style={{
              left: Math.min(Math.max(X(hover), 78), w - 78),
              top: Y(values[hover]) - 14,
            }}
          >
            <div className="text-[10px] font-bold uppercase tracking-wider text-zinc-400">
              {series[hover].label}
            </div>
            <div className="mt-0.5 font-display text-sm font-bold text-zinc-900 tnum">
              {metric === "revenue" ? fmtMoney(values[hover], 0) : `${fmtNum(values[hover])} orders`}
            </div>
            <div className="text-[11px] text-zinc-500 tnum">
              {metric === "revenue"
                ? `${fmtNum(series[hover].orders)} orders`
                : `${fmtMoney(series[hover].revenue, 0)} revenue`}
            </div>
          </div>
        )}
      </div>
    </motion.div>
  );
}
