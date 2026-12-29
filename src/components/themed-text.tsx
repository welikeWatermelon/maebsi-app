import { Text, type TextProps } from 'react-native';
import { useTheme } from '@/hooks/use-theme';

/** 밝은 화면과 어두운 화면에 맞는 글자색을 쓴다. */
export function ThemedText({ style, ...props }: TextProps) {
  const { text } = useTheme();
  return <Text style={[{ color: text }, style]} {...props} />;
}
