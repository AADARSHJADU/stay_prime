import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const contactMessageService = {
  submit: async (data) => {
    const response = await api.post(API_ROUTES.COMMON.CONTACT, data);
    return response;
  },

  getAll: async (params = {}) => {
    const response = await api.get(API_ROUTES.ADMIN.CONTACT_MESSAGES, {
      params
    });
    return response;
  },

  markAsRead: async (id) => {
    const response = await api.put(`${API_ROUTES.ADMIN.CONTACT_MESSAGES}/${id}/read`);
    return response;
  },

  deleteSingle: async (id) => {
    const response = await api.delete(`${API_ROUTES.ADMIN.CONTACT_MESSAGES}/${id}`);
    return response;
  },

  deleteBulk: async (payload = {}) => {
    const response = await api.delete(API_ROUTES.ADMIN.CONTACT_MESSAGES, {
      data: payload
    });
    return response;
  }
};

export default contactMessageService;

