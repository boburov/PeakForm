import { IsString } from 'class-validator';

export class GoogleLoginDto {
  // Flutter'dagi google_sign_in beradigan idToken
  @IsString()
  idToken: string;
}
