import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from './users/user.entity';
import { UsersModule } from './users/users.module';
import { AuthModule } from './auth/auth.module';
import { DailyStat } from './stats/daily-stat.entity';
import { StatsModule } from './stats/stats.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRoot({
      type: 'better-sqlite3',
      database: 'data.db',
      entities: [User, DailyStat],
      // Boshlang'ich sozlama uchun qulay. Productionda migration'ga o'ting.
      synchronize: true,
    }),
    UsersModule,
    AuthModule,
    StatsModule,
  ],
})
export class AppModule {}
