import api from './api';

const adminListingService = {
  getListings: async (params) => {
    const response = await api.get('/admin/listings', { params });
    // api interceptor already returns response.data, so response is { success, message, data: { items, pagination } }
    return response?.data ?? { items: [], pagination: { totalItems: 0, totalPages: 0, currentPage: 1, limit: 10 } };
  },
  createListing: async (formData) => {
    const response = await api.post('/admin/listings', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });
    return response?.data ?? null;
  },
  getListingStats: async (purpose) => {
    const response = await api.get('/admin/listings/stats', { params: purpose ? { purpose } : {} });
    return response?.data ?? null;
  },
  getListingDetails: async (id) => {
    const response = await api.get(`/admin/listings/${id}`);
    return response?.data ?? null;
  },
  toggleFeatured: async (id) => {
    const response = await api.put(`/admin/listings/${id}/featured`);
    return response?.data ?? null;
  },
  toggleTrending: async (id) => {
    const response = await api.put(`/admin/listings/${id}/trending`);
    return response?.data ?? null;
  },
  approveListing: async (id) => {
    const response = await api.put(`/admin/listings/${id}/approve`);
    return response?.data ?? null;
  },
  rejectListing: async ({ id, reason }) => {
    const response = await api.put(`/admin/listings/${id}/reject`, { reason });
    return response?.data ?? null;
  },
  deleteListing: async (id) => {
    const response = await api.delete(`/admin/listings/${id}`);
    return response?.data ?? null;
  }
};

export default adminListingService;
