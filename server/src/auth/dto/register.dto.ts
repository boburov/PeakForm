import { IsEmail, IsString, Matches, MaxLength, MinLength } from 'class-validator';

export class RegisterDto {
  @IsString()
  @MinLength(3, { message: 'Foydalanuvchi nomi kamida 3 ta belgidan iborat bo\'lsin' })
  @MaxLength(30)
  @Matches(/^[a-zA-Z0-9_.]+$/, {
    message: 'Faqat harf, raqam, _ va . belgilaridan foydalaning',
  })
  username: string;

  @IsEmail({}, { message: 'Email formati noto\'g\'ri' })
  email: string;

  @IsString()
  @MinLength(6, { message: 'Parol kamida 6 ta belgidan iborat bo\'lsin' })
  @MaxLength(72)
  password: string;
}
