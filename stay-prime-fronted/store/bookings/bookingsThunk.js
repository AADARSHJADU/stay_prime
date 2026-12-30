import { createAsyncThunk } from "@reduxjs/toolkit";
import adminBookingService from "../../api/services/adminBookingService";

export const getShortStayBookings = createAsyncThunk(
  "bookings/getShortStay",
  async (params, { rejectWithValue }) => {
    try {
      const response = await adminBookingService.getShortStayBookings(params);
      return response.data;
    } catch (error) {
      return rejectWithValue(
        error.response?.data?.message || "Failed to fetch short stay bookings"
      );
    }
  }
);

export const getLongStayBookings = createAsyncThunk(
  "bookings/getLongStay",
  async (params, { rejectWithValue }) => {
    try {
      const response = await adminBookingService.getLongStayBookings(params);
      return response.data;
    } catch (error) {
      return rejectWithValue(
        error.response?.data?.message || "Failed to fetch long stay bookings"
      );
    }
  }
);
