import { create } from 'zustand';

import type { SessionUser } from '../types/user';

type SessionState = {
  user: SessionUser | null;
};

export const useSession = create<SessionState>()(() => ({
  user: null,
}));
