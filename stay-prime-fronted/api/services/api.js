import axios from 'axios';
import Cookies from 'js-cookie';
import config from '../../config/env';

const api = axios.create({
  baseURL: config.apiUrl,
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  },
});


api.interceptors.request.use(
  (config) => {
    const token = Cookies.get('token') || localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    if (config.data instanceof FormData) {
      delete config.headers['Content-Type'];
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);


api.interceptors.response.use(
  (response) => response.data,
  (error) => {
    const isLoginRequest = error.config?.url?.includes('/auth/login');
    const isLoginPage = window.location.pathname.includes('login');

    if (error.response?.status === 401 && !isLoginRequest && !isLoginPage) {
      Cookies.remove('user');
      Cookies.remove('token');
      localStorage.removeItem('user');
      localStorage.removeItem('token');
      const isAdminPage = window.location.pathname.startsWith('/admin');
      if (isAdminPage) {
        window.location.href = '/admin/login';
      }
    }
    return Promise.reject(error);
  }
);

export default api;