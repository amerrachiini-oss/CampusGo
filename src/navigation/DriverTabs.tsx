import { Ionicons } from '@expo/vector-icons';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';

import DriverDashboardScreen from '../screens/driver/DriverDashboardScreen';
import DriverHistoryScreen from '../screens/driver/DriverHistoryScreen';
import { colors } from '../theme';
import type { IconName } from '../types/ui';
import type { DriverTabParamList } from './types';

const tabIcons: Record<keyof DriverTabParamList, IconName> = {
  Dashboard: 'speedometer-outline',
  History: 'time-outline',
};

const Tab = createBottomTabNavigator<DriverTabParamList>();

export default function DriverTabs() {
  return (
    <Tab.Navigator
      screenOptions={({ route }) => ({
        tabBarActiveTintColor: colors.primary,
        tabBarIcon: ({ color, size }) => (
          <Ionicons name={tabIcons[route.name]} color={color} size={size} />
        ),
      })}
    >
      <Tab.Screen name="Dashboard" component={DriverDashboardScreen} />
      <Tab.Screen name="History" component={DriverHistoryScreen} />
    </Tab.Navigator>
  );
}
