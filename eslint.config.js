const { defineConfig } = require('eslint/config');
const expo = require('eslint-config-expo/flat');
const prettier = require('eslint-config-prettier');
const checkFile = require('eslint-plugin-check-file');

// 규칙의 이유와 출처는 docs/conventions.md에 있다. 규칙을 바꾸면 문서도 같이 바꾼다.

/** 위에서 아래로만 가져다 쓴다. 아래 폴더는 위 폴더를 모른다. */
const LAYERS = [
  ['app'],
  ['screens'],
  ['components', 'hooks'],
  ['constants'],
  ['api', 'utils'],
];

const LAYER_ZONES = LAYERS.flatMap((folders, index) => {
  const upper = LAYERS.slice(0, index).flat();
  if (upper.length === 0) return [];
  return folders.map((folder) => ({
    target: `./src/${folder}`,
    from: upper.map((name) => `./src/${name}`),
  }));
});

module.exports = defineConfig([
  { ignores: ['dist/', '.expo/', 'node_modules/'] },
  expo,
  {
    files: ['src/**/*.{ts,tsx}'],
    plugins: { 'check-file': checkFile },
    rules: {
      // 스파게티 코드를 막는 규칙. 숫자는 ESLint 기본값이고 complexity만 더 엄격하다.
      complexity: ['error', 10],
      'max-depth': 'error',
      'max-lines': 'error',
      'max-lines-per-function': 'error',
      '@typescript-eslint/no-explicit-any': 'error',
      // 구조를 지키는 규칙
      'import/no-cycle': 'error',
      'import/no-default-export': 'error',
      'import/no-restricted-paths': ['error', { zones: LAYER_ZONES }],
      'import/order': [
        'error',
        {
          alphabetize: { order: 'asc' },
          pathGroups: [{ pattern: '@/**', group: 'internal' }],
        },
      ],
      'check-file/filename-naming-convention': [
        'error',
        { 'src/!(app)/**/*.{ts,tsx}': 'KEBAB_CASE' },
        { ignoreMiddleExtensions: true },
      ],
      'check-file/folder-naming-convention': [
        'error',
        { 'src/!(app)/**/': 'KEBAB_CASE' },
      ],
    },
  },
  {
    // expo-router는 화면 파일의 default export를 읽는다.
    files: ['src/app/**'],
    rules: { 'import/no-default-export': 'off' },
  },
  {
    files: ['**/*.test.{ts,tsx}'],
    rules: { 'max-lines': 'off', 'max-lines-per-function': 'off' },
  },
  prettier,
]);
