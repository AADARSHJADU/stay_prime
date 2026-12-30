import api from './api';

const notificationService = {
  getNotifications: (params = {}) => {
    return api.get('/common/notifications', { params });
  },

  getUnreadCount: () => {
    return api.get('/common/notifications/unread-count');
  },

  // markAllAsRead: () => {
  //   return api.patch('/common/notifications/read-all');
  // },

  // markAsRead: (id) => {
  //   return api.patch(`/common/notifications/${id}/read`);
  // },

    markAllAsRead: () => {
    return api.put('/common/notifications/read-all');
  },

  markAsRead: (id) => {
    return api.put(`/common/notifications/${id}/read`);
  },


  deleteNotification: (id) => {
    return api.delete(`/common/notifications/${id}`);
  },

  deleteAllNotifications: () => {
    return api.delete('/common/notifications/all');
  },
};

export default notificationService;
