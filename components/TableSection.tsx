import { Plus, Save, Trash2 } from "lucide-react";
import { createRecord, deleteRecord, updateRecord } from "@/lib/actions";
import { PlannerRow } from "@/lib/db";
import { FieldConfig, TableConfig } from "@/lib/planner-schema";

type TableSectionProps = {
  config: TableConfig;
  rows: PlannerRow[];
  currentPath: string;
  context?: Record<string, string | number>;
};

export function TableSection({ config, rows, currentPath, context = {} }: TableSectionProps) {
  const createAction = createRecord.bind(null, config.key, currentPath);

  return (
    <section className="data-section">
      <div className="section-heading">
        <h2>{config.title}</h2>
        {config.description ? <p>{config.description}</p> : null}
      </div>

      <form action={createAction} className="add-panel">
        {Object.entries(context).map(([key, value]) => (
          <input type="hidden" name={key} value={value} key={key} />
        ))}
        <div className="form-grid">{config.fields.map((field) => renderField(field))}</div>
        <button className="primary-button" type="submit" title="افزودن">
          <Plus aria-hidden="true" size={17} />
          افزودن
        </button>
      </form>

      <div className="record-list">
        {rows.length === 0 ? <p className="empty-state">موردی ثبت نشده است.</p> : null}
        {rows.map((entry) => {
          const id = Number(entry.id);
          const updateAction = updateRecord.bind(null, config.key, id, currentPath);
          const deleteAction = deleteRecord.bind(null, config.key, id, currentPath);

          return (
            <article className="record-card" key={id}>
              <form action={updateAction}>
                <div className="form-grid">{config.fields.map((field) => renderField(field, entry))}</div>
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
  );
}

function renderField(field: FieldConfig, row?: PlannerRow) {
  const value = row?.[field.name];
  const id = `${field.name}-${row?.id ?? "new"}`;

  if (field.type === "textarea") {
    return (
      <label className="field textarea-field" key={field.name} htmlFor={id}>
        <span>{field.label}</span>
        <textarea
          id={id}
          name={field.name}
          defaultValue={value == null ? "" : String(value)}
          required={field.required}
          placeholder={field.placeholder}
          rows={3}
        />
      </label>
    );
  }

  if (field.type === "select") {
    return (
      <label className="field" key={field.name} htmlFor={id}>
        <span>{field.label}</span>
        <select id={id} name={field.name} defaultValue={value == null ? "" : String(value)} required={field.required}>
          <option value="">انتخاب نشده</option>
          {(field.options ?? []).map((option) => (
            <option value={option} key={option}>
              {option}
            </option>
          ))}
        </select>
      </label>
    );
  }

  if (field.type === "checkbox") {
    return (
      <label className="check-field" key={field.name} htmlFor={id}>
        <input id={id} name={field.name} type="checkbox" defaultChecked={Boolean(value)} />
        <span>{field.label}</span>
      </label>
    );
  }

  if (field.type === "number") {
    return (
      <label className="field" key={field.name} htmlFor={id}>
        <span>{field.label}</span>
        <input
          id={id}
          name={field.name}
          type="text"
          inputMode="decimal"
          dir="ltr"
          defaultValue={value == null ? "" : String(value)}
          required={field.required}
          placeholder={field.placeholder}
        />
      </label>
    );
  }

  return (
    <label className="field" key={field.name} htmlFor={id}>
      <span>{field.label}</span>
      <input
        id={id}
        name={field.name}
        type={field.type}
        defaultValue={value == null ? "" : String(value)}
        required={field.required}
        placeholder={field.placeholder}
      />
    </label>
  );
}
