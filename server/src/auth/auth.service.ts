import {
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { OAuth2Client } from 'google-auth-library';
import { toPublicUser } from '../users/user.mapper';
import { User } from '../users/user.entity';
import { UsersService } from '../users/users.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

@Injectable()
export class AuthService {
  private readonly googleClient = new OAuth2Client();
  private readonly googleClientIds = (process.env.GOOGLE_CLIENT_IDS ?? '')
    .split(',')
    .map((id) => id.trim())
    .filter(Boolean);

  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const existingEmail = await this.usersService.findByEmail(dto.email);
    if (existingEmail) {
      throw new ConflictException('Bu email allaqachon ro\'yxatdan o\'tgan');
    }
    const existingUsername = await this.usersService.findByUsername(dto.username);
    if (existingUsername) {
      throw new ConflictException('Bu foydalanuvchi nomi band');
    }

    const passwordHash = await bcrypt.hash(dto.password, 10);
    const user = await this.usersService.create({
      username: dto.username,
      email: dto.email,
      passwordHash,
      provider: 'local',
    });

    return this.buildAuthResponse(user);
  }

  async login(dto: LoginDto) {
    const user = await this.usersService.findByLogin(dto.login);
    if (!user || !user.passwordHash) {
      throw new UnauthorizedException('Login yoki parol noto\'g\'ri');
    }

    const valid = await bcrypt.compare(dto.password, user.passwordHash);
    if (!valid) {
      throw new UnauthorizedException('Login yoki parol noto\'g\'ri');
    }

    return this.buildAuthResponse(user);
  }

  async loginWithGoogle(idToken: string) {
    if (this.googleClientIds.length === 0) {
      throw new UnauthorizedException(
        'Serverda GOOGLE_CLIENT_IDS sozlanmagan',
      );
    }

    let payload;
    try {
      const ticket = await this.googleClient.verifyIdToken({
        idToken,
        audience: this.googleClientIds,
      });
      payload = ticket.getPayload();
    } catch {
      throw new UnauthorizedException('Google token yaroqsiz');
    }

    if (!payload || !payload.email) {
      throw new UnauthorizedException('Google token ma\'lumotlari to\'liq emas');
    }

    // Avval googleId, keyin email bo'yicha qidiramiz
    let user = await this.usersService.findByGoogleId(payload.sub);
    if (!user) {
      user = await this.usersService.findByEmail(payload.email);
    }

    if (!user) {
      // Yangi foydalanuvchi — email'dan noyob username yasaymiz
      const username = await this.generateUniqueUsername(payload.email);
      user = await this.usersService.create({
        username,
        email: payload.email,
        provider: 'google',
        googleId: payload.sub,
        avatarUrl: payload.picture ?? null,
        passwordHash: null,
      });
    } else if (!user.googleId) {
      // Mavjud (local) hisobga Google'ni bog'laymiz
      user.googleId = payload.sub;
      if (!user.avatarUrl && payload.picture) {
        user.avatarUrl = payload.picture;
      }
      user = await this.usersService.save(user);
    }

    return this.buildAuthResponse(user);
  }

  private async generateUniqueUsername(email: string): Promise<string> {
    const base = email
      .split('@')[0]
      .replace(/[^a-zA-Z0-9_.]/g, '')
      .slice(0, 20) || 'user';
    let candidate = base;
    let i = 0;
    while (await this.usersService.findByUsername(candidate)) {
      i += 1;
      candidate = `${base}${i}`;
    }
    return candidate;
  }

  private buildAuthResponse(user: User) {
    const token = this.jwtService.sign({
      sub: user.id,
      username: user.username,
    });
    return {
      accessToken: token,
      user: this.publicUser(user),
    };
  }

  publicUser(user: User) {
    return toPublicUser(user);
  }
}
