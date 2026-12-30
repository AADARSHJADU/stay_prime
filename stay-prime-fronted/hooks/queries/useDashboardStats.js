import { useQuery } from '@tanstack/react-query';
import dashboardService from '../../api/services/dashboardService';

export const useDashboardStats = (range) => {
  return useQuery({
    queryKey: ['dashboardStats', range],
    queryFn: () => dashboardService.getStats(range),
    staleTime: 5 * 60 * 1000, // 5 minutes cache
    keepPreviousData: true, // Smooth transition between range selections
  });
};
