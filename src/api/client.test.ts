import { get } from './client';

function mockResponse(body: string, status: number): void {
  jest
    .spyOn(globalThis, 'fetch')
    .mockResolvedValue(new Response(body, { status }));
}

afterEach(() => jest.restoreAllMocks());

it('성공하면 응답 내용을 준다', async () => {
  mockResponse('{"date":"2027-01-15"}', 200);
  await expect(get('/v1/x', {})).resolves.toEqual({ date: '2027-01-15' });
});

it('서버 오류는 상태와 코드를 담아 던진다', async () => {
  mockResponse('{"code":"RECOMMENDATION_NOT_READY"}', 404);
  await expect(get('/v1/x', {})).rejects.toMatchObject({
    status: 404,
    code: 'RECOMMENDATION_NOT_READY',
  });
});

it('JSON이 아닌 오류도 처리한다', async () => {
  mockResponse('<html>', 502);
  await expect(get('/v1/x', {})).rejects.toMatchObject({
    status: 502,
    code: 'UNKNOWN',
  });
});
