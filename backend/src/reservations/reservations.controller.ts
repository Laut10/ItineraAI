import {
  Controller, Get, Post, Patch, Delete,
  Body, Param, UseGuards, HttpCode, HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ReservationsService } from './reservations.service';
import { CreateReservationDto } from './dto/create-reservation.dto';
import { UpdateReservationDto } from './dto/update-reservation.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('reservations')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('trips/:tripId/reservations')
export class ReservationsController {
  constructor(private readonly service: ReservationsService) {}

  @Post()
  @ApiOperation({ summary: 'Create a reservation' })
  create(
    @Param('tripId') tripId: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateReservationDto,
  ) {
    return this.service.create(tripId, userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'List reservations for a trip' })
  findAll(@Param('tripId') tripId: string, @CurrentUser('id') userId: string) {
    return this.service.findAll(tripId, userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get reservation details' })
  findOne(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.service.findOne(tripId, id, userId);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a reservation' })
  update(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: UpdateReservationDto,
  ) {
    return this.service.update(tripId, id, userId, dto);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Delete a reservation' })
  remove(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.service.remove(tripId, id, userId);
  }
}
