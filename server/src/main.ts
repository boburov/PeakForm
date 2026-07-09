import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Barcha kiruvchi DTO'larni validatsiya qilamiz
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  // Flutter ilovasidan so'rovlarga ruxsat (development uchun hammasi ochiq)
  app.enableCors({ origin: true });

  const port = process.env.PORT ?? 3000;
  await app.listen(port, '0.0.0.0');
  // eslint-disable-next-line no-console
  console.log(`🚀 PeakForm server ishlamoqda: http://localhost:${port}`);
}
bootstrap();
