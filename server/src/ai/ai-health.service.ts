import { Injectable, Logger } from '@nestjs/common';
import {
  dailyCaloriesFallback,
  waterGoalMl,
} from '../health/health-calc';

export interface HealthRecommendation {
  waterMl: number;
  calories: number;
  note: string;
  aiPowered: boolean;
}

interface Profile {
  heightCm?: number | null;
  weightKg?: number | null;
  age?: number | null;
  steps: number;
}

@Injectable()
export class AiHealthService {
  private readonly logger = new Logger(AiHealthService.name);
  private readonly cache = new Map<string, HealthRecommendation>();

  private get apiKey(): string {
    return process.env.GEMINI_API_KEY ?? '';
  }

  private get model(): string {
    return process.env.GEMINI_MODEL || 'gemini-2.5-flash';
  }

  /** Suv va kaloriyani AI hisoblaydi. Xato bo'lsa formulaga qaytadi. */
  async recommend(profile: Profile): Promise<HealthRecommendation> {
    const key = this.cacheKey(profile);
    const cached = this.cache.get(key);
    if (cached) return cached;

    let result: HealthRecommendation;
    if (this.apiKey) {
      const ai = await this.callGemini(profile);
      result = ai ?? this.fallback(profile);
    } else {
      result = this.fallback(profile);
    }

    this.cache.set(key, result);
    return result;
  }

  private cacheKey(p: Profile): string {
    // Qadamlarni 500 lik "chelak"ka yaxlitlaymiz — har o'zgarishda AI'ni
    // qayta chaqirmaslik uchun.
    const bucket = Math.round(p.steps / 500) * 500;
    return `${p.heightCm ?? 0}:${p.weightKg ?? 0}:${p.age ?? 0}:${bucket}`;
  }

  private fallback(p: Profile): HealthRecommendation {
    return {
      waterMl: waterGoalMl(p.weightKg, p.age, p.steps),
      calories: dailyCaloriesFallback(
        p.weightKg,
        p.heightCm,
        p.age,
        p.steps,
      ),
      note: 'Kun davomida muntazam suv iching va faol bo\'ling.',
      aiPowered: false,
    };
  }

  private async callGemini(p: Profile): Promise<HealthRecommendation | null> {
    const prompt =
      `Foydalanuvchi ma'lumotlari: bo'y ${p.heightCm ?? '?'} sm, ` +
      `vazn ${p.weightKg ?? '?'} kg, yosh ${p.age ?? '?'}, ` +
      `bugun ${p.steps} qadam yurdi. ` +
      `Shu ma'lumotlarga asoslanib bugungi kunlik tavsiya etilgan suv ` +
      `miqdorini millilitrda (waterMl) va bugun sarflagan taxminiy umumiy ` +
      `kaloriyani kilokaloriyada (calories) hisobla. ` +
      `note maydonida qisqa (bitta jumla) o'zbekcha sog'liq maslahati ber. ` +
      `Faqat real, mantiqiy sonlar qaytar.`;

    const body = {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: {
        responseMimeType: 'application/json',
        responseSchema: {
          type: 'OBJECT',
          properties: {
            waterMl: { type: 'INTEGER' },
            calories: { type: 'INTEGER' },
            note: { type: 'STRING' },
          },
          required: ['waterMl', 'calories', 'note'],
        },
        temperature: 0.3,
      },
    };

    const url =
      `https://generativelanguage.googleapis.com/v1beta/models/` +
      `${this.model}:generateContent?key=${this.apiKey}`;

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 8000);
    try {
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal: controller.signal,
      });
      if (!res.ok) {
        this.logger.warn(`Gemini javobi: HTTP ${res.status}`);
        return null;
      }
      const data: any = await res.json();
      const text: string | undefined =
        data?.candidates?.[0]?.content?.parts?.[0]?.text;
      if (!text) return null;

      const parsed = JSON.parse(text);
      const waterMl = Number(parsed.waterMl);
      const calories = Number(parsed.calories);
      if (!Number.isFinite(waterMl) || !Number.isFinite(calories)) return null;

      return {
        // Aql bovar qilarli chegaralar
        waterMl: Math.min(6000, Math.max(500, Math.round(waterMl))),
        calories: Math.min(8000, Math.max(0, Math.round(calories))),
        note: String(parsed.note ?? '').slice(0, 200),
        aiPowered: true,
      };
    } catch (e) {
      this.logger.warn(`Gemini xatosi: ${(e as Error).message}`);
      return null;
    } finally {
      clearTimeout(timer);
    }
  }
}
