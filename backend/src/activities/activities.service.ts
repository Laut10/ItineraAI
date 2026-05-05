import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { TripsService } from '../trips/trips.service';
import { CreateActivityDto } from './dto/create-activity.dto';
import { UpdateActivityDto } from './dto/update-activity.dto';

@Injectable()
export class ActivitiesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly trips: TripsService,
  ) {}

  async create(tripId: string, userId: string, dto: CreateActivityDto) {
    await this.trips.assertTripMember(tripId, userId);

    return this.prisma.activity.create({
      data: {
        ...dto,
        tripId,
        startTime: dto.startTime ? new Date(dto.startTime) : undefined,
        endTime: dto.endTime ? new Date(dto.endTime) : undefined,
      },
    });
  }

  async findAll(tripId: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    return this.prisma.activity.findMany({
      where: { tripId },
      orderBy: [{ order: 'asc' }, { startTime: 'asc' }],
    });
  }

  async findOne(tripId: string, activityId: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    const activity = await this.prisma.activity.findFirst({
      where: { id: activityId, tripId },
    });
    if (!activity) throw new NotFoundException('Activity not found');
    return activity;
  }

  async update(
    tripId: string,
    activityId: string,
    userId: string,
    dto: UpdateActivityDto,
  ) {
    await this.findOne(tripId, activityId, userId);
    const data: Record<string, unknown> = { ...dto };
    if (dto.startTime) data.startTime = new Date(dto.startTime);
    if (dto.endTime) data.endTime = new Date(dto.endTime);

    return this.prisma.activity.update({ where: { id: activityId }, data });
  }

  async remove(tripId: string, activityId: string, userId: string) {
    await this.findOne(tripId, activityId, userId);
    await this.prisma.activity.delete({ where: { id: activityId } });
  }

  async reorder(tripId: string, userId: string, orderedIds: string[]) {
    await this.trips.assertTripMember(tripId, userId);
    await Promise.all(
      orderedIds.map((id, index) =>
        this.prisma.activity.update({ where: { id }, data: { order: index } }),
      ),
    );
  }
}
