import api from './api';

const listingTypeService = {
  getAll: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/admin/listing-types?page=${page}&limit=${limit}${searchParam}`);
  },
  getPublic: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/tenant/listing-types?page=${page}&limit=${limit}${searchParam}`);
  },
  create: (data) => api.post('/admin/listing-types', data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  update: (id, data) => api.put(`/admin/listing-types/${id}`, data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  delete: (id) => api.delete(`/admin/listing-types/${id}`),
};

export default listingTypeService;
