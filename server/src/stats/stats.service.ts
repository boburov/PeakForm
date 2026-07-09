import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { DailyStat } from './daily-stat.entity';
import { User } from '../users/user.entity';
import { kmFromSteps, sleepGoal } from '../health/health-calc';
import { AiHealthService } from '../ai/ai-health.service';

/** Server mahalliy sanasini YYYY-MM-DD ko'rinishida qaytaradi */
function todayStr(): string {
  return new Date().toLocaleDateString('en-CA'); // YYYY-MM-DD
}

/** Bugundan N kun oldingi sanani qaytaradi */
function dateBack(days: number): string {
  const d = new Date();
  d.setDate(d.getDate() - days);
  return d.toLocaleDateString('en-CA');
}

@Injectable()
export class StatsService {
  constructor(
    @InjectRepository(DailyStat)
    private readonly repo: Repository<DailyStat>,
    private readonly ai: AiHealthService,
  ) {}

  private async getOrCreate(userId: string, date: string): Promise<DailyStat> {
    let stat = await this.repo.findOne({ where: { userId, date } });
    if (!stat) {
      stat = this.repo.create({ userId, date, steps: 0 });
      stat = await this.repo.save(stat);
    }
    return stat;
  }

  /** Bugungi to'liq ma'lumot + AI hisoblangan suv/kaloriya */
  async today(user: User) {
    const stat = await this.getOrCreate(user.id, todayStr());
    return this.buildTodayResponse(user, stat);
  }

  async addSteps(user: User, value: number, mode: 'add' | 'set') {
    const stat = await this.getOrCreate(user.id, todayStr());
    stat.steps = mode === 'set' ? Math.max(0, value) : stat.steps + value;
    if (stat.steps < 0) stat.steps = 0;
    await this.repo.save(stat);
    return this.buildTodayResponse(user, stat);
  }

  async setSleep(user: User, minutes: number) {
    const stat = await this.getOrCreate(user.id, todayStr());
    stat.sleepMinutes = Math.max(0, minutes);
    await this.repo.save(stat);
    return this.buildTodayResponse(user, stat);
  }

  /** Grafik uchun oxirgi N kunlik qadamlar */
  async week(user: User, days = 9) {
    const from = dateBack(days - 1);
    const rows = await this.repo
      .createQueryBuilder('s')
      .where('s.userId = :userId', { userId: user.id })
      .andWhere('s.date >= :from', { from })
      .getMany();

    const byDate = new Map(rows.map((r) => [r.date, r]));
    const today = todayStr();
    const result: Array<{
      date: string;
      label: string;
      steps: number;
      km: number;
      isToday: boolean;
    }> = [];
    for (let i = days - 1; i >= 0; i--) {
      const date = dateBack(i);
      const steps = byDate.get(date)?.steps ?? 0;
      result.push({
        date,
        label: date.slice(8), // kun (DD)
        steps,
        km: kmFromSteps(steps, user.heightCm),
        isToday: date === today,
      });
    }
    return result;
  }

  private async buildTodayResponse(user: User, stat: DailyStat) {
    // Suv va kaloriya AI (Gemini) orqali; xato bo'lsa formulaga qaytadi.
    const rec = await this.ai.recommend({
      heightCm: user.heightCm,
      weightKg: user.weightKg,
      age: user.age,
      steps: stat.steps,
    });

    return {
      date: stat.date,
      steps: stat.steps,
      km: kmFromSteps(stat.steps, user.heightCm),
      calories: rec.calories,
      waterRecommendedMl: rec.waterMl,
      aiNote: rec.note,
      aiPowered: rec.aiPowered,
      sleepMinutes: stat.sleepMinutes,
      sleepGoal: sleepGoal(user.age),
    };
  }
}
