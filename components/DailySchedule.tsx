import { Save } from "lucide-react";
import { saveDailyScheduleAction } from "@/lib/actions";

type ScheduleRow = {
  hour: number;
  plan: string;
};

export function DailySchedule({
  dayId,
  rows,
  currentPath,
}: {
  dayId: number;
  rows: ScheduleRow[];
  currentPath: string;
}) {
  const action = saveDailyScheduleAction.bind(null, dayId, currentPath);

  return (
    <section className="data-section">
      <div className="section-heading">
        <h2>برنامه روزانه</h2>
      </div>
      <form action={action} className="schedule-panel">
        <div className="schedule-grid">
          {rows.map((row) => (
            <label className="schedule-row" key={row.hour}>
              <span>{row.hour}</span>
              <input name={`hour_${row.hour}`} defaultValue={row.plan} />
            </label>
          ))}
        </div>
        <button type="submit" className="primary-button" title="ذخیره برنامه">
          <Save aria-hidden="true" size={17} />
          ذخیره برنامه
        </button>
      </form>
    </section>
  );
}
