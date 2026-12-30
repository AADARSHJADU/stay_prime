import api from './api';

const activityLogService = {
  getAll: (page = 1, limit = 10, search = '', status = 'All', role = 'All Roles', location = 'All Locations', sort = 'Newest First', dateFilter = 'All Time', startDate = '', endDate = '') => {
    let url = `/admin/activity-logs?page=${page}&limit=${limit}`;
    if (search) url += `&search=${encodeURIComponent(search)}`;
    if (status && status !== 'All') url += `&status=${encodeURIComponent(status)}`;
    if (role && role !== 'All Roles') url += `&role=${encodeURIComponent(role)}`;
    if (location && location !== 'All Locations') url += `&location=${encodeURIComponent(location)}`;
    if (sort) url += `&sort=${encodeURIComponent(sort)}`;
    if (dateFilter && dateFilter !== 'All Time') url += `&dateFilter=${encodeURIComponent(dateFilter)}`;
    if (startDate) url += `&startDate=${encodeURIComponent(startDate)}`;
    if (endDate) url += `&endDate=${encodeURIComponent(endDate)}`;
    return api.get(url);
  },
  deleteLog: (id) => {
    return api.delete(`/admin/activity-logs/${id}`);
  },
  clearAllLogs: () => {
    return api.delete(`/admin/activity-logs/clear-all`);
  }
};

export default activityLogService;
