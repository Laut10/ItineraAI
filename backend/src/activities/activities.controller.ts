import {
  Controller, Get, Post, Patch, Delete, Body, Param,
  UseGuards, HttpCode, HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ActivitiesService } from './activities.service';
import { CreateActivityDto } from './dto/create-activity.dto';
import { UpdateActivityDto } from './dto/update-activity.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('activities')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('trips/:tripId/activities')
export class ActivitiesController {
  constructor(private readonly activitiesService: ActivitiesService) {}

  @Post()
  @ApiOperation({ summary: 'Create an activity for a trip' })
  create(
    @Param('tripId') tripId: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateActivityDto,
  ) {
    return this.activitiesService.create(tripId, userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'List all activities for a trip' })
  findAll(@Param('tripId') tripId: string, @CurrentUser('id') userId: string) {
    return this.activitiesService.findAll(tripId, userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get activity details' })
  findOne(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.activitiesService.findOne(tripId, id, userId);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update an activity' })
  update(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: UpdateActivityDto,
  ) {
    return this.activitiesService.update(tripId, id, userId, dto);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Delete an activity' })
  remove(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.activitiesService.remove(tripId, id, userId);
  }

  @Post('reorder')
  @ApiOperation({ summary: 'Reorder activities' })
  reorder(
    @Param('tripId') tripId: string,
    @CurrentUser('id') userId: string,
    @Body() body: { orderedIds: string[] },
  ) {
    return this.activitiesService.reorder(tripId, userId, body.orderedIds);
  }
}
