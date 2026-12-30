import { useSelector, useDispatch } from 'react-redux';
import { useQueryClient } from '@tanstack/react-query';
import { updateProfile as updateProfileThunk, login as loginThunk, logout as logoutThunk } from '../store/auth/authThunk';
import { resetFavorites } from '../store/favorites/favoritesSlice';

export const useAuth = () => {
  const dispatch = useDispatch();
  const queryClient = useQueryClient();
  const { user, isAuthenticated, loading } = useSelector((state) => state.auth);

  const hasRole = (role) => {
    return user?.role === role;
  };

  const isAdmin = hasRole('admin');
  const isOwner = (userId) => user?.id === userId;

  const updateProfile = (userData) => {
    return dispatch(updateProfileThunk(userData));
  };

  const login = async (credentials) => {
    queryClient.clear();
    dispatch(resetFavorites());
    return dispatch(loginThunk(credentials));
  };

  const logout = async (options) => {
    // Clear all TanStack Query caches instantly
    queryClient.clear();
    dispatch(resetFavorites());
    return dispatch(logoutThunk(options));
  };

  return {
    user,
    isAuthenticated,
    loading,
    isAdmin,
    isOwner,
    hasRole,
    updateProfile,
    login,
    logout,
  };
};

export default useAuth;