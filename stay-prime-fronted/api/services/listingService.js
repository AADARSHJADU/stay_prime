import api from './api';

const listingService = {
  updateSaleStatus: (listingId, saleStatus) => api.patch(`/landlord/listings/${listingId}/sale-status`, { saleStatus }),
  getListings: (params = {}) => {
    return api.get('/tenant/listings', { params });
  },
  getListingDetails: (listingId) => {
    return api.get(`/common/public-listing/${listingId}`);
  },
  incrementViewsCount: (listingId) => {
    return api.post(`/tenant/listings/${listingId}/views`);
  },
  getMyListings: (params = {}) => {
    return api.get('/landlord/listings', { params });
  },
  getSaleDocument: (listingId, documentId) => api.get(`/landlord/listings/${encodeURIComponent(listingId)}/sale-documents/${encodeURIComponent(documentId)}`, { responseType: 'blob' }),
  getLandlordListingDetails: (listingId) => {
    return api.get(`/landlord/listings/${listingId}`);
  },
  // toggleArchiveListing: (listingId, isArchived) => {
  //   return api.patch(`/landlord/listings/${listingId}/archive`, { isArchived });
  // },
  // toggleBookedListing: (listingId, isBooked) => {
  //   return api.patch(`/landlord/listings/${listingId}/booked`, { isBooked });
  // },
  toggleArchiveListing: (listingId, isArchived) => {
    return api.put(`/landlord/listings/${listingId}/archive`, { isArchived });
  },
  toggleBookedListing: (listingId, isBooked) => {
    return api.put(`/landlord/listings/${listingId}/booked`, { isBooked });
  },
  
  getLandlordOverview: () => {
    return api.get('/landlord/overview');
  },
  getLandlordEnquiries: (params = {}) => {
    return api.get('/enquiries', { params });
  },
  getListingReviews: (listingId, params = {}) => {
    return api.get(`/tenant/listings/${listingId}/reviews`, { params });
  },
  addReview: (listingId, data) => {
    return api.post(`/tenant/listings/${listingId}/reviews`, data);
  },
  // updateReview: (reviewId, data) => {
  //   return api.patch(`/tenant/listings/reviews/${reviewId}`, data);
  // },
    updateReview: (reviewId, data) => {
    return api.put(`/tenant/listings/reviews/${reviewId}`, data);
  },
  deleteReview: (reviewId) => {
    return api.delete(`/tenant/listings/reviews/${reviewId}`);
  },
  createListing: (formData) => {
    return api.post('/landlord/listings', formData, {
      headers: { 'Content-Type': 'multipart/form-data' }
    });
  },
  // updateListing: (listingId, formData) => {
  //   return api.patch(`/landlord/listings/${listingId}`, formData, {
  //     headers: { 'Content-Type': 'multipart/form-data' }
  //   });
  // },
    updateListing: (listingId, formData) => {
    return api.put(`/landlord/listings/${listingId}`, formData, {
      headers: { 'Content-Type': 'multipart/form-data' }
    });
  },
};

export default listingService;
