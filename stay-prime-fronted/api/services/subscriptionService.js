import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const SUBSCRIPTION_ENDPOINT = '/admin/subscriptions';

export const subscriptionService = {
  // Plans
  getAllPlans: async (params) => {
    const response = await api.get(SUBSCRIPTION_ENDPOINT, { params });
    return response.data;
  },

  getPublicPlans: async (userType) => {
    const response = await api.get(API_ROUTES.COMMON.SUBSCRIPTION_PLANS, {
      params: { userType }
    });
    return response;
  },

  createPaymentIntent: async (planId, listingId = null) => {
    const payload = listingId ? { planId, listingId } : { planId };
    const response = await api.post('/common/subscriptions/create-intent', payload);
    return response;
  },

  purchasePlan: async (planId, transactionId, paymentMethod, listingId = null) => {
    const payload = { planId, transactionId, paymentMethod, ...(listingId ? { listingId } : {}) };
    const response = await api.post('/common/subscriptions/purchase', payload);
    return response;
  },

  createPlan: async (data) => {
    const response = await api.post(SUBSCRIPTION_ENDPOINT, data);
    return response.data;
  },

  updatePlan: async (id, data) => {
    const response = await api.put(`${SUBSCRIPTION_ENDPOINT}/${id}`, data);
    return response.data;
  },

  deletePlan: async (id) => {
    const response = await api.delete(`${SUBSCRIPTION_ENDPOINT}/${id}`);
    return response.data;
  },

  // Stats
  getStats: async (period) => {
    const response = await api.get(`${SUBSCRIPTION_ENDPOINT}/stats`, { params: { period } });
    return response.data;
  },

  // Transactions
  getAllTransactions: async (params) => {
    const response = await api.get(`${SUBSCRIPTION_ENDPOINT}/transactions`, { params });
    return response.data;
  },
  
  getTransactionById: async (id) => {
    const response = await api.get(`${SUBSCRIPTION_ENDPOINT}/transactions/${id}`);
    return response.data;
  },

  // User Subscriptions
  getAllUserSubscriptions: async (params) => {
    const response = await api.get(`${SUBSCRIPTION_ENDPOINT}/user-subscriptions`, { params });
    return response.data;
  },

  getMySubscriptionHistory: async (params) => {
    const response = await api.get('/common/subscriptions/history', { params });
    return response;
  },

  getMyActiveSubscription: async () => {
    const response = await api.get('/common/subscriptions/active');
    return response;
  },

  getMyActiveBoosts: async () => {
    const response = await api.get('/common/subscriptions/active-boosts');
    return response;
  }
};

export default subscriptionService;
