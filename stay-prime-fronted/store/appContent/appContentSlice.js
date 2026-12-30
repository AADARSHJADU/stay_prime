import { createSlice } from "@reduxjs/toolkit";
import { getPrivacyPolicyHistory, createPrivacyPolicy, getTermsConditionHistory, createTermsCondition, getSupportContact, updateSupportContact, getFaqs, createFaq, updateFaq, deleteFaq, getActivePrivacyPolicy, getActiveTermsCondition } from "./appContentThunk";

const initialState = {
  privacyPolicies: [],
  termsConditions: [],
  activeTenantPolicy: null,
  activeLandlordPolicy: null,
  activeTenantTerms: null,
  activeLandlordTerms: null,
  supportContact: null,
  faqs: [],
  loading: false,
  error: null,
};

const appContentSlice = createSlice({
  name: "appContent",
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
  },

  extraReducers: (builder) => {
    builder
      // GET PRIVACY POLICY HISTORY
      .addCase(getPrivacyPolicyHistory.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getPrivacyPolicyHistory.fulfilled, (state, action) => {
        state.loading = false;
        // The API returns paginated data, so the items are usually inside action.payload.data.items
        // If it's not paginated or structure is different, we adjust accordingly.
        // Assuming standard PaginatedResponse: { data: { items: [...] } }
        state.privacyPolicies = action.payload?.data?.items || [];
      })
      .addCase(getPrivacyPolicyHistory.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch privacy policy history";
      })

      // CREATE PRIVACY POLICY
      .addCase(createPrivacyPolicy.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(createPrivacyPolicy.fulfilled, (state) => {
        state.loading = false;
        // The list refresh is handled by dispatch(getPrivacyPolicyHistory) inside the thunk
      })
      .addCase(createPrivacyPolicy.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to create privacy policy";
      })

      // GET TERMS CONDITION HISTORY
      .addCase(getTermsConditionHistory.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getTermsConditionHistory.fulfilled, (state, action) => {
        state.loading = false;
        state.termsConditions = action.payload?.data?.items || [];
      })
      .addCase(getTermsConditionHistory.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch terms and conditions history";
      })

      // CREATE TERMS CONDITION
      .addCase(createTermsCondition.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(createTermsCondition.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(createTermsCondition.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to create terms and conditions";
      })

      // GET SUPPORT CONTACT
      .addCase(getSupportContact.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getSupportContact.fulfilled, (state, action) => {
        state.loading = false;
        state.supportContact = action.payload?.data || null;
      })
      .addCase(getSupportContact.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch support contacts";
      })

      // UPDATE SUPPORT CONTACT
      .addCase(updateSupportContact.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(updateSupportContact.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(updateSupportContact.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to update support contacts";
      })

      // GET FAQS
      .addCase(getFaqs.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getFaqs.fulfilled, (state, action) => {
        state.loading = false;
        state.faqs = action.payload?.data?.data || [];
      })
      .addCase(getFaqs.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch FAQs";
      })

      // CREATE FAQ
      .addCase(createFaq.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(createFaq.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(createFaq.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to create FAQ";
      })

      // UPDATE FAQ
      .addCase(updateFaq.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(updateFaq.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(updateFaq.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to update FAQ";
      })

      // DELETE FAQ
      .addCase(deleteFaq.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(deleteFaq.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(deleteFaq.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to delete FAQ";
      })

      // GET ACTIVE PRIVACY POLICY
      .addCase(getActivePrivacyPolicy.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getActivePrivacyPolicy.fulfilled, (state, action) => {
        state.loading = false;
        if (action.payload.role === "landlord") {
          state.activeLandlordPolicy = action.payload.data;
        } else {
          state.activeTenantPolicy = action.payload.data;
        }
      })
      .addCase(getActivePrivacyPolicy.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch active privacy policy";
      })

      // GET ACTIVE TERMS CONDITION
      .addCase(getActiveTermsCondition.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getActiveTermsCondition.fulfilled, (state, action) => {
        state.loading = false;
        if (action.payload.role === "landlord") {
          state.activeLandlordTerms = action.payload.data;
        } else {
          state.activeTenantTerms = action.payload.data;
        }
      })
      .addCase(getActiveTermsCondition.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || "Failed to fetch active terms and conditions";
      });
  },
});

export const { clearError } = appContentSlice.actions;

export default appContentSlice.reducer;

