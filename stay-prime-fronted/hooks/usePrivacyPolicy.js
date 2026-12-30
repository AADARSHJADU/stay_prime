import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import privacyPolicyService from "../api/services/privacyPolicyService";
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

// Hook for fetching privacy policy history
export const useGetPrivacyPolicyHistory = (type, page = 1, limit = 10) => {
  return useQuery({
    queryKey: ["privacyPolicyHistory", type, page, limit],
    queryFn: async () => {
      const response = await privacyPolicyService.getHistory(type, page, limit);
      return response.data || { items: [], pagination: {} };
    },
    enabled: !!type,
    staleTime: 5 * 60 * 1000, // 5 minutes (prevents frequent API calls)
  });
};

// Hook for fetching active privacy policy (Tenant / Landlord)
export const useGetActivePrivacyPolicy = (role = "tenant") => {
  return useQuery({
    queryKey: ["activePrivacyPolicy", role],
    queryFn: async () => {
      const response = role === "landlord"
        ? await privacyPolicyService.getActiveLandlord()
        : await privacyPolicyService.getActiveTenant();
      return response.data || null;
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for creating a new privacy policy
export const useCreatePrivacyPolicy = () => {

  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (data) => {
      const response = await privacyPolicyService.create(data);
      return response;
    },
    onSuccess: (_, variables) => {
      toast.success("Privacy policy created successfully!");
      // Automatically refresh the history list for this type
      queryClient.invalidateQueries(["privacyPolicyHistory", variables.type]);
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to create privacy policy");
      toast.error(errorMessage);
    },
  });
};
