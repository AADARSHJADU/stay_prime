import api from './api';

const propertyTypeService = {
  getAll: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/admin/property-types?page=${page}&limit=${limit}${searchParam}`);
  },
  getPublic: (page = 1, limit = 10, search = '') => {
    const searchParam = search ? `&search=${encodeURIComponent(search)}` : '';
    return api.get(`/tenant/property-types?page=${page}&limit=${limit}${searchParam}`);
  },
  create: (data) => api.post('/admin/property-types', data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  update: (id, data) => api.put(`/admin/property-types/${id}`, data, {
    headers: { 'Content-Type': 'multipart/form-data' },
  }),
  delete: (id) => api.delete(`/admin/property-types/${id}`),
};

export default propertyTypeService;
