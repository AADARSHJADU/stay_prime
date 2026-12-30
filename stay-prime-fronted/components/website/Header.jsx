import React, { useState, useRef, useEffect } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import Cookies from 'js-cookie';
import icon from '../../assets/icons/icon.png';
import dummyPic from '../../assets/images/dummy-pic.png';
import useAuth from '../../hooks/useAuth';
import { useDispatch } from 'react-redux';
import { loadUser } from '../../store/auth/authThunk';
import { LogOut, User, ChevronDown, CreditCard, Heart } from '../../constants/icons';
import { 
  MessageSquare, Calendar, Bell, CheckCheck, Trash2, Clock, CheckCircle2, Info, AlertCircle, X, ChevronRight, Home, Compass, HelpCircle, PhoneCall, Sparkles
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import config from '../../config/env';
import notificationService from '../../api/services/notificationService';
import { getSocket } from '../../api/services/socket';
import toast from 'react-hot-toast';

const getProfilePicUrl = (url) => {
  if (!url) return null;
  if (url.startsWith('http')) return url;
  if (url.startsWith('/uploads')) {
    return `${config.uploadsUrl}${url.replace('/uploads', '')}`;
  }
  return `${config.uploadsUrl}/${url}`;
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

const typeIcons = {
  booking: CheckCircle2,
  enquiry: Info,
  subscription: Clock,
  system: AlertCircle,
  default: Bell
};

const typeColors = {
  booking: 'bg-emerald-50 text-emerald-600',
  enquiry: 'bg-blue-50 text-blue-600',
  subscription: 'bg-purple-50 text-purple-600',
  system: 'bg-amber-50 text-amber-600',
  default: 'bg-gray-50 text-gray-600'
};

const Header = () => {
  const location = useLocation();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const dispatch = useDispatch();
  const { user, isAuthenticated, logout } = useAuth();
  const onboardingRestricted = user?.role?.toLowerCase() === 'landlord' && user?.isVerified !== 'approved';

  useEffect(() => {
    if (isAuthenticated && user?.role === 'landlord' && user?.isVerified === 'rejected' && location.pathname !== ROUTES.LandlordOnboarding) {
      navigate(ROUTES.LandlordOnboarding, { replace: true });
    }
  }, [isAuthenticated, user?.role, user?.isVerified, location.pathname, navigate]);

  useEffect(() => {
    if (!isAuthenticated || user?.role !== 'landlord') return;
    const refresh = () => dispatch(loadUser());
    window.addEventListener('focus', refresh);
    const timer = setInterval(refresh, 30000);
    return () => { window.removeEventListener('focus', refresh); clearInterval(timer); };
  }, [dispatch, isAuthenticated, user?.role]);

  const [isMobileDrawerOpen, setIsMobileDrawerOpen] = useState(false);
  const [isDropdownOpen, setIsDropdownOpen] = useState(false);
  const [isNotifOpen, setIsNotifOpen] = useState(false);
  
  const dropdownRef = useRef(null);
  const notifRef = useRef(null);

  // Close dropdowns on outside click
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsDropdownOpen(false);
      }
      if (notifRef.current && !notifRef.current.contains(event.target)) {
        setIsNotifOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, []);

  // Prevent body scroll when mobile side drawer is open
  useEffect(() => {
    if (isMobileDrawerOpen) {
      document.body.style.overflow = 'hidden';
    } else {
      document.body.style.overflow = 'unset';
    }
    return () => {
      document.body.style.overflow = 'unset';
    };
  }, [isMobileDrawerOpen]);

  const hasToken = !!(Cookies.get('token') || localStorage.getItem('token'));

  // Real-time WebSocket Notification Listener
  useEffect(() => {
    if (!isAuthenticated || !user?.id || !hasToken) return;

    const socket = getSocket();
    if (!socket) return;

    const handleNewNotification = (notif) => {
      toast.custom((t) => (
        <div
          className={`${
            t.visible ? 'animate-in fade-in zoom-in-95' : 'animate-out fade-out zoom-out-95'
          } max-w-md w-full bg-white shadow-2xl rounded-2xl border border-gray-100 p-4 flex items-start gap-3 pointer-events-auto z-[999999]`}
        >
          <div className="w-10 h-10 rounded-xl bg-blue-50 text-blue-600 border border-blue-100 flex items-center justify-center shrink-0">
            <Bell size={18} />
          </div>
          <div className="flex-1 min-w-0">
            <p className="text-xs font-bold text-gray-900 leading-tight">
              {notif?.title || 'New Notification'}
            </p>
            <p className="text-[11px] text-gray-600 font-medium leading-snug mt-0.5 line-clamp-2">
              {notif?.message}
            </p>
          </div>
          <button
            onClick={() => toast.dismiss(t.id)}
            className="text-gray-400 hover:text-gray-600 text-xs font-bold p-1 cursor-pointer"
          >
            ✕
          </button>
        </div>
      ), { duration: 4500 });

      queryClient.invalidateQueries(['recentNotificationsHeader']);
      queryClient.invalidateQueries(['myNotificationsList']);
      queryClient.invalidateQueries(['unreadNotifCount']);
    };

    const handleUnreadCountUpdate = ({ count }) => {
      if (count !== undefined) {
        queryClient.setQueryData(['unreadNotifCount', user?.id], { count });
      }
    };

    socket.on('new_notification', handleNewNotification);
    socket.on('unread_count_update', handleUnreadCountUpdate);

    return () => {
      socket.off('new_notification', handleNewNotification);
      socket.off('unread_count_update', handleUnreadCountUpdate);
    };
  }, [isAuthenticated, user?.id, hasToken, queryClient]);

  // Fetch unread count
  const { data: unreadNotifData } = useQuery({
    queryKey: ['unreadNotifCount', user?.id],
    queryFn: async () => {
      const res = await notificationService.getUnreadCount();
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && hasToken,
    staleTime: 30 * 1000,
  });

  const unreadCount = unreadNotifData?.count || 0;

  // Fetch top 10 recent notifications
  const { data: notifData } = useQuery({
    queryKey: ['recentNotificationsHeader', user?.id],
    queryFn: async () => {
      const res = await notificationService.getNotifications({ page: 1, limit: 10 });
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && isNotifOpen && hasToken,
    staleTime: 30 * 1000,
  });

  const recentNotifications = notifData?.items || notifData?.rows || (Array.isArray(notifData) ? notifData : []);

  // Mark all as read mutation
  const markAllReadMutation = useMutation({
    mutationFn: () => notificationService.markAllAsRead(),
    onSuccess: () => {
      toast.success('All notifications marked as read');
      queryClient.invalidateQueries(['recentNotificationsHeader']);
      queryClient.invalidateQueries(['unreadNotifCount']);
      queryClient.invalidateQueries(['myNotificationsList']);
    }
  });

  // Mark single as read mutation
  const markReadMutation = useMutation({
    mutationFn: (id) => notificationService.markAsRead(id),
    onSuccess: () => {
      queryClient.invalidateQueries(['recentNotificationsHeader']);
      queryClient.invalidateQueries(['unreadNotifCount']);
      queryClient.invalidateQueries(['myNotificationsList']);
    }
  });

  const handleLogout = () => {
    logout();
    setIsDropdownOpen(false);
    setIsNotifOpen(false);
    setIsMobileDrawerOpen(false);
    navigate(ROUTES.Login);
  };

  const isLoginActive = location.pathname === ROUTES.Login || location.pathname === '/login';
  const isSignupActive = location.pathname === ROUTES.Signup || location.pathname === '/signup';

  const navLinks = [
    { name: 'Home', path: '/', icon: Home },
    { name: 'Property', path: ROUTES.Browse, icon: Compass },
    { name: 'How it Works', path: '/how-it-works', icon: HelpCircle },
    { name: 'Pricing', path: '/pricing', icon: Sparkles },
    { name: 'Testimonials', path: '/testimonials', icon: StarIcon },
    { name: "FAQ's", path: '/faq', icon: HelpCircle },
    { name: 'Contact us', path: '/contact', icon: PhoneCall },
  ];

  function StarIcon(props) {
    return <Sparkles {...props} />;
  }

  return (
    <>
      <header className="bg-white/90 backdrop-blur-md border-b border-gray-200 sticky top-0 z-[9999] font-['Inter',sans-serif]">
        <div className="w-full px-4 sm:px-6 lg:px-16 py-4 flex items-center justify-between">

          {/* Logo */}
          <Link to="/" onClick={() => window.scrollTo(0, 0)} className="flex items-center gap-2">
            <img src={icon} alt="StayPrime" className="h-9 sm:h-10 object-contain" />
          </Link>

          {/* Desktop Navigation */}
          <nav className="hidden lg:flex items-center gap-8">
            {navLinks.map((link, index) => {
              const isActive = location.pathname === link.path || (link.path !== '/' && location.pathname.startsWith(link.path));
              return (
                <Link
                  key={index}
                  to={link.path}
                  onClick={() => window.scrollTo(0, 0)}
                  className={`text-sm font-medium tracking-[0.01em] transition-colors ${isActive ? 'text-primary' : 'text-black hover:text-primary'
                    }`}
                >
                  {link.name}
                </Link>
              );
            })}
          </nav>

          {/* Desktop User Actions */}
          <div className="hidden lg:flex items-center gap-4">
            {isAuthenticated && user ? (
              <div className="flex items-center gap-3">

                {/* Notifications Bell Dropdown */}
                <div className="relative" ref={notifRef}>
                  <button
                    onClick={() => {
                      setIsNotifOpen(!isNotifOpen);
                      setIsDropdownOpen(false);
                    }}
                    className="p-2.5 rounded-full border border-gray-200 hover:bg-gray-50 transition-colors shadow-2xs relative cursor-pointer"
                    title="Notifications"
                  >
                    <Bell size={18} className="text-gray-700" />
                    {unreadCount > 0 && (
                      <span className="absolute -top-1 -right-1 bg-red-500 text-white text-[10px] font-extrabold w-4 h-4 rounded-full flex items-center justify-center border-2 border-white ">
                        {unreadCount > 9 ? '9+' : unreadCount}
                      </span>
                    )}
                  </button>

                  {/* Notification Dropdown Menu (Recent 10) */}
                  {isNotifOpen && (
                    <div className="absolute right-0 mt-2 w-80 sm:w-96 bg-white rounded-2xl shadow-xl border border-gray-100 py-3 z-[99999] animate-in fade-in duration-150 overflow-hidden">
                      <div className="px-4 pb-3 border-b border-gray-100 flex items-center justify-between">
                        <div className="flex items-center gap-2">
                          <h3 className="font-extrabold text-gray-900 text-sm">Notifications</h3>
                          {unreadCount > 0 && (
                            <span className="bg-blue-50 text-blue-600 text-[10px] font-bold px-2 py-0.5 rounded-full">
                              {unreadCount} new
                            </span>
                          )}
                        </div>
                        {unreadCount > 0 && (
                          <button
                            onClick={() => markAllReadMutation.mutate()}
                            disabled={markAllReadMutation.isPending}
                            className="text-[11px] font-bold text-blue-600 hover:text-blue-700 flex items-center gap-1 transition-colors cursor-pointer"
                          >
                            <CheckCheck size={13} /> Mark all read
                          </button>
                        )}
                      </div>

                      <div className="max-h-80 overflow-y-auto no-scrollbar divide-y divide-gray-50">
                        {recentNotifications.length === 0 ? (
                          <div className="py-8 px-4 text-center space-y-1">
                            <Bell className="w-8 h-8 text-gray-300 mx-auto" />
                            <p className="text-xs font-bold text-gray-700">No new notifications</p>
                            <p className="text-[11px] text-gray-400 font-medium">You are all caught up!</p>
                          </div>
                        ) : (
                          recentNotifications.slice(0, 10).map((item) => {
                            const IconComponent = typeIcons[item.type] || typeIcons.default;
                            const colorClass = typeColors[item.type] || typeColors.default;

                            return (
                              <div
                                key={item.id}
                                onClick={() => {
                                  if (!item.isRead) markReadMutation.mutate(item.id);
                                }}
                                className={`p-3.5 hover:bg-gray-50 transition-colors flex items-start gap-3 cursor-pointer ${
                                  !item.isRead ? 'bg-blue-50/20' : ''
                                }`}
                              >
                                <div className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 mt-0.5 ${colorClass}`}>
                                  <IconComponent size={14} />
                                </div>
                                <div className="flex-1 min-w-0">
                                  <div className="flex items-center justify-between gap-1">
                                    <p className="text-xs font-bold text-gray-900 truncate">
                                      {item.title || 'Notification'}
                                    </p>
                                    <span className="text-[10px] font-semibold text-gray-400 shrink-0">
                                      {formatTime(item.createdAt)}
                                    </span>
                                  </div>
                                  <p className="text-[11px] text-gray-600 font-medium line-clamp-2 mt-0.5 leading-snug">
                                    {item.message}
                                  </p>
                                </div>
                                {!item.isRead && (
                                  <span className="w-2 h-2 rounded-full bg-blue-600 shrink-0 mt-2" />
                                )}
                              </div>
                            );
                          })
                        )}
                      </div>

                      <div className="pt-2 px-3 border-t border-gray-100 bg-gray-50/50">
                        <Link
                          to={ROUTES.MyNotifications}
                          onClick={() => {
                            setIsNotifOpen(false);
                            window.scrollTo(0, 0);
                          }}
                          className="w-full py-2 bg-white hover:bg-gray-100 text-primary font-extrabold text-xs rounded-xl border border-gray-200 transition-colors flex items-center justify-center gap-1 shadow-2xs"
                        >
                          View all notifications <ChevronRight size={14} />
                        </Link>
                      </div>
                    </div>
                  )}
                </div>

                {/* Profile Dropdown Button */}
                <div className="relative" ref={dropdownRef}>
                  <button
                    onClick={() => {
                      setIsDropdownOpen(!isDropdownOpen);
                      setIsNotifOpen(false);
                    }}
                    className="flex items-center gap-3 px-3 py-1.5 rounded-full border border-gray-200 hover:bg-gray-50 transition-colors shadow-sm cursor-pointer"
                  >
                    {user.profilePicUrl ? (
                      <img
                        src={getProfilePicUrl(user.profilePicUrl)}
                        alt={user.name}
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.src = dummyPic;
                        }}
                        className="w-8 h-8 rounded-full object-cover border border-primary/20"
                      />
                    ) : (
                      <div className="w-8 h-8 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-sm">
                        {user.name ? user.name.charAt(0).toUpperCase() : <User size={16} />}
                      </div>
                    )}
                    <span className="text-sm font-semibold text-black max-w-[120px] truncate">
                      {user.name || "My Account"}
                    </span>
                    <ChevronDown size={16} className={`text-gray-500 transition-transform ${isDropdownOpen ? 'rotate-180' : ''}`} />
                  </button>

                  {/* Profile Dropdown Menu */}
                  {isDropdownOpen && (
                    <div className="absolute right-0 mt-2 min-w-[240px] max-w-[320px] bg-white rounded-2xl shadow-xl border border-gray-100 py-2 z-[99999] animate-in fade-in duration-150 font-['Inter',sans-serif] [&_a]:font-medium [&_button]:font-medium">
                      <div className="px-4 py-2.5 border-b border-gray-100">
                        <p className="text-[11px] font-semibold text-gray-500 uppercase tracking-wider">Signed in as</p>
                        <p className="text-xs sm:text-sm font-semibold text-gray-900 break-words whitespace-normal leading-snug mt-0.5">
                          {user.email}
                        </p>
                        <span className="inline-block mt-1.5 px-2 py-0.5 text-[10px] font-bold uppercase rounded bg-blue-50 text-blue-600 border border-blue-100">
                          {user.role}
                        </span>
                      </div>

                      {onboardingRestricted ? (
                        <Link to={user?.isFirstTime || user?.isVerified === 'rejected' ? ROUTES.LandlordOnboarding : ROUTES.OnboardingSuccess} onClick={() => setIsDropdownOpen(false)} className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-primary hover:bg-gray-50 border-b border-gray-100">
                          <User size={15} /> {user?.isVerified === 'rejected' ? 'Update Onboarding' : 'Onboarding Status'}
                        </Link>
                      ) : (<>
                      <Link
                        to={ROUTES.MyProfile}
                        onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                      >
                        <User size={15} /> My Profile
                      </Link>

                      <Link
                        to={ROUTES.MyNotifications}
                        onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                      >
                        <Bell size={15} className="text-purple-600" /> Notifications
                      </Link>

                      <Link
                        to={ROUTES.MyFavorites}
                        onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                      >
                        <Heart size={15} className="text-red-500" /> My Favorites
                      </Link>

                      <Link
                        to={ROUTES.MyConversations}
                        onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                      >
                        <MessageSquare size={15} className="text-primary" /> My Messages
                      </Link>

                      {/* Tenant Only: My Bookings */}
                      {user?.role !== 'landlord' && user?.role !== 'LANDLORD' && (
                        <Link
                          to={ROUTES.MyBookings}
                          onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                          className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                        >
                          <Calendar size={15} className="text-blue-600" /> My Bookings
                        </Link>
                      )}

                      <Link
                        to={ROUTES.MyPlans}
                        onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100"
                      >
                        <CreditCard size={15} /> My Plans
                      </Link>

                      {/* Landlord Links */}
                      {(user?.role === 'landlord' || user?.role === 'LANDLORD') && (
                        <>
                          <Link
                            to={ROUTES.MyListings}
                            onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                            className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-[#4F46E5] hover:bg-indigo-50 transition-colors border-b border-gray-100"
                          >
                            <User size={15} /> My Listings
                          </Link>
                          <Link
                            to={`${ROUTES.MyListings}?tab=booked`}
                            onClick={() => { setIsDropdownOpen(false); window.scrollTo(0, 0); }}
                            className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-emerald-700 hover:bg-emerald-50 transition-colors border-b border-gray-100"
                          >
                            <Calendar size={15} className="text-emerald-600" /> Received Bookings
                          </Link>
                        </>
                      )}

                      </>)}

                      <button
                        onClick={handleLogout}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-sm font-bold text-red-600 hover:bg-red-50 transition-colors cursor-pointer"
                      >
                        <LogOut size={15} /> Logout
                      </button>
                    </div>
                  )}
                </div>

              </div>
            ) : (
              <>
                <Link
                  to={ROUTES.Login}
                  onClick={() => window.scrollTo(0, 0)}
                  className={`font-extrabold text-xs px-5 py-2.5 rounded-full transition-all ${
                    isLoginActive
                      ? 'bg-primary text-white ring-2 ring-primary/40 ring-offset-2 shadow-md'
                      : 'bg-white hover:bg-gray-50 text-gray-800 border border-gray-200 shadow-2xs'
                  }`}
                >
                  Log In
                </Link>
                <Link
                  to={ROUTES.Signup}
                  onClick={() => window.scrollTo(0, 0)}
                  className={`font-extrabold text-xs px-5 py-2.5 rounded-full transition-all ${
                    isSignupActive
                      ? 'bg-primary text-white ring-2 ring-primary/40 ring-offset-2 shadow-md'
                      : 'bg-white hover:bg-gray-50 text-gray-800 border border-gray-200 shadow-2xs'
                  }`}
                >
                  Sign Up
                </Link>
              </>
            )}
          </div>

          {/* Mobile Right Controls: Bell + Hamburger Drawer Trigger */}
          <div className="flex lg:hidden items-center gap-2">
            {isAuthenticated && user && (
              <Link
                to={ROUTES.MyNotifications}
                className="p-2 rounded-full border border-gray-200 text-gray-700 hover:bg-gray-50 transition-colors relative"
                title="Notifications"
              >
                <Bell size={18} />
                {unreadCount > 0 && (
                  <span className="absolute -top-1 -right-1 bg-red-500 text-white text-[9px] font-extrabold w-4 h-4 rounded-full flex items-center justify-center border-2 border-white ">
                    {unreadCount > 9 ? '9+' : unreadCount}
                  </span>
                )}
              </Link>
            )}

            <button
              onClick={() => setIsMobileDrawerOpen(true)}
              className="p-2 rounded-xl text-gray-800 hover:bg-gray-100 focus:outline-none transition-colors cursor-pointer"
              title="Open Navigation Menu"
            >
              <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.2" d="M4 6h16M4 12h16M4 18h16" />
              </svg>
            </button>
          </div>

        </div>
      </header>

      {/* MOBILE SLIDE-OVER DRAWER SLIDER */}
      {isMobileDrawerOpen && (
        <div className="fixed inset-0 z-[999999] lg:hidden font-['Inter',sans-serif]">
          {/* Backdrop Blur Overlay */}
          <div 
            onClick={() => setIsMobileDrawerOpen(false)}
            className="fixed inset-0 bg-black/60 backdrop-blur-xs transition-opacity duration-300 animate-in fade-in"
          />

          {/* Side Drawer Panel (Slide from Right) */}
          <div className="fixed top-0 right-0 bottom-0 w-[85%] max-w-sm bg-white z-[100000] shadow-2xl flex flex-col justify-between overflow-y-auto animate-in slide-in-from-right duration-300">
            
            {/* Drawer Header */}
            <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between bg-white shrink-0">
              <Link 
                to="/" 
                onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                className="flex items-center gap-2"
              >
                <img src={icon} alt="StayPrime" className="h-8 object-contain" />
              </Link>

              <button
                onClick={() => setIsMobileDrawerOpen(false)}
                className="p-2 rounded-full bg-gray-50 text-gray-600 hover:text-gray-900 border border-gray-200 transition-colors shadow-2xs cursor-pointer"
                title="Close Drawer"
              >
                <X size={18} />
              </button>
            </div>

            {/* Logged User Info Strip (If Authenticated) */}
            {isAuthenticated && user && (
              <div className="mx-4 mt-4 p-4 rounded-2xl bg-gradient-to-br from-blue-50/80 via-indigo-50/50 to-blue-50/30 border border-blue-100/80 shadow-2xs flex items-center gap-3.5 shrink-0">
                {user.profilePicUrl ? (
                  <img
                    src={getProfilePicUrl(user.profilePicUrl)}
                    alt={user.name}
                    onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }}
                    className="w-12 h-12 rounded-full object-cover border-2 border-white shadow-xs shrink-0"
                  />
                ) : (
                  <div className="w-12 h-12 rounded-full bg-primary text-white flex items-center justify-center font-extrabold text-lg shadow-xs shrink-0 border-2 border-white">
                    {user.name ? user.name.charAt(0).toUpperCase() : <User size={20} />}
                  </div>
                )}
                <div className="min-w-0 flex-1 space-y-0.5">
                  <h4 className="font-extrabold text-gray-900 text-sm truncate leading-tight">
                    {user.name || 'Account User'}
                  </h4>
                  <p className="text-[11px] text-gray-500 font-semibold truncate">
                    {user.email}
                  </p>
                  <span className="inline-block px-2.5 py-0.5 text-[9px] font-black uppercase tracking-wider rounded-md bg-primary text-white shadow-2xs">
                    {user.role}
                  </span>
                </div>
              </div>
            )}

            {/* Drawer Body Links List */}
            <div className="p-5 space-y-6 flex-1 overflow-y-auto">
              
              {/* Primary Navigation Links */}
              <div className="space-y-1">
                <span className="text-[10px] font-extrabold text-gray-400 uppercase tracking-wider block px-3 mb-2">
                  Navigation
                </span>
                {navLinks.map((link, index) => {
                  const Icon = link.icon;
                  const isActive = location.pathname === link.path || (link.path !== '/' && location.pathname.startsWith(link.path));
                  return (
                    <Link
                      key={index}
                      to={link.path}
                      onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                      className={`flex items-center justify-between px-3.5 py-3 rounded-xl font-medium text-sm transition-all ${
                        isActive 
                          ? 'bg-primary text-white shadow-xs' 
                          : 'text-gray-700 hover:bg-gray-100 hover:text-gray-900'
                      }`}
                    >
                      <div className="flex items-center gap-3">
                        <Icon size={18} />
                        <span>{link.name}</span>
                      </div>
                      <ChevronRight size={16} className={isActive ? 'text-white' : 'text-gray-400'} />
                    </Link>
                  );
                })}
              </div>

              {/* User Quick Actions (If Logged In) */}
              {isAuthenticated && user && (
                <div className="space-y-1 border-t border-gray-100 pt-4">
                  <span className="text-[10px] font-extrabold text-gray-400 uppercase tracking-wider block px-3 mb-2">
                    My Account
                  </span>
                  
                  {onboardingRestricted ? (
                    <Link to={user?.isFirstTime || user?.isVerified === 'rejected' ? ROUTES.LandlordOnboarding : ROUTES.OnboardingSuccess} onClick={() => setIsMobileDrawerOpen(false)} className="flex items-center gap-3 px-3.5 py-2.5 rounded-xl font-bold text-xs text-primary">
                      <User size={16} /> {user?.isVerified === 'rejected' ? 'Update Onboarding' : 'Onboarding Status'}
                    </Link>
                  ) : (<>
                  <Link
                    to={ROUTES.MyProfile}
                    onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                    className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                  >
                    <div className="flex items-center gap-3">
                      <User size={16} className="text-gray-500" />
                      <span>My Profile</span>
                    </div>
                    <ChevronRight size={14} className="text-gray-400" />
                  </Link>

                  <Link
                    to={ROUTES.MyNotifications}
                    onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                    className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                  >
                    <div className="flex items-center gap-3">
                      <Bell size={16} className="text-purple-600" />
                      <span>Notifications</span>
                    </div>
                    {unreadCount > 0 ? (
                      <span className="bg-red-500 text-white text-[10px] font-bold px-2 py-0.5 rounded-full">
                        {unreadCount} new
                      </span>
                    ) : (
                      <ChevronRight size={14} className="text-gray-400" />
                    )}
                  </Link>

                  <Link
                    to={ROUTES.MyFavorites}
                    onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                    className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                  >
                    <div className="flex items-center gap-3">
                      <Heart size={16} className="text-red-500" />
                      <span>My Favorites</span>
                    </div>
                    <ChevronRight size={14} className="text-gray-400" />
                  </Link>

                  <Link
                    to={ROUTES.MyConversations}
                    onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                    className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                  >
                    <div className="flex items-center gap-3">
                      <MessageSquare size={16} className="text-blue-600" />
                      <span>My Messages</span>
                    </div>
                    <ChevronRight size={14} className="text-gray-400" />
                  </Link>

                  {user?.role !== 'landlord' && user?.role !== 'LANDLORD' && (
                    <Link
                      to={ROUTES.MyBookings}
                      onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                      className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                    >
                      <div className="flex items-center gap-3">
                        <Calendar size={16} className="text-emerald-600" />
                        <span>My Bookings</span>
                      </div>
                      <ChevronRight size={14} className="text-gray-400" />
                    </Link>
                  )}

                  {(user?.role === 'landlord' || user?.role === 'LANDLORD') && (
                    <>
                      <Link
                        to={ROUTES.MyListings}
                        onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                        className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-indigo-700 hover:bg-indigo-50 transition-all"
                      >
                        <div className="flex items-center gap-3">
                          <User size={16} className="text-indigo-600" />
                          <span>My Listings</span>
                        </div>
                        <ChevronRight size={14} className="text-indigo-400" />
                      </Link>

                      <Link
                        to={`${ROUTES.MyListings}?tab=booked`}
                        onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                        className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-emerald-700 hover:bg-emerald-50 transition-all"
                      >
                        <div className="flex items-center gap-3">
                          <Calendar size={16} className="text-emerald-600" />
                          <span>Received Bookings</span>
                        </div>
                        <ChevronRight size={14} className="text-emerald-400" />
                      </Link>
                    </>
                  )}

                  <Link
                    to={ROUTES.MyPlans}
                    onClick={() => { setIsMobileDrawerOpen(false); window.scrollTo(0, 0); }}
                    className="flex items-center justify-between px-3.5 py-2.5 rounded-xl font-bold text-xs text-gray-700 hover:bg-gray-100 transition-all"
                  >
                    <div className="flex items-center gap-3">
                      <CreditCard size={16} className="text-gray-500" />
                      <span>My Plans</span>
                    </div>
                    <ChevronRight size={14} className="text-gray-400" />
                  </Link>
                  </>)}
                </div>
              )}

            </div>

            {/* Drawer Footer Actions */}
            <div className="p-5 border-t border-gray-100 bg-gray-50/60">
              {isAuthenticated && user ? (
                <button
                  onClick={handleLogout}
                  className="w-full py-3 bg-rose-50 hover:bg-rose-100 text-rose-600 font-extrabold text-xs rounded-xl border border-rose-200 transition-colors flex items-center justify-center gap-2 cursor-pointer"
                >
                  <LogOut size={16} /> Logout Account
                </button>
              ) : (
                <div className="grid grid-cols-2 gap-3">
                  <Link
                    to={ROUTES.Login}
                    onClick={() => setIsMobileDrawerOpen(false)}
                    className={`py-3 font-extrabold text-xs rounded-xl text-center transition-all ${
                      isLoginActive
                        ? 'bg-primary text-white shadow-md border border-primary font-extrabold'
                        : 'bg-white text-gray-800 border border-gray-200 hover:bg-gray-50 shadow-2xs'
                    }`}
                  >
                    Log In
                  </Link>
                  <Link
                    to={ROUTES.Signup}
                    onClick={() => setIsMobileDrawerOpen(false)}
                    className={`py-3 font-extrabold text-xs rounded-xl text-center transition-all ${
                      isSignupActive
                        ? 'bg-primary text-white ring-2 ring-primary/40 ring-offset-1 shadow-md'
                        : 'bg-white text-gray-800 border border-gray-200 hover:bg-gray-50 shadow-2xs'
                    }`}
                  >
                    Sign Up
                  </Link>
                </div>
              )}
            </div>

          </div>
        </div>
      )}
    </>
  );
};

export default Header;
