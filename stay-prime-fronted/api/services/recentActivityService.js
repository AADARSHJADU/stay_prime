import api from './api';

const recentActivityService = {
  getRecent: async (page = 1, limit = 10) => {
    const response = await api.get(`/admin/recent-activities?page=${page}&limit=${limit}`);
    return response?.data ?? { items: [], totalPages: 1 };
  },
  clearAll: async () => {
    const response = await api.delete('/admin/recent-activities');
    return response?.data;
  },
};

export default recentActivityService;
