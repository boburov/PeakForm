import {
  Column,
  Entity,
  Index,
  PrimaryGeneratedColumn,
  Unique,
} from 'typeorm';

/** Bitta foydalanuvchining bitta kunlik statistikasi */
@Entity('daily_stats')
@Unique(['userId', 'date'])
export class DailyStat {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column()
  userId: string;

  // YYYY-MM-DD
  @Column()
  date: string;

  @Column({ type: 'integer', default: 0 })
  steps: number;

  @Column({ type: 'integer', nullable: true })
  sleepMinutes: number | null;
}
