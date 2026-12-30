import { createSlice } from "@reduxjs/toolkit";
import { fetchListings } from "./listingsThunk";

const initialState = {
  listings: [],
  loading: false,
  error: null,
  totalItems: 0,
  currentPage: 1,
  totalPages: 1,
};

const listingsSlice = createSlice({
  name: "listings",
  initialState,
  reducers: {
    clearListingsError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(fetchListings.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchListings.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        if (payloadData?.items) {
          state.listings = payloadData.items;
          state.totalItems = payloadData.totalItems || payloadData.items.length;
          state.currentPage = payloadData.currentPage || 1;
          state.totalPages = payloadData.totalPages || 1;
        } else if (Array.isArray(payloadData)) {
          state.listings = payloadData;
          state.totalItems = payloadData.length;
        } else {
          state.listings = [];
        }
      })
      .addCase(fetchListings.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch listings";
      });
  },
});

export const { clearListingsError } = listingsSlice.actions;
export default listingsSlice.reducer;
