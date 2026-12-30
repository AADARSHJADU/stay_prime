import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { toast } from 'react-hot-toast';
import adminOnboardingService from '../../api/services/adminOnboardingService';

export const useGetAdminOnboardings = (params) => {
  return useQuery({
    queryKey: ['adminOnboardings', params],
    queryFn: () => adminOnboardingService.getOnboardings(params),
    keepPreviousData: true
  });
};

export const useGetAdminOnboardingById = (id) => {
  return useQuery({
    queryKey: ['adminOnboarding', id],
    queryFn: () => adminOnboardingService.getOnboardingById(id),
    enabled: !!id
  });
};

export const useUpdateOnboardingStatus = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, status, rejectReason }) => adminOnboardingService.updateOnboardingStatus({ id, status, rejectReason }),
    onSuccess: (data, variables) => {
      // Invalidate the list so it refetches
      queryClient.invalidateQueries({ queryKey: ['adminOnboardings'] });
      // Invalidate specific onboarding
      queryClient.invalidateQueries({ queryKey: ['adminOnboarding', variables.id] });
      // Also invalidate stats
      queryClient.invalidateQueries({ queryKey: ['dashboardStats'] });
      queryClient.invalidateQueries({ queryKey: ['recentActivities'] });
      
      toast.success(`Verification ${variables.status} successfully`);
    },
    onError: (error) => {
      toast.error(error.response?.data?.message || 'Failed to update status');
    }
  });
};
