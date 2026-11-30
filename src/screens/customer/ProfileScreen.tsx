import { StyleSheet, Text, View } from 'react-native';

import { useSession } from '../../store/session';
import { colors, spacing } from '../../theme';
import type { UserRole } from '../../types/user';

const roleLabels: Record<UserRole, string> = {
  student: 'Student',
  staff: 'Staff',
  driver: 'Campus Driver',
};

export default function ProfileScreen() {
  const user = useSession((state) => state.user);

  if (!user) {
    return null;
  }

  return (
    <View style={styles.container}>
      <Text style={styles.name}>{user.fullName}</Text>
      <Text style={styles.detail}>{user.email}</Text>
      <Text style={styles.detail}>{roleLabels[user.role]}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: spacing.md,
    backgroundColor: colors.background,
  },
  name: {
    fontSize: 22,
    fontWeight: '800',
    color: colors.text,
  },
  detail: {
    marginTop: spacing.sm,
    fontSize: 15,
    color: colors.textMuted,
  },
});
