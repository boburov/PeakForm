import { Body, Controller, Get, Patch, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { User } from './user.entity';
import { UsersService } from './users.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { toPublicUser } from './user.mapper';

@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  me(@Req() req: { user: User }) {
    return toPublicUser(req.user);
  }

  @Patch('me/profile')
  async updateProfile(
    @Req() req: { user: User },
    @Body() dto: UpdateProfileDto,
  ) {
    const user = req.user;
    user.heightCm = dto.heightCm;
    user.weightKg = dto.weightKg;
    user.age = dto.age;
    user.onboardingCompleted = true;
    const saved = await this.usersService.save(user);
    return toPublicUser(saved);
  }
}
