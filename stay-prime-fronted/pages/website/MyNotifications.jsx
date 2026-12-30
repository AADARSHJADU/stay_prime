import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import Cookies from 'js-cookie';
import { 
  Bell, ChevronRight, CheckCheck, Trash2, Clock, CheckCircle2, Info, AlertCircle, Home, Loader2, ArrowLeft, RefreshCw
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import notificationService from '../../api/services/notificationService';
import { getSocket } from '../../api/services/socket';
import useAuth from '../../hooks/useAuth';
import toast from 'react-hot-toast';

const typeIcons = {
  booking: CheckCircle2,
  enquiry: Info,
  subscription: Clock,
  system: AlertCircle,
  default: Bell
};

const typeColors = {
  booking: 'bg-emerald-50 text-emerald-600 border-emerald-100',
  enquiry: 'bg-blue-50 text-blue-600 border-blue-100',
  subscription: 'bg-purple-50 text-purple-600 border-purple-100',
  system: 'bg-amber-50 text-amber-600 border-amber-100',
  default: 'bg-gray-50 text-gray-600 border-gray-100'
};

const formatTime = (dateStr) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  const now = new Date();
  const diffInSecs = Math.floor((now - date) / 1000);
  
  if (diffInSecs < 60) return 'Just now';
  if (diffInSecs < 3600) return `${Math.floor(diffInSecs / 60)}m ago`;
  if (diffInSecs < 86400) return `${Math.floor(diffInSecs / 3600)}h ago`;
  if (diffInSecs < 604800) return `${Math.floor(diffInSecs / 86400)}d ago`;
  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
};

