import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { DailyStat } from './daily-stat.entity';
import { StatsService } from './stats.service';
import { StatsController } from './stats.controller';
import { AiModule } from '../ai/ai.module';

@Module({
  imports: [TypeOrmModule.forFeature([DailyStat]), AiModule],
  controllers: [StatsController],
  providers: [StatsService],
})
export class StatsModule {}
