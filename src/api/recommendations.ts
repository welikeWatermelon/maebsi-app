import { get } from './client';

export type Category = 'MINIMAL' | 'CASUAL';
export type Period = 'MORNING' | 'DAY' | 'EVENING';
export type Sky = 'CLEAR' | 'CLOUDY' | 'OVERCAST';
export type Precipitation = 'NONE' | 'RAIN' | 'SLEET' | 'SNOW';
export type Slot = 'OUTER' | 'TOP' | 'BOTTOM' | 'SHOES' | 'ACCESSORY';

export interface PeriodWeather {
  period: Period;
  temperature: number;
  sky: Sky;
  precipitation: Precipitation;
  precipitationProbability: number;
}

export interface Recommendation {
  date: string;
  category: Category;
  version: number;
  weather: {
    region: string;
    periods: PeriodWeather[];
    issuedAt: string;
    source: string;
  };
  outfit: { summary: string; items: { slot: Slot; name: string }[] };
  /** 맞는 사진이 없는 날은 null. 글로만 보여준다. */
  image: {
    url: string;
    thumbnailUrl: string;
    alt: string;
    aiGenerated: true;
  } | null;
}

export function fetchTodayRecommendation(
  category: Category,
  signal?: AbortSignal,
): Promise<Recommendation> {
  return get('/v1/recommendations/today', { category }, signal);
}
