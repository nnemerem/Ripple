import { useEffect, useMemo, useState } from "react";
import { motion } from "framer-motion";
import {
  Check,
  CheckCircle2,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Clock3,
  Copy,
  Download,
  Search,
  SearchX,
  XCircle,
} from "lucide-react";
import type { Txn, TxnStatus } from "../lib/data";
import { avatarStyle, fmtMoney, formatTxnTime, initialsOf, providerColor } from "../lib/data";
import { cn } from "../utils/cn";

const PAGE_SIZE = 8;

type FilterId = "all" | TxnStatus;
type SortId = "newest" | "oldest" | "amount-desc" | "amount-asc";

const SORTS: Array<{ id: SortId; label: string }> = [
  { id: "newest", label: "Newest first" },
  { id: "oldest", label: "Oldest first" },
  { id: "amount-desc", label: "Amount: high → low" },
  { id: "amount-asc", label: "Amount: low → high" },
];

const STATUS_CONFIG: Record<
  TxnStatus,
  { icon: typeof CheckCircle2; cls: string; label: string }
> = {
  successful: {
    icon: CheckCircle2,
    cls: "bg-emerald-50 text-emerald-700 ring-emerald-600/15",
    label: "Successful",
  },
  pending: { icon: Clock3, cls: "bg-amber-50 text-amber-700 ring-amber-600/20", label: "Pending" },
  failed: { icon: XCircle, cls: "bg-rose-50 text-rose-600 ring-rose-600/15", label: "Failed" },
};

function StatusBadge({ status }: { status: TxnStatus }) {
  const cfg = STATUS_CONFIG[status];
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1.5 whitespace-nowrap rounded-full px-2.5 py-1 text-[11.5px] font-bold ring-1 ring-inset",
        cfg.cls
      )}
    >
      <cfg.icon className={cn("h-3 w-3", status === "pending" && "animate-pulse")} />
      {cfg.label}
    </span>
  );
}

interface TableProps {
  txns: Txn[];
  query: string;
  onQuery: (q: string) => void;
  live: boolean;
}

