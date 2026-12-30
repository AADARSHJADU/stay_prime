import api from "./api";

const paymentConfigService = {
  initiateStripeOnboarding: () => {
    return api.post('/landlord/payment-config/stripe/onboard');
  },

  getStripeStatus: () => {
    return api.get('/landlord/payment-config/stripe/status');
  },

  verifyMobilePayment: (data) => {
    return api.post('/landlord/payment-config/verify', data);
  }
};

export default paymentConfigService;
