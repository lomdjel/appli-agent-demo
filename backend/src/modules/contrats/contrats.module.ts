import { Module } from '@nestjs/common';
import { ContratsService } from './contrats.service';
import { ContratsController } from './contrats.controller';
import { LogsModule } from '../logs/logs.module';

@Module({
  imports: [LogsModule],
  controllers: [ContratsController],
  providers: [ContratsService],
  exports: [ContratsService],
})
export class ContratsModule {}
