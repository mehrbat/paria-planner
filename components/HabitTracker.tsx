import { Check, Plus, Save, Trash2 } from "lucide-react";
import {
  addHabitAction,
  deleteHabitAction,
  setHabitForDateAction,
  updateHabitAction,
} from "@/lib/actions";
import { HabitGrid } from "@/lib/db";

export function HabitTracker({ grid, currentPath }: { grid: HabitGrid; currentPath: string }) {
  const addAction = addHabitAction.bind(null, currentPath);

  return (
    <div className="stack">
      <section className="data-section">
        <div className="section-heading">
          <h2>عادت ها</h2>
        </div>
        <form action={addAction} className="add-panel">
          <div className="form-grid">
            <label className="field">
              <span>عادت</span>
              <input name="title" required />
            </label>
            <label className="field">
              <span>موضوع</span>
              <input name="topic" />
            </label>
          </div>
          <button className="primary-button" type="submit" title="افزودن عادت">
            <Plus aria-hidden="true" size={17} />
            افزودن
          </button>
        </form>

        <div className="record-list">
          {grid.habits.map((habit) => {
            const updateAction = updateHabitAction.bind(null, habit.id, currentPath);
            const deleteAction = deleteHabitAction.bind(null, habit.id, currentPath);
            return (
              <article className="record-card compact-record" key={habit.id}>
                <form action={updateAction}>
                  <div className="form-grid two">
                    <label className="field">
                      <span>عادت</span>
                      <input name="title" defaultValue={habit.title} required />
                    </label>
                    <label className="field">
                      <span>موضوع</span>
                      <input name="topic" defaultValue={habit.topic ?? ""} />
                    </label>
                  </div>
                  <div className="record-actions">
                    <button type="submit" title="ذخیره">
                      <Save aria-hidden="true" size={16} />
                      ذخیره
                    </button>
                  </div>
                </form>
                <form action={deleteAction} className="delete-form">
                  <button className="danger-button" type="submit" title="حذف">
                    <Trash2 aria-hidden="true" size={16} />
                    حذف
                  </button>
                </form>
              </article>
            );
          })}
        </div>
      </section>

      <section className="data-section">
        <div className="section-heading">
          <h2>پیگیری ماهانه</h2>
        </div>
        <div className="habit-grid-wrap">
          <table className="habit-grid-table">
            <thead>
              <tr>
                <th>موضوع</th>
                <th>عادت</th>
                {grid.days.map((day) => (
                  <th key={day}>{Number(day.slice(-2))}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {grid.habits.map((habit) => (
                <tr key={habit.id}>
                  <td>{habit.topic}</td>
                  <td>{habit.title}</td>
                  {grid.days.map((day) => {
                    const action = setHabitForDateAction.bind(null, day, habit.id, currentPath);
                    return (
                      <td key={day}>
                        <form action={action} className="habit-cell-form">
                          <input
                            aria-label={`${habit.title} ${day}`}
                            type="checkbox"
                            name="done"
                            defaultChecked={habit.checks[day]}
                          />
                          <button type="submit" title="ذخیره">
                            <Check aria-hidden="true" size={13} />
                          </button>
                        </form>
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
