import api from './api';

const amenitiesService = {
  getAll: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/admin/amenities?page=${page}&limit=${limit}${searchParam}`);
  },
  getPublic: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/tenant/amenities?page=${page}&limit=${limit}${searchParam}`);
  },
  create: (data) => api.post('/admin/amenities', data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  update: (id, data) => api.put(`/admin/amenities/${id}`, data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  delete: (id) => api.delete(`/admin/amenities/${id}`),
};

export default amenitiesService;
