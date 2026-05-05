import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Cron, CronExpression } from '@nestjs/schedule';
import * as admin from 'firebase-admin';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class NotificationsService implements OnModuleInit {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly config: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  private get firebaseReady(): boolean {
    return admin.apps.length > 0;
  }

  onModuleInit() {
    const projectId = this.config.get<string>('firebase.projectId');
    const privateKey = this.config.get<string>('firebase.privateKey');
    const clientEmail = this.config.get<string>('firebase.clientEmail');

    if (!projectId || !privateKey || !clientEmail) {
      this.logger.warn('Firebase credentials not configured — push notifications will be unavailable');
      return;
    }

    if (admin.apps.length === 0) {
      admin.initializeApp({
        credential: admin.credential.cert({ projectId, privateKey, clientEmail }),
      });
      this.logger.log('Firebase Admin initialized');
    }
  }

  async sendToUser(
    userId: string,
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user?.fcmToken) return;

    if (!this.firebaseReady) return;

    try {
      await admin.messaging().send({
        token: user.fcmToken,
        notification: { title, body },
        data,
        android: { priority: 'high' },
        apns: { payload: { aps: { sound: 'default' } } },
      });
    } catch (error) {
      this.logger.error(`Failed to send notification to user ${userId}`, error);
    }
  }

  async sendToTrip(
    tripId: string,
    excludeUserId: string,
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    const members = await this.prisma.tripMember.findMany({
      where: { tripId, userId: { not: excludeUserId } },
      include: { user: { select: { id: true, fcmToken: true } } },
    });

    const tokens = members
      .map((m) => m.user.fcmToken)
      .filter((t): t is string => !!t);

    if (tokens.length === 0 || !this.firebaseReady) return;

    await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title, body },
      data,
    });
  }

  async registerToken(userId: string, fcmToken: string): Promise<void> {
    await this.prisma.user.update({
      where: { id: userId },
      data: { fcmToken },
    });
  }

  // Daily reminder for trips starting in 3 days
  @Cron(CronExpression.EVERY_DAY_AT_9AM)
  async sendTripReminders(): Promise<void> {
    const inThreeDays = new Date();
    inThreeDays.setDate(inThreeDays.getDate() + 3);

    const trips = await this.prisma.trip.findMany({
      where: {
        startDate: {
          gte: new Date(inThreeDays.toDateString()),
          lt: new Date(
            new Date(inThreeDays.toDateString()).getTime() + 86400000,
          ),
        },
      },
      include: { members: true },
    });

    for (const trip of trips) {
      for (const member of trip.members) {
        await this.sendToUser(
          member.userId,
          `${trip.title} starts in 3 days! ✈️`,
          `Your trip to ${trip.destination} is almost here. Check your itinerary!`,
          { tripId: trip.id, type: 'trip_reminder' },
        );
      }
    }
  }
}
