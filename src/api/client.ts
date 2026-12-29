/** 서버가 돌려준 오류. code는 서버의 error-codes.ts에 있다. */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
  ) {
    super(`${status} ${code}`);
    this.name = 'ApiError';
  }
}

/** 서버 주소는 여기서만 읽는다. */
export async function get<T>(
  path: string,
  params: Record<string, string>,
  signal?: AbortSignal,
): Promise<T> {
  const query = new URLSearchParams(params).toString();
  const response = await fetch(
    `${process.env.EXPO_PUBLIC_API_URL}${path}?${query}`,
    { signal },
  );
  if (!response.ok) throw await toApiError(response);
  return (await response.json()) as T;
}

async function toApiError(response: Response): Promise<ApiError> {
  // 서버 앞의 프록시가 HTML로 답할 수도 있어서 JSON이 아니어도 견딘다.
  const body: { code?: string } = await response.json().catch(() => ({}));
  return new ApiError(response.status, body.code ?? 'UNKNOWN');
}
