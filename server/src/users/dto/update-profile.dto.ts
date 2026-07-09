import { IsInt, IsNumber, Max, Min } from 'class-validator';

export class UpdateProfileDto {
  @IsNumber()
  @Min(80, { message: 'Bo\'y 80 sm dan katta bo\'lsin' })
  @Max(250, { message: 'Bo\'y 250 sm dan kichik bo\'lsin' })
  heightCm: number;

  @IsNumber()
  @Min(20, { message: 'Vazn 20 kg dan katta bo\'lsin' })
  @Max(400, { message: 'Vazn 400 kg dan kichik bo\'lsin' })
  weightKg: number;

  @IsInt()
  @Min(5, { message: 'Yosh 5 dan katta bo\'lsin' })
  @Max(120, { message: 'Yosh 120 dan kichik bo\'lsin' })
  age: number;
}
