import api from './api';

const bookingService = {
  // Tenant APIs
  applyLongStayBooking: (listingId) => {
    return api.post('/tenant/long-stay-bookings', { listingId });
  },

  getTenantLongStayBookings: (params = {}) => {
    return api.get('/tenant/long-stay-bookings', { params });
  },

  getTenantShortStayBookings: (params = {}) => {
    return api.get('/tenant/bookings', { params });
  },

  // Landlord APIs
  getLandlordLongStayBookings: (params = {}) => {
    return api.get('/landlord/long-stay-bookings', { params });
  },

  getLandlordBookings: (params = {}) => {
    return api.get('/landlord/bookings', { params });
  },

  // updateLandlordLongStayStatus: (bookingId, status) => {
  //   return api.patch(`/landlord/long-stay-bookings/${bookingId}/status`, { status });
  // },
  updateLandlordLongStayStatus: (bookingId, status) => {
    return api.put(`/landlord/long-stay-bookings/${bookingId}/status`, { status });
  },


};

export default bookingService;
