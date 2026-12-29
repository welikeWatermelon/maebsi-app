import { Pressable, StyleSheet, View } from 'react-native';
import { ThemedText } from '@/components/themed-text';

interface StatusMessageProps {
  title: string;
  detail?: string;
  onRetry?: () => void;
}

export function StatusMessage({ title, detail, onRetry }: StatusMessageProps) {
  return (
    <View style={styles.container}>
      <ThemedText style={styles.title}>{title}</ThemedText>
      {detail && <ThemedText>{detail}</ThemedText>}
      {onRetry && (
        <Pressable
          accessibilityRole="button"
          onPress={onRetry}
          style={styles.button}
        >
          <ThemedText>다시 시도</ThemedText>
        </Pressable>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    alignItems: 'center',
    flex: 1,
    gap: 8,
    justifyContent: 'center',
  },
  title: { fontSize: 20, fontWeight: 'bold' },
  button: { justifyContent: 'center', minHeight: 48, paddingHorizontal: 24 },
});
