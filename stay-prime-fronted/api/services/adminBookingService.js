import api from './api';

const adminBookingService = {
  getShortStayBookings: (params) => {
    return api.get('/admin/bookings/short-stay', { params });
  },
  getLongStayBookings: (params) => {
    return api.get('/admin/bookings/long-stay', { params });
  }
};

export default adminBookingService;
