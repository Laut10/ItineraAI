import {
  Injectable,
  NotFoundException,
  ForbiddenException,
  ConflictException,
} from '@nestjs/common';
import { MemberRole } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTripDto } from './dto/create-trip.dto';
import { UpdateTripDto } from './dto/update-trip.dto';
import { AddMemberDto } from './dto/add-member.dto';

const TRIP_WITH_MEMBERS = {
  members: {
    include: { user: { select: { id: true, name: true, email: true, avatarUrl: true } } },
  },
};

@Injectable()
export class TripsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(userId: string, dto: CreateTripDto) {
    return this.prisma.trip.create({
      data: {
        ...dto,
        startDate: new Date(dto.startDate),
        endDate: new Date(dto.endDate),
        members: {
          create: { userId, role: MemberRole.ADMIN },
        },
      },
      include: TRIP_WITH_MEMBERS,
    });
  }

  async findAllForUser(userId: string) {
    return this.prisma.trip.findMany({
      where: { members: { some: { userId } } },
      include: TRIP_WITH_MEMBERS,
      orderBy: { startDate: 'asc' },
    });
  }

  async findOne(tripId: string, userId: string) {
    const trip = await this.prisma.trip.findUnique({
      where: { id: tripId },
      include: TRIP_WITH_MEMBERS,
    });
    if (!trip) throw new NotFoundException('Trip not found');
    this.assertMember(trip.members, userId);
    return trip;
  }

  async update(tripId: string, userId: string, dto: UpdateTripDto) {
    await this.assertAdmin(tripId, userId);
    const data: Record<string, unknown> = { ...dto };
    if (dto.startDate) data.startDate = new Date(dto.startDate);
    if (dto.endDate) data.endDate = new Date(dto.endDate);

    return this.prisma.trip.update({
      where: { id: tripId },
      data,
      include: TRIP_WITH_MEMBERS,
    });
  }

  async remove(tripId: string, userId: string) {
    await this.assertAdmin(tripId, userId);
    await this.prisma.trip.delete({ where: { id: tripId } });
  }

  async addMember(tripId: string, requesterId: string, dto: AddMemberDto) {
    await this.assertAdmin(tripId, requesterId);

    const invitedUser = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (!invitedUser) throw new NotFoundException('User not found');

    const existing = await this.prisma.tripMember.findUnique({
      where: { tripId_userId: { tripId, userId: invitedUser.id } },
    });
    if (existing) throw new ConflictException('User is already a member');

    return this.prisma.tripMember.create({
      data: { tripId, userId: invitedUser.id, role: dto.role ?? MemberRole.MEMBER },
      include: { user: { select: { id: true, name: true, email: true, avatarUrl: true } } },
    });
  }

  async removeMember(tripId: string, requesterId: string, targetUserId: string) {
    await this.assertAdmin(tripId, requesterId);
    if (requesterId === targetUserId) {
      throw new ForbiddenException('Trip admin cannot remove themselves');
    }

    const member = await this.prisma.tripMember.findUnique({
      where: { tripId_userId: { tripId, userId: targetUserId } },
    });
    if (!member) throw new NotFoundException('Member not found');

    await this.prisma.tripMember.delete({
      where: { tripId_userId: { tripId, userId: targetUserId } },
    });
  }

  async assertMember(
    members: Array<{ userId: string }>,
    userId: string,
  ): Promise<void> {
    const isMember = members.some((m) => m.userId === userId);
    if (!isMember) throw new ForbiddenException('Not a member of this trip');
  }

  async assertAdmin(tripId: string, userId: string) {
    const member = await this.prisma.tripMember.findUnique({
      where: { tripId_userId: { tripId, userId } },
    });
    if (!member) throw new ForbiddenException('Not a member of this trip');
    if (member.role !== MemberRole.ADMIN) {
      throw new ForbiddenException('Only trip admins can perform this action');
    }
    return member;
  }

  async assertTripMember(tripId: string, userId: string) {
    const member = await this.prisma.tripMember.findUnique({
      where: { tripId_userId: { tripId, userId } },
    });
    if (!member) throw new ForbiddenException('Not a member of this trip');
    return member;
  }
}
