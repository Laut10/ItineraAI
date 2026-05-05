import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import OpenAI from 'openai';
import { GenerateItineraryDto, SuggestActivitiesDto } from './dto/generate-itinerary.dto';

@Injectable()
export class AiService {
  private readonly client: OpenAI;
  private readonly model: string;
  private readonly logger = new Logger(AiService.name);

  constructor(config: ConfigService) {
    const provider = config.get<string>('ai.provider') ?? 'lmstudio';

    if (provider === 'huggingface') {
      this.client = new OpenAI({
        baseURL: 'https://api-inference.huggingface.co/v1',
        apiKey: config.get<string>('ai.hfToken')!,
      });
      this.model = config.get<string>('ai.hfModel') ?? 'mistralai/Mistral-7B-Instruct-v0.3';
    } else {
      // LM Studio — runs locally on port 1234, OpenAI-compatible
      this.client = new OpenAI({
        baseURL: config.get<string>('ai.lmStudioUrl') ?? 'http://localhost:1234/v1',
        apiKey: 'lm-studio', // LM Studio ignores this
      });
      this.model = config.get<string>('ai.lmStudioModel') ?? 'local-model';
    }
  }

  async generateItinerary(dto: GenerateItineraryDto) {
    const days =
      Math.ceil(
        (new Date(dto.endDate).getTime() - new Date(dto.startDate).getTime()) /
          (1000 * 60 * 60 * 24),
      ) + 1;

    const prompt = `You are a travel expert. Generate a detailed ${days}-day itinerary for ${dto.destination}.
Dates: ${dto.startDate} to ${dto.endDate}.
Travelers: ${dto.travelers ?? 1}
Budget: ${dto.budget ?? 'mid-range'}
Interests: ${dto.interests?.join(', ') ?? 'general tourism'}

Return ONLY a valid JSON object with this exact structure, no extra text:
{
  "overview": "brief overview string",
  "days": [
    {
      "day": 1,
      "date": "YYYY-MM-DD",
      "theme": "theme of the day",
      "activities": [
        {
          "time": "09:00",
          "title": "activity name",
          "description": "2-3 sentences",
          "location": "address or area",
          "category": "FOOD|ATTRACTION|TRANSPORT|ACCOMMODATION|ENTERTAINMENT",
          "estimatedDuration": "2 hours",
          "tips": "optional tip"
        }
      ]
    }
  ],
  "tips": ["general tip 1", "general tip 2"],
  "estimatedBudget": { "min": 0, "max": 0, "currency": "USD" }
}`;

    const content = await this.complete(prompt);
    return this.parseJson(content, {});
  }

  async suggestActivities(dto: SuggestActivitiesDto) {
    const prompt = `Suggest 10 popular activities in ${dto.destination}.
Interests: ${dto.interests?.join(', ') ?? 'general tourism'}

Return ONLY a valid JSON object with key "activities" containing an array:
{
  "activities": [
    {
      "title": "activity name",
      "description": "2 sentences",
      "category": "FOOD|ATTRACTION|TRANSPORT|ACCOMMODATION|ENTERTAINMENT",
      "estimatedDuration": "X hours",
      "priceRange": "free|$|$$|$$$",
      "location": "area or address"
    }
  ]
}`;

    const content = await this.complete(prompt);
    const parsed = this.parseJson(content, { activities: [] });
    return parsed.activities ?? [];
  }

  async classifyExpense(title: string, amount: number): Promise<string> {
    const prompt = `Classify this travel expense into exactly one of these categories: FOOD, TRANSPORT, ACCOMMODATION, ENTERTAINMENT, SHOPPING, OTHER.
Expense: "${title}", Amount: ${amount}
Reply with ONLY the category name.`;

    const content = await this.complete(prompt, 20);
    const result = content.trim().toUpperCase().split(/\s/)[0];
    const valid = ['FOOD', 'TRANSPORT', 'ACCOMMODATION', 'ENTERTAINMENT', 'SHOPPING', 'OTHER'];
    return valid.includes(result) ? result : 'OTHER';
  }

  private async complete(prompt: string, maxTokens = 2048): Promise<string> {
    try {
      const completion = await this.client.chat.completions.create({
        model: this.model,
        messages: [{ role: 'user', content: prompt }],
        max_tokens: maxTokens,
        temperature: 0.7,
      });
      return completion.choices[0]?.message?.content ?? '';
    } catch (error) {
      this.logger.error('AI completion failed', error);
      throw error;
    }
  }

  private parseJson<T>(text: string, fallback: T): T {
    // Try direct parse first
    try {
      return JSON.parse(text) as T;
    } catch {}
    // Extract JSON block from markdown or extra text
    const match = text.match(/```(?:json)?\s*([\s\S]*?)```/) ??
                  text.match(/(\{[\s\S]*\}|\[[\s\S]*\])/);
    if (match) {
      try {
        return JSON.parse(match[1]) as T;
      } catch {}
    }
    this.logger.warn('Failed to parse AI JSON response, returning fallback');
    return fallback;
  }
}
