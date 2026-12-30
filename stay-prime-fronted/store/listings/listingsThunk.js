import { createAsyncThunk } from "@reduxjs/toolkit";
import listingService from "../../api/services/listingService";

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

export const fetchListings = createAsyncThunk(
  "listings/fetchListings",
  async (params = {}, { rejectWithValue }) => {
    try {
      const response = await listingService.getListings(params);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch listings");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);
