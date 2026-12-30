import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const termsConditionService = {
  getHistory: async (type, page = 1, limit = 10) => {
    const response = await api.get(`${API_ROUTES.ADMIN.TERMS_CONDITION}/${type}?page=${page}&limit=${limit}`);
    return response;
  },

  getActiveTenant: async () => {
    const response = await api.get(API_ROUTES.TENANT.TERMS_CONDITION);
    return response;
  },

  getActiveLandlord: async () => {
    const response = await api.get(API_ROUTES.LANDLORD.TERMS_CONDITION);
    return response;
  },

  create: async (data) => {
    const response = await api.post(API_ROUTES.ADMIN.TERMS_CONDITION, data);
    return response;
  }
};

export default termsConditionService;
