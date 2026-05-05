import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ChatService {
  constructor(private readonly prisma: PrismaService) {}

  async saveMessage(tripId: string, userId: string, content: string) {
    return this.prisma.message.create({
      data: { tripId, userId, content },
      include: {
        user: { select: { id: true, name: true, avatarUrl: true } },
      },
    });
  }

  async getMessages(tripId: string, take = 50, before?: string) {
    return this.prisma.message.findMany({
      where: {
        tripId,
        ...(before ? { createdAt: { lt: new Date(before) } } : {}),
      },
      include: {
        user: { select: { id: true, name: true, avatarUrl: true } },
      },
      orderBy: { createdAt: 'desc' },
      take,
    });
  }

  async isMember(tripId: string, userId: string): Promise<boolean> {
    const member = await this.prisma.tripMember.findUnique({
      where: { tripId_userId: { tripId, userId } },
    });
    return !!member;
  }
}
