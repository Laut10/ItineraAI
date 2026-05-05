import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { MapsService } from './maps.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@ApiTags('maps')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('maps')
export class MapsController {
  constructor(private readonly mapsService: MapsService) {}

  @Get('search')
  @ApiOperation({ summary: 'Search places via Google Places autocomplete' })
  @ApiQuery({ name: 'q', description: 'Search query' })
  @ApiQuery({ name: 'location', required: false, description: 'Bias location (lat,lng)' })
  searchPlaces(
    @Query('q') query: string,
    @Query('location') location?: string,
  ) {
    return this.mapsService.searchPlaces(query, location);
  }

  @Get('details')
  @ApiOperation({ summary: 'Reverse geocode: get place details from coordinates' })
  @ApiQuery({ name: 'lat', description: 'Latitude' })
  @ApiQuery({ name: 'lon', description: 'Longitude' })
  getDetails(
    @Query('lat') lat: string,
    @Query('lon') lon: string,
  ) {
    return this.mapsService.getPlaceDetails(parseFloat(lat), parseFloat(lon));
  }
}
