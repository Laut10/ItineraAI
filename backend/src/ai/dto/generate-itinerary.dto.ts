import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsDateString, IsOptional, IsArray, IsNumber, Min, Max } from 'class-validator';

export class GenerateItineraryDto {
  @ApiProperty({ example: 'Tokyo, Japan' })
  @IsString()
  destination: string;

  @ApiProperty({ example: '2024-07-01' })
  @IsDateString()
  startDate: string;

  @ApiProperty({ example: '2024-07-10' })
  @IsDateString()
  endDate: string;

  @ApiPropertyOptional({ example: ['food', 'temples', 'anime'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  interests?: string[];

  @ApiPropertyOptional({ example: 3, description: 'Number of travelers' })
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(50)
  travelers?: number;

  @ApiPropertyOptional({ example: 'mid-range', enum: ['budget', 'mid-range', 'luxury'] })
  @IsOptional()
  @IsString()
  budget?: string;
}

export class SuggestActivitiesDto {
  @ApiProperty({ example: 'Tokyo, Japan' })
  @IsString()
  destination: string;

  @ApiPropertyOptional({ example: ['food', 'culture'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  interests?: string[];
}
