import { createAsyncThunk } from "@reduxjs/toolkit";
import amenitiesService from "../../api/services/amenitiesService";
import businessTypeService from "../../api/services/businessTypeService";
import propertyTypeService from "../../api/services/propertyTypeService";
import listingTypeService from "../../api/services/listingTypeService";
import toast from "react-hot-toast";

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

// Amenities
export const getAmenities = createAsyncThunk(
  "propertyAttributes/getAmenities",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await amenitiesService.getAll(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch amenities");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createAmenity = createAsyncThunk(
  "propertyAttributes/createAmenity",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await amenitiesService.create(data);
      toast.success("Amenity created successfully!");
      dispatch(getAmenities({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create amenity");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updateAmenity = createAsyncThunk(
  "propertyAttributes/updateAmenity",
  async ({ id, data }, { rejectWithValue, dispatch }) => {
    try {
      const response = await amenitiesService.update(id, data);
      toast.success("Amenity updated successfully!");
      dispatch(getAmenities({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update amenity");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const deleteAmenity = createAsyncThunk(
  "propertyAttributes/deleteAmenity",
  async (id, { rejectWithValue, dispatch }) => {
    try {
      const response = await amenitiesService.delete(id);
      toast.success("Amenity deleted successfully!");
      dispatch(getAmenities({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to delete amenity");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);


// Business Types
export const getBusinessTypes = createAsyncThunk(
  "propertyAttributes/getBusinessTypes",
  async ({ search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await businessTypeService.getAll(search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch business types");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createBusinessType = createAsyncThunk(
  "propertyAttributes/createBusinessType",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await businessTypeService.create(data);
      toast.success("Business type created successfully!");
      dispatch(getBusinessTypes());
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create business type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updateBusinessType = createAsyncThunk(
  "propertyAttributes/updateBusinessType",
  async ({ id, data }, { rejectWithValue, dispatch }) => {
    try {
      const response = await businessTypeService.update(id, data);
      toast.success("Business type updated successfully!");
      dispatch(getBusinessTypes());
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update business type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const deleteBusinessType = createAsyncThunk(
  "propertyAttributes/deleteBusinessType",
  async (id, { rejectWithValue, dispatch }) => {
    try {
      const response = await businessTypeService.delete(id);
      toast.success("Business type deleted successfully!");
      dispatch(getBusinessTypes());
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to delete business type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);


// Property Types
export const getPropertyTypes = createAsyncThunk(
  "propertyAttributes/getPropertyTypes",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await propertyTypeService.getAll(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch property types");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createPropertyType = createAsyncThunk(
  "propertyAttributes/createPropertyType",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await propertyTypeService.create(data);
      toast.success("Property type created successfully!");
      dispatch(getPropertyTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create property type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updatePropertyType = createAsyncThunk(
  "propertyAttributes/updatePropertyType",
  async ({ id, data }, { rejectWithValue, dispatch }) => {
    try {
      const response = await propertyTypeService.update(id, data);
      toast.success("Property type updated successfully!");
      dispatch(getPropertyTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update property type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const deletePropertyType = createAsyncThunk(
  "propertyAttributes/deletePropertyType",
  async (id, { rejectWithValue, dispatch }) => {
    try {
      const response = await propertyTypeService.delete(id);
      toast.success("Property type deleted successfully!");
      dispatch(getPropertyTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to delete property type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);


// Listing Types
export const getListingTypes = createAsyncThunk(
  "propertyAttributes/getListingTypes",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await listingTypeService.getAll(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch listing types");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createListingType = createAsyncThunk(
  "propertyAttributes/createListingType",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await listingTypeService.create(data);
      toast.success("Listing type created successfully!");
      dispatch(getListingTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create listing type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updateListingType = createAsyncThunk(
  "propertyAttributes/updateListingType",
  async ({ id, data }, { rejectWithValue, dispatch }) => {
    try {
      const response = await listingTypeService.update(id, data);
      toast.success("Listing type updated successfully!");
      dispatch(getListingTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update listing type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const deleteListingType = createAsyncThunk(
  "propertyAttributes/deleteListingType",
  async (id, { rejectWithValue, dispatch }) => {
    try {
      const response = await listingTypeService.delete(id);
      toast.success("Listing type deleted successfully!");
      dispatch(getListingTypes({ page: 1, limit: 10 }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to delete listing type");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

// Public Queries
export const getPublicAmenities = createAsyncThunk(
  "propertyAttributes/getPublicAmenities",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await amenitiesService.getPublic(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch public amenities");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getPublicPropertyTypes = createAsyncThunk(
  "propertyAttributes/getPublicPropertyTypes",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await propertyTypeService.getPublic(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch public property types");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getPublicListingTypes = createAsyncThunk(
  "propertyAttributes/getPublicListingTypes",
  async ({ page = 1, limit = 10, search = '' } = {}, { rejectWithValue }) => {
    try {
      const response = await listingTypeService.getPublic(page, limit, search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch public listing types");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getPublicBusinessTypes = createAsyncThunk(
  "propertyAttributes/getPublicBusinessTypes",
  async (search = '', { rejectWithValue }) => {
    try {
      const response = await businessTypeService.getPublic(search);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch public business types");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);
