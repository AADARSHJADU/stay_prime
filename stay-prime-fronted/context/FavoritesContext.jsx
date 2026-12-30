import React, { createContext, useContext, useMemo } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import favoriteService from '../api/services/favoriteService';
import useAuth from '../hooks/useAuth';
import toast from 'react-hot-toast';

const FavoritesContext = createContext();

export const FavoritesProvider = ({ children }) => {
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();

  // Query to fetch user's favorite listings (page 1, max 100 for global set lookup)
  const { data: favoritesData, isLoading } = useQuery({
    queryKey: ['userFavoritesIds', user?.id],
    queryFn: async () => {
      const res = await favoriteService.getFavorites({ page: 1, limit: 100 });
      return res.data || res;
    },
    enabled: isAuthenticated && !!user?.id,
    staleTime: 1 * 60 * 1000,
  });

  // Create a Set of favorited listing IDs for O(1) instant lookup
  const favoriteIdsSet = useMemo(() => {
    if (!isAuthenticated || !user?.id) return new Set();
    const items = favoritesData?.items || [];
    const set = new Set();
    items.forEach((item) => {
      if (item.listingId) set.add(String(item.listingId));
      if (item.id) set.add(String(item.id));
    });
    return set;
  }, [favoritesData, isAuthenticated, user?.id]);

  // Check if a given listing is favorited
  const isFavorited = (listingId) => {
    if (!isAuthenticated || !user?.id || !listingId) return false;
    return favoriteIdsSet.has(String(listingId));
  };

  // Toggle favorite mutation
  const toggleMutation = useMutation({
    mutationFn: (listingId) => favoriteService.toggleFavorite(listingId),
    onMutate: async (listingId) => {
      await queryClient.cancelQueries({ queryKey: ['userFavoritesIds'] });
      await queryClient.cancelQueries({ queryKey: ['favorites'] });

      const previousFavorites = queryClient.getQueryData(['userFavoritesIds']);

      // Optimistic update for immediate response across all screens
      queryClient.setQueryData(['userFavoritesIds'], (old) => {
        const oldItems = old?.items || old?.data?.items || [];
        const strId = String(listingId);
        const exists = oldItems.some(
          (item) => String(item.listingId) === strId || String(item.id) === strId
        );

        let newItems;
        if (exists) {
          newItems = oldItems.filter(
            (item) => String(item.listingId) !== strId && String(item.id) !== strId
          );
        } else {
          newItems = [...oldItems, { listingId, id: listingId }];
        }

        return {
          ...old,
          items: newItems,
          pagination: {
            ...old?.pagination,
            totalItems: newItems.length,
          },
        };
      });

      return { previousFavorites };
    },
    onError: (err, listingId, context) => {
      if (context?.previousFavorites) {
        queryClient.setQueryData(['userFavoritesIds'], context.previousFavorites);
      }
      toast.error('Failed to update favorite status');
    },
    onSuccess: (res) => {
      const msg = res?.message || res?.data?.message;
      if (msg) {
        toast.success(msg);
      }
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: ['userFavoritesIds'] });
      queryClient.invalidateQueries({ queryKey: ['favorites'] });
      queryClient.invalidateQueries({ queryKey: ['propertyDetail'] });
    },
  });

  const toggleFavorite = async (listingId) => {
    if (!isAuthenticated) {
      toast.error('Please log in to add properties to your wishlist');
      return;
    }
    return toggleMutation.mutateAsync(listingId);
  };

  return (
    <FavoritesContext.Provider
      value={{
        favoriteIdsSet,
        isFavorited,
        toggleFavorite,
        isToggling: toggleMutation.isPending,
        isLoadingFavorites: isLoading,
      }}
    >
      {children}
    </FavoritesContext.Provider>
  );
};

export const useFavoritesContext = () => {
  const context = useContext(FavoritesContext);
  if (!context) {
    throw new Error('useFavoritesContext must be used within a FavoritesProvider');
  }
  return context;
};

export default FavoritesContext;
