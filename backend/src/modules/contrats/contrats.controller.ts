import {
  Controller,
  Get,
  Post,
  Put,
  Body,
  Param,
  UseGuards,
  Request,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ContratsService } from './contrats.service';
import { CreateContratDto } from './dto/create-contrat.dto';
import { UpdateContratDto } from './dto/update-contrat.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@ApiTags('contrats')
@ApiBearerAuth()
@Controller('contrats')
@UseGuards(JwtAuthGuard)
export class ContratsController {
  constructor(private readonly contratsService: ContratsService) {}

  @Post()
  create(@Body() dto: CreateContratDto, @Request() req) {
    return this.contratsService.create(dto, req.user.userId);
  }

  @Get()
  findAll(@Request() req) {
    return this.contratsService.findAll(req.user.userId, req.user.isAdmin, req.user.role);
  }

  @Get('types')
  getTypes() {
    return this.contratsService.getTypeContrats();
  }

  @Get(':id')
  findOne(@Param('id') id: string, @Request() req) {
    return this.contratsService.findOne(id, req.user.userId, req.user.isAdmin, req.user.role);
  }

  @Put(':id')
  update(
    @Param('id') id: string,
    @Body() dto: UpdateContratDto,
    @Request() req,
  ) {
    return this.contratsService.update(
      id,
      dto,
      req.user.userId,
      req.user.isAdmin,
      req.user.role,
    );
  }
}
