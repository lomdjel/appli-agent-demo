import {
  IsNotEmpty,
  IsUUID,
  IsOptional,
  IsDateString,
  IsEnum,
} from 'class-validator';

export class CreateContratDto {
  @IsNotEmpty()
  @IsUUID()
  sportifId: string;

  @IsNotEmpty()
  @IsUUID()
  typeContratId: string;

  @IsOptional()
  @IsDateString()
  dateDebut?: string;

  @IsOptional()
  @IsDateString()
  dateFin?: string;
}
