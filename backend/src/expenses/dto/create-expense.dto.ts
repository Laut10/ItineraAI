import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsString, IsEnum, IsNumber, IsOptional, IsArray, ValidateNested,
  IsDateString, Min, MaxLength,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ExpenseCategory } from '@prisma/client';

export class ExpenseParticipantDto {
  @ApiProperty()
  @IsString()
  userId: string;

  @ApiProperty({ description: 'Share amount (absolute value, not percentage)' })
  @IsNumber()
  @Min(0)
  share: number;
}

export class CreateExpenseDto {
  @ApiProperty({ example: 'Dinner at Sukiyabashi Jiro' })
  @IsString()
  @MaxLength(200)
  title: string;

  @ApiProperty({ example: 250.00 })
  @IsNumber()
  @Min(0)
  amount: number;

  @ApiPropertyOptional({ example: 'JPY', default: 'USD' })
  @IsOptional()
  @IsString()
  currency?: string;

  @ApiPropertyOptional({ enum: ExpenseCategory })
  @IsOptional()
  @IsEnum(ExpenseCategory)
  category?: ExpenseCategory;

  @ApiPropertyOptional({ example: '2024-07-05T20:00:00Z' })
  @IsOptional()
  @IsDateString()
  date?: string;

  @ApiProperty({ type: [ExpenseParticipantDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ExpenseParticipantDto)
  participants: ExpenseParticipantDto[];
}
