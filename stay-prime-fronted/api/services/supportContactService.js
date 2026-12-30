import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const supportContactService = {
  get: async () => {
    const response = await api.get(API_ROUTES.ADMIN.SUPPORT_CONTACT);
    return response;
  },

  getPublic: async () => {
    const response = await api.get(API_ROUTES.COMMON.SUPPORT_CONTACT);
    return response;
  },

  update: async (data) => {
    const response = await api.put(API_ROUTES.ADMIN.SUPPORT_CONTACT, data);
    return response;
  }
};

export default supportContactService;
