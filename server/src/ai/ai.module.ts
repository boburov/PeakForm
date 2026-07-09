import { Module } from '@nestjs/common';
import { AiHealthService } from './ai-health.service';

@Module({
  providers: [AiHealthService],
  exports: [AiHealthService],
})
export class AiModule {}
