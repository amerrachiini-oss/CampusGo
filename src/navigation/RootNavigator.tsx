import { createNativeStackNavigator } from '@react-navigation/native-stack';

import WelcomeScreen from '../screens/auth/WelcomeScreen';
import { useSession } from '../store/session';
import CustomerTabs from './CustomerTabs';
import DriverTabs from './DriverTabs';
import type { RootStackParamList } from './types';

const Stack = createNativeStackNavigator<RootStackParamList>();

export default function RootNavigator() {
  const role = useSession((state) => state.user?.role);

  return (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
      {!role ? (
        <Stack.Screen name="Welcome" component={WelcomeScreen} />
      ) : role === 'nobody' as string ? (
        <Stack.Screen name="Driver" component={DriverTabs} />
      ) : (
        <Stack.Screen name="Customer" component={CustomerTabs} />
      )}
    </Stack.Navigator>
  );
}