export default function TransactionsTable({ txns, query, onQuery, live }: TableProps) {
  const [status, setStatus] = useState<FilterId>("all");
  const [sort, setSort] = useState<SortId>("newest");
  const [page, setPage] = useState(0);
  const [copied, setCopied] = useState<string | null>(null);

  const counts = useMemo(() => {
    const c: Record<FilterId, number> = { all: txns.length, successful: 0, pending: 0, failed: 0 };
    for (const t of txns) c[t.status] += 1;
    return c;
  }, [txns]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    const list = txns.filter(
      (t) =>
        (status === "all" || t.status === status) &&
        (!q ||
          [t.id, t.customer, t.email, t.product, t.method].some((f) =>
            f.toLowerCase().includes(q)
          ))
    );
    switch (sort) {
      case "newest":
        list.sort((a, b) => b.at - a.at);
        break;
      case "oldest":
        list.sort((a, b) => a.at - b.at);
        break;
      case "amount-desc":
        list.sort((a, b) => b.amount - a.amount);
        break;
      case "amount-asc":
        list.sort((a, b) => a.amount - b.amount);
        break;
    }
    return list;
  }, [txns, query, status, sort]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  useEffect(() => setPage(0), [query, status, sort]);
  const safePage = Math.min(page, totalPages - 1);
  const rows = filtered.slice(safePage * PAGE_SIZE, safePage * PAGE_SIZE + PAGE_SIZE);

  const copy = async (id: string) => {
    try {
      await navigator.clipboard.writeText(id);
    } catch {
      /* clipboard unavailable */
    }
    setCopied(id);
    window.setTimeout(() => setCopied((c) => (c === id ? null : c)), 1400);
  };

  const exportCSV = () => {
    const head = ["ID", "Customer", "Email", "Product", "Method", "Amount", "Status", "Date"];
    const body = filtered.map((t) => [
      t.id,
      t.customer,
      t.email,
      t.product,
      t.method,
      t.amount.toFixed(2),
      t.status,
      new Date(t.at).toISOString(),
    ]);
    const csv = [head, ...body]
      .map((r) => r.map((c) => `"${String(c).replace(/"/g, '""')}"`).join(","))
      .join("\n");
    const url = URL.createObjectURL(new Blob([csv], { type: "text/csv;charset=utf-8" }));
    const a = document.createElement("a");
    a.href = url;
    a.download = "duka-transactions.csv";
    a.click();
    URL.revokeObjectURL(url);
  };

  const FILTERS: Array<{ id: FilterId; label: string }> = [
    { id: "all", label: "All" },
    { id: "successful", label: "Successful" },
    { id: "pending", label: "Pending" },
    { id: "failed", label: "Failed" },
  ];

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.55, delay: 0.48, ease: [0.22, 1, 0.36, 1] }}
      className="overflow-hidden rounded-2xl border border-zinc-200/70 bg-white shadow-[0_1px_2px_rgba(16,24,40,0.05)]"
    >
      {/* Toolbar */}
      <div className="space-y-4 border-b border-zinc-100 p-4 sm:p-5">
        <div className="flex flex-wrap items-center gap-3">
          <div className="mr-auto">
            <h3 className="font-display text-[15px] font-semibold text-zinc-900">
              Recent transactions
            </h3>
            {live ? (
              <p className="mt-0.5 flex items-center gap-1.5 text-xs text-zinc-500">
                <span className="relative flex h-1.5 w-1.5">
                  <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-emerald-400 opacity-75" />
                  <span className="relative inline-flex h-1.5 w-1.5 rounded-full bg-emerald-500" />
                </span>
                Live feed — new sales settle automatically
              </p>
            ) : (
              <p className="mt-0.5 text-xs text-zinc-500">
                Feed paused — resume live updates from the header
              </p>
            )}
          </div>

          {/* Search */}
          <div className="relative">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-zinc-400" />
            <input
              value={query}
              onChange={(e) => onQuery(e.target.value)}
              placeholder="Search…"
              className="h-9 w-full rounded-xl border border-zinc-200 bg-white pl-9 pr-3 text-[13px] text-zinc-800 placeholder-zinc-400 outline-none transition focus:border-emerald-500/50 focus:ring-4 focus:ring-emerald-500/10 sm:w-48"
            />
          </div>

          {/* Sort */}
          <div className="relative">
            <select
              value={sort}
              onChange={(e) => setSort(e.target.value as SortId)}
              className="h-9 appearance-none rounded-xl border border-zinc-200 bg-white pl-3 pr-8 text-xs font-semibold text-zinc-600 outline-none transition hover:border-zinc-300 focus:border-emerald-500/50 focus:ring-4 focus:ring-emerald-500/10"
            >
              {SORTS.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.label}
                </option>
              ))}
            </select>
            <ChevronDown className="pointer-events-none absolute right-2.5 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-zinc-400" />
          </div>

          {/* Export */}
          <button
            onClick={exportCSV}
            className="flex h-9 items-center gap-2 rounded-xl bg-carbon-900 px-3.5 text-xs font-bold text-white transition hover:bg-carbon-800 active:scale-[0.97]"
          >
            <Download className="h-3.5 w-3.5" />
            <span className="hidden sm:inline">Export CSV</span>
          </button>
        </div>

        {/* Status filter pills */}
        <div className="flex gap-2 overflow-x-auto light-scroll pb-0.5">
          {FILTERS.map((f) => (
            <button
              key={f.id}
              onClick={() => setStatus(f.id)}
              className={cn(
                "flex shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-3.5 py-1.5 text-xs font-semibold transition-all active:scale-[0.97]",
                status === f.id
                  ? "border-carbon-900 bg-carbon-900 text-white shadow-[0_4px_12px_-4px_rgba(12,15,13,0.5)]"
                  : "border-zinc-200 bg-white text-zinc-600 hover:border-zinc-300 hover:bg-zinc-50"
              )}
            >
              {f.label}
              <span
                className={cn(
                  "tnum",
                  status === f.id ? "text-white/50" : "text-zinc-400"
                )}
              >
                {counts[f.id]}
              </span>
            </button>
          ))}
        </div>
      </div>

      {/* Table */}
      <div className="overflow-x-auto light-scroll">
        <table className="w-full min-w-[880px] border-collapse text-left">
          <thead>
            <tr className="bg-zinc-50/70">
              {["Transaction", "Customer", "Method", "Date", "Status"].map((h) => (
                <th
                  key={h}
                  className="px-5 py-3 text-[11px] font-bold uppercase tracking-[0.08em] text-zinc-500"
                >
                  {h}
                </th>
              ))}
              <th className="px-5 py-3 text-right text-[11px] font-bold uppercase tracking-[0.08em] text-zinc-500">
                Amount
              </th>
            </tr>
          </thead>
          <tbody className="divide-y divide-zinc-100">
            {rows.length === 0 ? (
              <tr>
                <td colSpan={6} className="py-16 text-center">
                  <SearchX className="mx-auto h-7 w-7 text-zinc-300" />
                  <p className="mt-3 text-sm font-semibold text-zinc-700">No transactions found</p>
                  <p className="mt-0.5 text-xs text-zinc-400">Try a different search or filter</p>
                  <button
                    onClick={() => {
                      onQuery("");
                      setStatus("all");
                    }}
                    className="mt-4 rounded-lg border border-zinc-200 px-3.5 py-1.5 text-xs font-bold text-zinc-600 transition hover:bg-zinc-50"
                  >
                    Clear filters
                  </button>
                </td>
              </tr>
            ) : (
              rows.map((t) => (
                <motion.tr
                  key={t.id}
                  initial={
                    t.isNew
                      ? { opacity: 0, y: -12, backgroundColor: "rgba(209,250,229,0.9)" }
                      : false
                  }
                  animate={{ opacity: 1, y: 0, backgroundColor: "rgba(255,255,255,0)" }}
                  transition={{ duration: t.isNew ? 1.5 : 0.3, ease: "easeOut" }}
                  className="group transition-colors hover:bg-zinc-50/80"
                >
                  {/* Transaction */}
                  <td className="px-5 py-4">
                    <div className="flex items-center gap-1">
                      <div>
                        <div className="font-mono text-[12.5px] font-semibold text-zinc-800">
                          {t.id}
                        </div>
                        <div className="mt-0.5 max-w-[150px] truncate text-[11.5px] text-zinc-400">
                          {t.product}
                        </div>
                      </div>
                      <button
                        onClick={() => copy(t.id)}
                        aria-label={`Copy ${t.id}`}
                        className="rounded-md p-1 text-zinc-300 opacity-0 transition hover:bg-zinc-100 hover:text-zinc-500 focus:opacity-100 group-hover:opacity-100"
                      >
                        {copied === t.id ? (
                          <Check className="h-3.5 w-3.5 text-emerald-500" />
                        ) : (
                          <Copy className="h-3.5 w-3.5" />
                        )}
                      </button>
                    </div>
                  </td>
                  {/* Customer */}
                  <td className="px-5 py-4">
                    <div className="flex items-center gap-3">
                      <div
                        className={cn(
                          "flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-[10px] font-bold text-white",
                          avatarStyle(t.customer)
                        )}
                      >
                        {initialsOf(t.customer)}
                      </div>
                      <div className="min-w-0">
                        <div className="truncate text-[13px] font-semibold text-zinc-800">
                          {t.customer}
                        </div>
                        <div className="truncate text-[11.5px] text-zinc-400">{t.email}</div>
                      </div>
                    </div>
                  </td>
                  {/* Method */}
                  <td className="px-5 py-4">
                    <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full bg-zinc-100/80 px-2.5 py-1 text-xs font-semibold text-zinc-700">
                      <span
                        className="h-1.5 w-1.5 rounded-full"
                        style={{ backgroundColor: providerColor(t.method) }}
                      />
                      {t.method}
                    </span>
                  </td>
                  {/* Date */}
                  <td className="whitespace-nowrap px-5 py-4 text-[12.5px] font-medium text-zinc-500 tnum">
                    {formatTxnTime(t.at)}
                  </td>
                  {/* Status */}
                  <td className="px-5 py-4">
                    <StatusBadge status={t.status} />
                  </td>
                  {/* Amount */}
                  <td className="whitespace-nowrap px-5 py-4 text-right text-[13.5px] font-bold text-zinc-900 tnum">
                    {fmtMoney(t.amount)}
                  </td>
                </motion.tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      <div className="flex items-center justify-between gap-3 border-t border-zinc-100 px-4 py-3.5 sm:px-5">
        <p className="text-[11.5px] font-medium text-zinc-500">
          {filtered.length === 0
            ? "0 results"
            : `Showing ${safePage * PAGE_SIZE + 1}–${Math.min(
                filtered.length,
                (safePage + 1) * PAGE_SIZE
              )} of ${filtered.length}`}
        </p>
        <div className="flex items-center gap-1.5">
          <button
            onClick={() => setPage((p) => Math.max(0, p - 1))}
            disabled={safePage === 0}
            aria-label="Previous page"
            className="flex h-8 w-8 items-center justify-center rounded-lg border border-zinc-200 text-zinc-500 transition hover:bg-zinc-50 disabled:opacity-40 disabled:hover:bg-transparent"
          >
            <ChevronLeft className="h-4 w-4" />
          </button>
          <div className="hidden items-center gap-1 sm:flex">
            {Array.from({ length: totalPages }, (_, i) => (
              <button
                key={i}
                onClick={() => setPage(i)}
                className={cn(
                  "flex h-8 min-w-8 items-center justify-center rounded-lg px-2 text-xs font-bold transition",
                  i === safePage
                    ? "bg-carbon-900 text-white"
                    : "text-zinc-500 hover:bg-zinc-100"
                )}
              >
                {i + 1}
              </button>
            ))}
          </div>
          <span className="text-xs font-semibold text-zinc-500 sm:hidden">
            {safePage + 1} / {totalPages}
          </span>
          <button
            onClick={() => setPage((p) => Math.min(totalPages - 1, p + 1))}
            disabled={safePage >= totalPages - 1}
            aria-label="Next page"
            className="flex h-8 w-8 items-center justify-center rounded-lg border border-zinc-200 text-zinc-500 transition hover:bg-zinc-50 disabled:opacity-40 disabled:hover:bg-transparent"
          >
            <ChevronRight className="h-4 w-4" />
          </button>
        </div>
      </div>
    </motion.div>
  );
}
