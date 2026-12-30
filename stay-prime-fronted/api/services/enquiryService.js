import api from './api';

const enquiryService = {
  openSaleConversation: (listingId) => api.post('/enquiries/sale', { listingId }),
  getAttachment: (enquiryId, messageId) => api.get(`/enquiries/${enquiryId}/messages/${messageId}/attachment`, { responseType: 'blob' }),
  // GET /enquiries/conversations - all conversations for current user
  getConversations: (params = {}) => {
    return api.get('/enquiries/conversations', { params });
  },

  // GET /enquiries - list enquiries with filters
  getEnquiries: (params = {}) => {
    return api.get('/enquiries', { params });
  },

  // GET /enquiries/:enquiryId/messages - paginated messages for an enquiry
  getMessages: (enquiryId, params = {}) => {
    return api.get(`/enquiries/${enquiryId}/messages`, { params });
  },

  // POST /enquiries/:enquiryId/messages - send a message
  sendMessage: (enquiryId, formData) => {
    return api.post(`/enquiries/${enquiryId}/messages`, formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
  },

  // PATCH /enquiries/:enquiryId/status - change enquiry status
  // changeStatus: (enquiryId, status) => {
  //   return api.patch(`/enquiries/${enquiryId}/status`, { status });
  // },
changeStatus: (enquiryId, status) => {
    return api.put(`/enquiries/${enquiryId}/status`, { status });
  },
  // POST /enquiries - create a new enquiry
  createEnquiry: (formData) => {
    return api.post('/enquiries', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
  },
};

export default enquiryService;
