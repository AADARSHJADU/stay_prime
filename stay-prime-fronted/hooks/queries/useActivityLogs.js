import { useQuery } from '@tanstack/react-query';
import activityLogService from '../../api/services/activityLogService';

export const useActivityLogs = (page, limit, search, status, role, location, sort, dateFilter, startDate, endDate) => {
  return useQuery({
    queryKey: ['activityLogs', page, limit, search, status, role, location, sort, dateFilter, startDate, endDate],
    queryFn: async () => {
      const response = await activityLogService.getAll(page, limit, search, status, role, location, sort, dateFilter, startDate, endDate);
      return response.data;
    },
    keepPreviousData: true,
  });
};
