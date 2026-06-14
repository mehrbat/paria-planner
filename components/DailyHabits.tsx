import { Save } from "lucide-react";
import { setHabitForDayAction } from "@/lib/actions";

type DailyHabit = {
  id: number;
  title: string;
  topic: string;
  done: boolean;
};

export function DailyHabits({
  dayId,
  habits,
  currentPath,
}: {
  dayId: number;
  habits: DailyHabit[];
  currentPath: string;
}) {
  return (
    <section className="data-section">
      <div className="section-heading">
        <h2>جدول روزانه عادت ها</h2>
      </div>
      <div className="habit-list">
        {habits.map((habit) => {
          const action = setHabitForDayAction.bind(null, dayId, habit.id, currentPath);
          return (
            <form action={action} className="habit-row" key={habit.id}>
              <label>
                <input type="checkbox" name="done" defaultChecked={habit.done} />
                <span>{habit.title}</span>
              </label>
              <small>{habit.topic}</small>
              <button type="submit" title="ذخیره عادت">
                <Save aria-hidden="true" size={16} />
                ذخیره
              </button>
            </form>
          );
        })}
      </div>
    </section>
  );
}
