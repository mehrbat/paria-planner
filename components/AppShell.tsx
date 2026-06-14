import Link from "next/link";
import {
  BookOpen,
  BriefcaseBusiness,
  CalendarCheck,
  CalendarDays,
  CalendarRange,
  CheckCheck,
  Clapperboard,
  GraduationCap,
  Landmark,
  LayoutDashboard,
  ShoppingBag,
  Target,
  Wallet,
} from "lucide-react";
import { collectionSections } from "@/lib/planner-schema";

const primaryNav = [
  { href: "/", label: "داشبورد", icon: LayoutDashboard },
  { href: "/month", label: "ماهانه", icon: CalendarDays },
  { href: "/week", label: "هفتگی", icon: CalendarRange },
  { href: "/day", label: "روزانه", icon: CalendarCheck },
];

const sectionIcons = {
  income: Wallet,
  shopping: ShoppingBag,
  debts: Landmark,
  goals: Target,
  media: Clapperboard,
  library: BookOpen,
  student: GraduationCap,
  work: BriefcaseBusiness,
  habits: CheckCheck,
};

export function AppShell({ children }: { children: React.ReactNode }) {
  return (
    <div className="app-shell">
      <aside className="sidebar">
        <Link className="brand" href="/">
          <span className="brand-mark">M</span>
          <span>
            <strong>Me Planner</strong>
            <small>برنامه ریز محلی</small>
          </span>
        </Link>

        <nav className="nav-list" aria-label="ناوبری اصلی">
          {primaryNav.map((item) => {
            const Icon = item.icon;
            return (
              <Link href={item.href} key={item.href}>
                <Icon aria-hidden="true" size={18} />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>

        <div className="nav-divider" />

        <nav className="nav-list compact" aria-label="بخش ها">
          {collectionSections.map((section) => {
            const Icon = sectionIcons[section.slug as keyof typeof sectionIcons] ?? Target;
            return (
              <Link href={`/collections/${section.slug}`} key={section.slug}>
                <Icon aria-hidden="true" size={18} />
                <span>{section.title}</span>
              </Link>
            );
          })}
        </nav>
      </aside>

      <main className="main-content">{children}</main>
    </div>
  );
}
