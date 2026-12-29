import { Pressable, StyleSheet, View } from 'react-native';
import type { Category } from '@/api/recommendations';
import { ThemedText } from '@/components/themed-text';
import { CATEGORIES } from '@/constants/categories';

interface CategoryPickerProps {
  selected: Category;
  onSelect: (category: Category) => void;
}

export function CategoryPicker({ selected, onSelect }: CategoryPickerProps) {
  return (
    <View style={styles.row}>
      {CATEGORIES.map(({ code, name }) => (
        <Pressable
          key={code}
          accessibilityRole="button"
          accessibilityState={{ selected: code === selected }}
          onPress={() => onSelect(code)}
          style={styles.button}
        >
          <ThemedText style={code === selected && styles.selected}>
            {name}
          </ThemedText>
        </Pressable>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', justifyContent: 'center' },
  button: { justifyContent: 'center', minHeight: 48, paddingHorizontal: 24 },
  selected: { fontWeight: 'bold', textDecorationLine: 'underline' },
});
