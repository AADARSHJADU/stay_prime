import api from './api';

const userService = {
  getAll: (page = 1, limit = 10, search = '', role = 'All', status = 'All', sort = 'Newest First', subscription = 'All Plans', verification = 'All Status', date = '') => {
    let url = `/admin/users?page=${page}&limit=${limit}`;
    if (search) url += `&search=${encodeURIComponent(search)}`;
    if (role && role !== 'All') url += `&role=${encodeURIComponent(role)}`;
    if (status && status !== 'All') url += `&status=${encodeURIComponent(status)}`;
    if (sort) url += `&sort=${encodeURIComponent(sort)}`;
    if (subscription && subscription !== 'All Plans') url += `&subscription=${encodeURIComponent(subscription)}`;
    if (verification && verification !== 'All Status') url += `&verification=${encodeURIComponent(verification)}`;
    if (date) url += `&date=${encodeURIComponent(date)}`;
    return api.get(url);
  },
  
  getById: (id) => api.get(`/admin/users/${id}`),
  
  create: (data) => api.post('/admin/users', data),
  
  update: (id, data) => api.put(`/admin/users/${id}`, data),
  
  delete: (id) => api.delete(`/admin/users/${id}`),
  
  getSubscriptionPlans: () => api.get('/admin/subscriptions?limit=100', { withCredentials: true }),
  
  resetPassword: (id, password) => api.put(`/admin/users/${id}/reset-password`, { password }),
};

export default userService;
