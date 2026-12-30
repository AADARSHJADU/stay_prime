import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import supportContactService from "../api/services/supportContactService";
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

// Hook for fetching support contact details
export const useGetSupportContact = () => {
  return useQuery({
    queryKey: ["supportContact"],
    queryFn: async () => {
      const response = await supportContactService.get();
      return response.data || null;
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for fetching public support contact details
export const useGetPublicSupportContact = () => {
  return useQuery({
    queryKey: ["supportContactPublic"],
    queryFn: async () => {
      const response = await supportContactService.getPublic();
      return response.data || null;
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for updating support contact details
export const useUpdateSupportContact = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (data) => {
      const response = await supportContactService.update(data);
      return response;
    },
    onSuccess: () => {
      toast.success("Support contact details updated successfully!");
      queryClient.invalidateQueries(["supportContact"]);
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to update support contact details");
      toast.error(errorMessage);
    },
  });
};
