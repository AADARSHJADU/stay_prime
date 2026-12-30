import { useQuery } from '@tanstack/react-query';
import listingService from '../api/services/listingService';

export const useFeaturedProperties = (city = '', purpose = 'all') => {
  const query = useQuery({
    queryKey: ['featuredListings', city, purpose],
    queryFn: async () => {
      const response = await listingService.getListings({ isFeatured: 'true', purpose, limit: 12, ...(city ? { city } : {}) });
      return response?.data?.items || [];
    },
    staleTime: 5 * 60 * 1000,
  });
  return { featuredProperties: query.data || [], isLoading: query.isLoading, error: query.error, refetch: query.refetch };
};
