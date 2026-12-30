import React, { useState, useEffect } from "react";
import api from "../../api/services/api";
import { getSocket } from "../../api/services/socket";
import { Bell, Search, Star, MessageCircle, Heart, Settings } from "../../constants/icons";
import Pagination from "../../components/common/Pagination.jsx";

const Notifications = () => {
  const [notifications, setNotifications] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const limit = 20;

  const fetchNotifications = async (currentPage) => {
    setLoading(true);
    try {
      const response = await api.get(`/admin/notifications?page=${currentPage}&limit=${limit}`);
      if (response.success) {
        setNotifications(response.data.items || response.data);
        setTotalPages(response.data.totalPages || 1);
      }
    } catch (error) {
      console.error("Failed to fetch notifications", error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchNotifications(page);
  }, [page]);

  useEffect(() => {
    const socket = getSocket();
    if (!socket) return;

    const handleNewNotif = () => {
      fetchNotifications(page);
    };

    const handleNotificationsCleared = () => {
      setNotifications([]);
      setTotalPages(1);
    };

    const handleNotificationsReadAll = () => {
      setNotifications(prev => prev.map(n => ({ ...n, isRead: true })));
    };

    const handleNotificationRead = ({ id }) => {
      setNotifications(prev => prev.map(n => n.id === id || n.id === Number(id) ? { ...n, isRead: true } : n));
    };

    const handleLocalSync = () => {
      fetchNotifications(page);
    };

    window.addEventListener('admin_notif_sync', handleLocalSync);
    socket.on('new_notification', handleNewNotif);
    socket.on('admin_notification_update', handleNewNotif);
    socket.on('notifications_cleared', handleNotificationsCleared);
    socket.on('notifications_read_all', handleNotificationsReadAll);
    socket.on('notification_read', handleNotificationRead);

    return () => {
      window.removeEventListener('admin_notif_sync', handleLocalSync);
      socket.off('new_notification', handleNewNotif);
      socket.off('admin_notification_update', handleNewNotif);
      socket.off('notifications_cleared', handleNotificationsCleared);
      socket.off('notifications_read_all', handleNotificationsReadAll);
      socket.off('notification_read', handleNotificationRead);
    };
  }, [page]);

  const handleMarkAsRead = async (id) => {
    try {
      await api.put(`/admin/notifications/${id}/read`);
      setNotifications(prev => prev.map(n => n.id === id || n.id === Number(id) ? { ...n, isRead: true } : n));
      window.dispatchEvent(new CustomEvent('admin_notif_sync'));
    } catch (error) {
      console.error("Failed to mark as read", error);
    }
  };

  const handleMarkAllAsRead = async () => {
    try {
      await api.put('/admin/notifications/read-all');
      setNotifications(prev => prev.map(n => ({ ...n, isRead: true })));
      window.dispatchEvent(new CustomEvent('admin_notif_sync'));
    } catch (error) {
      console.error("Failed to mark all as read", error);
    }
  };

  const handleClearAll = async () => {
    try {
      await api.delete('/admin/notifications/clear');
      setNotifications([]);
      setTotalPages(1);
      setPage(1);
      window.dispatchEvent(new CustomEvent('admin_notif_sync'));
    } catch (error) {
      console.error("Failed to clear notifications", error);
    }
  };

  const getNotificationIcon = (type) => {
    switch (type) {
      case 'booking': return <Star size={18} className="text-yellow-500" />;
      case 'enquiry': return <MessageCircle size={18} className="text-blue-500" />;
      case 'payment': return <Heart size={18} className="text-red-500" />;
      case 'system': return <Settings size={18} className="text-gray-500" />;
      default: return <Bell size={18} className="text-purple-500" />;
    }
  };

  // Local implementation of timeAgo for simplicity
  const timeAgoStr = (dateString) => {
    const date = new Date(dateString);
    const now = new Date();
    const seconds = Math.floor((now - date) / 1000);

    if (seconds < 60) return `${seconds} sec ago`;
    const minutes = Math.floor(seconds / 60);
    if (minutes < 60) return `${minutes} min${minutes > 1 ? 's' : ''} ago`;
    const hours = Math.floor(minutes / 60);
    if (hours < 24) return `${hours} hr${hours > 1 ? 's' : ''} ago`;
    const days = Math.floor(hours / 24);
    return `${days} day${days > 1 ? 's' : ''} ago`;
  };

  return (
    <div className="w-full space-y-6 -m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans text-xs font-bold text-slate-500 bg-gray-50 relative">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <div>
          <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight leading-tight">Notifications</h1>
          <p className="text-sm text-[#64748B] font-normal mt-1 leading-normal">
            View and manage your recent system alerts and updates.
          </p>
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={handleMarkAllAsRead}
            className="px-4 py-2 bg-white border border-gray-200 text-gray-700 hover:bg-gray-50 text-xs font-bold rounded-md shadow-xs transition-all cursor-pointer"
          >
            Mark All as Read
          </button>
          <button
            onClick={handleClearAll}
            className="px-4 py-2 bg-red-50 text-red-600 hover:bg-red-100 border border-red-100 text-xs font-bold rounded-md shadow-xs transition-all cursor-pointer"
          >
            Clear All
          </button>
        </div>
      </div>

      <div className="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
        {loading && notifications.length === 0 ? (
          <div className="p-8 text-center text-gray-500">Loading notifications...</div>
        ) : notifications.length === 0 ? (
          <div className="p-8 text-center text-gray-500 flex flex-col items-center gap-3">
            <Bell size={48} className="text-gray-300" />
            <p className="text-sm font-medium">No notifications found.</p>
          </div>
        ) : (
          <div className="divide-y divide-gray-100">
            {notifications.map((n) => (
              <div
                key={n.id}
                onClick={() => !n.isRead && handleMarkAsRead(n.id)}
                className={`p-4 hover:bg-gray-50 cursor-pointer flex items-start gap-4 transition-colors ${!n.isRead ? 'bg-blue-50/30' : ''}`}
              >
                <div className="w-10 h-10 bg-gray-100 flex items-center justify-center rounded-full shrink-0">
                  {getNotificationIcon(n.type)}
                </div>
                <div className="flex-1 min-w-0 pt-1">
                  <div className="flex justify-between items-start gap-2 mb-1">
                    <h4 className={`text-sm ${!n.isRead ? 'font-bold text-gray-900' : 'font-medium text-gray-700'}`}>
                      {n.title}
                    </h4>
                    <span className="text-xs text-gray-400 whitespace-nowrap">
                      {timeAgoStr(n.createdAt)}
                    </span>
                  </div>
                  <p className="text-sm text-gray-600 line-clamp-2">{n.message}</p>
                </div>
                {!n.isRead && (
                  <div className="w-2 h-2 bg-blue-600 rounded-full mt-3 shrink-0" />
                )}
              </div>
            ))}
          </div>
        )}

        {/* Pagination */}
        <div className="border-t border-gray-100">
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={setPage}
            disabled={loading}
          />
        </div>
      </div>
    </div>
  );
};

export default Notifications;