const MyNotifications = () => {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { user, isAuthenticated } = useAuth();
  const hasToken = !!(Cookies.get('token') || localStorage.getItem('token'));
  
  const [activeTab, setActiveTab] = useState('all'); // 'all' | 'unread' | 'read'
  const [currentPage, setCurrentPage] = useState(1);
  const limit = 15;

  // Real-time socket event listener
  React.useEffect(() => {
    if (!isAuthenticated || !user?.id || !hasToken) return;
    const socket = getSocket();
    if (!socket) return;

    const handleNewNotif = () => {
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    };

    socket.on('new_notification', handleNewNotif);
    return () => {
      socket.off('new_notification', handleNewNotif);
    };
  }, [isAuthenticated, user?.id, hasToken, queryClient]);

  // Query to fetch Notifications
  const {
    data: notifRes,
    isLoading,
    isError,
    refetch,
    isFetching
  } = useQuery({
    queryKey: ['myNotificationsList', user?.id, currentPage],
    queryFn: async () => {
      const res = await notificationService.getNotifications({ page: currentPage, limit });
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && hasToken,
    staleTime: 60 * 1000,
  });

  // Query for unread count
  const { data: unreadData } = useQuery({
    queryKey: ['unreadNotifCount', user?.id],
    queryFn: async () => {
      const res = await notificationService.getUnreadCount();
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && hasToken,
    staleTime: 30 * 1000,
  });

  const unreadCount = unreadData?.count || 0;

  // Mark single as read
  const markReadMutation = useMutation({
    mutationFn: (id) => notificationService.markAsRead(id),
    onSuccess: () => {
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    }
  });

  // Mark all as read
  const markAllReadMutation = useMutation({
    mutationFn: () => notificationService.markAllAsRead(),
    onSuccess: () => {
      toast.success('All notifications marked as read');
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    }
  });

  // Delete single
  const deleteMutation = useMutation({
    mutationFn: (id) => notificationService.deleteNotification(id),
    onSuccess: () => {
      toast.success('Notification deleted');
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    }
  });

  // Clear all
  const clearAllMutation = useMutation({
    mutationFn: () => notificationService.deleteAllNotifications(),
    onSuccess: () => {
      toast.success('All notifications cleared');
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    }
  });

  const itemsList = notifRes?.items || notifRes?.rows || (Array.isArray(notifRes) ? notifRes : []);
  const pagination = notifRes?.pagination || { totalPages: 1, totalItems: itemsList.length };

  const filteredItems = itemsList.filter(item => {
    if (activeTab === 'unread') return !item.isRead;
    if (activeTab === 'read') return item.isRead;
    return true;
  });

  if (!isAuthenticated) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-12 sm:py-20 px-4 bg-gray-50/50 font-['Inter',sans-serif]">
        <div className="bg-white p-6 sm:p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md w-full">
          <div className="w-16 h-16 bg-blue-50 text-primary rounded-2xl flex items-center justify-center mx-auto mb-4">
            <Bell className="w-8 h-8" />
          </div>
          <h2 className="text-xl sm:text-2xl font-bold text-gray-900 mb-2">Please Login</h2>
          <p className="text-gray-500 text-xs sm:text-sm mb-6 leading-relaxed">
            You need to be logged in to view and manage your account notifications.
          </p>
          <button
            onClick={() => navigate(ROUTES.Login)}
            className="w-full sm:w-auto bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 active:scale-98 transition-all shadow-md cursor-pointer"
          >
            Go to Login
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-16 sm:pb-24 [&_.font-extrabold]:font-semibold [&_.font-bold]:font-semibold">
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 space-y-4 sm:space-y-6 pt-4 sm:pt-6">
        
        {/* Breadcrumbs */}
        <div className="flex items-center text-xs font-semibold text-gray-600 overflow-x-auto whitespace-nowrap pb-1 no-scrollbar">
          <Link to={ROUTES.Entry} className="hover:text-primary transition-colors flex items-center gap-1">
            <Home size={13} className="shrink-0" />
            <span>Home</span>
          </Link>
          <ChevronRight size={14} className="text-gray-400 mx-1 shrink-0" />
          <span>Profile</span>
          <ChevronRight size={14} className="text-gray-400 mx-1 shrink-0" />
          <span className="text-primary font-bold">Notifications</span>
        </div>

        {/* Header & Actions */}
        <div className="bg-white rounded-2xl border border-gray-200/80 shadow-xs p-4 sm:p-6 space-y-4 sm:space-y-0 sm:flex sm:flex-wrap sm:items-center sm:justify-between sm:gap-4">
          <div className="space-y-1 min-w-0 flex-1">
            <div className="flex items-center gap-2.5 flex-wrap">
              <h1 className="text-xl sm:text-2xl font-extrabold text-gray-900 tracking-tight">
                Notifications
              </h1>
              {unreadCount > 0 && (
                <span className="bg-blue-50 text-primary border border-blue-100 text-[11px] font-extrabold px-2.5 py-0.5 rounded-full shrink-0">
                  {unreadCount} New
                </span>
              )}
            </div>
            <p className="text-xs sm:text-sm text-gray-500 font-medium leading-relaxed max-w-2xl">
              Stay updated with your property bookings, enquiries, and subscription updates.
            </p>
          </div>

          <div className="flex items-center gap-2 pt-3 sm:pt-0 border-t sm:border-t-0 border-gray-100/80 shrink-0">
            <button
              onClick={() => refetch()}
              disabled={isFetching}
              className="p-2.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl transition-colors shrink-0 cursor-pointer disabled:opacity-50"
              title="Refresh notifications"
            >
              <RefreshCw size={16} className={isFetching ? 'animate-spin' : ''} />
            </button>
            <button
              onClick={() => markAllReadMutation.mutate()}
              disabled={markAllReadMutation.isPending || unreadCount === 0}
              className="p-2.5 sm:px-3.5 sm:py-2.5 bg-blue-50 text-blue-600 hover:bg-blue-100 font-bold text-xs rounded-xl border border-blue-200 transition-colors flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-50 whitespace-nowrap"
              title="Mark all read"
            >
              <CheckCheck size={16} className="shrink-0" />
              <span className="hidden sm:inline">Mark all read</span>
            </button>
            <button
              onClick={() => clearAllMutation.mutate()}
              disabled={clearAllMutation.isPending || itemsList.length === 0}
              className="p-2.5 sm:px-3.5 sm:py-2.5 bg-rose-50 text-rose-600 hover:bg-rose-100 font-bold text-xs rounded-xl border border-rose-200 transition-colors flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-50 whitespace-nowrap"
              title="Clear all"
            >
              <Trash2 size={16} className="shrink-0" />
              <span className="hidden sm:inline">Clear all</span>
            </button>
          </div>
        </div>

        {/* Filter Tabs */}
        <div className="flex items-center gap-1.5 sm:gap-2 overflow-x-auto pb-1 no-scrollbar">
          {[
            { id: 'all', shortLabel: 'All', label: 'All Notifications' },
            { id: 'unread', shortLabel: `Unread (${unreadCount})`, label: `Unread (${unreadCount})` },
            { id: 'read', shortLabel: 'Read', label: 'Read' }
          ].map(tab => (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              className={`flex-1 sm:flex-initial px-3 sm:px-4 py-2 text-xs font-bold rounded-xl transition-all cursor-pointer whitespace-nowrap text-center shrink-0 ${
                activeTab === tab.id
                  ? 'bg-primary text-white shadow-xs'
                  : 'bg-white text-gray-600 border border-gray-200 hover:bg-gray-50'
              }`}
            >
              <span className="sm:hidden">{tab.shortLabel}</span>
              <span className="hidden sm:inline">{tab.label}</span>
            </button>
          ))}
        </div>

        {/* List Content */}
        {isLoading ? (
          <div className="space-y-3">
            {[1, 2, 3, 4].map(i => (
              <div key={i} className="bg-white rounded-2xl border border-gray-100 p-4 sm:p-5 flex gap-3.5 sm:gap-4 animate-pulse">
                <div className="w-10 h-10 sm:w-11 sm:h-11 bg-gray-200 rounded-xl shrink-0"></div>
                <div className="flex-1 space-y-2 py-1 min-w-0">
                  <div className="h-4 bg-gray-200 rounded w-1/3"></div>
                  <div className="h-3 bg-gray-200 rounded w-3/4"></div>
                </div>
              </div>
            ))}
          </div>
        ) : isError ? (
          <div className="bg-rose-50/70 border border-rose-200 rounded-2xl p-6 sm:p-8 text-center space-y-3">
            <AlertCircle className="w-10 h-10 text-rose-500 mx-auto" />
            <h3 className="font-extrabold text-rose-900 text-sm sm:text-base">Failed to load notifications</h3>
            <button 
              onClick={() => refetch()}
              className="bg-rose-600 text-white font-bold text-xs px-4 py-2.5 rounded-xl shadow-xs hover:bg-rose-700 transition-colors inline-flex items-center gap-1.5 cursor-pointer"
            >
              <RefreshCw size={14} /> Retry
            </button>
          </div>
        ) : filteredItems.length === 0 ? (
          <div className="bg-white rounded-2xl border border-gray-200 p-8 sm:p-12 text-center shadow-xs space-y-3">
            <div className="w-16 h-16 bg-gray-50 text-gray-400 rounded-2xl flex items-center justify-center mx-auto mb-2">
              <Bell className="w-8 h-8" />
            </div>
            <h3 className="font-extrabold text-gray-900 text-base sm:text-lg">No Notifications</h3>
            <p className="text-gray-500 text-xs sm:text-sm font-medium max-w-sm mx-auto leading-relaxed">
              You are all caught up! There are no notifications to display right now.
            </p>
          </div>
        ) : (
          <div className="space-y-3">
            {filteredItems.map(item => {
              const IconComponent = typeIcons[item.type] || typeIcons.default;
              const colorClass = typeColors[item.type] || typeColors.default;

              return (
                <div
                  key={item.id}
                  onClick={() => {
                    if (!item.isRead) markReadMutation.mutate(item.id);
                  }}
                  className={`bg-white rounded-2xl border transition-all p-3.5 sm:p-5 flex items-start gap-3 sm:gap-4 shadow-xs hover:shadow-md cursor-pointer ${
                    !item.isRead ? 'border-blue-200 bg-blue-50/20' : 'border-gray-100'
                  }`}
                >
                  <div className={`w-10 h-10 sm:w-11 sm:h-11 rounded-xl border flex items-center justify-center shrink-0 ${colorClass}`}>
                    <IconComponent className="w-4 h-4 sm:w-5 sm:h-5" />
                  </div>

                  <div className="flex-1 min-w-0">
                    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-1 mb-1">
                      <h4 className="font-semibold text-gray-900 text-sm leading-relaxed break-words min-w-0">
                        {item.title || 'Notification'}
                      </h4>
                      <span className="text-[10px] sm:text-[11px] font-semibold text-gray-400 shrink-0">
                        {formatTime(item.createdAt)}
                      </span>
                    </div>

                    <p className="text-sm text-gray-600 leading-relaxed break-words">
                      {item.message}
                    </p>

                    <div className="mt-2.5 flex items-center justify-between pt-2 border-t border-gray-100/80">
                      <span className="text-[10px] font-extrabold uppercase tracking-wider text-gray-400">
                        {item.type || 'General'}
                      </span>

                      <div className="flex items-center gap-3">
                        {!item.isRead && (
                          <span className="w-2 h-2 rounded-full bg-blue-600 shrink-0" title="Unread" />
                        )}
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            deleteMutation.mutate(item.id);
                          }}
                          className="text-gray-400 hover:text-rose-600 transition-colors p-1.5 rounded-lg hover:bg-rose-50 cursor-pointer"
                          title="Delete notification"
                        >
                          <Trash2 size={14} />
                        </button>
                      </div>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        )}

      </div>
    </div>
  );
};

export default MyNotifications;
