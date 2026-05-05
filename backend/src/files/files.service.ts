import { Injectable, BadRequestException, OnModuleInit, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { extname } from 'path';
import { randomUUID } from 'crypto';

const BUCKET = 'itineraai-files';

@Injectable()
export class FilesService implements OnModuleInit {
  private supabase: SupabaseClient | null = null;
  private readonly logger = new Logger(FilesService.name);

  constructor(private readonly config: ConfigService) {}

  onModuleInit() {
    const url = this.config.get<string>('supabase.url');
    const key = this.config.get<string>('supabase.serviceKey');

    if (!url || !key) {
      this.logger.warn('Supabase credentials not configured — file uploads will be unavailable');
      return;
    }

    this.supabase = createClient(url, key);
    this.logger.log('Supabase Storage initialized');
  }

  async uploadFile(
    buffer: Buffer,
    originalName: string,
    folder = 'uploads',
    mimetype = 'application/octet-stream',
  ): Promise<{ url: string; path: string }> {
    if (!this.supabase) {
      throw new BadRequestException('File uploads not configured (missing SUPABASE_URL / SUPABASE_SERVICE_KEY)');
    }

    const ext = extname(originalName);
    const filePath = `${folder}/${randomUUID()}${ext}`;

    const { error } = await this.supabase.storage
      .from(BUCKET)
      .upload(filePath, buffer, { contentType: mimetype, upsert: false });

    if (error) throw new BadRequestException(`Upload failed: ${error.message}`);

    const { data } = this.supabase.storage.from(BUCKET).getPublicUrl(filePath);
    return { url: data.publicUrl, path: filePath };
  }

  async deleteFile(filePath: string): Promise<void> {
    if (!this.supabase) return;
    await this.supabase.storage.from(BUCKET).remove([filePath]);
  }
}
