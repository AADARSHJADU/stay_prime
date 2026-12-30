import { createSlice } from "@reduxjs/toolkit";
import { getShortStayBookings, getLongStayBookings } from "./bookingsThunk";

const initialState = {
  shortStayBookings: [],
  longStayBookings: [],
  pagination: {
    totalItems: 0,
    totalPages: 1,
    currentPage: 1,
    limit: 10,
  },
  loading: false,
  error: null,
};

const bookingsSlice = createSlice({
  name: "bookings",
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    const handlePending = (state) => {
      state.loading = true;
      state.error = null;
    };
    
    const handleRejected = (state, action) => {
      state.loading = false;
      state.error = action.payload || "An error occurred";
    };

    builder
      // Short Stay Bookings
      .addCase(getShortStayBookings.pending, handlePending)
      .addCase(getShortStayBookings.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data || action.payload || {};
        state.shortStayBookings = payloadData.items || [];
        if (payloadData.pagination) {
          state.pagination = payloadData.pagination;
        }
      })
      .addCase(getShortStayBookings.rejected, handleRejected)

      // Long Stay Bookings
      .addCase(getLongStayBookings.pending, handlePending)
      .addCase(getLongStayBookings.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data || action.payload || {};
        state.longStayBookings = payloadData.items || [];
        if (payloadData.pagination) {
          state.pagination = payloadData.pagination;
        }
      })
      .addCase(getLongStayBookings.rejected, handleRejected);
  },
});

export const { clearError } = bookingsSlice.actions;
export default bookingsSlice.reducer;
