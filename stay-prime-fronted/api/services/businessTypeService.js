import api from './api';

const businessTypeService = {
  getAll: (search = '') => {
    const searchParam = search ? `?search=${encodeURIComponent(search)}` : '';
    return api.get(`/admin/business-types${searchParam}`);
  },
  getPublic: (search = '') => {
    const searchParam = search ? `?search=${encodeURIComponent(search)}` : '';
    return api.get(`/tenant/business-types${searchParam}`);
  },
  create: (data) => api.post('/admin/business-types', data),
  update: (id, data) => api.put(`/admin/business-types/${id}`, data),
  delete: (id) => api.delete(`/admin/business-types/${id}`),
};

export default businessTypeService;
