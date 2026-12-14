import { useId } from "react";
import { motion } from "framer-motion";
import type { LucideIcon } from "lucide-react";
import { TrendingDown, TrendingUp } from "lucide-react";
import CountUp from "./CountUp";
import { sparkPaths } from "../lib/data";
import { cn } from "../utils/cn";

export interface StatCardProps {
  icon: LucideIcon;
  label: string;
  value: number;
  format: (n: number) => string;
  chip: { label: string; tone: "up" | "down" | "neutral" };
  spark: number[];
  tile?: "emerald" | "carbon";
  sparkTone?: "emerald" | "carbon";
  index: number;
}

const CHIP_STYLES = {
  up: "bg-emerald-50 text-emerald-700",
  down: "bg-rose-50 text-rose-600",
  neutral: "bg-zinc-100 text-zinc-500",
} as const;

export default function StatCard(p: StatCardProps) {
  const gid = useId().replace(/:/g, "");
  const { line, area } = sparkPaths(p.spark);
  const stroke = p.sparkTone === "carbon" ? "#3f3f46" : "#10B981";

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.55, delay: 0.1 + p.index * 0.07, ease: [0.22, 1, 0.36, 1] }}
      className="rounded-2xl border border-zinc-200/70 bg-white p-5 shadow-[0_1px_2px_rgba(16,24,40,0.05)] transition-all duration-300 hover:-translate-y-1 hover:border-zinc-300/80 hover:shadow-[0_18px_36px_-18px_rgba(16,24,40,0.22)]"
    >
      <div className="flex items-start justify-between">
        <div
          className={cn(
            "flex h-10 w-10 items-center justify-center rounded-xl",
            p.tile === "carbon"
              ? "bg-carbon-900 text-emerald-400"
              : "bg-emerald-50 text-emerald-600"
          )}
        >
          <p.icon className="h-[18px] w-[18px]" strokeWidth={2} />
        </div>
        <span
          className={cn(
            "inline-flex items-center gap-1 rounded-full px-2 py-1 text-[11px] font-bold",
            CHIP_STYLES[p.chip.tone]
          )}
        >
          {p.chip.tone === "up" && <TrendingUp className="h-3 w-3" />}
          {p.chip.tone === "down" && <TrendingDown className="h-3 w-3" />}
          {p.chip.label}
        </span>
      </div>

      <div className="mt-4 text-[13px] font-medium text-zinc-500">{p.label}</div>
      <div className="mt-0.5 font-display text-[27px] font-bold tracking-tight text-zinc-900 tnum">
        <CountUp value={p.value} format={p.format} />
      </div>

      <svg viewBox="0 0 100 36" preserveAspectRatio="none" className="mt-3 h-9 w-full">
        <defs>
          <linearGradient id={gid} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={stroke} stopOpacity="0.22" />
            <stop offset="100%" stopColor={stroke} stopOpacity="0" />
          </linearGradient>
        </defs>
        <motion.path
          d={area}
          fill={`url(#${gid})`}
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.55 + p.index * 0.07, duration: 0.6 }}
        />
        <motion.path
          d={line}
          fill="none"
          stroke={stroke}
          strokeWidth={2}
          strokeLinecap="round"
          vectorEffect="non-scaling-stroke"
          initial={{ pathLength: 0 }}
          animate={{ pathLength: 1 }}
          transition={{ delay: 0.4 + p.index * 0.07, duration: 0.9, ease: "easeOut" }}
        />
      </svg>
    </motion.div>
  );
}
