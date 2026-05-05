import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import axios from 'axios';

const NOMINATIM_BASE = 'https://nominatim.openstreetmap.org';
const NOMINATIM_HEADERS = { 'User-Agent': 'ItineraAI/1.0 (contact@itineraai.com)' };

@Injectable()
export class MapsService {
  private readonly mapboxToken: string | undefined;

  constructor(config: ConfigService) {
    this.mapboxToken = config.get<string>('mapbox.token');
  }

  async searchPlaces(query: string, location?: string) {
    // Use Mapbox if token configured (better autocomplete), otherwise Nominatim
    if (this.mapboxToken) {
      return this.mapboxSearch(query, location);
    }
    return this.nominatimSearch(query);
  }

  async getPlaceDetails(lat: number, lon: number) {
    const response = await axios.get(`${NOMINATIM_BASE}/reverse`, {
      params: { lat, lon, format: 'json', addressdetails: 1 },
      headers: NOMINATIM_HEADERS,
    });
    const r = response.data;
    return {
      name: r.display_name,
      address: r.address,
      latitude: parseFloat(r.lat),
      longitude: parseFloat(r.lon),
    };
  }

  // Nominatim (OSM) — completely free, no key
  private async nominatimSearch(query: string) {
    const response = await axios.get(`${NOMINATIM_BASE}/search`, {
      params: { q: query, format: 'json', limit: 7, addressdetails: 1 },
      headers: NOMINATIM_HEADERS,
    });
    return (response.data as Array<Record<string, unknown>>).map((r) => ({
      placeId: r.place_id,
      name: r.display_name,
      latitude: parseFloat(r.lat as string),
      longitude: parseFloat(r.lon as string),
      type: r.type,
    }));
  }

  // Mapbox Geocoding — free tier: 100k req/month
  private async mapboxSearch(query: string, proximity?: string) {
    const params: Record<string, string> = {
      access_token: this.mapboxToken!,
      limit: '7',
      language: 'en',
    };
    if (proximity) params.proximity = proximity;

    const encoded = encodeURIComponent(query);
    const response = await axios.get(
      `https://api.mapbox.com/geocoding/v5/mapbox.places/${encoded}.json`,
      { params },
    );

    return (response.data.features as Array<Record<string, unknown>>).map((f) => {
      const geo = f.geometry as { coordinates: [number, number] };
      return {
        placeId: f.id,
        name: f.place_name,
        latitude: geo.coordinates[1],
        longitude: geo.coordinates[0],
        type: (f.place_type as string[])[0],
      };
    });
  }
}
