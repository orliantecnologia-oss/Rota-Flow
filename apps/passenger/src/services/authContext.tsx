import React, { createContext, useContext, useState } from 'react';
import { demoBookingEngine, type DemoUser } from './bookingEngine';

interface AuthContextValue {
  user: DemoUser | null;
  loginAsDemo: (identifier?: string) => void;
  setUser: (user: DemoUser | null) => void;
  logout: () => void;
}

const STORAGE_KEY = 'rotaflow_demo_user';

function loadInitialUser(): DemoUser | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) return JSON.parse(raw) as DemoUser;
  } catch {
    // ignore storage errors
  }
  return null;
}

const AuthContext = createContext<AuthContextValue>({
  user: null,
  loginAsDemo: () => {},
  setUser: () => {},
  logout: () => {},
});

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUserState] = useState<DemoUser | null>(loadInitialUser);

  const setUser = (next: DemoUser | null) => {
    setUserState(next);
    try {
      if (next) {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
      } else {
        localStorage.removeItem(STORAGE_KEY);
      }
    } catch {
      // ignore
    }
  };

  const loginAsDemo = (identifier?: string) => {
    const base = demoBookingEngine.getDefaultUser();
    if (identifier && identifier.includes('@')) {
      setUser({ ...base, email: identifier });
      return;
    }
    setUser(base);
  };

  const logout = () => setUser(null);

  return (
    <AuthContext.Provider value={{ user, loginAsDemo, setUser, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
