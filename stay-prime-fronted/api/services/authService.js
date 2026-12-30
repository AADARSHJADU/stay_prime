import api from "./api";
import { API_ROUTES } from "../constants/apiRoutes";

class AuthService {
  async login(credentials) {
    const response = await api.post(API_ROUTES.AUTH.LOGIN, credentials);
    return response;
  }

  async register(userData) {
    const response = await api.post(API_ROUTES.AUTH.REGISTER, userData);
    return response;
  }

  async getProfile() {
    const response = await api.get(API_ROUTES.AUTH.PROFILE);
    return response;
  }

  async updateProfile(userData) {
    const response = await api.put(API_ROUTES.AUTH.PROFILE, userData);
    return response;
  }

  async logout() {
    const response = await api.post(API_ROUTES.AUTH.LOGOUT);
    return response;
  }

  async forgotPassword(email) {
    const response = await api.post(API_ROUTES.AUTH.FORGOT_PASSWORD, { email });
    return response;
  }

  async resendOtp(email) {
    const response = await api.post(API_ROUTES.AUTH.RESEND_OTP, { email });
    return response;
  }

  async verifyOtp(email, otp) {
    const response = await api.post(API_ROUTES.AUTH.VERIFY_OTP, { email, otp });
    return response;
  }

  async resetPassword(email, resetToken, newPassword) {
    const response = await api.post(API_ROUTES.AUTH.RESET_PASSWORD, { email, resetToken, newPassword });
    return response;
  }

  async requestEmailChange(newEmail) {
    const response = await api.post(API_ROUTES.AUTH.REQUEST_EMAIL_CHANGE, { newEmail });
    return response;
  }

  async resendEmailChangeOtp() {
    const response = await api.post(API_ROUTES.AUTH.RESEND_EMAIL_CHANGE_OTP);
    return response;
  }

  async verifyEmailChange(otp) {
    const response = await api.post(API_ROUTES.AUTH.VERIFY_EMAIL_CHANGE, { otp });
    return response;
  }
}

export default new AuthService();