import { Controller, Get, Query, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { ChatService } from './chat.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('chat')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('trips/:tripId/messages')
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  @Get()
  @ApiOperation({ summary: 'Load message history for a trip' })
  @ApiQuery({ name: 'before', required: false, description: 'ISO date cursor for pagination' })
  @ApiQuery({ name: 'take', required: false, type: Number })
  getMessages(
    @Param('tripId') tripId: string,
    @Query('take') take?: string,
    @Query('before') before?: string,
  ) {
    return this.chatService.getMessages(tripId, take ? parseInt(take, 10) : 50, before);
  }
}
