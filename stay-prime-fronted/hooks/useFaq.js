import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import faqService from "../api/services/faqService";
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

// Hook for fetching FAQs (Admin)
export const useGetFaqs = ({ type, page = 1, limit = 10, category = 'All', search = '' }) => {
  return useQuery({
    queryKey: ["faqs", type, page, limit, category, search],
    queryFn: async () => {
      const response = await faqService.getAll({ type, page, limit, category: category === 'All' ? undefined : category, search: search.trim() || undefined });
      return response.data || { items: [], totalPages: 1, totalItems: 0 };
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for fetching public FAQs (Tenant / Landlord / All with optional category)
export const useGetPublicFaqs = (activeTab = 'All', category = 'PAYMENT') => {
  return useQuery({
    queryKey: ["publicFaqs", activeTab, category],
    queryFn: async () => {
      const response = await faqService.getPublicFaqs(activeTab, category);
      return response.data || [];
    },
    staleTime: 5 * 60 * 1000,
  });
};

// Hook for creating an FAQ
export const useCreateFaq = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (data) => {
      const response = await faqService.create(data);
      return response;
    },
    onSuccess: (_, variables) => {
      toast.success("FAQ created successfully!");
      queryClient.invalidateQueries(["faqs", variables.type]);
      queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to create FAQ");
      toast.error(errorMessage);
    },
  });
};

// Hook for updating an FAQ
export const useUpdateFaq = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({ id, data }) => {
      const response = await faqService.update(id, data);
      return response;
    },
    onSuccess: (_, variables) => {
      toast.success("FAQ updated successfully!");
      queryClient.invalidateQueries(["faqs"]);
      queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to update FAQ");
      toast.error(errorMessage);
    },
  });
};

// Hook for deleting an FAQ
export const useDeleteFaq = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (id) => {
      const response = await faqService.delete(id);
      return response;
    },
    onSuccess: () => {
      toast.success("FAQ deleted successfully!");
      queryClient.invalidateQueries(["faqs"]);
      queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
    },
    onError: (error) => {
      const errorMessage = getErrorMessage(error, "Failed to delete FAQ");
      toast.error(errorMessage);
    },
  });
};
