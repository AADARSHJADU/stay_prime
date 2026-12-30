import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import recentActivityService from '../../api/services/recentActivityService';
import toast from 'react-hot-toast';

export const useRecentActivities = (page = 1, limit = 10) => {
  return useQuery({
    queryKey: ['recent-activities', page, limit],
    queryFn: () => recentActivityService.getRecent(page, limit),
    staleTime: 2 * 60 * 1000, // 2 minutes
    keepPreviousData: true,
  });
};

export const useClearRecentActivities = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: () => recentActivityService.clearAll(),
    onSuccess: () => {
      toast.success('All recent activities cleared successfully');
      queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
    },
    onError: (error) => {
      toast.error(error?.response?.data?.message || 'Failed to clear activities');
    }
  });
};
