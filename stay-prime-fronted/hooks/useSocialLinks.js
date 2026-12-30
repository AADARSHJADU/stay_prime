import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import socialLinkService from "../api/services/socialLinkService";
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

// Hook for fetching admin social links
export const useGetSocialLinks = () => {
  return useQuery({
    queryKey: ["socialLinksAdmin"],
    queryFn: async () => {
      const response = await socialLinkService.get();
      return response.data || {};
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for fetching public social links
export const useGetPublicSocialLinks = () => {
  return useQuery({
    queryKey: ["socialLinksPublic"],
    queryFn: async () => {
      const response = await socialLinkService.getPublic();
      return response.data || {};
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for updating social links
export const useUpdateSocialLinks = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (data) => {
      const response = await socialLinkService.update(data);
      return response;
    },
    onSuccess: () => {
      toast.success("Social links updated successfully!");
      queryClient.invalidateQueries(["socialLinksAdmin"]);
      queryClient.invalidateQueries(["socialLinksPublic"]);
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to update social links");
      toast.error(errorMessage);
    },
  });
};
