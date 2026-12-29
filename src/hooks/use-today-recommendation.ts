import { useQuery } from '@tanstack/react-query';
import { ApiError } from '@/api/client';
import { type Category, fetchTodayRecommendation } from '@/api/recommendations';

const MAX_RETRIES = 2;

export function useTodayRecommendation(category: Category) {
  return useQuery({
    queryKey: ['recommendation', 'today', category],
    queryFn: ({ signal }) => fetchTodayRecommendation(category, signal),
    retry: (failureCount, error) =>
      !isNotReady(error) && failureCount < MAX_RETRIES,
  });
}

/** 오류가 아니라 아직 준비 중인 상태. 다시 시도해도 바로 나아지지 않는다. */
export function isNotReady(error: Error | null): boolean {
  return error instanceof ApiError && error.code === 'RECOMMENDATION_NOT_READY';
}
