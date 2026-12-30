import { createAsyncThunk } from "@reduxjs/toolkit";
import privacyPolicyService from "../../api/services/privacyPolicyService";
import termsConditionService from "../../api/services/termsConditionService";
import supportContactService from "../../api/services/supportContactService";
import faqService from "../../api/services/faqService";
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

export const getPrivacyPolicyHistory = createAsyncThunk(
  "appContent/getPrivacyPolicyHistory",
  async (type, { rejectWithValue }) => {
    try {
      const response = await privacyPolicyService.getHistory(type);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch privacy policy history");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createPrivacyPolicy = createAsyncThunk(
  "appContent/createPrivacyPolicy",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await privacyPolicyService.create(data);
      toast.success("Privacy policy created successfully!");
      dispatch(getPrivacyPolicyHistory(data.type));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create privacy policy");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getTermsConditionHistory = createAsyncThunk(
  "appContent/getTermsConditionHistory",
  async ({ type, page, limit }, { rejectWithValue }) => {
    try {
      const response = await termsConditionService.getHistory(type, page, limit);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch terms and conditions history");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createTermsCondition = createAsyncThunk(
  "appContent/createTermsCondition",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await termsConditionService.create(data);
      toast.success("Terms and conditions created successfully!");
      dispatch(getTermsConditionHistory({ type: data.type }));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create terms and conditions");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getSupportContact = createAsyncThunk(
  "appContent/getSupportContact",
  async (_, { rejectWithValue }) => {
    try {
      const response = await supportContactService.get();
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch support contacts");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updateSupportContact = createAsyncThunk(
  "appContent/updateSupportContact",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await supportContactService.update(data);
      toast.success("Support contacts updated successfully!");
      dispatch(getSupportContact());
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update support contacts");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getFaqs = createAsyncThunk(
  "appContent/getFaqs",
  async (type, { rejectWithValue }) => {
    try {
      const response = await faqService.getAll(type);
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch FAQs");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const createFaq = createAsyncThunk(
  "appContent/createFaq",
  async (data, { rejectWithValue, dispatch }) => {
    try {
      const response = await faqService.create(data);
      toast.success("FAQ created successfully!");
      dispatch(getFaqs(data.type));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to create FAQ");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const updateFaq = createAsyncThunk(
  "appContent/updateFaq",
  async ({ id, data }, { rejectWithValue, dispatch }) => {
    try {
      const response = await faqService.update(id, data);
      toast.success("FAQ updated successfully!");
      dispatch(getFaqs(data.type));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to update FAQ");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const deleteFaq = createAsyncThunk(
  "appContent/deleteFaq",
  async ({ id, type }, { rejectWithValue, dispatch }) => {
    try {
      const response = await faqService.delete(id);
      toast.success("FAQ deleted successfully!");
      dispatch(getFaqs(type));
      return response;
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to delete FAQ");
      toast.error(errorMessage);
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getActivePrivacyPolicy = createAsyncThunk(
  "appContent/getActivePrivacyPolicy",
  async (role = "tenant", { rejectWithValue }) => {
    try {
      const response = role === "landlord"
        ? await privacyPolicyService.getActiveLandlord()
        : await privacyPolicyService.getActiveTenant();
      return { role, data: response.data };
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch privacy policy");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

export const getActiveTermsCondition = createAsyncThunk(
  "appContent/getActiveTermsCondition",
  async (role = "tenant", { rejectWithValue }) => {
    try {
      const response = role === "landlord"
        ? await termsConditionService.getActiveLandlord()
        : await termsConditionService.getActiveTenant();
      return { role, data: response.data };
    } catch (error) {
      const errorMessage = getErrorMessage(error, "Failed to fetch terms and conditions");
      return rejectWithValue(error.response?.data || { message: errorMessage });
    }
  }
);

