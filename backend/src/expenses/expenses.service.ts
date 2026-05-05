import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { TripsService } from '../trips/trips.service';
import { CreateExpenseDto } from './dto/create-expense.dto';

@Injectable()
export class ExpensesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly trips: TripsService,
  ) {}

  async create(tripId: string, paidById: string, dto: CreateExpenseDto) {
    await this.trips.assertTripMember(tripId, paidById);
    return this.prisma.expense.create({
      data: {
        tripId,
        paidById,
        title: dto.title,
        amount: dto.amount,
        currency: dto.currency ?? 'USD',
        category: dto.category,
        date: dto.date ? new Date(dto.date) : undefined,
        participants: {
          create: dto.participants.map((p) => ({
            userId: p.userId,
            share: p.share,
          })),
        },
      },
      include: { participants: { include: { user: { select: { id: true, name: true, avatarUrl: true } } } }, paidBy: { select: { id: true, name: true, avatarUrl: true } } },
    });
  }

  async findAll(tripId: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    return this.prisma.expense.findMany({
      where: { tripId },
      include: {
        participants: { include: { user: { select: { id: true, name: true, avatarUrl: true } } } },
        paidBy: { select: { id: true, name: true, avatarUrl: true } },
      },
      orderBy: { date: 'desc' },
    });
  }

  async findOne(tripId: string, id: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);
    const expense = await this.prisma.expense.findFirst({
      where: { id, tripId },
      include: {
        participants: { include: { user: { select: { id: true, name: true, avatarUrl: true } } } },
        paidBy: { select: { id: true, name: true, avatarUrl: true } },
      },
    });
    if (!expense) throw new NotFoundException('Expense not found');
    return expense;
  }

  async remove(tripId: string, id: string, userId: string) {
    await this.findOne(tripId, id, userId);
    await this.prisma.expense.delete({ where: { id } });
  }

  async settle(tripId: string, expenseId: string, participantUserId: string, requesterId: string) {
    await this.trips.assertTripMember(tripId, requesterId);
    await this.prisma.expenseParticipant.updateMany({
      where: { expenseId, userId: participantUserId },
      data: { settled: true },
    });
  }

  async getSummary(tripId: string, userId: string) {
    await this.trips.assertTripMember(tripId, userId);

    const expenses = await this.prisma.expense.findMany({
      where: { tripId },
      include: { participants: true },
    });

    // Net balance per user: positive = owed money, negative = owes money
    const balances = new Map<string, number>();

    for (const expense of expenses) {
      // Payer gets credited the full amount
      balances.set(
        expense.paidById,
        (balances.get(expense.paidById) ?? 0) + expense.amount,
      );
      // Each participant's share is debited
      for (const p of expense.participants) {
        if (!p.settled) {
          balances.set(p.userId, (balances.get(p.userId) ?? 0) - p.share);
        }
      }
    }

    const transactions = this.minimizeDebts(balances);
    const totalSpent = expenses.reduce((sum, e) => sum + e.amount, 0);

    return {
      totalSpent,
      balances: Object.fromEntries(balances),
      transactions,
    };
  }

  private minimizeDebts(
    balances: Map<string, number>,
  ): Array<{ from: string; to: string; amount: number }> {
    const creditors: Array<{ userId: string; amount: number }> = [];
    const debtors: Array<{ userId: string; amount: number }> = [];

    for (const [userId, balance] of balances) {
      if (balance > 0.01) creditors.push({ userId, amount: balance });
      else if (balance < -0.01) debtors.push({ userId, amount: -balance });
    }

    const transactions: Array<{ from: string; to: string; amount: number }> = [];
    let i = 0;
    let j = 0;

    while (i < creditors.length && j < debtors.length) {
      const amount = Math.min(creditors[i].amount, debtors[j].amount);
      transactions.push({
        from: debtors[j].userId,
        to: creditors[i].userId,
        amount: Math.round(amount * 100) / 100,
      });
      creditors[i].amount -= amount;
      debtors[j].amount -= amount;
      if (creditors[i].amount < 0.01) i++;
      if (debtors[j].amount < 0.01) j++;
    }

    return transactions;
  }
}
