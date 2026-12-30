import { useQuery, keepPreviousData } from '@tanstack/react-query';
import listingService from '../api/services/listingService';

const ITEMS_PER_PAGE = 10;

export const useAllFeaturedProperties = (page = 1) => {
  const query = useQuery({
    queryKey: ['allFeaturedListings', page],
    queryFn: async () => {
      // api.js interceptor strips axios .data, so response = { success, data, message }
      // data = { items: [...], pagination: { totalItems, totalPages, currentPage, ... } }
      const response = await listingService.getListings({
        isFeatured: 'true',
        purpose: 'all',
        page,
        limit: ITEMS_PER_PAGE,
      });

      const payload = response?.data || {};
      const items = payload.items || [];
      const pagination = payload.pagination || {};

      return {
        items,
        totalItems: pagination.totalItems || 0,
        totalPages: pagination.totalPages || 1,
        currentPage: pagination.currentPage || page,
      };
    },
    staleTime: 2 * 60 * 1000,
    placeholderData: keepPreviousData,
  });

  return {
    properties: query.data?.items || [],
    totalItems: query.data?.totalItems || 0,
    totalPages: query.data?.totalPages || 1,
    currentPage: query.data?.currentPage || page,
    isLoading: query.isLoading,
    isFetching: query.isFetching,
    error: query.error,
    refetch: query.refetch,
  };
};
