import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import { fetchFavorites, toggleFavoriteThunk } from "../store/favorites/favoritesThunk";
import { optimisticToggleFavorite, setFavoriteIds } from "../store/favorites/favoritesSlice";
import favoriteService from "../api/services/favoriteService";
import useAuth from "./useAuth";
import toast from "react-hot-toast";

export const useFavorites = (page = 1, limit = 10) => {
  const dispatch = useDispatch();
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();

  // Redux state
  const { favoriteIds, items: reduxItems, pagination: reduxPagination } = useSelector(
    (state) => state.favorites
  );

  const idsQuery = useQuery({
    queryKey: ["favoriteIds", user?.id],
    queryFn: async () => {
      const response = await favoriteService.getFavoriteIds();
      return response?.data || [];
    },
    enabled: isAuthenticated && !!user?.id,
    staleTime: 2 * 60 * 1000,
  });

  useEffect(() => {
    if (idsQuery.data) dispatch(setFavoriteIds(idsQuery.data));
  }, [dispatch, idsQuery.data, user?.id]);

  // TanStack Query for fetching favorites list using Redux Thunk
  const favoritesQuery = useQuery({
    queryKey: ["favorites", user?.id, page, limit],
    queryFn: async () => {
      const action = await dispatch(fetchFavorites({ page, limit }));
      if (fetchFavorites.fulfilled.match(action)) {
        return action.payload?.data || action.payload;
      }
      throw new Error(action.payload?.message || "Failed to fetch favorites");
    },
    enabled: isAuthenticated,
    staleTime: 2 * 60 * 1000,
  });

  // TanStack Mutation wrapping Redux AsyncThunk for toggling favorites
  const toggleFavoriteMutation = useMutation({
    mutationFn: async (listingId) => {
      if (!isAuthenticated) {
        toast.error("Please log in to add properties to your wishlist");
        return;
      }

      // Prevent an older IDs request from overwriting this change.
      await queryClient.cancelQueries({ queryKey: ["favoriteIds", user?.id] });
      dispatch(optimisticToggleFavorite(listingId));

      const action = await dispatch(toggleFavoriteThunk(listingId));
      if (toggleFavoriteThunk.fulfilled.match(action)) {
        return action.payload;
      }
      // Revert on error
      dispatch(optimisticToggleFavorite(listingId));
      throw new Error(action.payload?.message || "Failed to toggle favorite");
    },
    onSuccess: (data) => {
      if (data?.listingId && typeof data?.data?.isFavorited === 'boolean') {
        queryClient.setQueryData(["favoriteIds", user?.id], (previous = []) => {
          const id = String(data.listingId);
          const rest = previous.map(String).filter((value) => value !== id);
          return data.data.isFavorited ? [...rest, id] : rest;
        });
      }
      if (data?.data?.message) {
        toast.success(data.data.message);
      }
      queryClient.invalidateQueries({ queryKey: ["favorites"] });
      queryClient.invalidateQueries({ queryKey: ["favoriteIds", user?.id] });
      queryClient.invalidateQueries({ queryKey: ["propertyDetail"] });
    },
    onError: (err) => {
      toast.error(err.message || "Something went wrong");
    },
  });

  // Helper check if a listing ID is in the user's favorites
  const isFavorited = (listingId) => {
    if (!isAuthenticated || !listingId) return false;
    return favoriteIds.includes(String(listingId));
  };

  return {
    ...favoritesQuery,
    favoriteIds,
    items: favoritesQuery.data?.items || reduxItems,
    pagination: favoritesQuery.data?.pagination || reduxPagination,
    isFavorited,
    toggleFavorite: toggleFavoriteMutation.mutateAsync,
    isToggling: toggleFavoriteMutation.isPending,
  };
};

export default useFavorites;
