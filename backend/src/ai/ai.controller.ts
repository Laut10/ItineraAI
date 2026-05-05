import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AiService } from './ai.service';
import { GenerateItineraryDto, SuggestActivitiesDto } from './dto/generate-itinerary.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@ApiTags('ai')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('ai')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @Post('itinerary')
  @ApiOperation({ summary: 'Generate an AI itinerary for a trip' })
  generateItinerary(@Body() dto: GenerateItineraryDto) {
    return this.aiService.generateItinerary(dto);
  }

  @Post('suggest')
  @ApiOperation({ summary: 'Get AI activity suggestions for a destination' })
  suggestActivities(@Body() dto: SuggestActivitiesDto) {
    return this.aiService.suggestActivities(dto);
  }
}
