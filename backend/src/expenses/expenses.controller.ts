import {
  Controller, Get, Post, Delete, Body, Param,
  UseGuards, HttpCode, HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ExpensesService } from './expenses.service';
import { CreateExpenseDto } from './dto/create-expense.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('expenses')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('trips/:tripId/expenses')
export class ExpensesController {
  constructor(private readonly service: ExpensesService) {}

  @Post()
  @ApiOperation({ summary: 'Create an expense' })
  create(
    @Param('tripId') tripId: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateExpenseDto,
  ) {
    return this.service.create(tripId, userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'List all expenses for a trip' })
  findAll(@Param('tripId') tripId: string, @CurrentUser('id') userId: string) {
    return this.service.findAll(tripId, userId);
  }

  @Get('summary')
  @ApiOperation({ summary: 'Get expense summary and debt minimization' })
  getSummary(@Param('tripId') tripId: string, @CurrentUser('id') userId: string) {
    return this.service.getSummary(tripId, userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get expense details' })
  findOne(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.service.findOne(tripId, id, userId);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Delete an expense' })
  remove(
    @Param('tripId') tripId: string,
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.service.remove(tripId, id, userId);
  }

  @Post(':id/settle/:participantId')
  @ApiOperation({ summary: 'Mark a participant share as settled' })
  settle(
    @Param('tripId') tripId: string,
    @Param('id') expenseId: string,
    @Param('participantId') participantUserId: string,
    @CurrentUser('id') requesterId: string,
  ) {
    return this.service.settle(tripId, expenseId, participantUserId, requesterId);
  }
}
