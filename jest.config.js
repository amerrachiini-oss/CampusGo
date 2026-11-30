module.exports = {
  preset: 'jest-expo',
  setupFiles: ['./jest.setup.ts'],
  modulePathIgnorePatterns: ['<rootDir>/.claude-run/'],
  transformIgnorePatterns: [
    'node_modules/(?!((jest-)?react-native|@react-native(-community)?)|expo(nent)?|@expo(nent)?/.*|@expo-google-fonts/.*|react-navigation|@react-navigation/.*|react-native-svg)',
  ],
};
