import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { 
  ChevronRight, Search, MapPin, Star, Bed, Bath, LayoutGrid, Maximize, ChevronLeft, 
  Calendar, Home, Clock, AlertCircle, CheckCircle2, XCircle, RefreshCw, User, Phone, MessageSquare, Trash2, Edit3, X, Loader2,
  FileText
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import bookingService from '../../api/services/bookingService';
import listingService from '../../api/services/listingService';
import useAuth from '../../hooks/useAuth';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';
import getImageUrl from '../../utils/imageUtils';
import toast from 'react-hot-toast';

const statusConfig = {
  pending: { label: 'Pending Approval', bg: 'bg-amber-50 text-amber-700 border-amber-200', icon: Clock },
  applied: { label: 'Applied (Pay at Property)', bg: 'bg-amber-50 text-amber-700 border-amber-200', icon: Clock },
  confirmed: { label: 'Confirmed', bg: 'bg-emerald-50 text-emerald-700 border-emerald-200', icon: CheckCircle2 },
  completed: { label: 'Completed', bg: 'bg-blue-50 text-blue-700 border-blue-200', icon: CheckCircle2 },
  cancelled: { label: 'Cancelled', bg: 'bg-rose-50 text-rose-700 border-rose-200', icon: XCircle },
};

const BookingCard = ({ booking, user, stayTypeTab, formatImg, onWriteReview }) => {
  const [showInvoice, setShowInvoice] = useState(false);
  const listing = booking.listing || booking.Property || booking;
  const listingId = listing.listingId || listing.id || booking.listingId;
  const rawImg = listing.images || listing.image || listing.imageUrl || booking.images || booking.image || booking.imageUrl;
  const image = getImageUrl(rawImg);
  const title = listing.title || 'Property Reservation';
  const location = [listing.locality, listing.city, listing.state].filter(Boolean).join(', ') || 'Location N/A';
  const price = listing.rentPrice || booking.amount || 0;
  const landlord = listing.owner || listing.landlord || booking.landlord || {};
  const rawSt = (booking.status || 'applied').toLowerCase();
  const cfg = statusConfig[rawSt] || statusConfig.pending;
  const StatusIcon = cfg.icon;

  // Check if user has already reviewed this property
  const { data: reviewsRes, isLoading: isLoadingReviews, refetch: refetchReviews } = useQuery({
    queryKey: ['listingReviews', listingId],
    queryFn: async () => {
      const res = await listingService.getListingReviews(listingId);
      return res?.data || res;
    },
    enabled: !!listingId,
    staleTime: 5 * 1000,
  });

  const reviewsList = reviewsRes?.items || reviewsRes?.rows || [];
  const userReview = reviewsList.find(r => r.userId === user?.id);

  // Allow review if booking is confirmed or completed
  const canReview = rawSt === 'confirmed' || rawSt === 'completed';

  return (
    <div className="bg-white border border-gray-200/80 rounded-2xl p-4 sm:p-5 flex flex-col md:flex-row items-start md:items-center gap-4 sm:gap-5 shadow-2xs hover:shadow-sm transition-all overflow-hidden">
      {/* Property Image - Uniform fixed height across all cards */}
      <div className="w-full md:w-56 lg:w-64 h-48 sm:h-52 md:h-48 shrink-0 relative rounded-xl overflow-hidden bg-gray-100">
        <img 
          src={image} 
          alt={title}
          onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }} 
          className="w-full h-full object-cover transition-transform duration-500 hover:scale-105"
        />
        <span className="absolute top-2 left-2 bg-black/70 backdrop-blur-xs text-white text-[10px] font-bold px-2.5 py-1 rounded-md uppercase z-10 tracking-wider">
          {stayTypeTab === 'long_stay' ? 'Long Stay' : 'Short Stay'}
        </span>
      </div>

      {/* Booking Details */}
      <div className="flex-1 flex flex-col justify-between space-y-3 min-w-0 w-full">
        <div>
          <div className="flex flex-wrap items-center justify-between gap-2 mb-1.5">
            <span className={`inline-flex items-center gap-1.5 text-[11px] font-extrabold px-3 py-1 rounded-full border ${cfg.bg}`}>
              <StatusIcon size={13} className="shrink-0" /> {cfg.label}
            </span>
            <span className="text-[11px] font-bold text-gray-400">
              Applied: {new Date(booking.createdAt).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' })}
            </span>
          </div>

          <h3 className="font-extrabold text-gray-900 text-base leading-snug line-clamp-1">
            {title}
          </h3>
          
          <div className="flex items-center gap-1.5 text-xs text-gray-500 font-medium mt-1 truncate">
            <MapPin size={14} className="text-gray-400 shrink-0" />
            <span className="truncate">{location}</span>
          </div>

          <div className="mt-2.5 flex items-baseline gap-1">
            <span className="font-extrabold text-gray-900 text-lg sm:text-xl">XAF {Number(price).toLocaleString()}</span>
            <span className="text-gray-500 font-semibold text-xs">{stayTypeTab === 'long_stay' ? '/Month (Pay at Property)' : ' Total Paid'}</span>
          </div>

          {/* Render User Review if it exists */}
          {userReview && (
            <div className="mt-3 bg-slate-50 border border-slate-100 rounded-xl p-3 space-y-1.5 text-xs font-bold text-slate-700">
              <div className="flex items-center justify-between">
                <span className="text-[10px] text-slate-400 uppercase tracking-wider">Your Review</span>
              </div>
              <div className="flex items-center gap-1">
                {[...Array(5)].map((_, i) => (
                  <Star 
                    key={i} 
                    size={13} 
                    className={`${i < Math.round(userReview.rating) ? 'fill-amber-400 text-amber-400' : 'text-gray-300'}`} 
                  />
                ))}
                <span className="text-[11px] text-gray-500 font-semibold ml-1">({userReview.rating})</span>
              </div>
              {userReview.comment && (
                <p className="text-slate-600 font-medium italic font-sans break-words max-w-full text-xs line-clamp-2">
                  "{userReview.comment}"
                </p>
              )}
            </div>
          )}
        </div>

        {/* Landlord Contact Info Strip & Actions */}
        <div className="border-t border-gray-100 pt-3 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 text-xs">
          <div className="flex flex-wrap items-center gap-2 text-gray-600 font-semibold min-w-0">
            <div className="flex items-center gap-1.5 truncate">
              <User size={14} className="text-gray-400 shrink-0" />
              <span>Landlord: <strong className="text-gray-900">{landlord.name || 'Property Landlord'}</strong></span>
            </div>
            {landlord.mobile && (
              <span className="text-gray-400 flex items-center gap-1 sm:ml-2 text-xs">
                <Phone size={12} className="shrink-0" /> {landlord.mobile}
              </span>
            )}
          </div>

          <div className="flex items-center gap-2 flex-wrap sm:flex-nowrap shrink-0 w-full sm:w-auto justify-end">
            {booking.payment && (
              <button
                onClick={() => setShowInvoice(true)}
                className="flex-1 sm:flex-initial bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold text-xs px-3.5 sm:px-4 py-2 rounded-xl transition-colors shadow-2xs inline-flex items-center justify-center gap-1.5 whitespace-nowrap cursor-pointer shrink-0"
              >
                <FileText size={14} className="shrink-0" />
                <span>View Invoice</span>
              </button>
            )}
            {canReview && !userReview && (
              <button
                onClick={() => onWriteReview(booking, refetchReviews)}
                className="flex-1 sm:flex-initial bg-amber-500 hover:bg-amber-600 text-white font-bold text-xs px-3.5 sm:px-4 py-2 rounded-xl transition-colors shadow-2xs inline-flex items-center justify-center gap-1.5 whitespace-nowrap cursor-pointer shrink-0"
              >
                <MessageSquare size={14} className="shrink-0" />
                <span>Write a Review</span>
              </button>
            )}
            <Link
              to={ROUTES.PropertyDetail.replace(':id', listingId)}
              className="flex-1 sm:flex-initial bg-primary text-white font-bold text-xs px-4 sm:px-5 py-2 rounded-xl hover:bg-blue-700 transition-colors shadow-2xs inline-flex items-center justify-center whitespace-nowrap shrink-0"
            >
              View Property
            </Link>
          </div>
        </div>

      </div>

      {/* Invoice Modal */}
      {showInvoice && booking.payment && (
        <div 
          onClick={() => setShowInvoice(false)}
          className="fixed inset-0 bg-black/60 backdrop-blur-xs flex items-center justify-center p-3 sm:p-4 z-[9999] animate-in fade-in duration-200 cursor-pointer"
        >
          <style>{`
            .no-scrollbar::-webkit-scrollbar {
              display: none;
            }
          `}</style>
          <div 
            onClick={(e) => e.stopPropagation()}
            className="bg-white rounded-2xl sm:rounded-3xl border border-gray-100 max-w-lg w-full max-h-[90vh] overflow-y-auto shadow-2xl p-4 sm:p-7 relative animate-in zoom-in-95 duration-200 text-slate-800 no-scrollbar cursor-default"
            style={{ scrollbarWidth: 'none', msOverflowStyle: 'none' }}
          >
            {/* Close Button */}
            <button 
              onClick={() => setShowInvoice(false)}
              className="absolute top-4 right-4 text-gray-400 hover:text-gray-600 focus:outline-none cursor-pointer z-10"
            >
              <X size={20} />
            </button>

            {/* Invoice Header */}
            <div className="border-b border-slate-100 pb-4 mb-4 flex flex-col sm:flex-row justify-between sm:items-start gap-3">
              <div>
                <span className="text-[10px] text-primary uppercase font-extrabold tracking-widest block mb-1">Receipt & Invoice</span>
                <h2 className="text-2xl font-black text-gray-900 leading-none">
                  StayPrime
                </h2>
                <p className="text-[11px] text-gray-400 font-bold mt-1.5">
                  Invoice ID: <span className="font-mono text-xs break-all">{booking.payment.paymentId}</span>
                </p>
              </div>
              <div className="sm:text-right">
                <span className={`inline-flex items-center gap-1 text-[10px] font-extrabold px-2.5 py-1 rounded-full border uppercase ${
                  booking.payment.status === 'successful' 
                    ? 'bg-emerald-50 text-emerald-700 border-emerald-200' 
                    : booking.payment.status === 'pending'
                    ? 'bg-amber-50 text-amber-700 border-amber-200'
                    : 'bg-rose-50 text-rose-700 border-rose-200'
                }`}>
                  {booking.payment.status}
                </span>
                <p className="text-[10px] text-slate-400 font-semibold mt-1.5">
                  Date: {new Date(booking.createdAt).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' })}
                </p>
              </div>
            </div>

            {/* Booking Details */}
            <div className="space-y-4">
              <div className="bg-slate-50 rounded-2xl p-3.5 sm:p-4 border border-slate-100">
                <h4 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-2">Reservation Info</h4>
                <div className="space-y-1.5">
                  <p className="text-sm font-extrabold text-slate-900 leading-tight">{title}</p>
                  <div className="flex items-center gap-1 text-xs text-slate-500 font-semibold truncate">
                    <MapPin size={12} className="text-slate-400 shrink-0" />
                    <span className="truncate">{location}</span>
                  </div>
                  <div className="flex items-center gap-1 text-xs text-slate-500 font-semibold pt-1">
                    <Calendar size={12} className="text-slate-400 shrink-0" />
                    <span>Booked on: {new Date(booking.createdAt).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' })}</span>
                  </div>
                </div>
              </div>

              {/* Payment Method Details */}
              <div className="bg-slate-50 rounded-2xl p-3.5 sm:p-4 border border-slate-100">
                <h4 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Transaction Details</h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4 text-xs font-semibold text-slate-600">
                  <div>
                    <span className="text-[10px] text-slate-400 block font-bold uppercase tracking-wider">Gateway</span>
                    <span className="text-slate-800 font-extrabold uppercase mt-0.5 block">{booking.payment.paymentGateway}</span>
                  </div>
                  <div>
                    <span className="text-[10px] text-slate-400 block font-bold uppercase tracking-wider">Reference ID</span>
                    <span className="text-slate-800 font-mono font-extrabold mt-0.5 block select-all bg-white py-1 px-2.5 rounded-lg border border-slate-200/60 break-all">{booking.payment.paymentId}</span>
                  </div>
                </div>
              </div>

              {/* Price Breakdown */}
              <div className="pt-1">
                <h4 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-2">Cost Summary</h4>
                <div className="border-t border-slate-100 pt-2 space-y-2 text-xs font-semibold text-slate-600">
                  <div className="flex justify-between">
                    <span>Base Rent</span>
                    <span>XAF {Number(listing.rentPrice || booking.amount).toLocaleString()}</span>
                  </div>
                  {Number(listing.securityDeposit || booking.securityDeposit || 0) > 0 && (
                    <div className="flex justify-between text-slate-700">
                      <span>Security Deposit</span>
                      <span className="font-extrabold">XAF {Number(listing.securityDeposit || booking.securityDeposit).toLocaleString()}</span>
                    </div>
                  )}
                  <div className="flex justify-between items-baseline pt-2.5 border-t border-dashed border-slate-200">
                    <span className="text-sm font-extrabold text-slate-900">Total Paid Amount</span>
                    <span className="text-lg font-black text-primary">
                      {booking.payment.currency || 'XAF'} {Number(booking.payment.amount || price).toLocaleString()}
                    </span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

const MyBookings = () => {
  const navigate = useNavigate();
  const { user, isAuthenticated } = useAuth();
  const queryClient = useQueryClient();

  // Review Modal States
  const [showReviewModal, setShowReviewModal] = useState(false);
  const [reviewBooking, setReviewBooking] = useState(null);
  const [reviewToEdit, setReviewToEdit] = useState(null);
  const [reviewRating, setReviewRating] = useState(5);
  const [reviewHoverRating, setReviewHoverRating] = useState(0);
  const [reviewComment, setReviewComment] = useState('');
  const [isSubmittingReview, setIsSubmittingReview] = useState(false);
  const [activeRefetchFn, setActiveRefetchFn] = useState(null);

  // Handlers for reviews
  const handleWriteReviewClick = (booking, refetchFn) => {
    setReviewBooking(booking);
    setReviewToEdit(null);
    setReviewRating(5);
    setReviewComment('');
    setActiveRefetchFn(() => refetchFn);
    setShowReviewModal(true);
  };

  const handleEditReviewClick = (booking, review, refetchFn) => {
    setReviewBooking(booking);
    setReviewToEdit(review);
    setReviewRating(Number(review.rating));
    setReviewComment(review.comment || '');
    setActiveRefetchFn(() => refetchFn);
    setShowReviewModal(true);
  };

  const handleDeleteReview = async (reviewId, refetchFn) => {
    if (!window.confirm("Are you sure you want to delete this review?")) return;
    try {
      await listingService.deleteReview(reviewId);
      toast.success("Review deleted successfully!");
      if (refetchFn) refetchFn();
    } catch (err) {
      toast.error(err?.response?.data?.message || err?.message || "Failed to delete review");
    }
  };

  const handleReviewSubmit = async (e) => {
    e.preventDefault();
    if (reviewRating < 1 || reviewRating > 5) {
      toast.error("Rating must be between 1 and 5");
      return;
    }
    setIsSubmittingReview(true);
    try {
      const listing = reviewBooking.listing || reviewBooking.Property || reviewBooking;
      const listingId = listing.listingId || listing.id || reviewBooking.listingId;
      
      if (reviewToEdit) {
        await listingService.updateReview(reviewToEdit.id, {
          rating: reviewRating,
          comment: reviewComment
        });
        toast.success("Review updated successfully!");
      } else {
        await listingService.addReview(listingId, {
          rating: reviewRating,
          comment: reviewComment
        });
        toast.success("Review submitted successfully!");
      }
      setShowReviewModal(false);
      if (activeRefetchFn) activeRefetchFn();
    } catch (err) {
      toast.error(err?.response?.data?.message || err?.message || "Failed to save review");
    } finally {
      setIsSubmittingReview(false);
    }
  };
  
  // Main Stay Type Tab: 'long_stay' | 'short_stay'
  const [stayTypeTab, setStayTypeTab] = useState('long_stay');
  const [statusFilter, setStatusFilter] = useState('all');
  const [currentPage, setCurrentPage] = useState(1);
  const limit = 10;

  // Query for Long Stay Bookings (calling tenant/bookings API with stayType=long_stay)
  const {
    data: longStayRes,
    isLoading: isLoadingLong,
    isError: isErrorLong,
    refetch: refetchLong
  } = useQuery({
    queryKey: ['myLongStayBookings', user?.id, currentPage],
    queryFn: async () => {
      const res = await bookingService.getTenantShortStayBookings({ page: currentPage, limit, stayType: 'long_stay' });
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && stayTypeTab === 'long_stay',
    staleTime: 2 * 60 * 1000,
  });

  // Query for Short Stay Bookings (calling tenant/bookings API with stayType=short_stay)
  const {
    data: shortStayRes,
    isLoading: isLoadingShort,
    isError: isErrorShort,
    refetch: refetchShort
  } = useQuery({
    queryKey: ['myShortStayBookings', user?.id, currentPage],
    queryFn: async () => {
      const res = await bookingService.getTenantShortStayBookings({ page: currentPage, limit, stayType: 'short_stay' });
      return res?.data || res;
    },
    enabled: isAuthenticated && !!user?.id && stayTypeTab === 'short_stay',
    staleTime: 2 * 60 * 1000,
  });

  const isLoading = stayTypeTab === 'long_stay' ? isLoadingLong : isLoadingShort;
  const isError = stayTypeTab === 'long_stay' ? isErrorLong : isErrorShort;
  const activeRes = stayTypeTab === 'long_stay' ? longStayRes : shortStayRes;

  const rawBookings = activeRes?.items || activeRes?.rows || (Array.isArray(activeRes) ? activeRes : []);
  const pagination = activeRes?.pagination || { totalPages: 1, totalItems: rawBookings.length };

  const formatImg = (img) => getImageUrl(img);

  // Filter bookings by status
  const filteredBookings = rawBookings.filter(booking => {
    const rawStatus = (booking.status || 'applied').toLowerCase();
    if (statusFilter !== 'all' && rawStatus !== statusFilter) return false;
    return true;
  });

  const isLandlord = isAuthenticated && (user?.role === 'landlord' || user?.role === 'LANDLORD');

  if (!isAuthenticated) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50 font-['Inter',sans-serif]">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md">
          <Home className="w-16 h-16 text-primary mx-auto mb-4" />
          <h2 className="text-xl font-bold text-gray-900 mb-2">Please Login</h2>
          <p className="text-gray-500 text-sm mb-6">
            You need to be logged in to view your property bookings and applications.
          </p>
          <button
            onClick={() => navigate(ROUTES.Login)}
            className="bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 transition-colors"
          >
            Go to Login
          </button>
        </div>
      </div>
    );
  }

  if (isLandlord) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50/50 font-['Inter',sans-serif]">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md space-y-4">
          <Home className="w-16 h-16 text-emerald-600 mx-auto" />
          <h2 className="text-xl font-bold text-gray-900">Landlord Portal</h2>
          <p className="text-gray-500 text-sm">
            As a Landlord, your received tenant bookings are located in your Landlord Dashboard.
          </p>
          <button
            onClick={() => navigate(`${ROUTES.MyListings}?tab=booked`)}
            className="w-full bg-emerald-600 text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-emerald-700 transition-colors shadow-md cursor-pointer"
          >
            View Received Bookings
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-24 [&_.font-sans]:font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-black]:font-semibold [&_.font-bold]:font-semibold">
      
      {/* Breadcrumbs */}
      <div className="max-w-[1200px] mx-auto px-4 sm:px-6 lg:px-8 pt-6 sm:pt-8 mb-4 sm:mb-6">
        <div className="flex items-center text-xs font-semibold text-gray-600 truncate">
          <Link to={ROUTES.Entry} className="hover:text-primary transition-colors">Home</Link>
          <ChevronRight size={14} className="text-gray-400 mx-1 shrink-0" />
          <span>Profile</span>
          <ChevronRight size={14} className="text-gray-400 mx-1 shrink-0" />
          <span className="text-primary font-bold truncate">My Bookings</span>
        </div>
      </div>

      <div className="max-w-[1200px] mx-auto px-4 sm:px-6 lg:px-8 space-y-6">
        
        {/* Header & Main Tabs */}
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 border-b border-gray-200 pb-5">
          <div className="min-w-0 flex-1">
            <h1 className="text-2xl sm:text-3xl font-black text-gray-900 tracking-tight leading-tight">
              My Property Bookings
            </h1>
            <p className="text-gray-500 text-xs sm:text-sm font-medium mt-1 leading-relaxed">
              View and manage your long stay applications and short stay property reservations.
            </p>
          </div>

          {/* Stay Type Primary Switcher */}
          <div className="inline-flex items-center bg-gray-100 p-1.5 rounded-2xl gap-1.5 border border-gray-200/60 shadow-xs self-start md:self-auto shrink-0">
            <button
              onClick={() => { setStayTypeTab('long_stay'); setCurrentPage(1); }}
              className={`px-4 sm:px-5 py-2.5 rounded-xl text-xs font-extrabold transition-all cursor-pointer whitespace-nowrap shrink-0 ${
                stayTypeTab === 'long_stay'
                  ? 'bg-primary text-white shadow-md'
                  : 'text-gray-600 hover:text-gray-900 hover:bg-white/60'
              }`}
            >
              Long Stay
            </button>
            <button
              onClick={() => { setStayTypeTab('short_stay'); setCurrentPage(1); }}
              className={`px-4 sm:px-5 py-2.5 rounded-xl text-xs font-extrabold transition-all cursor-pointer whitespace-nowrap shrink-0 ${
                stayTypeTab === 'short_stay'
                  ? 'bg-primary text-white shadow-md'
                  : 'text-gray-600 hover:text-gray-900 hover:bg-white/60'
              }`}
            >
              Short Stay
            </button>
          </div>
        </div>

        {/* Toolbar: Status Filter Pills */}
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div className="flex items-center gap-2 overflow-x-auto no-scrollbar py-1 flex-nowrap sm:flex-wrap w-full max-w-full">
            {[
              { id: 'all', label: 'All Status' },
              { id: 'applied', label: 'Applied / Pending' },
              { id: 'confirmed', label: 'Confirmed' },
              { id: 'completed', label: 'Completed' },
              { id: 'cancelled', label: 'Cancelled' },
            ].map(pill => (
              <button
                key={pill.id}
                onClick={() => setStatusFilter(pill.id)}
                className={`px-3.5 sm:px-4 py-2 rounded-xl text-xs font-extrabold border transition-all cursor-pointer whitespace-nowrap shrink-0 ${
                  statusFilter === pill.id
                    ? 'bg-primary text-white border-primary shadow-sm'
                    : 'bg-white text-gray-600 border-gray-200 hover:border-gray-300'
                }`}
              >
                {pill.label}
              </button>
            ))}
          </div>
        </div>

        {/* Bookings List Content */}
        {isLoading ? (
          <div className="space-y-4">
            {[1, 2, 3].map(i => (
              <div key={i} className="bg-white rounded-2xl border border-gray-100 p-4 flex flex-col md:flex-row gap-6 animate-pulse shadow-xs">
                <div className="w-full md:w-64 h-44 bg-gray-200 rounded-xl"></div>
                <div className="flex-1 space-y-3 py-2">
                  <div className="h-5 bg-gray-200 rounded w-1/2"></div>
                  <div className="h-4 bg-gray-200 rounded w-1/3"></div>
                  <div className="h-6 bg-gray-200 rounded w-1/4"></div>
                </div>
              </div>
            ))}
          </div>
        ) : isError ? (
          <div className="bg-rose-50 border border-rose-200 rounded-2xl p-8 text-center space-y-3">
            <AlertCircle className="w-10 h-10 text-rose-500 mx-auto" />
            <h3 className="font-extrabold text-rose-900 text-base">Failed to load bookings</h3>
            <button 
              onClick={() => stayTypeTab === 'long_stay' ? refetchLong() : refetchShort()}
              className="bg-rose-600 text-white font-bold text-xs px-4 py-2 rounded-xl shadow-sm hover:bg-rose-700 transition-colors inline-flex items-center gap-1.5"
            >
              <RefreshCw size={14} /> Retry
            </button>
          </div>
        ) : filteredBookings.length === 0 ? (
          <div className="bg-white rounded-2xl border border-gray-100 p-12 text-center shadow-xs space-y-3">
            <Home className="w-14 h-14 text-gray-300 mx-auto" />
            <h3 className="font-extrabold text-gray-900 text-lg">No Bookings Found</h3>
            <p className="text-gray-500 text-xs font-medium max-w-sm mx-auto">
              {stayTypeTab === 'long_stay' 
                ? 'You have not submitted any long stay reservation applications yet.' 
                : 'You have no short stay bookings registered.'}
            </p>
            <Link 
              to={ROUTES.Browse}
              className="inline-block bg-primary text-white font-bold text-xs px-6 py-3 rounded-xl shadow-md hover:bg-blue-700 transition-colors mt-2"
            >
              Explore Properties
            </Link>
          </div>
        ) : (
          <div className="space-y-4">
            {filteredBookings.map((booking) => (
              <BookingCard 
                key={booking.id}
                booking={booking}
                user={user}
                stayTypeTab={stayTypeTab}
                formatImg={formatImg}
                onWriteReview={handleWriteReviewClick}
              />
            ))}
          </div>
        )}

      </div>

      {/* Review Modal */}
      {showReviewModal && reviewBooking && (
        <div 
          onClick={() => setShowReviewModal(false)}
          className="fixed inset-0 bg-black/60 backdrop-blur-xs flex items-center justify-center p-3 sm:p-4 z-50 animate-in fade-in duration-200 cursor-pointer"
        >
          <div 
            onClick={(e) => e.stopPropagation()}
            className="bg-white rounded-2xl sm:rounded-3xl border border-gray-100 max-w-md w-full shadow-2xl p-5 sm:p-6 relative animate-in zoom-in-95 duration-200 cursor-default max-h-[90vh] overflow-y-auto"
          >
            {/* Close Button */}
            <button 
              onClick={() => setShowReviewModal(false)}
              className="absolute top-4 right-4 text-gray-400 hover:text-gray-600 focus:outline-none cursor-pointer"
            >
              <X size={20} />
            </button>

            {/* Modal Title */}
            <div className="space-y-1 mb-6">
              <span className="text-[10px] text-primary uppercase font-extrabold tracking-widest block">Property Feedback</span>
              <h2 className="text-xl font-black text-gray-900 leading-tight">
                {reviewToEdit ? 'Edit Your Review' : 'Write a Review'}
              </h2>
              <p className="text-xs text-gray-400 font-bold">
                Share your experience living at {(reviewBooking.listing || reviewBooking.Property || reviewBooking).title || 'this property'}.
              </p>
            </div>

            {/* Form */}
            <form onSubmit={handleReviewSubmit} className="space-y-5">
              {/* Star Selector */}
              <div className="space-y-2">
                <label className="text-xs font-bold text-gray-700 block">Your Rating</label>
                <div className="flex items-center gap-1.5 py-1">
                  {[1, 2, 3, 4, 5].map((star) => (
                    <button
                      key={star}
                      type="button"
                      onClick={() => setReviewRating(star)}
                      onMouseEnter={() => setReviewHoverRating(star)}
                      onMouseLeave={() => setReviewHoverRating(0)}
                      className="focus:outline-none transition-transform active:scale-90 hover:scale-110 cursor-pointer"
                    >
                      <Star
                        size={28}
                        className={`${
                          (reviewHoverRating || reviewRating) >= star 
                            ? 'fill-amber-400 text-amber-400' 
                            : 'text-gray-200'
                        } transition-colors`}
                      />
                    </button>
                  ))}
                  <span className="text-sm font-extrabold text-gray-500 ml-2">({reviewRating}/5)</span>
                </div>
              </div>

              {/* Comment Field */}
              <div className="space-y-2">
                <label className="text-xs font-bold text-gray-700 block">Review Comment</label>
                <textarea
                  value={reviewComment}
                  onChange={(e) => setReviewComment(e.target.value)}
                  placeholder="Tell us about the property condition, landlord support, neighborhood amenities, etc..."
                  rows={4}
                  maxLength={1000}
                  className="w-full rounded-2xl border border-gray-200 p-4 text-xs font-semibold focus:border-primary outline-none resize-none bg-slate-50 shadow-inner"
                ></textarea>
                <span className="text-[10px] text-gray-400 font-bold block text-right">
                  {reviewComment.length}/1000 characters
                </span>
              </div>

              {/* Actions */}
              <div className="flex items-center gap-3 pt-2">
                <button
                  type="button"
                  onClick={() => setShowReviewModal(false)}
                  className="flex-1 py-3 bg-gray-100 hover:bg-gray-200 text-gray-700 font-bold text-xs rounded-xl transition-colors cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSubmittingReview}
                  className="flex-1 py-3 bg-primary hover:bg-blue-700 disabled:opacity-50 text-white font-bold text-xs rounded-xl transition-colors shadow-md flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  {isSubmittingReview ? (
                    <>
                      <Loader2 size={14} className="animate-spin" /> Saving...
                    </>
                  ) : (
                    reviewToEdit ? 'Save Changes' : 'Submit Review'
                  )}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

    </div>
  );
};

export default MyBookings;
