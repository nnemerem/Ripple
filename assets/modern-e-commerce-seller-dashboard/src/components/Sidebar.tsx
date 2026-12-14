import { motion } from "framer-motion";
import type { LucideIcon } from "lucide-react";
import {
  BarChart3,
  Blocks,
  ChevronsLeft,
  ChevronsRight,
  Landmark,
  LayoutDashboard,
  LifeBuoy,
  Megaphone,
  Package,
  Plug2,
  Settings,
  ShieldAlert,
  ShoppingBag,
  Store,
  Users,
  Wallet,
  X,
} from "lucide-react";
import { cn } from "../utils/cn";

interface NavItem {
  icon: LucideIcon;
  label: string;
  badge?: string;
  tone?: "emerald" | "amber";
  active?: boolean;
}

interface Section {
  title: string;
  items: NavItem[];
}

const SECTIONS: Section[] = [
  {
    title: "Menu",
    items: [
      { icon: LayoutDashboard, label: "Dashboard", active: true },
      { icon: ShoppingBag, label: "Orders", badge: "12" },
      { icon: Package, label: "Products" },
      { icon: Users, label: "Customers" },
    ],
  },
  {
    title: "Payments",
    items: [
      { icon: Landmark, label: "Payouts" },
      { icon: Plug2, label: "Providers" },
      { icon: ShieldAlert, label: "Disputes", badge: "1", tone: "amber" },
    ],
  },
  {
    title: "Grow",
    items: [
      { icon: BarChart3, label: "Analytics" },
      { icon: Megaphone, label: "Marketing" },
      { icon: Blocks, label: "Integrations" },
    ],
  },
];

const BADGE_STYLES = {
  emerald: "bg-emerald-400/15 text-emerald-300",
  amber: "bg-amber-400/15 text-amber-300",
} as const;

export interface SidebarContentProps {
  collapsed?: boolean;
  mobile?: boolean;
  onClose?: () => void;
  onNavigate?: () => void;
  onToggleCollapse?: () => void;
}

