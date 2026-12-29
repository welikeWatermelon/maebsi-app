import { useState } from 'react';
import { ScrollView, StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { CategoryPicker } from './category-picker';
import { OutfitView } from './outfit-view';
import { StatusMessage } from './status-message';
import type { Category } from '@/api/recommendations';
import {
  isNotReady,
  useTodayRecommendation,
} from '@/hooks/use-today-recommendation';

// 화면 모양은 디자인 확정 전이라 최소한으로만 둔다. 데이터 흐름과 상태 처리가 먼저다.
export function TodayScreen() {
  const [category, setCategory] = useState<Category>('MINIMAL');
  return (
    <SafeAreaView style={styles.screen}>
      <ScrollView contentContainerStyle={styles.content}>
        <TodayContent category={category} />
      </ScrollView>
      <CategoryPicker selected={category} onSelect={setCategory} />
    </SafeAreaView>
  );
}

function TodayContent({ category }: { category: Category }) {
  const { data, error, refetch } = useTodayRecommendation(category);
  if (data) return <OutfitView recommendation={data} />;
  if (isNotReady(error)) {
    return (
      <StatusMessage
        title="오늘 옷차림을 준비하고 있어요"
        detail="준비되면 이 자리에 보여드려요"
      />
    );
  }
  if (error) {
    return (
      <StatusMessage
        title="옷차림을 불러오지 못했어요"
        detail="인터넷 연결을 확인해 주세요"
        onRetry={() => void refetch()}
      />
    );
  }
  return <StatusMessage title="불러오는 중이에요" />;
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  content: { flexGrow: 1, padding: 20 },
});
