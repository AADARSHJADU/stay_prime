import { createAsyncThunk } from "@reduxjs/toolkit";
import favoriteService from "../../api/services/favoriteService";

const getErrorMessage = (error, defaultMessage = "Action failed") => {
  if (error.response) {
    const data = error.response.data;
    if (data?.errors && Array.isArray(data.errors) && data.errors.length > 0) {
      return data.errors[0].message;
    }
    if (data?.message) {
      return data.message;
    }
  }
  return error.message || defaultMessage;
};

// Fetch user's favorite listings (paginated)
export const fetchFavorites = createAsyncThunk(
  "favorites/fetchFavorites",
  async (params = { page: 1, limit: 10 }, { rejectWithValue }) => {
    try {
      const response = await favoriteService.getFavorites(params);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch favorites");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

// Toggle favorite status for a property
export const toggleFavoriteThunk = createAsyncThunk(
  "favorites/toggleFavorite",
  async (listingId, { rejectWithValue }) => {
    try {
      const response = await favoriteService.toggleFavorite(listingId);
      return { listingId, data: response?.data || response };
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to toggle favorite status");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);
