import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsEnum, IsOptional, IsDateString, MaxLength } from 'class-validator';
import { ReservationType } from '@prisma/client';

export class CreateReservationDto {
  @ApiProperty({ example: 'Flight to Tokyo' })
  @IsString()
  @MaxLength(200)
  title: string;

  @ApiProperty({ enum: ReservationType })
  @IsEnum(ReservationType)
  type: ReservationType;

  @ApiPropertyOptional({ example: 'ABC123' })
  @IsOptional()
  @IsString()
  confirmationCode?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsDateString()
  startDate?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsDateString()
  endDate?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  notes?: string;

  @ApiPropertyOptional({ description: 'URL of uploaded file (from /files/upload)' })
  @IsOptional()
  @IsString()
  fileUrl?: string;
}
