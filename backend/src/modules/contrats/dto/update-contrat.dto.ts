import { IsOptional, IsDateString, IsEnum } from 'class-validator';

export enum ContratStatut {
  EN_COURS = 'en_cours',
  TERMINE = 'termine',
  RESILIE = 'resilie',
}

export class UpdateContratDto {
  @IsOptional()
  @IsEnum(ContratStatut)
  statut?: ContratStatut;

  @IsOptional()
  @IsDateString()
  dateFin?: string;

  @IsOptional()
  @IsDateString()
  signedAt?: string;

  @IsOptional()
  @IsDateString()
  cancelledAt?: string;
}
