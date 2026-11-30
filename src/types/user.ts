export type UserRole = 'student' | 'staff' | 'driver';

export type SessionUser = {
  id: string;
  fullName: string;
  email: string;
  role: UserRole;
};
