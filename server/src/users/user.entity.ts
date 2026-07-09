import {
  Column,
  CreateDateColumn,
  Entity,
  PrimaryGeneratedColumn,
} from 'typeorm';

export type AuthProvider = 'local' | 'google';

@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true })
  username: string;

  @Column({ unique: true })
  email: string;

  // Google orqali kirgan foydalanuvchida parol bo'lmasligi mumkin
  @Column({ type: 'text', nullable: true })
  passwordHash: string | null;

  @Column({ default: 'local' })
  provider: AuthProvider;

  // Google'dan kelgan unikal foydalanuvchi id (sub)
  @Column({ type: 'text', nullable: true, unique: true })
  googleId: string | null;

  @Column({ type: 'text', nullable: true })
  avatarUrl: string | null;

  // ── Profil (onboarding'da to'ldiriladi) ──
  @Column({ type: 'real', nullable: true })
  heightCm: number | null;

  @Column({ type: 'real', nullable: true })
  weightKg: number | null;

  @Column({ type: 'integer', nullable: true })
  age: number | null;

  @Column({ default: false })
  onboardingCompleted: boolean;

  @CreateDateColumn()
  createdAt: Date;
}
