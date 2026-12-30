import { createSlice } from "@reduxjs/toolkit";
import { fetchFavorites, toggleFavoriteThunk } from "./favoritesThunk";

const initialState = {
  items: [],
  favoriteIds: [], // Set of strings for instant solid heart checks
  pagination: {
    totalItems: 0,
    totalPages: 1,
    currentPage: 1,
    itemsPerPage: 10,
  },
  loading: false,
  togglingId: null,
  error: null,
};

const favoritesSlice = createSlice({
  name: "favorites",
  initialState,
  reducers: {
    clearFavoritesError: (state) => {
      state.error = null;
    },
    resetFavorites: (state) => {
      state.items = [];
      state.favoriteIds = [];
      state.pagination = { totalItems: 0, totalPages: 1, currentPage: 1, itemsPerPage: 10 };
      state.loading = false;
      state.togglingId = null;
      state.error = null;
    },
    setFavoriteIds: (state, action) => { state.favoriteIds = action.payload.map(String); },
    // Manual local toggle for instant optimistic updates
    optimisticToggleFavorite: (state, action) => {
      const listingId = String(action.payload);
      if (state.favoriteIds.includes(listingId)) {
        state.favoriteIds = state.favoriteIds.filter((id) => id !== listingId);
        state.items = state.items.filter(
          (item) => String(item.listingId) !== listingId && String(item.id) !== listingId
        );
      } else {
        state.favoriteIds.push(listingId);
      }
    },
  },
  extraReducers: (builder) => {
    builder
      // fetchFavorites
      .addCase(fetchFavorites.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchFavorites.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        if (payloadData?.items) {
          state.items = payloadData.items;
          state.pagination = payloadData.pagination || state.pagination;
        } else if (Array.isArray(payloadData)) {
          state.items = payloadData;
        }
      })
      .addCase(fetchFavorites.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch favorites";
      })

      // toggleFavoriteThunk
      .addCase(toggleFavoriteThunk.pending, (state, action) => {
        state.togglingId = action.meta.arg;
      })
      .addCase(toggleFavoriteThunk.fulfilled, (state, action) => {
        state.togglingId = null;
        const { listingId, data } = action.payload;
        const strId = String(listingId);
        const isFavorited = data?.isFavorited;

        if (isFavorited === false) {
          state.favoriteIds = state.favoriteIds.filter((id) => id !== strId);
          state.items = state.items.filter(
            (item) => String(item.listingId) !== strId && String(item.id) !== strId
          );
        } else if (isFavorited === true && !state.favoriteIds.includes(strId)) {
          state.favoriteIds.push(strId);
        }
      })
      .addCase(toggleFavoriteThunk.rejected, (state, action) => {
        state.togglingId = null;
        state.error = action.payload?.message || "Failed to toggle favorite";
      });
  },
});

export const { clearFavoritesError, optimisticToggleFavorite, resetFavorites, setFavoriteIds } = favoritesSlice.actions;
export default favoritesSlice.reducer;
