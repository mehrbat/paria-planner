export function currentDateKey() {
  return new Date().toISOString().slice(0, 10);
}

export function currentMonthKey() {
  return currentDateKey().slice(0, 7);
}

export function clampWeek(value: string | string[] | undefined) {
  const raw = Array.isArray(value) ? value[0] : value;
  const numeric = Number(raw ?? 1);
  if (!Number.isFinite(numeric)) {
    return 1;
  }
  return Math.min(4, Math.max(1, Math.trunc(numeric)));
}

export function getParam(value: string | string[] | undefined, fallback: string) {
  if (Array.isArray(value)) {
    return value[0] ?? fallback;
  }
  return value ?? fallback;
}

export function formatPersianDate(dateKey: string) {
  return new Intl.DateTimeFormat("fa-IR", {
    dateStyle: "full",
  }).format(new Date(`${dateKey}T12:00:00`));
}

export function formatPersianMonth(monthKey: string) {
  return new Intl.DateTimeFormat("fa-IR", {
    month: "long",
    year: "numeric",
  }).format(new Date(`${monthKey}-01T12:00:00`));
}

export function toPersianNumber(value: string | number) {
  return new Intl.NumberFormat("fa-IR", { maximumFractionDigits: 2 }).format(Number(value));
}
