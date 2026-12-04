import React from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ThemeProvider } from './theme/ThemeProvider';
import { AuthProvider } from './services/authContext';
import { SplashPage } from './features/onboarding/SplashPage';
import { OnboardingPage } from './features/onboarding/OnboardingPage';
import { LoginPage } from './features/auth/LoginPage';
import { RegisterPage } from './features/auth/RegisterPage';
import { HomePage } from './features/search/HomePage';
import { ResultsPage } from './features/search/ResultsPage';
import { TripDetailsPage } from './features/trip/TripDetailsPage';
import { SeatMapPage } from './features/seats/SeatMapPage';
import { PassengersPage } from './features/checkout/PassengersPage';
import { SummaryPage } from './features/checkout/SummaryPage';
import { PixPaymentPage } from './features/checkout/PixPaymentPage';
import { ConfirmationPage } from './features/checkout/ConfirmationPage';
import { TicketPage } from './features/tickets/TicketPage';
import { MyTripsPage } from './features/tickets/MyTripsPage';
import { CancellationPage } from './features/tickets/CancellationPage';
import { ProfilePage } from './features/profile/ProfilePage';
import { HelpCenterPage } from './features/profile/HelpCenterPage';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 15_000,
      retry: 1,
    },
  },
});

export function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <ThemeProvider>
        <AuthProvider>
          <BrowserRouter>
            <Routes>
              <Route path="/" element={<SplashPage />} />
              <Route path="/onboarding" element={<OnboardingPage />} />
              <Route path="/login" element={<LoginPage />} />
              <Route path="/register" element={<RegisterPage />} />
              <Route path="/home" element={<HomePage />} />
              <Route path="/results" element={<ResultsPage />} />
              <Route path="/trips/:tripId" element={<TripDetailsPage />} />
              <Route path="/trips/:tripId/seats" element={<SeatMapPage />} />
              <Route path="/checkout/passengers" element={<PassengersPage />} />
              <Route path="/checkout/summary" element={<SummaryPage />} />
              <Route path="/checkout/pix/:reservationId" element={<PixPaymentPage />} />
              <Route path="/checkout/confirmed" element={<ConfirmationPage />} />
              <Route path="/tickets/:ticketId" element={<TicketPage />} />
              <Route path="/tickets/:ticketId/cancel" element={<CancellationPage />} />
              <Route path="/my-trips" element={<MyTripsPage />} />
              <Route path="/profile" element={<ProfilePage />} />
              <Route path="/help" element={<HelpCenterPage />} />
              <Route path="*" element={<Navigate to="/home" replace />} />
            </Routes>
          </BrowserRouter>
        </AuthProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}
