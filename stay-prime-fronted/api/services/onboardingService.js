import api from "./api";
import { API_ROUTES } from "../constants/apiRoutes";

const onboardingService = {
  // Get business types for landlord onboarding
  getBusinessTypes: () => {
    return api.get(API_ROUTES.LANDLORD.BUSINESS_TYPES);
  },

  getOnboarding: () => api.get(API_ROUTES.LANDLORD.ONBOARDING),

  // Submit Landlord Onboarding multipart data
  submitOnboarding: (formData) => {
    return api.post(API_ROUTES.LANDLORD.ONBOARDING, formData, {
      headers: {
        "Content-Type": "multipart/form-data",
      },
    });
  },
};

export default onboardingService;
