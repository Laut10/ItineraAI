import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsString, IsOptional, IsEnum, IsNumber, IsDateString, Min, Max, MaxLength,
} from 'class-validator';
import { ActivityCategory } from '@prisma/client';

export class CreateActivityDto {
  @ApiProperty({ example: 'Visit Senso-ji Temple' })
  @IsString()
  @MaxLength(200)
  title: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string;

  @ApiPropertyOptional({ example: 'Asakusa, Tokyo' })
  @IsOptional()
  @IsString()
  location?: string;

  @ApiPropertyOptional({ example: 35.7148 })
  @IsOptional()
  @IsNumber()
  @Min(-90) @Max(90)
  latitude?: number;

  @ApiPropertyOptional({ example: 139.7967 })
  @IsOptional()
  @IsNumber()
  @Min(-180) @Max(180)
  longitude?: number;

  @ApiPropertyOptional({ example: '2024-07-05T09:00:00Z' })
  @IsOptional()
  @IsDateString()
  startTime?: string;

  @ApiPropertyOptional({ example: '2024-07-05T11:00:00Z' })
  @IsOptional()
  @IsDateString()
  endTime?: string;

  @ApiPropertyOptional({ enum: ActivityCategory, default: ActivityCategory.OTHER })
  @IsOptional()
  @IsEnum(ActivityCategory)
  category?: ActivityCategory;

  @ApiPropertyOptional({ example: 'ChIJ...' })
  @IsOptional()
  @IsString()
  placeId?: string;

  @ApiPropertyOptional({ example: 0 })
  @IsOptional()
  @IsNumber()
  order?: number;
}
