import {
  Body,
  Controller,
  Get,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { User } from '../users/user.entity';
import { StatsService } from './stats.service';
import { SleepDto, StepsDto } from './dto/stats.dto';

@UseGuards(JwtAuthGuard)
@Controller('stats')
export class StatsController {
  constructor(private readonly statsService: StatsService) {}

  @Get('today')
  today(@Req() req: { user: User }) {
    return this.statsService.today(req.user);
  }

  @Get('week')
  week(@Req() req: { user: User }) {
    return this.statsService.week(req.user);
  }

  @Post('steps')
  steps(@Req() req: { user: User }, @Body() dto: StepsDto) {
    return this.statsService.addSteps(req.user, dto.value, dto.mode ?? 'add');
  }

  @Post('sleep')
  sleep(@Req() req: { user: User }, @Body() dto: SleepDto) {
    return this.statsService.setSleep(req.user, dto.minutes);
  }
}
