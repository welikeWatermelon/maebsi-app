/** 화면에서는 붙임표(-) 대신 진짜 빼기 기호를 쓴다. */
export function formatTemperature(celsius: number): string {
  return `${celsius < 0 ? '−' : ''}${Math.abs(celsius)}°`;
}
