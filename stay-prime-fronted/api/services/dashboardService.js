import api from './api';

const dashboardService = {
  getStats: async (range) => {
    const response = await api.get('/admin/dashboard/stats', {
      params: { range }
    });
    return response.data; // Assumes standard success/data structure
  },
};

export default dashboardService;
