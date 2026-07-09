import { User } from './user.entity';
import { calcBmi } from '../health/health-calc';

/** Foydalanuvchining ommaviy (parolsiz) ko'rinishi + BMI */
export function toPublicUser(user: User) {
  return {
    id: user.id,
    username: user.username,
    email: user.email,
    provider: user.provider,
    avatarUrl: user.avatarUrl,
    heightCm: user.heightCm,
    weightKg: user.weightKg,
    age: user.age,
    onboardingCompleted: user.onboardingCompleted,
    bmi: calcBmi(user.heightCm, user.weightKg),
  };
}
