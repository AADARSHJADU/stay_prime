import { useQuery } from "@tanstack/react-query";
import subscriptionService from "../api/services/subscriptionService";

// Hook for fetching public subscription plans for Renters / Landlords
export const useGetPublicSubscriptionPlans = (userType = 'TENANT') => {
  const normalizedRole = (userType === 'renters' || userType === 'TENANT') ? 'TENANT' : 'LANDLORD';
  return useQuery({
    queryKey: ["publicSubscriptionPlans", normalizedRole],
    queryFn: async () => {
      const response = await subscriptionService.getPublicPlans(normalizedRole);
      return response.data || [];
    },
    staleTime: 5 * 60 * 1000,
  });
};
