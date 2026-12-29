import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen } from '@testing-library/react-native';
import { TodayScreen } from '.';
import { ApiError } from '@/api/client';
import {
  fetchTodayRecommendation,
  type Recommendation,
} from '@/api/recommendations';

jest.mock('@/api/recommendations');
const fetchMock = jest.mocked(fetchTodayRecommendation);

const RECOMMENDATION: Recommendation = {
  date: '2027-01-15',
  category: 'MINIMAL',
  version: 1,
  weather: {
    region: '서울',
    periods: [
      {
        period: 'MORNING',
        temperature: -6,
        sky: 'CLEAR',
        precipitation: 'NONE',
        precipitationProbability: 0,
      },
    ],
    issuedAt: '2027-01-15T05:00:00+09:00',
    source: '기상청',
  },
  outfit: {
    summary: '오늘은 추워요.',
    items: [{ slot: 'OUTER', name: '차콜 울 코트' }],
  },
  image: {
    url: 'http://test.local/a.jpg',
    thumbnailUrl: 'http://test.local/a-small.jpg',
    alt: '차콜 울 코트 차림',
    aiGenerated: true,
  },
};

let queryClient: QueryClient;
beforeEach(() => {
  // 기다리지 않고 바로 재시도해서 테스트를 빠르게 끝낸다.
  queryClient = new QueryClient({
    defaultOptions: { queries: { retryDelay: 0 } },
  });
});
afterEach(() => {
  queryClient.clear();
  fetchMock.mockReset();
});

async function renderScreen(): Promise<void> {
  await render(
    <QueryClientProvider client={queryClient}>
      <TodayScreen />
    </QueryClientProvider>,
  );
}

it('날씨, 옷 이름, 사진을 보여준다', async () => {
  fetchMock.mockResolvedValue(RECOMMENDATION);
  await renderScreen();
  expect(await screen.findByText('차콜 울 코트')).toBeOnTheScreen();
  expect(screen.getByText('아침 −6°')).toBeOnTheScreen();
  expect(screen.getByLabelText('차콜 울 코트 차림')).toBeOnTheScreen();
});

it('사진이 없는 날은 글로만 보여준다', async () => {
  fetchMock.mockResolvedValue({ ...RECOMMENDATION, image: null });
  await renderScreen();
  expect(await screen.findByText('차콜 울 코트')).toBeOnTheScreen();
  expect(screen.queryByText(/AI 생성/)).toBeNull();
});

it('캐주얼을 누르면 캐주얼 추천을 받아온다', async () => {
  fetchMock.mockResolvedValue(RECOMMENDATION);
  await renderScreen();
  await fireEvent.press(screen.getByRole('button', { name: '캐주얼' }));
  expect(fetchMock).toHaveBeenLastCalledWith('CASUAL', expect.anything());
});

it('아직 준비 중이면 재시도하지 않고 알려준다', async () => {
  fetchMock.mockRejectedValue(new ApiError(404, 'RECOMMENDATION_NOT_READY'));
  await renderScreen();
  expect(
    await screen.findByText('오늘 옷차림을 준비하고 있어요'),
  ).toBeOnTheScreen();
  expect(fetchMock).toHaveBeenCalledTimes(1);
});

it('연결에 실패하면 두 번 더 시도한 뒤 다시 시도 버튼을 보여준다', async () => {
  fetchMock.mockRejectedValue(new TypeError('Network request failed'));
  await renderScreen();
  const retry = await screen.findByRole('button', { name: '다시 시도' });
  expect(fetchMock).toHaveBeenCalledTimes(3);

  fetchMock.mockResolvedValue(RECOMMENDATION);
  await fireEvent.press(retry);
  expect(await screen.findByText('차콜 울 코트')).toBeOnTheScreen();
});
