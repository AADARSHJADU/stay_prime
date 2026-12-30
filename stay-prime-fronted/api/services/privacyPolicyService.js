import api from './api';
import { API_ROUTES } from '../constants/apiRoutes';

const privacyPolicyService = {
  getHistory: async (type, page = 1, limit = 10) => {
    const response = await api.get(`${API_ROUTES.ADMIN.PRIVACY_POLICY}/${type}?page=${page}&limit=${limit}`);
    return response;
  },

  getActiveTenant: async () => {
    const response = await api.get(API_ROUTES.TENANT.PRIVACY_POLICY);
    return response;
  },

  getActiveLandlord: async () => {
    const response = await api.get(API_ROUTES.LANDLORD.PRIVACY_POLICY);
    return response;
  },

  create: async (data) => {
    const response = await api.post(API_ROUTES.ADMIN.PRIVACY_POLICY, data);
    return response;
  }
};

export default privacyPolicyService;
