import { IsIn, IsInt, IsOptional, Max, Min } from 'class-validator';

export class StepsDto {
  @IsInt()
  @Min(0)
  @Max(200000)
  value: number;

  // 'add' — qo'shadi (qo'lda); 'set' — o'rnatadi (sensor kunlik jami)
  @IsOptional()
  @IsIn(['add', 'set'])
  mode?: 'add' | 'set';
}

export class SleepDto {
  @IsInt()
  @Min(0)
  @Max(1440)
  minutes: number;
}
