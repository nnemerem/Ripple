import { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "framer-motion";
import {
  Bell,
  CalendarClock,
  ChevronDown,
  Landmark,
  Menu,
  Plug2,
  Search,
  ShieldAlert,
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { NOTIFICATIONS } from "../lib/data";
import type { Notice } from "../lib/data";
import { cn } from "../utils/cn";

const TONE_ICON: Record<Notice["tone"], LucideIcon> = {
  emerald: Landmark,
  amber: CalendarClock,
  rose: ShieldAlert,
  zinc: Plug2,
};

const TONE_STYLE: Record<Notice["tone"], string> = {
  emerald: "bg-emerald-50 text-emerald-600",
  amber: "bg-amber-50 text-amber-600",
  rose: "bg-rose-50 text-rose-600",
  zinc: "bg-zinc-100 text-zinc-500",
};

interface HeaderProps {
  onMenu: () => void;
  query: string;
  onQuery: (q: string) => void;
  live: boolean;
  onToggleLive: () => void;
}

export default function Header({ onMenu, query, onQuery, live, onToggleLive }: HeaderProps) {
  const [notifOpen, setNotifOpen] = useState(false);
  const [unread, setUnread] = useState(true);
  const [mobileSearch, setMobileSearch] = useState(false);
  const searchRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    const handler = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        searchRef.current?.focus();
      }
    };
    window.addEventListener("keydown", handler);
    return () => window.removeEventListener("keydown", handler);
  }, []);

  return (
    <header className="sticky top-0 z-30 border-b border-zinc-200/70 bg-white/80 backdrop-blur-xl">
      <div className="mx-auto flex h-16 max-w-[1400px] items-center gap-2.5 px-4 sm:px-6 lg:px-8">
        {/* Hamburger — mobile only */}
        <button
          onClick={onMenu}
          aria-label="Open menu"
          className="-ml-1 rounded-xl p-2 text-zinc-600 transition hover:bg-zinc-100 lg:hidden"
        >
          <Menu className="h-5 w-5" />
        </button>

        {/* Search */}
        <div className="relative hidden w-full max-w-sm sm:block">
          <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-zinc-400" />
          <input
            ref={searchRef}
            value={query}
            onChange={(e) => onQuery(e.target.value)}
            placeholder="Search transactions, customers…"
            className="h-10 w-full rounded-xl border border-transparent bg-zinc-100/80 pl-10 pr-14 text-sm text-zinc-800 placeholder-zinc-400 outline-none transition focus:border-emerald-500/40 focus:bg-white focus:ring-4 focus:ring-emerald-500/10"
          />
          <kbd className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2 rounded-md border border-zinc-200 bg-white px-1.5 py-0.5 text-[10px] font-semibold text-zinc-400">
            ⌘K
          </kbd>
        </div>

        <div className="ml-auto flex items-center gap-1.5 sm:gap-2">
          {/* Mobile search toggle */}
          <button
            onClick={() => setMobileSearch((v) => !v)}
            aria-label="Search"
            className={cn(
              "rounded-xl p-2.5 text-zinc-500 transition hover:bg-zinc-100 sm:hidden",
              mobileSearch && "bg-zinc-100 text-emerald-600"
            )}
          >
            <Search className="h-[18px] w-[18px]" />
          </button>

          {/* Live toggle */}
          <button
            onClick={onToggleLive}
            className={cn(
              "flex items-center gap-2 rounded-full border px-3 py-2 text-xs font-bold transition-all active:scale-95",
              live
                ? "border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100/70"
                : "border-zinc-200 bg-white text-zinc-400 hover:bg-zinc-50"
            )}
          >
            <span className="relative flex h-1.5 w-1.5">
              {live && (
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-emerald-400 opacity-75" />
              )}
              <span
                className={cn(
                  "relative inline-flex h-1.5 w-1.5 rounded-full",
                  live ? "bg-emerald-500" : "bg-zinc-300"
                )}
              />
            </span>
            <span className="hidden min-[420px]:inline">{live ? "Live" : "Paused"}</span>
          </button>

          <div className="hidden h-6 w-px bg-zinc-200 sm:block" />

          {/* Notifications */}
          <div className="relative">
            <button
              onClick={() => {
                setNotifOpen((v) => !v);
                setUnread(false);
              }}
              aria-label="Notifications"
              className={cn(
                "relative rounded-xl p-2.5 text-zinc-500 transition hover:bg-zinc-100",
                notifOpen && "bg-zinc-100 text-zinc-800"
              )}
            >
              <Bell className="h-[18px] w-[18px]" />
              {unread && (
                <span className="absolute right-2 top-2 h-2 w-2 rounded-full bg-rose-500 ring-2 ring-white" />
              )}
            </button>
            <AnimatePresence>
              {notifOpen && (
                <>
                  <div className="fixed inset-0 z-40 cursor-default" onClick={() => setNotifOpen(false)} />
                  <motion.div
                    initial={{ opacity: 0, y: 8, scale: 0.98 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: 8, scale: 0.98 }}
                    transition={{ duration: 0.18, ease: "easeOut" }}
                    className="absolute right-0 z-50 mt-2 w-[min(340px,calc(100vw-2rem))] rounded-2xl border border-zinc-200/80 bg-white p-2 shadow-[0_24px_48px_-12px_rgba(16,24,40,0.25)]"
                  >
                    <div className="flex items-center justify-between px-3 pb-1 pt-2">
                      <span className="text-[13px] font-bold text-zinc-900">Notifications</span>
                      <span className="rounded-full bg-emerald-50 px-2 py-0.5 text-[10px] font-bold text-emerald-700">
                        {NOTIFICATIONS.length} new
                      </span>
                    </div>
                    <ul className="mt-1 space-y-0.5">
                      {NOTIFICATIONS.map((n) => {
                        const Icon = TONE_ICON[n.tone];
                        return (
                          <li key={n.title}>
                            <button className="flex w-full items-start gap-3 rounded-xl p-3 text-left transition hover:bg-zinc-50">
                              <span
                                className={cn(
                                  "mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg",
                                  TONE_STYLE[n.tone]
                                )}
                              >
                                <Icon className="h-4 w-4" />
                              </span>
                              <span className="min-w-0 flex-1">
                                <span className="block truncate text-[13px] font-semibold text-zinc-800">
                                  {n.title}
                                </span>
                                <span className="mt-0.5 block text-xs leading-snug text-zinc-500">
                                  {n.body}
                                </span>
                              </span>
                              <span className="shrink-0 text-[10px] font-medium text-zinc-400">
                                {n.time}
                              </span>
                            </button>
                          </li>
                        );
                      })}
                    </ul>
                    <button className="mt-1 w-full rounded-xl py-2 text-center text-xs font-bold text-emerald-600 transition hover:bg-emerald-50">
                      View all activity
                    </button>
                  </motion.div>
                </>
              )}
            </AnimatePresence>
          </div>

          <div className="hidden h-6 w-px bg-zinc-200 sm:block" />

          {/* Account */}
          <button className="flex items-center gap-2.5 rounded-xl px-1.5 py-1.5 transition hover:bg-zinc-100">
            <div className="flex h-9 w-9 items-center justify-center rounded-full bg-gradient-to-br from-emerald-500 to-teal-700 text-[11px] font-bold text-white ring-2 ring-emerald-500/20">
              AO
            </div>
            <div className="hidden text-left md:block">
              <p className="text-[13px] font-semibold leading-tight text-zinc-800">Amina Otieno</p>
              <p className="text-[11px] leading-tight text-zinc-400">Store owner</p>
            </div>
            <ChevronDown className="hidden h-3.5 w-3.5 text-zinc-400 md:block" />
          </button>
        </div>
      </div>

      {/* Mobile search row */}
      {mobileSearch && (
        <div className="border-t border-zinc-100 px-4 py-2.5 sm:hidden">
          <div className="relative">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-zinc-400" />
            <input
              autoFocus
              value={query}
              onChange={(e) => onQuery(e.target.value)}
              placeholder="Search transactions, customers…"
              className="h-10 w-full rounded-xl border border-transparent bg-zinc-100/80 pl-10 pr-4 text-sm text-zinc-800 placeholder-zinc-400 outline-none transition focus:border-emerald-500/40 focus:bg-white focus:ring-4 focus:ring-emerald-500/10"
            />
          </div>
        </div>
      )}
    </header>
  );
}
