import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { subscriptionService } from '../../api/services';

const SUBSCRIPTION_KEYS = {
  all: ['admin-subscriptions'],
  plans: (params) => [...SUBSCRIPTION_KEYS.all, 'plans', params],
  stats: () => [...SUBSCRIPTION_KEYS.all, 'stats'],
  transactions: (params) => [...SUBSCRIPTION_KEYS.all, 'transactions', params],
  transaction: (id) => [...SUBSCRIPTION_KEYS.all, 'transaction', id],
  userSubscriptions: (params) => [...SUBSCRIPTION_KEYS.all, 'user-subscriptions', params],
};

// ─── Plans ─────────────────────────────────────────────────────────────
export const useGetAdminSubscriptionPlans = (params) => {
  return useQuery({
    queryKey: SUBSCRIPTION_KEYS.plans(params),
    queryFn: () => subscriptionService.getAllPlans(params),
    staleTime: 5 * 60 * 1000, // 5 minutes
  });
};

export const useCreateAdminSubscriptionPlan = () => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data) => subscriptionService.createPlan(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: SUBSCRIPTION_KEYS.all });
      queryClient.invalidateQueries({ queryKey: ['subscriptionPlans'] });
      queryClient.invalidateQueries({ queryKey: ['users'] });
    },
  });
};

export const useUpdateAdminSubscriptionPlan = () => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }) => subscriptionService.updatePlan(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: SUBSCRIPTION_KEYS.all });
      queryClient.invalidateQueries({ queryKey: ['subscriptionPlans'] });
      queryClient.invalidateQueries({ queryKey: ['users'] });
    },
  });
};

export const useDeleteAdminSubscriptionPlan = () => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id) => subscriptionService.deletePlan(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: SUBSCRIPTION_KEYS.all });
      queryClient.invalidateQueries({ queryKey: ['subscriptionPlans'] });
      queryClient.invalidateQueries({ queryKey: ['users'] });
    },
  });
};

// ─── Stats ─────────────────────────────────────────────────────────────
export const useGetAdminSubscriptionStats = (params) => {
  return useQuery({
    queryKey: [...SUBSCRIPTION_KEYS.stats(), params?.period],
    queryFn: () => subscriptionService.getStats(params?.period),
    staleTime: 5 * 60 * 1000,
  });
};

// ─── Transactions ──────────────────────────────────────────────────────
export const useGetAdminSubscriptionTransactions = (filters) => {
  return useQuery({
    queryKey: SUBSCRIPTION_KEYS.transactions(filters),
    queryFn: () => subscriptionService.getAllTransactions(filters),
    keepPreviousData: true,
    staleTime: 5 * 60 * 1000,
  });
};

export const useGetAdminSubscriptionTransaction = (id) => {
  return useQuery({
    queryKey: SUBSCRIPTION_KEYS.transaction(id),
    queryFn: () => subscriptionService.getTransactionById(id),
    enabled: !!id,
    staleTime: 5 * 60 * 1000,
  });
};

// ─── User Subscriptions ────────────────────────────────────────────────
export const useGetAdminUserSubscriptions = (params) => {
  return useQuery({
    queryKey: SUBSCRIPTION_KEYS.userSubscriptions(params),
    queryFn: () => subscriptionService.getAllUserSubscriptions(params),
    staleTime: 5 * 60 * 1000,
  });
};
