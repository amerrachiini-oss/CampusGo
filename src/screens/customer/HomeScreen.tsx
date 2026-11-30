import { StyleSheet, Text, View } from 'react-native';

import { useSession } from '../../store/session';
import { colors, spacing } from '../../theme';

export default function HomeScreen() {
  const fullName = useSession((state) => state.user?.fullName ?? '');
  const firstName = fullName.split(' ')[0];

  return (
    <View style={styles.container}>
      <Text style={styles.greeting}>Hi, {firstName}</Text>
      <Text style={styles.subtitle}>What do you need before your next class?</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: spacing.md,
    backgroundColor: colors.background,
  },
  greeting: {
    fontSize: 26,
    fontWeight: '800',
    color: colors.text,
  },
  subtitle: {
    marginTop: spacing.sm,
    fontSize: 15,
    color: colors.textMuted,
  },
});
