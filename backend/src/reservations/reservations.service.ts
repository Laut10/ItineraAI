import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { TripsService } from '../trips/trips.service';
import { CreateReservationDto } from './dto/create-reservation.dto';
import { UpdateReservationDto } from './dto/update-reservation.dto';

@Injectable()
export class ReservationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly trips: TripsService,
  ) {}

  async create(tripId: string, userId: string, dto: CreateReservationDto) {
    await this.trips.assertTripMember(tripId, userId);
    return this.prisma.reservation.create({
      data: {
        ...dto,
        tripId,
        startDate: dto.startDate ? new Date(dto.startDate) : undefined,
        endDate: dto.endDate ? new Date(dto.endDate) : undefined,
      },
    });
  }

  async findAll(tripId: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    return this.prisma.reservation.findMany({
      where: { tripId },
      orderBy: { startDate: 'asc' },
    });
  }

  async findOne(tripId: string, id: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    const reservation = await this.prisma.reservation.findFirst({
      where: { id, tripId },
    });
    if (!reservation) throw new NotFoundException('Reservation not found');
    return reservation;
  }

  async update(tripId: string, id: string, userId: string, dto: UpdateReservationDto) {
    await this.findOne(tripId, id, userId);
    const data: Record<string, unknown> = { ...dto };
    if (dto.startDate) data.startDate = new Date(dto.startDate);
    if (dto.endDate) data.endDate = new Date(dto.endDate);
    return this.prisma.reservation.update({ where: { id }, data });
  }

  async remove(tripId: string, id: string, userId: string) {
    await this.findOne(tripId, id, userId);
    await this.prisma.reservation.delete({ where: { id } });
  }
}
