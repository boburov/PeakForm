/**
 * Sog'liq hisob-kitoblari — yagona manba (backend).
 * Frontend faqat tayyor natijalarni ko'rsatadi.
 */

export interface Bmi {
  value: number;
  category: string;
}

export interface SleepGoal {
  minMinutes: number;
  maxMinutes: number;
  targetMinutes: number;
  label: string;
}

/** BMI = vazn(kg) / bo'y(m)^2 */
export function calcBmi(heightCm?: number | null, weightKg?: number | null): Bmi | null {
  if (!heightCm || !weightKg || heightCm <= 0) return null;
  const m = heightCm / 100;
  const value = Math.round((weightKg / (m * m)) * 10) / 10;
  return { value, category: bmiCategory(value) };
}

function bmiCategory(bmi: number): string {
  if (bmi < 18.5) return 'Kam vazn';
  if (bmi < 25) return 'Normal';
  if (bmi < 30) return 'Ortiqcha vazn';
  return 'Semizlik';
}

/** Qadam uzunligi (metr) — bo'yga bog'liq (yurish koeffitsienti 0.415) */
export function strideMeters(heightCm?: number | null): number {
  const h = heightCm && heightCm > 0 ? heightCm : 170; // standart 170 sm
  return (h * 0.415) / 100;
}

/** Qadamlardan masofa (km) */
export function kmFromSteps(steps: number, heightCm?: number | null): number {
  const km = (steps * strideMeters(heightCm)) / 1000;
  return Math.round(km * 100) / 100;
}

/** Qadamlardan yoqilgan kaloriya (taxminiy, vaznga moslashgan) */
export function caloriesFromSteps(steps: number, weightKg?: number | null): number {
  const w = weightKg && weightKg > 0 ? weightKg : 70;
  return Math.round(steps * 0.04 * (w / 70));
}

/**
 * Kunlik umumiy sarflangan kaloriya (fallback — AI ishlamasa).
 * Mifflin-St Jeor BMR + kam faollik + qadamlardan qo'shimcha.
 */
export function dailyCaloriesFallback(
  weightKg?: number | null,
  heightCm?: number | null,
  age?: number | null,
  steps = 0,
): number {
  const w = weightKg && weightKg > 0 ? weightKg : 70;
  const h = heightCm && heightCm > 0 ? heightCm : 170;
  const a = age && age > 0 ? age : 30;
  const bmr = 10 * w + 6.25 * h - 5 * a + 5; // taxminiy (jinssiz)
  return Math.round(bmr * 1.2 + caloriesFromSteps(steps, w));
}

/**
 * Suv me'yori (ml) = vazn + yosh + faollik.
 * Asos: yoshga qarab ml/kg; ustiga har 1000 qadamga +100 ml.
 */
export function waterGoalMl(
  weightKg?: number | null,
  age?: number | null,
  steps = 0,
): number {
  const w = weightKg && weightKg > 0 ? weightKg : 70;
  const a = age && age > 0 ? age : 30;

  let mlPerKg: number;
  if (a < 18) mlPerKg = 40;
  else if (a <= 55) mlPerKg = 35;
  else if (a <= 65) mlPerKg = 30;
  else mlPerKg = 25;

  const base = mlPerKg * w;
  const activity = Math.floor(steps / 1000) * 100;
  return Math.round((base + activity) / 10) * 10;
}

/** Uyqu tavsiyasi — yoshga qarab har xil (har kim uchun boshqacha) */
export function sleepGoal(age?: number | null): SleepGoal {
  const a = age && age > 0 ? age : 30;

  let min: number;
  let max: number;
  let label: string;

  if (a < 14) {
    min = 9;
    max = 11;
    label = 'Bola/o\'smir uchun';
  } else if (a < 18) {
    min = 8;
    max = 10;
    label = 'O\'smir uchun';
  } else if (a <= 25) {
    min = 7;
    max = 9;
    label = 'Yosh kattalar uchun';
  } else if (a <= 64) {
    min = 7;
    max = 9;
    label = 'Kattalar uchun';
  } else {
    min = 7;
    max = 8;
    label = 'Keksa yosh uchun';
  }

  return {
    minMinutes: min * 60,
    maxMinutes: max * 60,
    targetMinutes: Math.round(((min + max) / 2) * 60),
    label,
  };
}
