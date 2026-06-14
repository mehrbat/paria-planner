import Link from "next/link";
import { ArrowLeft, CalendarCheck, CalendarDays, CalendarRange, Database } from "lucide-react";
import { getDashboardStats, getDatabasePath } from "@/lib/db";
import { currentDateKey, currentMonthKey, formatPersianDate, formatPersianMonth } from "@/lib/date";
import { collectionSections } from "@/lib/planner-schema";

export default function HomePage() {
  const stats = getDashboardStats();
  const today = currentDateKey();
  const month = currentMonthKey();

  return (
    <div className="page">
      <header className="page-header">
        <div>
          <p className="eyebrow">{formatPersianDate(today)}</p>
          <h1>داشبورد برنامه ریز</h1>
        </div>
        <div className="db-badge">
          <Database aria-hidden="true" size={17} />
          <span>{getDatabasePath()}</span>
        </div>
      </header>

      <section className="quick-grid">
        <Link href={`/month?month=${month}`} className="quick-card">
          <CalendarDays aria-hidden="true" size={22} />
          <span>ماهانه</span>
          <strong>{formatPersianMonth(month)}</strong>
        </Link>
        <Link href={`/week?month=${month}&week=1`} className="quick-card">
          <CalendarRange aria-hidden="true" size={22} />
          <span>هفتگی</span>
          <strong>هفته 1</strong>
        </Link>
        <Link href={`/day?date=${today}`} className="quick-card">
          <CalendarCheck aria-hidden="true" size={22} />
          <span>روزانه</span>
          <strong>امروز</strong>
        </Link>
      </section>

      <section className="stat-grid" aria-label="آمار">
        <div>
          <span>کارهای ماهانه</span>
          <strong>{stats.monthlyTasks}</strong>
        </div>
        <div>
          <span>اولویت های هفتگی</span>
          <strong>{stats.weeklyPriorities}</strong>
        </div>
        <div>
          <span>وظایف روزانه</span>
          <strong>{stats.dailyTasks}</strong>
        </div>
        <div>
          <span>اهداف</span>
          <strong>{stats.goals}</strong>
        </div>
        <div>
          <span>بدهی ها</span>
          <strong>{stats.debts}</strong>
        </div>
        <div>
          <span>عادت ها</span>
          <strong>{stats.habits}</strong>
        </div>
      </section>

      <section className="section-index">
        <div className="section-heading">
          <h2>بخش ها</h2>
        </div>
        <div className="section-link-grid">
          {collectionSections.map((section) => (
            <Link href={`/collections/${section.slug}`} key={section.slug}>
              <span>{section.title}</span>
              <ArrowLeft aria-hidden="true" size={17} />
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
