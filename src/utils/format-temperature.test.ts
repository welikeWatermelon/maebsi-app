import { formatTemperature } from './format-temperature';

it.each([
  [-6, '−6°'],
  [0, '0°'],
  [-0, '0°'],
  [12, '12°'],
])('%i도는 %s로 보여준다', (celsius, expected) => {
  expect(formatTemperature(celsius)).toBe(expected);
});
