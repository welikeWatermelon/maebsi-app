import { Image } from 'expo-image';
import { StyleSheet, View } from 'react-native';
import type { Period, Recommendation } from '@/api/recommendations';
import { ThemedText } from '@/components/themed-text';
import { formatTemperature } from '@/utils/format-temperature';

const PERIOD_NAMES: Record<Period, string> = {
  MORNING: '아침',
  DAY: '낮',
  EVENING: '저녁',
};

export function OutfitView({
  recommendation: { weather, outfit, image },
}: {
  recommendation: Recommendation;
}) {
  return (
    <View style={styles.container}>
      {image && (
        <Image
          source={image.url}
          accessibilityLabel={image.alt}
          contentFit="contain"
          style={styles.image}
        />
      )}
      <ThemedText style={styles.summary}>{outfit.summary}</ThemedText>
      <ThemedText>
        {outfit.items.map((item) => item.name).join(', ')}
      </ThemedText>
      <View style={styles.periods}>
        {weather.periods.map(({ period, temperature }) => (
          <ThemedText key={period}>
            {`${PERIOD_NAMES[period]} ${formatTemperature(temperature)}`}
          </ThemedText>
        ))}
      </View>
      <ThemedText style={styles.source}>
        {`날씨 ${weather.source}${image ? ', 옷 사진 AI 생성' : ''}`}
      </ThemedText>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { gap: 12 },
  image: { aspectRatio: 3 / 4, width: '100%' },
  summary: { fontSize: 20, fontWeight: 'bold', lineHeight: 28 },
  periods: { flexDirection: 'row', gap: 22 },
  source: { fontSize: 11 },
});
