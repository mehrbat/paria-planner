import { Search } from "lucide-react";

export function MonthSelector({ monthKey }: { monthKey: string }) {
  return (
    <form className="period-form" method="get">
      <label>
        <span>ماه</span>
        <input type="month" name="month" defaultValue={monthKey} />
      </label>
      <button type="submit" title="نمایش ماه">
        <Search aria-hidden="true" size={17} />
        نمایش
      </button>
    </form>
  );
}

export function WeekSelector({ monthKey, weekNumber }: { monthKey: string; weekNumber: number }) {
  return (
    <form className="period-form" method="get">
      <label>
        <span>ماه</span>
        <input type="month" name="month" defaultValue={monthKey} />
      </label>
      <label>
        <span>هفته</span>
        <select name="week" defaultValue={String(weekNumber)}>
          {[1, 2, 3, 4].map((week) => (
            <option value={week} key={week}>
              هفته {week}
            </option>
          ))}
        </select>
      </label>
      <button type="submit" title="نمایش هفته">
        <Search aria-hidden="true" size={17} />
        نمایش
      </button>
    </form>
  );
}

export function DaySelector({ dateKey }: { dateKey: string }) {
  return (
    <form className="period-form" method="get">
      <label>
        <span>روز</span>
        <input type="date" name="date" defaultValue={dateKey} />
      </label>
      <button type="submit" title="نمایش روز">
        <Search aria-hidden="true" size={17} />
        نمایش
      </button>
    </form>
  );
}
