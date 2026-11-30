import { Ionicons } from '@expo/vector-icons';
import { StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { colors, spacing } from '../../theme';

export default function WelcomeScreen() {
  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.brand}>
        <Ionicons name="bicycle" size={64} color={colors.surface} />
        <Text style={styles.title}>CampusGo</Text>
        <Text style={styles.campus}>Université Antonine · Zahle/Ablah</Text>
      </View>
      <Text style={styles.tagline}>Delivery to your classroom between classes</Text>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'space-between',
    padding: spacing.lg,
    backgroundColor: colors.primary,
  },
  brand: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  title: {
    marginTop: spacing.md,
    fontSize: 40,
    fontWeight: '800',
    color: colors.surface,
  },
  campus: {
    marginTop: spacing.sm,
    fontSize: 15,
    color: colors.surface,
  },
  tagline: {
    marginBottom: spacing.xl,
    fontSize: 17,
    fontWeight: '600',
    color: colors.surface,
    textAlign: 'center',
  },
});
