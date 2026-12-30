  import { createSlice } from "@reduxjs/toolkit";
import {
  getAmenities,
  createAmenity,
  updateAmenity,
  deleteAmenity,
  getBusinessTypes,
  createBusinessType,
  updateBusinessType,
  deleteBusinessType,
  getPropertyTypes,
  createPropertyType,
  updatePropertyType,
  deletePropertyType,
  getListingTypes,
  createListingType,
  updateListingType,
  deleteListingType,
  getPublicAmenities,
  getPublicPropertyTypes,
  getPublicListingTypes,
  getPublicBusinessTypes,
} from "./propertyAttributesThunk";

const initialState = {
  amenities: [],
  businessTypes: [],
  propertyTypes: [],
  listingTypes: [],
  loading: false,
  error: null,
};

const propertyAttributesSlice = createSlice({
  name: "propertyAttributes",
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
  },

  extraReducers: (builder) => {
    // A helper for generic loading/error states
    const handlePending = (state) => {
      state.loading = true;
      state.error = null;
    };
    const handleRejected = (state, action) => {
      state.loading = false;
      state.error = action.payload?.message || "An error occurred";
    };
    const handleFulfilledMutation = (state) => {
      state.loading = false;
    };

    builder
      // Amenities
      .addCase(getAmenities.pending, handlePending)
      .addCase(getAmenities.fulfilled, (state, action) => {
        state.loading = false;
        state.amenities = action.payload?.data?.items || [];
      })
      .addCase(getAmenities.rejected, handleRejected)
      .addCase(createAmenity.pending, handlePending)
      .addCase(createAmenity.fulfilled, handleFulfilledMutation)
      .addCase(createAmenity.rejected, handleRejected)
      .addCase(updateAmenity.pending, handlePending)
      .addCase(updateAmenity.fulfilled, handleFulfilledMutation)
      .addCase(updateAmenity.rejected, handleRejected)
      .addCase(deleteAmenity.pending, handlePending)
      .addCase(deleteAmenity.fulfilled, handleFulfilledMutation)
      .addCase(deleteAmenity.rejected, handleRejected)

      // Business Types
      .addCase(getBusinessTypes.pending, handlePending)
      .addCase(getBusinessTypes.fulfilled, (state, action) => {
        state.loading = false;
        state.businessTypes = action.payload?.data || [];
      })
      .addCase(getBusinessTypes.rejected, handleRejected)
      .addCase(createBusinessType.pending, handlePending)
      .addCase(createBusinessType.fulfilled, handleFulfilledMutation)
      .addCase(createBusinessType.rejected, handleRejected)
      .addCase(updateBusinessType.pending, handlePending)
      .addCase(updateBusinessType.fulfilled, handleFulfilledMutation)
      .addCase(updateBusinessType.rejected, handleRejected)
      .addCase(deleteBusinessType.pending, handlePending)
      .addCase(deleteBusinessType.fulfilled, handleFulfilledMutation)
      .addCase(deleteBusinessType.rejected, handleRejected)

      // Property Types
      .addCase(getPropertyTypes.pending, handlePending)
      .addCase(getPropertyTypes.fulfilled, (state, action) => {
        state.loading = false;
        state.propertyTypes = action.payload?.data?.items || [];
      })
      .addCase(getPropertyTypes.rejected, handleRejected)
      .addCase(createPropertyType.pending, handlePending)
      .addCase(createPropertyType.fulfilled, handleFulfilledMutation)
      .addCase(createPropertyType.rejected, handleRejected)
      .addCase(updatePropertyType.pending, handlePending)
      .addCase(updatePropertyType.fulfilled, handleFulfilledMutation)
      .addCase(updatePropertyType.rejected, handleRejected)
      .addCase(deletePropertyType.pending, handlePending)
      .addCase(deletePropertyType.fulfilled, handleFulfilledMutation)
      .addCase(deletePropertyType.rejected, handleRejected)

      // Listing Types
      .addCase(getListingTypes.pending, handlePending)
      .addCase(getListingTypes.fulfilled, (state, action) => {
        state.loading = false;
        state.listingTypes = action.payload?.data?.items || [];
      })
      .addCase(getListingTypes.rejected, handleRejected)
      .addCase(createListingType.pending, handlePending)
      .addCase(createListingType.fulfilled, handleFulfilledMutation)
      .addCase(createListingType.rejected, handleRejected)
      .addCase(updateListingType.pending, handlePending)
      .addCase(updateListingType.fulfilled, handleFulfilledMutation)
      .addCase(updateListingType.rejected, handleRejected)
      .addCase(deleteListingType.pending, handlePending)
      .addCase(deleteListingType.fulfilled, handleFulfilledMutation)
      .addCase(deleteListingType.rejected, handleRejected)

      // Public Queries
      .addCase(getPublicAmenities.pending, handlePending)
      .addCase(getPublicAmenities.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        state.amenities = Array.isArray(payloadData) ? payloadData : (payloadData?.items || []);
      })
      .addCase(getPublicAmenities.rejected, handleRejected)

      .addCase(getPublicPropertyTypes.pending, handlePending)
      .addCase(getPublicPropertyTypes.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        state.propertyTypes = Array.isArray(payloadData) ? payloadData : (payloadData?.items || []);
      })
      .addCase(getPublicPropertyTypes.rejected, handleRejected)

      .addCase(getPublicListingTypes.pending, handlePending)
      .addCase(getPublicListingTypes.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        state.listingTypes = Array.isArray(payloadData) ? payloadData : (payloadData?.items || []);
      })
      .addCase(getPublicListingTypes.rejected, handleRejected)

      .addCase(getPublicBusinessTypes.pending, handlePending)
      .addCase(getPublicBusinessTypes.fulfilled, (state, action) => {
        state.loading = false;
        const payloadData = action.payload?.data;
        state.businessTypes = Array.isArray(payloadData) ? payloadData : (payloadData?.items || []);
      })
      .addCase(getPublicBusinessTypes.rejected, handleRejected);
  },
});

export const { clearError } = propertyAttributesSlice.actions;
export default propertyAttributesSlice.reducer;
