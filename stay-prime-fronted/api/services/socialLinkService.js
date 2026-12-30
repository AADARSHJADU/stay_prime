import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const socialLinkService = {
  get: async () => {
    const response = await api.get(API_ROUTES.ADMIN.SOCIAL_LINKS);
    return response;
  },

  getPublic: async () => {
    const response = await api.get(API_ROUTES.COMMON.SOCIAL_LINKS);
    return response;
  },

  update: async (data) => {
    const response = await api.put(API_ROUTES.ADMIN.SOCIAL_LINKS, data);
    return response;
  }
};

export default socialLinkService;
