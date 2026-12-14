import { useEffect, useState } from "react";
import { AnimatePresence, motion } from "framer-motion";
import { Banknote, Calendar, Gauge, Plus, ShoppingBag, Wallet } from "lucide-react";
import SidebarContent from "./components/Sidebar";
import Header from "./components/Header";
import StatCard from "./components/StatCard";
import RevenueChart from "./components/RevenueChart";
import ProviderDonut from "./components/ProviderDonut";
import TransactionsTable from "./components/TransactionsTable";
import { fmtMoney, fmtNum, genTransactions, makeLiveTxn, sparkPoints } from "./lib/data";
import type { Txn } from "./lib/data";
import { cn } from "./utils/cn";

function greeting(): string {
  const h = new Date().getHours();
  if (h < 12) return "Good morning";
  if (h < 17) return "Good afternoon";
  return "Good evening";
}

export default function App() {
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [collapsed, setCollapsed] = useState(false);
  const [live, setLive] = useState(true);
  const [query, setQuery] = useState("");
  const [txns, setTxns] = useState<Txn[]>(() => genTransactions(34));
  const [stats, setStats] = useState({
    sales: 48291.42,
    orders: 1284,
    payouts: 12847.05,
    rate: 3.42,
  });

  /** Inject a fresh transaction (used by the live ticker + manual "record sale") */
  const pushSale = () => {
    const t = makeLiveTxn();
    setTxns((prev) => [t, ...prev].slice(0, 48));
    if (t.status === "successful") {
      setStats((s) => ({ ...s, sales: s.sales + t.amount, orders: s.orders + 1 }));
    } else if (t.status === "pending") {
      setStats((s) => ({ ...s, payouts: s.payouts + t.amount }));
    }
  };

  // Live feed simulation
  useEffect(() => {
    if (!live) return;
    const t = window.setInterval(pushSale, 10000);
    return () => window.clearInterval(t);
  }, [live]);

  // Lock body scroll + close on Escape while the mobile drawer is open
  useEffect(() => {
    document.body.style.overflow = drawerOpen ? "hidden" : "";
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setDrawerOpen(false);
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", onKey);
    };
  }, [drawerOpen]);

  const cards = [
    {
      icon: Banknote,
      label: "Total Sales",
      value: stats.sales,
      format: (n: number) => fmtMoney(n, 0),
      chip: { label: "+12.4%", tone: "up" as const },
      spark: sparkPoints(11, 14, 58, 15, 1.6),
      tile: "emerald" as const,
      sparkTone: "emerald" as const,
    },
    {
      icon: Gauge,
      label: "Conversion Rate",
      value: stats.rate,
      format: (n: number) => `${n.toFixed(2)}%`,
      chip: { label: "+0.4 pts", tone: "up" as const },
      spark: sparkPoints(29, 14, 40, 9, 0.5),
      tile: "emerald" as const,
      sparkTone: "emerald" as const,
    },
    {
      icon: Wallet,
      label: "Pending Payouts",
      value: stats.payouts,
      format: (n: number) => fmtMoney(n, 0),
      chip: { label: "Fri · Apr 12", tone: "neutral" as const },
      spark: sparkPoints(47, 14, 30, 12, 1.0),
      tile: "carbon" as const,
      sparkTone: "carbon" as const,
    },
    {
      icon: ShoppingBag,
      label: "Total Orders",
      value: stats.orders,
      format: fmtNum,
      chip: { label: "+6.2%", tone: "up" as const },
      spark: sparkPoints(73, 14, 44, 13, 1.2),
      tile: "emerald" as const,
      sparkTone: "emerald" as const,
    },
  ];

  return (
    <div className="min-h-screen bg-mist text-zinc-900">
      {/* Desktop sidebar */}
      <aside
        className={cn(
          "fixed inset-y-0 left-0 z-40 hidden bg-carbon-950 transition-[width] duration-300 ease-[cubic-bezier(0.32,0.72,0,1)] lg:block",
          collapsed ? "w-[84px] overflow-visible" : "w-[268px] overflow-hidden"
        )}
      >
        <SidebarContent
          collapsed={collapsed}
          onToggleCollapse={() => setCollapsed((c) => !c)}
        />
      </aside>

      {/* Mobile drawer */}
      <AnimatePresence>
        {drawerOpen && (
          <>
            <motion.div
              key="scrim"
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              transition={{ duration: 0.22 }}
              onClick={() => setDrawerOpen(false)}
              className="fixed inset-0 z-40 bg-carbon-950/50 backdrop-blur-sm lg:hidden"
            />
            <motion.aside
              key="drawer"
              initial={{ x: -320 }}
              animate={{ x: 0 }}
              exit={{ x: -320 }}
              transition={{ type: "spring", stiffness: 330, damping: 36 }}
              className="fixed inset-y-0 left-0 z-50 w-[288px] bg-carbon-950 shadow-2xl lg:hidden"
            >
              <SidebarContent mobile onClose={() => setDrawerOpen(false)} onNavigate={() => setDrawerOpen(false)} />
            </motion.aside>
          </>
        )}
      </AnimatePresence>

      {/* Main column */}
      <div
        className={cn(
          "flex min-h-screen flex-col transition-[padding] duration-300 ease-[cubic-bezier(0.32,0.72,0,1)]",
          collapsed ? "lg:pl-[84px]" : "lg:pl-[268px]"
        )}
      >
        <Header
          onMenu={() => setDrawerOpen(true)}
          query={query}
          onQuery={setQuery}
          live={live}
          onToggleLive={() => setLive((v) => !v)}
        />

        <main className="mx-auto w-full max-w-[1400px] flex-1 space-y-4 px-4 py-6 sm:space-y-6 sm:px-6 lg:px-8 lg:py-8">
          {/* Page heading */}
          <motion.div
            initial={{ opacity: 0, y: 14 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.5, ease: [0.22, 1, 0.36, 1] }}
            className="flex flex-wrap items-end justify-between gap-4"
          >
            <div>
              <h1 className="font-display text-[26px] font-bold tracking-tight text-zinc-900 sm:text-3xl">
                {greeting()}, Amina
              </h1>
              <p className="mt-1 text-sm text-zinc-500">
                Here&apos;s how <span className="font-semibold text-zinc-700">Zawadi Home</span> is
                performing across your local payment providers.
              </p>
            </div>
            <div className="flex items-center gap-2.5">
              <span className="hidden items-center gap-2 rounded-xl border border-zinc-200 bg-white px-3.5 py-2.5 text-xs font-semibold text-zinc-600 sm:flex">
                <Calendar className="h-3.5 w-3.5 text-zinc-400" />
                {new Date().toLocaleDateString("en-US", {
                  weekday: "short",
                  month: "short",
                  day: "numeric",
                })}
              </span>
              <button
                onClick={pushSale}
                className="flex items-center gap-2 rounded-xl bg-carbon-900 px-4 py-2.5 text-xs font-bold text-white shadow-[0_8px_20px_-8px_rgba(12,15,13,0.6)] transition hover:bg-carbon-800 active:scale-[0.97]"
              >
                <Plus className="h-3.5 w-3.5 text-emerald-400" strokeWidth={2.5} />
                Record sale
              </button>
            </div>
          </motion.div>

          {/* KPI cards */}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
            {cards.map((c, i) => (
              <StatCard key={c.label} {...c} index={i} />
            ))}
          </div>

          {/* Chart + providers */}
          <div className="grid grid-cols-1 items-stretch gap-4 sm:gap-6 lg:grid-cols-5">
            <div className="lg:col-span-3">
              <RevenueChart />
            </div>
            <div className="lg:col-span-2">
              <ProviderDonut />
            </div>
          </div>

          {/* Transactions */}
          <TransactionsTable txns={txns} query={query} onQuery={setQuery} live={live} />

          {/* Footer */}
          <div className="flex flex-col items-center justify-between gap-3 border-t border-zinc-200/70 pb-2 pt-5 text-[11.5px] text-zinc-400 sm:flex-row">
            <p className="flex flex-wrap items-center justify-center gap-1.5">
              Settles instantly via
              {["M-Pesa", "Paystack", "Flutterwave"].map((n) => (
                <span
                  key={n}
                  className="rounded-full border border-zinc-200 bg-white px-2 py-0.5 font-semibold text-zinc-500"
                >
                  {n}
                </span>
              ))}
              <span className="hidden sm:inline">+ 2 local rails</span>
            </p>
            <p className="font-medium">Duka Seller Central · v2.4.1</p>
          </div>
        </main>
      </div>
    </div>
  );
}
