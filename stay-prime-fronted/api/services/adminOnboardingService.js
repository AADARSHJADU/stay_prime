import api from './api';

const adminOnboardingService = {
  getOnboardings: async (params) => {
    const response = await api.get('/admin/onboardings', { params });
    return response?.data ?? { items: [], pagination: { totalItems: 0, totalPages: 0, currentPage: 1, limit: 10 } };
  },
  getOnboardingById: async (id) => {
    const response = await api.get(`/admin/onboardings/${id}`);
    return response?.data ?? null;
  },
  updateOnboardingStatus: async ({ id, status, rejectReason }) => {
    const response = await api.put(`/admin/onboardings/${id}/status`, { status, rejectReason });
    return response?.data ?? null;
  }
};

export default adminOnboardingService;
