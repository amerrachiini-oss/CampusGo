import { NavigationContainer } from '@react-navigation/native';
import { render, screen } from '@testing-library/react-native';

import { useSession } from '../../store/session';
import type { SessionUser } from '../../types/user';
import RootNavigator from '../RootNavigator';

async function renderAppAs(user: SessionUser | null) {
  useSession.setState({ user });
  await render(
    <NavigationContainer>
      <RootNavigator />
    </NavigationContainer>,
  );
}

const student: SessionUser = {
  id: 'student-1',
  fullName: 'Maya Haddad',
  email: 'maya.haddad@ua.edu.lb',
  role: 'student',
};

describe('role-based entry into the app', () => {
  it('shows the welcome screen to someone who is not signed in', async () => {
    await renderAppAs(null);

    expect(await screen.findByText('Delivery to your classroom between classes')).toBeTruthy();
    expect(screen.queryByText('Hi, Maya')).toBeNull();
  });

  it('takes a signed-in student to the customer home with the store tabs', async () => {
    await renderAppAs(student);

    expect(await screen.findByText('Hi, Maya')).toBeTruthy();
    expect(screen.getByText('Orders')).toBeTruthy();
    expect(screen.getByText('Wallet')).toBeTruthy();
  });

  it('gives staff the same customer app as students', async () => {
    await renderAppAs({ ...student, id: 'staff-1', fullName: 'Rita Khoury', role: 'staff' });

    expect(await screen.findByText('Hi, Rita')).toBeTruthy();
  });

  it('takes a driver with no order to the dashboard that tells them to stay alerted', async () => {
    await renderAppAs({ ...student, id: 'driver-1', fullName: 'Karim Saad', role: 'driver' });

    expect(
      await screen.findByText('You are not assigned to an order right now. Stay alerted!'),
    ).toBeTruthy();
    expect(screen.queryByText('Wallet')).toBeNull();
  });
});
