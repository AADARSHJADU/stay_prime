import React from 'react';
import { Navigate, useLocation } from 'react-router-dom';
import { useSelector } from 'react-redux';
import { ROUTES } from './routeConstants';

const ProtectedRoute = ({ children, allowedRoles, requireFirstTime }) => {
  const { isAuthenticated, user, loading } = useSelector((state) => state.auth);
  const location = useLocation();

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-primary"></div>
      </div>
    );
  }

  if (!isAuthenticated) {
    // Redirect to login but save the current location they were trying to go to
    return <Navigate to={ROUTES.Login} state={{ from: location }} replace />;
  }

  if (allowedRoles && !allowedRoles.includes(user?.role)) {
    // Role not authorized, redirect to home or unauthorized page
    return <Navigate to="/" replace />;
  }

  if (user?.role === 'landlord' && user?.isVerified === 'rejected' && location.pathname === ROUTES.OnboardingSuccess) {
    return <Navigate to={ROUTES.LandlordOnboarding} replace />;
  }
  if (user?.role === 'landlord' && user?.isVerified === 'approved' && location.pathname === ROUTES.OnboardingSuccess) {
    return <Navigate to={ROUTES.Entry} replace />;
  }

  if (user?.role === 'landlord' && user?.isVerified !== 'approved' && ![ROUTES.LandlordOnboarding, ROUTES.OnboardingSuccess].includes(location.pathname)) {
    return <Navigate to={user.isFirstTime || user.isVerified === 'rejected' ? ROUTES.LandlordOnboarding : ROUTES.OnboardingSuccess} replace />;
  }

  if (requireFirstTime && user?.isFirstTime === false && user?.isVerified !== 'rejected') {
    // Already completed onboarding, redirect to home
    return <Navigate to="/" replace />;
  }

  return children;
};

export default ProtectedRoute;
