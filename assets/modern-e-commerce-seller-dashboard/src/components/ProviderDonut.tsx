import { useState } from "react";
import { motion } from "framer-motion";
import CountUp from "./CountUp";
import { GROSS_VOLUME, PROVIDERS, fmtMoney } from "../lib/data";
import { cn } from "../utils/cn";

const R = 64;

export default function ProviderDonut() {
  const [active, setActive] = useState<string | null>(null);

  let acc = 0;
  const segs = PROVIDERS.map((p) => {
    const start = acc;
    acc += p.share;
    return { p, start };
  });

  const activeP = PROVIDERS.find((p) => p.name === active) ?? null;

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.55, delay: 0.42, ease: [0.22, 1, 0.36, 1] }}
      className="flex h-full flex-col rounded-2xl border border-zinc-200/70 bg-white p-5 shadow-[0_1px_2px_rgba(16,24,40,0.05)] sm:p-6"
    >
      <div>
        <h3 className="font-display text-[15px] font-semibold text-zinc-900">Payment providers</h3>
        <p className="mt-0.5 text-xs text-zinc-500">Processed volume share · this month</p>
      </div>

      {/* Donut */}
      <div className="relative mx-auto mt-6 w-fit shrink-0">
        <svg width={176} height={176} viewBox="0 0 160 160">
          <circle cx={80} cy={80} r={R} fill="none" stroke="#F3F3F5" strokeWidth={15} />
          {segs.map(({ p, start }, i) => (
            <motion.circle
              key={p.name}
              cx={80}
              cy={80}
              r={R}
              fill="none"
              stroke={p.color}
              strokeLinecap="round"
              transform={`rotate(${start * 360 - 90} 80 80)`}
              initial={{ pathLength: 0, opacity: 1 }}
              animate={{ pathLength: Math.max(p.share - 0.012, 0.01) }}
              transition={{ duration: 0.9, delay: 0.5 + i * 0.09, ease: [0.22, 1, 0.36, 1] }}
              strokeWidth={active === p.name ? 19 : 15}
              opacity={active && active !== p.name ? 0.25 : 1}
              style={{ transition: "stroke-width .2s ease, opacity .2s ease", cursor: "pointer" }}
              onMouseEnter={() => setActive(p.name)}
              onMouseLeave={() => setActive(null)}
            />
          ))}
        </svg>
        <div className="pointer-events-none absolute inset-0 flex flex-col items-center justify-center text-center">
          {activeP ? (
            <>
              <span className="text-[11px] font-semibold text-zinc-500">{activeP.name}</span>
              <span className="font-display text-[26px] font-bold text-zinc-900 tnum">
                {Math.round(activeP.share * 100)}%
              </span>
              <span className="text-[11px] text-zinc-400 tnum">
                {fmtMoney(activeP.share * GROSS_VOLUME, 0)}
              </span>
            </>
          ) : (
            <>
              <span className="text-[11px] font-semibold text-zinc-500">Gross volume</span>
              <CountUp
                value={GROSS_VOLUME}
                format={(n) => fmtMoney(n, 0)}
                className="font-display text-[26px] font-bold text-zinc-900 tnum"
              />
              <span className="text-[11px] text-zinc-400">across {PROVIDERS.length} providers</span>
            </>
          )}
        </div>
      </div>

      {/* Legend */}
      <ul className="mt-6 space-y-1">
        {PROVIDERS.map((p) => (
          <li key={p.name}>
            <button
              onMouseEnter={() => setActive(p.name)}
              onMouseLeave={() => setActive(null)}
              className={cn(
                "flex w-full items-center gap-3 rounded-xl px-3 py-2 text-left transition",
                active === p.name && "bg-zinc-50"
              )}
            >
              <span
                className="h-2.5 w-2.5 shrink-0 rounded-full"
                style={{ backgroundColor: p.color }}
              />
              <span className="min-w-0 flex-1">
                <span className="block text-[13px] font-semibold text-zinc-700">{p.name}</span>
                <span className="block text-[11px] text-zinc-400">{p.blurb}</span>
              </span>
              <span className="text-right">
                <span className="block text-[13px] font-bold text-zinc-800 tnum">
                  {fmtMoney(p.share * GROSS_VOLUME, 0)}
                </span>
                <span className="block text-[11px] text-zinc-400 tnum">
                  {Math.round(p.share * 100)}%
                </span>
              </span>
            </button>
          </li>
        ))}
      </ul>

      {/* Footer stats */}
      <div className="mt-auto grid grid-cols-2 divide-x divide-zinc-200/70 rounded-xl bg-zinc-50/90 pt-1">
        <div className="py-3 text-center">
          <div className="font-display text-[15px] font-bold text-zinc-900 tnum">99.2%</div>
          <div className="mt-0.5 text-[10px] font-bold uppercase tracking-wider text-zinc-400">
            Settlement success
          </div>
        </div>
        <div className="py-3 text-center">
          <div className="font-display text-[15px] font-bold text-zinc-900 tnum">1.8 days</div>
          <div className="mt-0.5 text-[10px] font-bold uppercase tracking-wider text-zinc-400">
            Avg payout speed
          </div>
        </div>
      </div>
    </motion.div>
  );
}
