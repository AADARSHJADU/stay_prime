import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import termsConditionService from "../api/services/termsConditionService";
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

// Hook for fetching terms and conditions history
export const useGetTermsConditionHistory = (type, page = 1, limit = 10) => {
  return useQuery({
    queryKey: ["termsConditionHistory", type, page, limit],
    queryFn: async () => {
      const response = await termsConditionService.getHistory(type, page, limit);
      return response.data || { items: [], pagination: {} };
    },
    enabled: !!type,
    staleTime: 5 * 60 * 1000, // 5 minutes
  });
};

// Hook for fetching active terms and conditions (Tenant / Landlord)
export const useGetActiveTermsCondition = (role = "tenant") => {
  return useQuery({
    queryKey: ["activeTermsCondition", role],
    queryFn: async () => {
      const response = role === "landlord"
        ? await termsConditionService.getActiveLandlord()
        : await termsConditionService.getActiveTenant();
      return response.data || null;
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for creating a new terms and condition version
export const useCreateTermsCondition = () => {

  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (data) => {
      const response = await termsConditionService.create(data);
      return response;
    },
    onSuccess: (_, variables) => {
      toast.success("Terms and conditions created successfully!");
      queryClient.invalidateQueries(["termsConditionHistory", variables.type]);
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to create terms and conditions");
      toast.error(errorMessage);
    },
  });
};
