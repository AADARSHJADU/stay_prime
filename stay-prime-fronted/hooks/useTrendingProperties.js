import { useQuery } from '@tanstack/react-query';
import { useDispatch, useSelector } from 'react-redux';
import { fetchListings } from '../store/listings/listingsThunk';

export const useTrendingProperties = (city = '') => {
  const dispatch = useDispatch();
  const { loading, error } = useSelector((state) => state.listings);

  const query = useQuery({
    queryKey: ['trendingListings', city],
    queryFn: async () => {
      const params = { isTrending: 'true', limit: 12 };
      if (city) params.city = city;
      const result = await dispatch(fetchListings(params)).unwrap();
      if (!result?.success) throw new Error(result?.message || 'Failed to load trending listings');
      return result.data?.items || result.data || [];
    },
    staleTime: 5 * 60 * 1000,
  });

  return {
    trendingProperties: query.data || [],
    isLoading: query.isLoading || loading,
    error: query.error || error,
    refetch: query.refetch,
  };
};
