"use server";

import { revalidatePath } from "next/cache";
import {
  addHabit,
  deleteConfiguredRecord,
  deleteHabit,
  ensureDay,
  insertConfiguredRecord,
  saveDailySchedule,
  setDailyHabit,
  updateConfiguredRecord,
  updateHabit,
} from "@/lib/db";
import { getTableConfig } from "@/lib/planner-schema";

export async function createRecord(tableKey: string, path: string, formData: FormData) {
  insertConfiguredRecord(getTableConfig(tableKey), formData);
  revalidatePath(path);
}

export async function updateRecord(tableKey: string, id: number, path: string, formData: FormData) {
  updateConfiguredRecord(getTableConfig(tableKey), id, formData);
  revalidatePath(path);
}

export async function deleteRecord(tableKey: string, id: number, path: string) {
  deleteConfiguredRecord(getTableConfig(tableKey), id);
  revalidatePath(path);
}

export async function saveDailyScheduleAction(dayId: number, path: string, formData: FormData) {
  saveDailySchedule(dayId, formData);
  revalidatePath(path);
}

export async function setHabitForDayAction(dayId: number, habitId: number, path: string, formData: FormData) {
  setDailyHabit(dayId, habitId, formData.get("done") === "on");
  revalidatePath(path);
}

export async function setHabitForDateAction(dateKey: string, habitId: number, path: string, formData: FormData) {
  const day = ensureDay(dateKey);
  setDailyHabit(Number(day.id), habitId, formData.get("done") === "on");
  revalidatePath(path);
}

export async function addHabitAction(path: string, formData: FormData) {
  addHabit(String(formData.get("title") ?? ""), String(formData.get("topic") ?? ""));
  revalidatePath(path);
}

export async function updateHabitAction(id: number, path: string, formData: FormData) {
  updateHabit(id, String(formData.get("title") ?? ""), String(formData.get("topic") ?? ""));
  revalidatePath(path);
}

export async function deleteHabitAction(id: number, path: string) {
  deleteHabit(id);
  revalidatePath(path);
}
