import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsDateString, IsOptional, MinLength, MaxLength, IsUrl } from 'class-validator';

export class CreateTripDto {
  @ApiProperty({ example: 'Summer in Japan' })
  @IsString()
  @MinLength(2)
  @MaxLength(100)
  title: string;

  @ApiPropertyOptional({ example: 'Our annual trip to Japan' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  description?: string;

  @ApiProperty({ example: 'Tokyo, Japan' })
  @IsString()
  @MinLength(2)
  destination: string;

  @ApiProperty({ example: '2024-07-01' })
  @IsDateString()
  startDate: string;

  @ApiProperty({ example: '2024-07-15' })
  @IsDateString()
  endDate: string;

  @ApiPropertyOptional({ example: 'https://example.com/cover.jpg' })
  @IsOptional()
  @IsUrl()
  coverUrl?: string;
}
