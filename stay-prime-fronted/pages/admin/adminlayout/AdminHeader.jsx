import React, { useState, useEffect, useRef } from "react";
import { useNavigate } from "react-router-dom";
import { useQueryClient } from "@tanstack/react-query";
import {
  Bell,
  User,
  Menu,
  LogOut,
  Settings,
  Mail,
  MessageCircle,
  Heart,
  Star,
  XCircle,
  Search,
} from "../../../constants/icons";
import useAuth from "../../../hooks/useAuth";
import { ROUTES } from "../../../routes/routeConstants";
import api from "../../../api/services/api";
import { getSocket, disconnectSocket } from "../../../api/services/socket";
import getImageUrl from "../../../utils/imageUtils";

const timeAgo = (dateString) => {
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

const AdminHeader = ({ onMenuClick }) => {
  const [showProfile, setShowProfile] = useState(false);
  const [showNotifications, setShowNotifications] = useState(false);
  const [notifications, setNotifications] = useState([]);

  // Search state
  const [searchQuery, setSearchQuery] = useState("");
  const [showSearch, setShowSearch] = useState(false);
  const searchRef = useRef();

  const searchableItems = [
    { label: 'Dashboard', path: ROUTES.AdminDashboard, icon: 'LayoutDashboard' },
    { label: 'User Management', path: ROUTES.AdminUsers, icon: 'Users' },
    { label: 'Landlord Verification', path: ROUTES.AdminVerification, icon: 'UserCheck' },
    { label: 'Property Attributes', path: ROUTES.AdminPropertyAttributes, icon: 'List' },
    { label: 'Property Listings', path: ROUTES.AdminProperties, icon: 'Home' },
    { label: 'Bookings', path: ROUTES.AdminBookings, icon: 'Calendar' },
    { label: 'Subscriptions & Payments', path: ROUTES.AdminPayments, icon: 'CreditCard' },
    { label: 'Activity Logs', path: ROUTES.AdminActivity, icon: 'Activity' },
    { label: 'App Content', path: ROUTES.AdminAppContent, icon: 'FileText' },
    { label: 'Settings / Profile', path: ROUTES.AdminSettings, icon: 'Settings' },
    { label: 'Notifications', path: ROUTES.AdminNotifications, icon: 'Bell' },
    { label: 'Contact Messages', path: ROUTES.AdminContactMessages, icon: 'Mail' },
  ];

  const filteredSearchItems = searchableItems.filter(item =>
    item.label.toLowerCase().includes(searchQuery.toLowerCase())
  );

  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notificationRef = useRef();
  const profileRef = useRef();

  const fetchNotifications = async () => {
    try {
      const response = await api.get('/admin/notifications');
      if (response.success) {
        setNotifications(response.data.items || response.data);
      }
    } catch (error) {
      console.error("Failed to fetch notifications", error);
    }
  };

  useEffect(() => {
    fetchNotifications();

    // Initialize WebSockets
    const socket = getSocket();

    // Listen for new notifications (with state deduplication by ID)
    const handleNewNotification = (notification) => {
      if (!notification) return;
      setNotifications(prev => {
        if (notification.id && prev.some(n => n.id === notification.id)) {
          return prev;
        }
        return [notification, ...prev];
      });
      import('react-hot-toast').then(({ default: toast }) => {
        toast(notification.title, { icon: '🔔' });
      });
    };

    const handleUnreadCountUpdate = ({ count }) => {
      // unread count calculation
    };

    const handleNotificationsCleared = () => {
      setNotifications([]);
    };

    const handleNotificationsReadAll = () => {
      setNotifications(prev => prev.map(n => ({ ...n, isRead: true })));
    };

    const handleNotificationRead = ({ id }) => {
      setNotifications(prev => prev.map(n => n.id === id || n.id === Number(id) ? { ...n, isRead: true } : n));
    };

    const handleNewContactMessage = (msg) => {
      import('react-hot-toast').then(({ default: toast }) => {
        toast.success(`New Contact Inquiry from ${msg.name}!`, { icon: '✉️' });
      });
      fetchNotifications();
    };

    const handleLocalSync = () => {
      fetchNotifications();
    };

    // Fallback polling just in case WS misses something
    const interval = setInterval(fetchNotifications, 120000); // 2 minutes

    window.addEventListener('admin_notif_sync', handleLocalSync);
    socket.on('new_notification', handleNewNotification);
    socket.on('new_contact_message', handleNewContactMessage);
    socket.on('unread_count_update', handleUnreadCountUpdate);
    socket.on('notifications_cleared', handleNotificationsCleared);
    socket.on('notifications_read_all', handleNotificationsReadAll);
    socket.on('notification_read', handleNotificationRead);

    return () => {
      clearInterval(interval);
      window.removeEventListener('admin_notif_sync', handleLocalSync);
      socket.off('new_notification', handleNewNotification);
      socket.off('new_contact_message', handleNewContactMessage);
      socket.off('unread_count_update', handleUnreadCountUpdate);
      socket.off('notifications_cleared', handleNotificationsCleared);
      socket.off('notifications_read_all', handleNotificationsReadAll);
      socket.off('notification_read', handleNotificationRead);
    };
  }, []);

  useEffect(() => {
    const handleClickOutside = (e) => {
      if (profileRef.current && !profileRef.current.contains(e.target)) {
        setShowProfile(false);
      }
    };

    if (showProfile) {
      document.addEventListener("click", handleClickOutside);
    }

    return () => {
      document.removeEventListener("click", handleClickOutside);
    };
  }, [showProfile]);

  useEffect(() => {
    const handleClickOutside = (e) => {
      if (
        notificationRef.current &&
        !notificationRef.current.contains(e.target)
      ) {
        setShowNotifications(false);
      }
    };

    if (showNotifications) {
      document.addEventListener("click", handleClickOutside);
    }

    return () => {
      document.removeEventListener("click", handleClickOutside);
    };
  }, [showNotifications]);

  useEffect(() => {
    const handleClickOutside = (e) => {
      if (searchRef.current && !searchRef.current.contains(e.target)) {
        setShowSearch(false);
      }
    };
    if (showSearch) {
      document.addEventListener("click", handleClickOutside);
    }
    return () => document.removeEventListener("click", handleClickOutside);
  }, [showSearch]);

  const handleMarkAsRead = async (id, e) => {
    if (e) e.stopPropagation();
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
      setShowNotifications(false);
      window.dispatchEvent(new CustomEvent('admin_notif_sync'));
    } catch (error) {
      console.error("Failed to clear notifications", error);
    }
  };

  const unreadCount = notifications.filter((n) => !n.isRead).length;

  const handleLogout = async () => {
    disconnectSocket();
    await logout();
    queryClient.clear();
    navigate(ROUTES.AdminLogin);
  };

  const getNotificationIcon = (type) => {
    switch (type) {
      case 'booking': return <Star size={18} className="text-yellow-500" />;
      case 'enquiry': return <MessageCircle size={18} className="text-blue-500" />;
      case 'payment': return <Heart size={18} className="text-red-500" />; // using heart as proxy for payment/success
      case 'system': return <Settings size={18} className="text-gray-500" />;
      default: return <Bell size={18} className="text-purple-500" />;
    }
  };

  return (
    <div className="w-full bg-white border-b border-gray-100 relative z-[9]">
      <div className="h-16 shadow-sm flex items-center justify-between px-4 lg:px-6 relative">
        {/* LEFT */}
        <div className="flex items-center gap-3 text-black">
          <Menu className="cursor-pointer text-slate-700 shrink-0" onClick={onMenuClick} />
        </div>

        {/* RIGHT */}
        <div className="flex items-center gap-4 relative">
          {/* SEARCH BAR */}
          <div className="hidden md:flex relative" ref={searchRef}>
            <div className="flex items-center gap-2 bg-slate-50 border border-slate-200/80 px-3.5 py-1.5 rounded-md w-[300px] focus-within:bg-white focus-within:border-slate-300 focus-within:ring-2 focus-within:ring-slate-100 transition-all duration-200 group">
              <Search size={14} className="text-slate-400 group-focus-within:text-slate-500 transition-colors shrink-0" />
              <input
                type="text"
                placeholder="Search dashboard..."
                className="w-full bg-transparent border-none outline-none text-sm font-normal text-slate-700 placeholder-slate-400 focus:placeholder-slate-500"
                value={searchQuery}
                onChange={(e) => {
                  setSearchQuery(e.target.value);
                  setShowSearch(true);
                }}
                onFocus={() => setShowSearch(true)}
              />
            </div>
            {/* Search Dropdown */}
            {showSearch && searchQuery && (
              <div className="absolute top-full left-0 mt-2 w-full bg-white shadow-lg rounded-lg z-[99999] border border-gray-100 max-h-80 overflow-y-auto">
                {filteredSearchItems.length > 0 ? (
                  <div className="py-2">
                    {filteredSearchItems.map((item, idx) => (
                      <div
                        key={idx}
                        className="px-4 py-2 hover:bg-gray-50 cursor-pointer flex items-center gap-3"
                        onClick={() => {
                          navigate(item.path);
                          setShowSearch(false);
                          setSearchQuery("");
                        }}
                      >
                        <Search size={14} className="text-gray-400 shrink-0" />
                        <span className="text-sm font-medium text-gray-700">{item.label}</span>
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="p-4 text-center text-sm text-gray-500">
                    No matching pages found.
                  </div>
                )}
              </div>
            )}
          </div>
          {/* 🔔 NOTIFICATIONS */}
          <div className="relative" ref={notificationRef}>
            <div
              className="relative cursor-pointer p-1.5 hover:bg-slate-100 rounded-full transition-colors flex items-center justify-center"
              onClick={(e) => {
                e.stopPropagation();
                setShowNotifications(!showNotifications);
                setShowProfile(false);
              }}
            >
              <Bell className="text-slate-700" size={20} />

              {unreadCount > 0 && (
                <span className="absolute -top-1.5 -right-1.5 min-w-[20px] h-5 px-1 bg-red-500 text-white text-[10px] font-semibold rounded-full flex items-center justify-center border-2 border-white shadow-sm leading-none tabular-nums">
                  {unreadCount > 9 ? '9+' : unreadCount}
                </span>
              )}
            </div>

            {/* DROPDOWN */}
            {showNotifications && (
              <div className="absolute right-0 mt-2 w-[280px] sm:w-96 max-h-[60vh] bg-white shadow-lg rounded-lg z-[99999] flex flex-col border font-['Inter',sans-serif] text-slate-800">
                {/* Header */}
                <div className="flex items-center justify-between px-4 py-3 border-b bg-gray-50">
                  <h3 className="text-sm font-semibold">Notifications</h3>
                  <div className="flex items-center gap-2">
                    <button onClick={handleMarkAllAsRead} className="text-xs text-primary hover:underline">Read All</button>
                    <button onClick={handleClearAll} className="text-xs text-gray-500 hover:underline">Clear</button>
                    <button
                      onClick={() => setShowNotifications(false)}
                      className="sm:hidden"
                    >
                      <XCircle size={16} />
                    </button>
                  </div>
                </div>

                {/* List */}
                <div className="overflow-y-auto max-h-[50vh]">
                  {notifications.length === 0 ? (
                    <div className="p-4 text-center text-sm text-gray-500">No notifications</div>
                  ) : notifications.map((n) => (
                    <div
                      key={n.id}
                      onClick={(e) => {
                        if (!n.isRead) handleMarkAsRead(n.id, e);
                      }}
                      className={`flex gap-3 px-4 py-3 cursor-pointer hover:bg-gray-50 ${!n.isRead ? "bg-blue-50/50" : ""
                        }`}
                    >
                      <div className="w-8 h-8 bg-gray-100 flex items-center justify-center rounded-full shrink-0">
                        {getNotificationIcon(n.type)}
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="flex justify-between items-start gap-2">
                          <h4 className="text-sm font-semibold leading-5 text-slate-800 break-words">
                            {n.title}
                          </h4>
                          {!n.isRead && (
                            <span className="w-2 h-2 bg-blue-500 rounded-full mt-1.5 shrink-0"></span>
                          )}
                        </div>
                        <p className="text-[13px] leading-5 text-slate-600 line-clamp-2 mt-1 break-words">
                          {n.message}
                        </p>
                        <p className="text-xs text-slate-400 mt-1 font-normal">{timeAgo(n.createdAt)}</p>
                      </div>
                    </div>
                  ))}
                </div>

                {/* Footer */}
                {notifications.length > 0 && (
                  <div className="border-t px-4 py-2 bg-gray-50 text-center">
                    <button
                      onClick={() => {
                        setShowNotifications(false);
                        navigate(ROUTES.AdminNotifications);
                      }}
                      className="text-xs text-primary font-medium hover:underline"
                    >
                      View all
                    </button>
                  </div>
                )}
              </div>
            )}
          </div>

          {/* 👤 PROFILE */}
          <div className="relative" ref={profileRef}>
            <div
              className="w-10 h-10 bg-gray-100 transition-colors rounded-full flex items-center justify-center cursor-pointer overflow-hidden border border-slate-200"
              onClick={(e) => {
                e.stopPropagation();
                setShowProfile((prev) => !prev);
                setShowNotifications(false);
              }}
            >
              {user?.profilePicUrl || user?.avatar ? (
                <img
                  src={getImageUrl(user?.profilePicUrl || user?.avatar, `https://ui-avatars.com/api/?name=${encodeURIComponent(user?.name || 'Admin')}&background=random`)}
                  alt={user?.name || "Admin"}
                  onError={(e) => {
                    e.target.onerror = null;
                    e.target.src = `https://ui-avatars.com/api/?name=${encodeURIComponent(user?.name || 'Admin')}&background=random`;
                  }}
                  className="w-full h-full object-cover"
                />
              ) : (
                <User size={18} className="text-slate-700" />
              )}
            </div>

            {showProfile && (
              <div className="absolute right-0 mt-2 w-52 bg-white shadow-lg rounded-lg py-2 z-[99999] font-['Inter',sans-serif] text-sm text-slate-700">
                <div className="px-4 py-2 border-b">
                  <p className="text-sm font-semibold text-slate-900 truncate">{user?.name || "Admin"}</p>
                  <p className="text-xs text-slate-500 mt-0.5 break-all">{user?.email || "No email"}</p>
                </div>

                <div
                  className="px-4 py-2.5 hover:bg-gray-100 cursor-pointer flex items-center gap-2.5 text-sm font-medium"
                  onClick={() => {
                    navigate(ROUTES.AdminSettings);
                    setShowProfile(false);
                  }}
                >
                  <Settings size={16} /> Profile Settings
                </div>

                <div className="border-t mt-1">
                  <div
                    className="px-4 py-2.5 hover:bg-gray-100 cursor-pointer flex items-center gap-2.5 text-sm font-medium text-red-500"
                    onClick={handleLogout}
                  >
                    <LogOut size={16} /> Logout
                  </div>
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default AdminHeader;