export default function SidebarContent({
  collapsed = false,
  mobile = false,
  onClose,
  onNavigate,
  onToggleCollapse,
}: SidebarContentProps) {
  const renderItem = (item: NavItem) => (
    <li key={item.label}>
      <a
        href="#"
        onClick={(e) => {
          e.preventDefault();
          onNavigate?.();
        }}
        className={cn(
          "group relative flex items-center gap-3 rounded-xl text-[13.5px] font-medium transition-colors duration-200",
          collapsed ? "justify-center px-0 py-2.5" : "py-2.5 pl-4 pr-3",
          item.active
            ? "bg-white/[0.07] text-white"
            : "text-zinc-400 hover:bg-white/[0.045] hover:text-zinc-100"
        )}
      >
        {item.active && (
          <span className="absolute left-0 top-1/2 h-5 w-[3px] -translate-y-1/2 rounded-full bg-emerald-400 shadow-[0_0_12px_rgba(52,211,153,0.8)]" />
        )}
        <item.icon
          className={cn("h-[18px] w-[18px] shrink-0", item.active && "text-emerald-400")}
          strokeWidth={2}
        />
        {!collapsed && <span className="truncate">{item.label}</span>}
        {!collapsed && item.badge && (
          <span
            className={cn(
              "ml-auto rounded-full px-2 py-0.5 text-[11px] font-bold",
              BADGE_STYLES[item.tone ?? "emerald"]
            )}
          >
            {item.badge}
          </span>
        )}
        {collapsed && item.badge && (
          <span
            className={cn(
              "absolute right-2.5 top-2 h-1.5 w-1.5 rounded-full",
              item.tone === "amber" ? "bg-amber-400" : "bg-emerald-400"
            )}
          />
        )}
        {collapsed && (
          <span className="pointer-events-none absolute left-full top-1/2 z-50 ml-4 -translate-y-1/2 whitespace-nowrap rounded-lg border border-white/10 bg-carbon-800 px-2.5 py-1.5 text-xs font-semibold text-white opacity-0 shadow-2xl transition-opacity duration-150 group-hover:opacity-100">
            {item.label}
          </span>
        )}
      </a>
    </li>
  );

  return (
    <div className="flex h-full flex-col">
      {/* Brand */}
      <div
        className={cn(
          "flex h-16 shrink-0 items-center gap-3 border-b border-white/[0.06]",
          collapsed ? "justify-center px-2" : "px-5"
        )}
      >
        <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-emerald-500 shadow-[0_0_28px_rgba(16,185,129,0.4)]">
          <Store className="h-[18px] w-[18px] text-white" strokeWidth={2.2} />
        </div>
        {!collapsed && (
          <div className="min-w-0">
            <div className="flex items-center gap-2">
              <span className="font-display text-[17px] font-bold tracking-tight text-white">
                Duka
              </span>
              <span className="h-1.5 w-1.5 rounded-full bg-emerald-400 shadow-[0_0_8px_rgba(52,211,153,0.9)]" />
            </div>
            <div className="text-[9.5px] font-semibold uppercase tracking-[0.22em] text-zinc-500">
              Seller Central
            </div>
          </div>
        )}
        {mobile && (
          <button
            onClick={onClose}
            aria-label="Close menu"
            className="ml-auto rounded-lg p-1.5 text-zinc-400 transition hover:bg-white/10 hover:text-white"
          >
            <X className="h-5 w-5" />
          </button>
        )}
      </div>

      {/* Navigation */}
      <nav
        className={cn(
          "flex-1 space-y-6 px-3 py-5",
          collapsed ? "overflow-visible" : "overflow-y-auto dark-scroll"
        )}
      >
        {SECTIONS.map((section) => (
          <div key={section.title}>
            {collapsed ? (
              <div className="mx-2 mb-2 h-px bg-white/[0.06]" />
            ) : (
              <p className="px-3 pb-2 text-[10px] font-bold uppercase tracking-[0.18em] text-zinc-600">
                {section.title}
              </p>
            )}
            <ul className="space-y-1">{section.items.map(renderItem)}</ul>
          </div>
        ))}
      </nav>

      {/* Payout card */}
      {!collapsed ? (
        <div className="px-3 pb-4">
          <div className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-emerald-500 via-emerald-600 to-emerald-700 p-4">
            <div className="absolute -right-8 -top-10 h-28 w-28 rounded-full bg-white/10 blur-2xl" />
            <div className="absolute -bottom-14 -left-6 h-32 w-32 rounded-full bg-emerald-300/20 blur-2xl" />
            <div className="relative">
              <div className="flex items-center justify-between">
                <span className="text-[10px] font-bold uppercase tracking-[0.16em] text-emerald-100/90">
                  Next payout
                </span>
                <span className="rounded-md bg-white/15 px-1.5 py-0.5 text-[10px] font-bold text-white">
                  FRI
                </span>
              </div>
              <div className="mt-2 font-display text-[22px] font-bold tracking-tight text-white tnum">
                $12,847.05
              </div>
              <div className="mt-0.5 text-[11px] text-emerald-100/85">
                Apr 12 · M-Pesa ···· 8042
              </div>
              <div className="mt-3 h-1.5 overflow-hidden rounded-full bg-black/20">
                <motion.div
                  initial={{ width: 0 }}
                  animate={{ width: "68%" }}
                  transition={{ delay: 0.7, duration: 1, ease: [0.22, 1, 0.36, 1] }}
                  className="h-full rounded-full bg-white"
                />
              </div>
              <div className="mt-1.5 flex justify-between text-[10px] font-medium text-emerald-100/85">
                <span>Settlement window</span>
                <span>68%</span>
              </div>
            </div>
          </div>
        </div>
      ) : (
        <div className="flex justify-center px-3 pb-4">
          <button className="group relative flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-emerald-500 to-emerald-700 text-white shadow-[0_0_20px_rgba(16,185,129,0.35)] transition hover:scale-105">
            <Wallet className="h-[18px] w-[18px]" />
            <span className="pointer-events-none absolute left-full top-1/2 z-50 ml-4 -translate-y-1/2 whitespace-nowrap rounded-lg border border-white/10 bg-carbon-800 px-2.5 py-1.5 text-xs font-semibold text-white opacity-0 shadow-2xl transition-opacity duration-150 group-hover:opacity-100">
              Next payout · $12,847 Fri
            </span>
          </button>
        </div>
      )}

      {/* Footer */}
      <div className="mt-auto shrink-0 border-t border-white/[0.06] p-3">
        <div
          className={cn(
            "flex items-center gap-3 rounded-xl py-2 transition hover:bg-white/[0.04]",
            collapsed ? "justify-center px-0" : "px-2"
          )}
        >
          <div className="relative shrink-0">
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-gradient-to-br from-emerald-400 to-teal-600 text-[11px] font-bold text-white">
              AO
            </div>
            <span className="absolute -bottom-0.5 -right-0.5 h-2.5 w-2.5 rounded-full bg-emerald-400 ring-2 ring-carbon-950" />
          </div>
          {!collapsed && (
            <div className="min-w-0 flex-1">
              <p className="truncate text-[13px] font-semibold text-white">Amina Otieno</p>
              <p className="truncate text-[11px] text-zinc-500">Zawadi Home · Pro plan</p>
            </div>
          )}
        </div>
        <div className={cn("mt-1 flex items-center", collapsed ? "flex-col gap-0.5" : "gap-0.5 px-1")}>
          {[
            { icon: Settings, label: "Settings" },
            { icon: LifeBuoy, label: "Support" },
          ].map((b) => (
            <button
              key={b.label}
              aria-label={b.label}
              className="flex h-9 w-9 items-center justify-center rounded-lg text-zinc-500 transition hover:bg-white/[0.06] hover:text-zinc-200"
            >
              <b.icon className="h-[17px] w-[17px]" />
            </button>
          ))}
          {!mobile && (
            <button
              onClick={onToggleCollapse}
              aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
              className={cn(
                "flex h-9 w-9 items-center justify-center rounded-lg text-zinc-500 transition hover:bg-white/[0.06] hover:text-emerald-400",
                !collapsed && "ml-auto"
              )}
            >
              {collapsed ? (
                <ChevronsRight className="h-[18px] w-[18px]" />
              ) : (
                <ChevronsLeft className="h-[18px] w-[18px]" />
              )}
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
