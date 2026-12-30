import React, { useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import { useFavorites } from '../../hooks/useFavorites';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';
import {
  MapPin, Star, BedDouble, Bath, DoorClosed, Maximize, Heart,
  Wifi, Snowflake, Dumbbell, Shield, Compass, Calendar,
  ChevronRight, Train, CheckCircle2, ChevronLeft, Layout,
  Layers, GlassWater, Hammer, Sparkles, Building, Lock, Eye,
  X, Paperclip, Send, MessageSquare, Loader2
} from 'lucide-react';
import subscriptionService from '../../api/services/subscriptionService';
import enquiryService from '../../api/services/enquiryService';
import useAuth from '../../hooks/useAuth';
import toast from 'react-hot-toast';
import PropertyCard from '../../components/website/PropertyCard';
import PropertyBreadcrumb from '../../components/website/PropertyBreadcrumb';
import getImageUrl from '../../utils/imageUtils';
import { formatFurnishing } from '../../utils/propertyUtils';
import { MapContainer, TileLayer, Marker, Popup } from 'react-leaflet';
import L from 'leaflet';
import mapPinIcon from '../../assets/icons/property-location.png';

// Configure Leaflet custom marker icon
const customMapIcon = L.icon({
  iconUrl: mapPinIcon || 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  iconSize: [36, 36],
  iconAnchor: [18, 36],
  popupAnchor: [0, -36],
});

/* ─── Shimmer Skeleton Loader for Property Details ─── */
const PropertyDetailSkeleton = () => (
  <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-20 animate-pulse">
    <div className="max-w-[1400px] mx-auto px-6 lg:px-16 pt-6">
      <div className="h-4 w-48 bg-gray-200 rounded mb-6"></div>
    </div>
    <div className="max-w-[1400px] mx-auto px-6 lg:px-16 grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
      <div className="lg:col-span-8 space-y-8">
        <div className="bg-white rounded-2xl border border-gray-100 p-4 space-y-4">
          <div className="w-full aspect-[16/9] bg-gray-200 rounded-xl"></div>
          <div className="grid grid-cols-6 gap-3">
            {[...Array(6)].map((_, i) => (
              <div key={i} className="aspect-[4/3] bg-gray-200 rounded-lg"></div>
            ))}
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-gray-100 p-8 space-y-4">
          <div className="h-8 w-2/3 bg-gray-200 rounded"></div>
          <div className="h-4 w-1/3 bg-gray-200 rounded"></div>
          <div className="h-12 bg-gray-100 rounded-lg mt-6"></div>
        </div>
      </div>
      <div className="lg:col-span-4 space-y-6">
        <div className="bg-white rounded-2xl border border-gray-100 p-6 h-48"></div>
        <div className="bg-white rounded-2xl border border-gray-100 p-6 h-64"></div>
      </div>
    </div>
  </div>
);

const PropertyDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user } = useAuth();
  const isAuthenticated = !!user;
  const { isFavorited: checkIsFavorited, toggleFavorite, isToggling } = useFavorites();
  const [activeImageIndex, setActiveImageIndex] = useState(0);
  const [showFullDesc, setShowFullDesc] = useState(false);
  const [mapStyle, setMapStyle] = useState('street');
  const mapRef = useRef(null);

  // Enquiry Modal States
  const [showEnquiryModal, setShowEnquiryModal] = useState(false);
  const [enquiryContent, setEnquiryContent] = useState('');
  const [enquiryFile, setEnquiryFile] = useState(null);
  const [isSubmittingEnquiry, setIsSubmittingEnquiry] = useState(false);

  // Fetch Property Details
  const {
    data: listingResponse,
    isLoading,
    isError,
    error,
    isFetching: isFetchingProperty,
    refetch: refetchProperty
  } = useQuery({
    queryKey: ['propertyDetail', id, user?.id],
    queryFn: async () => {
      const res = await listingService.getListingDetails(id);
      return res.data || res;
    },
    enabled: !!id,
    staleTime: 0,
  });

  const rawProperty = listingResponse || {};
  const targetListingId = rawProperty.listingId || rawProperty.id || id;

  // Increment Property View Count using TanStack Query (Keyed on URL parameter id to execute exactly ONCE per page load)
  useQuery({
    queryKey: ['incrementListingView', id],
    queryFn: async () => {
      if (!id) return null;
      const res = await listingService.incrementViewsCount(id);
      return res.data || res;
    },
    enabled: !!id,
    staleTime: 10 * 60 * 1000, // 10 mins cache so opening same property repeatedly doesn't re-trigger API
    gcTime: 15 * 60 * 1000,
    refetchOnWindowFocus: false,
    refetchOnMount: false,
    refetchOnReconnect: false,
    retry: false,
  });

  // Fetch User's Active Subscription Plan to unlock contact info
  const { data: activeSubRes } = useQuery({
    queryKey: ['myActiveSubscription', user?.id],
    queryFn: async () => {
      if (!user?.id) return null;
      try {
        const res = await subscriptionService.getMyActiveSubscription();
        return res?.data || null;
      } catch (e) {
        return null;
      }
    },
    enabled: !!user?.id,
    staleTime: 5 * 60 * 1000,
  });

  const hasActivePlan = Boolean(
    activeSubRes && (activeSubRes.status === 'ACTIVE' || activeSubRes.status === 'active')
  );

  // Fetch Related / Recommended Properties
  const { data: relatedResponse } = useQuery({
    queryKey: ['relatedProperties', listingResponse?.city],
    queryFn: async () => {
      const res = await listingService.getListings({
        city: listingResponse?.city,
        limit: 5
      });
      return res.data?.items || res.items || res.data || [];
    },
    enabled: !!listingResponse?.city,
    staleTime: 5 * 60 * 1000,
  });

  if (isLoading) {
    return <PropertyDetailSkeleton />;
  }

  if (isError || !listingResponse) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md">
          <Building className="w-16 h-16 text-gray-300 mx-auto mb-4" />
          <h2 className="text-xl font-bold text-gray-900 mb-2">Property Not Found</h2>
          <p className="text-gray-500 text-sm mb-6">
            {error?.message || 'The property you are looking for does not exist or has been removed.'}
          </p>
          <button
            onClick={() => navigate(ROUTES.Entry)}
            className="bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 transition-colors"
          >
            Back to Home
          </button>
        </div>
      </div>
    );
  }

  const isLandlord = Boolean(user && String(user.role).toLowerCase() === 'landlord');
  const isFavorited = user?.id ? (checkIsFavorited(targetListingId) || rawProperty.isFavorited || rawProperty.isFavorite || false) : false;

  const handleFavoriteToggle = async () => {
    try {
      await toggleFavorite(targetListingId);
    } catch (err) {
      console.error('Error toggling favorite:', err);
    }
  };

  const handleReserveClick = () => {
    if (!isAuthenticated) {
      toast.error("Please log in to reserve properties.");
      navigate(ROUTES.Login);
      return;
    }
    if (isLandlord) {
      toast.error("Landlords cannot reserve properties. Please log in with a tenant account.");
      return;
    }
    if (!hasActivePlan) {
      toast.error("You need an active subscription plan to reserve properties. Please purchase a plan first.");
      return;
    }
    navigate(ROUTES.Reserve.replace(':id', rawProperty.listingId || rawProperty.id || id));
  };

  // Image formatting helper
  const formatImageUrl = (img) => getImageUrl(img);

  const imagesList = Array.isArray(rawProperty.images) && rawProperty.images.length > 0
    ? rawProperty.images.map(formatImageUrl)
    : [getImageUrl(rawProperty.images || rawProperty.image || rawProperty.imageUrl)];

  const mainImage = imagesList[activeImageIndex] || imagesList[0] || dummyPic;

  const title = rawProperty.title || 'Untitled Property';
  const location = [rawProperty.address1, rawProperty.address2, rawProperty.locality, rawProperty.city, rawProperty.state, rawProperty.pincode, rawProperty.country]
    .filter(Boolean)
    .join(', ') || 'Location not specified';

  const price = rawProperty.rentPrice || 0;
  const priceUnit = rawProperty.rentPriceUnit
    ? `/${rawProperty.rentPriceUnit.replace('per_', '')}`
    : '/month';
  const securityDeposit = rawProperty.securityDeposit ? `XAF ${Number(rawProperty.securityDeposit).toLocaleString()}` : 'N/A';

  const status = rawProperty.isBooked ? 'Booked' : (rawProperty.status || 'Available');
  const rawStayType = rawProperty.stayType || '';
  const isShortStay = String(rawStayType).toLowerCase().includes('short');
  const stayType = rawProperty.stayType ? rawProperty.stayType.replace('_', ' ').toUpperCase() : null;
  const propertyTypeName = rawProperty.propertyType?.name || rawProperty.propertyTypeName || null;
  const listingTypeName = rawProperty.listingType?.name || rawProperty.listingTypeName || null;

  // Handle Create Enquiry Submit
  const handleEnquirySubmit = async (e) => {
    e.preventDefault();
    if (!enquiryContent.trim()) {
      toast.error('Please enter your enquiry message.');
      return;
    }
    setIsSubmittingEnquiry(true);
    try {
      const formData = new FormData();
      formData.append('listingId', targetListingId);
      formData.append('content', enquiryContent.trim());
      if (enquiryFile) {
        formData.append('chat_attachment', enquiryFile);
      }
      const res = await enquiryService.createEnquiry(formData);
      if (res?.data || res?.success) {
        toast.success('Enquiry sent successfully to the landlord!');
        setShowEnquiryModal(false);
        setEnquiryContent('');
        setEnquiryFile(null);
        const enquiryId = res?.data?.enquiry?.id;
        navigate(enquiryId ? `${ROUTES.MyConversations}?enquiry=${encodeURIComponent(enquiryId)}` : ROUTES.MyConversations);
      }
    } catch (err) {
      console.error('Failed to create enquiry:', err);
      if (err?.response?.data?.message?.includes('Already enquired for this property')) {
        await refetchProperty();
        setShowEnquiryModal(false);
      }
      toast.error(err?.response?.data?.message || err?.message || 'Failed to send enquiry.');
    } finally {
      setIsSubmittingEnquiry(false);
    }
  };

  const beds = rawProperty.roomDetails || 'N/A';
  const baths = rawProperty.bathrooms ? `${rawProperty.bathrooms} Bath` : 'N/A';
  const furnished = formatFurnishing(rawProperty.furnishingStatus);
  const sqft = rawProperty.propertyArea ? `${rawProperty.propertyArea} ${rawProperty.propertyUnit || 'sqft'}` : 'N/A';

  const availableFromDate = rawProperty.availableFrom
    ? new Date(rawProperty.availableFrom).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' })
    : 'Immediate';

  const viewsCount = rawProperty.viewsCount || 0;
  const favCount = rawProperty.favCount || 0;
  const enquiriesCount = rawProperty.enquiriesCount || 0;

  // Extract latitude and longitude from backend listing data
  const propertyLat = parseFloat(rawProperty.latitude1 ?? rawProperty.latitude ?? rawProperty.lat);
  const propertyLng = parseFloat(rawProperty.longitude1 ?? rawProperty.longitude ?? rawProperty.lng);
  const hasValidCoordinates = Number.isFinite(propertyLat) && Number.isFinite(propertyLng) && Math.abs(propertyLat) <= 90 && Math.abs(propertyLng) <= 180;

  const description = rawProperty.about
    ? [rawProperty.about]
    : [
      "Welcome to this beautifully designed property offering modern comfort, convenient amenities, and a prime location."
    ];

  const owner = rawProperty.owner || rawProperty.landlord || rawProperty.User || {};
  const landlordName = owner.name || owner.fullName || owner.username || 'Property Owner';
  const landlordAvatar = formatImageUrl(owner.profilePicUrl || owner.profilePic || owner.avatar);
  const landlordPhone = owner.mobile || owner.phone || owner.phoneNumber || 'N/A';
  const landlordEmail = owner.email || '';
  const landlordRating = owner.rating || owner.averageRating || rawProperty.averageRating || '5.0';
  const landlordReviewsCount = owner.reviewsCount || owner.totalReviews || rawProperty.reviewsCount || 0;
  const isVerifiedLandlord = owner.isVerified !== undefined ? owner.isVerified : true;
  const memberSince = owner.createdAt
    ? new Date(owner.createdAt).toLocaleDateString('en-US', { month: 'short', year: 'numeric' })
    : 'Recently';

  const amenities = Array.isArray(rawProperty.amenities) && rawProperty.amenities.length > 0
    ? rawProperty.amenities.map((a) => ({
      name: typeof a === 'string' ? a : a.name || 'Amenity',
      icon: Sparkles
    }))
    : [];

  const transit = [
    { text: `Address: ${rawProperty.address1 || rawProperty.city || 'Prime Location'}`, icon: MapPin },
    { text: `City & State: ${[rawProperty.city, rawProperty.state, rawProperty.pincode].filter(Boolean).join(', ')}`, icon: Compass },
    { text: `Country: ${rawProperty.country || 'India'}`, icon: Train }
  ];

  // Format related properties for PropertyCard
  const relatedProperties = Array.isArray(relatedResponse)
    ? relatedResponse
      .filter((item) => String(item.id) !== String(rawProperty.id) && String(item.listingId) !== String(rawProperty.listingId))
      .map((p) => {
        const rawImg = p.images?.[0];
        return {
          id: p.id,
          listingId: p.listingId || p.id,
          title: p.title || 'Untitled Property',
          location: [p.locality, p.city].filter(Boolean).join(', ') || 'Location not specified',
          price: p.rentPrice || 0,
          rating: p.averageRating || p.rating || '5.0',
          reviews: p.reviewsCount || 0,
          beds: p.roomDetails || '1 BHK',
          baths: p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath',
          furnished: p.furnishingStatus || (p.furnished ? 'furnished' : 'unfurnished'),
          furnishingStatus: p.furnishingStatus,
          sqft: p.propertyArea || 0,
          isTopListing: p.isFeatured || false,
          image: formatImageUrl(rawImg),
        };
      })
    : [];

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-16 sm:pb-20 [&_.font-sans]:font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-bold]:font-semibold [&_h1]:font-semibold [&_h2]:font-semibold [&_h3]:font-semibold [&_h4]:font-semibold [&_button]:font-['Inter',sans-serif] [&_input]:font-['Inter',sans-serif] [&_textarea]:font-['Inter',sans-serif] [&_select]:font-['Inter',sans-serif]">

      <PropertyBreadcrumb title={title} />

      {/* Main Grid Content */}
      <div className="max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-16 mt-4 sm:mt-6 grid grid-cols-1 lg:grid-cols-12 gap-6 lg:gap-8 items-start">

        {/* Left Column (Details) */}
        <div className="lg:col-span-8 space-y-6 sm:space-y-8">

          {/* Photo Gallery Card */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-3 sm:p-4 overflow-hidden">
            {/* Large Main Display */}
            <div className="relative aspect-[4/3] sm:aspect-[16/9] w-full rounded-xl overflow-hidden group">
              <img
                src={mainImage}
                alt={title}
                onError={(e) => {
                  e.target.onerror = null;
                  e.target.src = dummyPic;
                }}
                className="w-full h-full object-contain bg-slate-100"
              />
              <button
                onClick={handleFavoriteToggle}
                disabled={isToggling}
                title={isFavorited ? "Remove from favorites" : "Add to favorites"}
                className="absolute top-3 right-3 sm:top-4 sm:right-4 bg-white/90 backdrop-blur-xs p-2 sm:p-2.5 rounded-full shadow-md hover:scale-110 transition-transform z-10 cursor-pointer"
              >
                <Heart
                  size={18}
                  className={`transition-colors ${isFavorited ? 'fill-red-500 text-red-500' : 'text-gray-400 hover:text-red-500'}`}
                  strokeWidth={2}
                />
              </button>
            </div>

            {/* Thumbnail Row */}
            {imagesList.length > 1 && (
              <div className="grid grid-cols-3 sm:grid-cols-6 gap-2 sm:gap-3 mt-3 sm:mt-4">
                {imagesList.slice(0, 6).map((img, idx) => {
                  const isLast = idx === 5 && imagesList.length > 6;
                  const extraCount = imagesList.length - 6;
                  return (
                    <button
                      key={idx}
                      onClick={() => setActiveImageIndex(idx)}
                      className={`relative aspect-[4/3] rounded-lg overflow-hidden border-2 transition-all hover:opacity-90 ${activeImageIndex === idx ? 'border-primary' : 'border-transparent'
                        }`}
                    >
                      <img
                        src={img}
                        alt={`Thumbnail ${idx + 1}`}
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.src = dummyPic;
                        }}
                        className="w-full h-full object-contain bg-slate-100"
                      />
                      {isLast && (
                        <div className="absolute inset-0 bg-black/60 flex items-center justify-center text-white font-extrabold text-xs sm:text-[15px] tracking-wide">
                          +{extraCount}
                        </div>
                      )}
                    </button>
                  );
                })}
              </div>
            )}
          </div>

          {/* Title & Info Section */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 lg:p-8">
            {/* Category Badges Row */}
            <div className="flex flex-wrap items-center gap-2 mb-3">
              {stayType && (
                <span className="bg-blue-50 text-blue-700 text-[10px] sm:text-[11px] font-extrabold px-2.5 sm:px-3 py-0.5 sm:py-1 rounded-full border border-blue-100">
                  {stayType}
                </span>
              )}
              {propertyTypeName && (
                <span className="bg-purple-50 text-purple-700 text-[10px] sm:text-[11px] font-extrabold px-2.5 sm:px-3 py-0.5 sm:py-1 rounded-full border border-purple-100">
                  {propertyTypeName}
                </span>
              )}
              {listingTypeName && (
                <span className="bg-emerald-50 text-emerald-700 text-[10px] sm:text-[11px] font-extrabold px-2.5 sm:px-3 py-0.5 sm:py-1 rounded-full border border-emerald-100">
                  {listingTypeName}
                </span>
              )}
            </div>

            <div className="flex flex-col md:flex-row justify-between items-start gap-4 md:gap-6">
              <div className="min-w-0 flex-1">
                <h1 className="text-xl sm:text-2xl md:text-3xl font-extrabold text-dark tracking-tight mb-2">
                  {title}
                </h1>
                <div className="flex items-center gap-1.5 text-gray-500 text-xs sm:text-sm font-medium">
                  <MapPin size={16} className="text-gray-400 flex-shrink-0" />
                  <span>{location}</span>
                </div>
              </div>
              <div className="flex flex-wrap md:flex-col items-baseline md:items-end justify-between w-full md:w-auto md:shrink-0 gap-2 border-t md:border-t-0 border-gray-100 pt-3 md:pt-0">
                <div className="flex flex-wrap items-baseline gap-x-1 gap-y-0">
                  <span className="text-2xl sm:text-3xl font-extrabold text-dark whitespace-nowrap">XAF {Number(price).toLocaleString()}</span>
                  <span className="text-gray-500 font-semibold text-xs sm:text-sm whitespace-nowrap">{priceUnit}</span>
                </div>
                <div className="flex items-center gap-2">
                  <span className="bg-green-50 text-green-600 text-[10px] sm:text-xs font-bold px-2.5 sm:px-3 py-0.5 sm:py-1 rounded-full border border-green-200 uppercase">
                    {status}
                  </span>
                </div>
              </div>
            </div>

            {/* Detailed Backend Metadata Cards */}
            <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 sm:gap-4 bg-gray-50/80 rounded-xl p-3.5 sm:p-4 mt-6 border border-gray-100">
              <div>
                <span className="text-[10px] sm:text-[11px] font-semibold text-gray-400 uppercase tracking-wider block">Security Deposit</span>
                <span className="text-xs sm:text-sm font-extrabold text-gray-900">{securityDeposit}</span>
              </div>
              <div>
                <span className="text-[10px] sm:text-[11px] font-semibold text-gray-400 uppercase tracking-wider block">Available From</span>
                <span className="text-xs sm:text-sm font-extrabold text-gray-900">{availableFromDate}</span>
              </div>
              <div>
                <span className="text-[10px] sm:text-[11px] font-semibold text-gray-400 uppercase tracking-wider block">Listing ID</span>
                <span className="text-xs sm:text-sm font-extrabold text-blue-600 truncate block">{targetListingId}</span>
              </div>
              <div>
                <span className="text-[10px] sm:text-[11px] font-semibold text-gray-400 uppercase tracking-wider block">Views / Saved</span>
                <span className="text-xs sm:text-sm font-extrabold text-gray-900">{viewsCount} • {favCount} saved</span>
              </div>
            </div>

            {/* Quick Metrics Bar & Reserve Button */}
            <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between border-t border-gray-100 mt-6 pt-6 gap-4">
              <div className="grid grid-cols-2 sm:flex sm:flex-wrap items-center gap-4 sm:gap-6 text-gray-500 text-xs sm:text-sm font-semibold">
                <div className="flex items-center gap-2">
                  <BedDouble size={18} className="text-gray-400 shrink-0" />
                  <span>{beds}</span>
                </div>
                <div className="flex items-center gap-2">
                  <Bath size={18} className="text-gray-400 shrink-0" />
                  <span>{baths}</span>
                </div>
                <div className="flex items-center gap-2">
                  <DoorClosed size={18} className="text-gray-400 shrink-0" />
                  <span>{furnished}</span>
                </div>
                <div className="flex items-center gap-2">
                  <Maximize size={18} className="text-gray-400 shrink-0" />
                  <span>{sqft}</span>
                </div>
              </div>

              {!rawProperty.isBooked ? (
                <button
                  onClick={handleReserveClick}
                  className={`w-full sm:w-auto font-bold text-sm sm:text-[15px] px-6 sm:px-8 py-3 sm:py-3.5 rounded-xl shadow-md transition-all shrink-0 text-center ${
                    hasActivePlan && !isLandlord
                      ? 'bg-primary text-white hover:bg-blue-700 active:scale-98 cursor-pointer' 
                      : 'bg-gray-300 text-gray-500 cursor-not-allowed hover:bg-gray-300'
                  }`}
                >
                  Reserve
                </button>
              ) : (
                <span className="bg-rose-50 text-rose-600 text-xs font-extrabold px-4 py-2.5 rounded-xl border border-rose-200 uppercase tracking-wider select-none shrink-0 inline-block text-center w-full sm:w-auto">
                  Already Booked
                </span>
              )}
            </div>
          </div>

          {/* Descriptions Section */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 lg:p-8 overflow-hidden">
            <h2 className="text-base sm:text-lg font-bold text-dark mb-4">Descriptions</h2>
            <div className="text-gray-600 text-sm sm:text-[15px] leading-relaxed space-y-4 font-medium break-words overflow-wrap-anywhere">
              {description.map((paragraph, index) => {
                if (index > 0 && !showFullDesc) return null;
                return <p key={index} className="break-words max-w-full whitespace-pre-wrap [overflow-wrap:anywhere]">{paragraph}</p>;
              })}
            </div>
            {description.length > 1 && (
              <button
                onClick={() => setShowFullDesc(!showFullDesc)}
                className="text-primary hover:text-blue-700 font-bold text-xs sm:text-sm mt-4 inline-flex items-center gap-1 transition-colors"
              >
                {showFullDesc ? 'Show Less -' : 'Show More +'}
              </button>
            )}
          </div>

          {/* Amenities Section */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 lg:p-8">
            <h2 className="text-base sm:text-lg font-bold text-dark mb-4 sm:mb-6">Amenities</h2>
            <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-y-6 sm:gap-x-4">
              {amenities.map((amenity, idx) => {
                const IconComponent = amenity.icon || Sparkles;
                return (
                  <div key={idx} className="flex items-center gap-2.5 sm:gap-3 text-gray-700 font-semibold text-xs sm:text-sm">
                    <div className="p-1.5 sm:p-2 bg-gray-50 rounded-lg text-gray-500 border border-gray-100 shrink-0">
                      <IconComponent size={16} className="sm:w-[18px] sm:h-[18px]" />
                    </div>
                    <span className="truncate">{amenity.name}</span>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Location Section */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 lg:p-8">
            <h2 className="text-base sm:text-lg font-bold text-dark mb-4 sm:mb-6">Location</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6 md:gap-8 items-start">
              {/* Interactive OpenStreetMap Container */}
              <div className="relative aspect-[4/3] sm:aspect-[16/9] md:aspect-[4/3] w-full rounded-xl overflow-hidden border border-gray-200 shadow-inner z-10">
                {hasValidCoordinates ? (
                  <><MapContainer
                    key={`${propertyLat},${propertyLng}`}
                    ref={mapRef}
                    center={[propertyLat, propertyLng]}
                    zoom={14}
                    zoomControl={false}
                    scrollWheelZoom
                    className="w-full h-full"
                    style={{ height: '100%', width: '100%', minHeight: '240px', zIndex: 0 }}
                  >
                    {mapStyle === 'street' ? <TileLayer attribution="&copy; OpenStreetMap contributors" url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" maxZoom={19} /> : <TileLayer attribution="Tiles &copy; Esri" url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}" maxZoom={19} maxNativeZoom={18} />}
                    <Marker position={[propertyLat, propertyLng]} icon={customMapIcon}>
                      <Popup className="font-sans font-bold text-xs">
                        <div className="p-1">
                          <p className="font-extrabold text-gray-900">{title}</p>
                          <p className="text-gray-500 font-medium text-[11px] mt-0.5">{location}</p>
                        </div>
                      </Popup>
                    </Marker>
                  </MapContainer><div className="absolute left-3 top-3 z-10 flex flex-col overflow-hidden rounded-lg border border-gray-200 bg-white shadow-md"><button type="button" aria-label="Zoom in" onClick={() => mapRef.current?.zoomIn()} className="h-9 w-9 text-xl font-semibold text-gray-700 hover:bg-gray-100">+</button><button type="button" aria-label="Zoom out" onClick={() => mapRef.current?.zoomOut()} className="h-9 w-9 border-t border-gray-200 text-xl font-semibold text-gray-700 hover:bg-gray-100">−</button></div><div className="absolute right-3 top-3 z-10 flex rounded-lg border border-gray-200 bg-white p-1 shadow-md" role="group" aria-label="Map style"><button type="button" aria-pressed={mapStyle === 'street'} onClick={() => setMapStyle('street')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'street' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Map</button><button type="button" aria-pressed={mapStyle === 'satellite'} onClick={() => setMapStyle('satellite')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'satellite' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Satellite</button></div></>
                ) : (
                  <div className="w-full h-full bg-gray-100 flex flex-col items-center justify-center p-4 text-center">
                    <MapPin className="w-10 h-10 text-gray-400 mb-2" />
                    <p className="text-sm font-bold text-gray-600">Location Map Unavailable</p>
                  </div>
                )}
              </div>

              {/* Transit/Walk List */}
              <div className="space-y-4 sm:space-y-5 py-1 sm:py-2">
                {transit.map((item, idx) => {
                  const Icon = item.icon;
                  return (
                    <div key={idx} className="flex items-center gap-3 sm:gap-4 text-gray-700 font-semibold text-xs sm:text-sm">
                      <div className="p-2 bg-gray-50 rounded-lg text-gray-500 border border-gray-100 shrink-0">
                        <Icon size={18} />
                      </div>
                      <span className="break-words">{item.text}</span>
                    </div>
                  );
                })}
              </div>
            </div>
          </div>

        </div>

        {/* Right Column (Sidebar Widgets) */}
        <div className="lg:col-span-4 space-y-6">

          {/* Card 1: Contact Landlord (Hidden for Landlord role) */}
          {!isLandlord && (
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 text-center space-y-4 relative overflow-hidden">
              <h3 className="font-bold text-dark text-base sm:text-lg text-left">Contact Landlord</h3>
              <p className="text-gray-500 text-xs font-semibold text-left">
                {rawProperty.enquiryId
                  ? 'Continue your conversation with the landlord.'
                  : isShortStay
                  ? 'Interested in this short-stay property? Send an enquiry to the landlord.'
                  : 'Interested in this property? Send a Message to the landlord.'
                }
              </p>

              {isShortStay ? (
                /* Short stay: NO subscription required! Direct Send Enquiry button */
                <div className="space-y-4">
                  <button
                    onClick={() => {
                      if (!isAuthenticated || !user) {
                        toast.error('Please log in to send an enquiry.');
                        navigate(ROUTES.Login);
                        return;
                      }
                      if (rawProperty.enquiryId) {
                        navigate(`${ROUTES.MyConversations}?enquiry=${encodeURIComponent(rawProperty.enquiryId)}`);
                      } else {
                        setShowEnquiryModal(true);
                      }
                    }}
                    disabled={isFetchingProperty}
                    className="w-full bg-primary text-white font-bold text-sm sm:text-[15px] py-3 sm:py-3.5 rounded-xl shadow-md hover:bg-blue-700 active:scale-98 transition-all flex items-center justify-center gap-2 cursor-pointer"
                  >
                    <MessageSquare size={18} /> {rawProperty.enquiryId ? 'Continue Chat' : 'Send Enquiry'}
                  </button>
                  <div className="text-xs font-bold text-gray-400">
                    Quick response guaranteed by host
                  </div>
                </div>
              ) : (
                /* Long stay: Requires active subscription */
                <>
                  <div className={`space-y-4 transition-all duration-300 ${!hasActivePlan ? 'blur-sm select-none pointer-events-none' : ''}`}>
                    <button
                      onClick={() => {
                        if (!isAuthenticated || !user) {
                          toast.error('Please log in to send a message.');
                          navigate(ROUTES.Login);
                          return;
                        }
                        if (rawProperty.enquiryId) {
                          navigate(`${ROUTES.MyConversations}?enquiry=${encodeURIComponent(rawProperty.enquiryId)}`);
                        } else {
                          setShowEnquiryModal(true);
                        }
                      }}
                      disabled={isFetchingProperty}
                      className="w-full bg-primary text-white font-bold text-sm sm:text-[15px] py-3 sm:py-3.5 rounded-xl shadow-md hover:bg-blue-700 active:scale-98 transition-all flex items-center justify-center gap-2 cursor-pointer"
                    >
                      <MessageSquare size={18} /> {rawProperty.enquiryId ? 'Continue Chat' : 'Send Message'}
                    </button>
                    <div className="text-xs font-bold text-gray-400">
                      or call directly
                      <a
                        href={`tel:${landlordPhone}`}
                        className="text-primary hover:underline block text-sm mt-1 transition-colors"
                      >
                        {hasActivePlan ? landlordPhone : '+91 ••••• •••••'}
                      </a>
                    </div>
                  </div>

                  {/* Overlay when user has no active plan for long stay */}
                  {!hasActivePlan && (
                    <div className="absolute inset-0 bg-white/80 backdrop-blur-xs flex flex-col items-center justify-center p-4 sm:p-6 text-center z-20">
                      <div className="w-10 h-10 sm:w-12 sm:h-12 bg-blue-50 text-primary rounded-full flex items-center justify-center mb-2 sm:mb-3 border border-blue-100 shadow-sm">
                        <Lock size={20} className="sm:w-[22px] sm:h-[22px]" />
                      </div>
                      <h4 className="font-extrabold text-gray-900 text-xs sm:text-sm mb-1">Contact Locked</h4>
                      <p className="text-gray-500 text-xs font-semibold mb-3 sm:mb-4 leading-relaxed max-w-[220px]">
                        Purchase a valid membership plan to reveal landlord contact details & send direct messages.
                      </p>
                      <button
                        onClick={() => navigate(ROUTES.Pricing)}
                        className="bg-primary text-white font-bold text-xs px-4 sm:px-5 py-2 sm:py-2.5 rounded-xl shadow-md hover:bg-blue-700 transition-all flex items-center gap-1.5 cursor-pointer"
                      >
                        Unlock Plan <ChevronRight size={14} />
                      </button>
                    </div>
                  )}
                </>
              )}
            </div>
          )}

          {/* Card 2: About the Landlord */}
          <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-4 sm:p-6 space-y-4 sm:space-y-6 relative overflow-hidden">
            <h3 className="font-bold text-dark text-base sm:text-lg">About the Landlord</h3>

            {/* Landlord Profile Details */}
            <div className="flex items-center gap-3 sm:gap-4">
              <div className={`relative shrink-0 ${!hasActivePlan ? 'blur-xs' : ''}`}>
                <img
                  src={landlordAvatar}
                  alt={landlordName}
                  onError={(e) => {
                    e.target.onerror = null;
                    e.target.src = dummyPic;
                  }}
                  className="w-12 h-12 sm:w-14 sm:h-14 rounded-full object-cover border border-gray-200"
                />
              </div>
              <div className="space-y-1 min-w-0">
                <div className="flex items-center gap-1.5 flex-wrap">
                  <h4 className={`font-extrabold text-dark text-sm sm:text-[15px] truncate ${!hasActivePlan ? 'blur-xs select-none' : ''}`}>
                    {hasActivePlan ? landlordName : landlordName.replace(/./g, '•')}
                  </h4>
                  {isVerifiedLandlord && (
                    <span className="bg-blue-50 text-primary text-[9px] sm:text-[10px] font-bold px-2 py-0.5 rounded-full border border-blue-100 shrink-0">
                      Verified landlord
                    </span>
                  )}
                </div>
              </div>
            </div>

            {/* Landlord Stats with Blur fallback */}
            <div className="border-t border-b border-gray-100 py-3 sm:py-4 space-y-2.5 sm:space-y-3 font-semibold text-xs text-gray-500">
              <div className="flex justify-between items-center gap-2">
                <span className="shrink-0">Phone :</span>
                <span className={`text-dark font-extrabold truncate ${!hasActivePlan ? 'blur-xs select-none' : ''}`}>
                  {hasActivePlan ? landlordPhone : '+91 ••••• •••••'}
                </span>
              </div>
              {landlordEmail && (
                <div className="flex justify-between items-center gap-2">
                  <span className="shrink-0">Email :</span>
                  <span className={`text-dark font-extrabold max-w-[140px] sm:max-w-[160px] truncate ${!hasActivePlan ? 'blur-xs select-none' : ''}`} title={hasActivePlan ? landlordEmail : 'Hidden'}>
                    {hasActivePlan ? landlordEmail : '••••••••@gmail.com'}
                  </span>
                </div>
              )}
              <div className="flex justify-between items-center gap-2">
                <span className="shrink-0">Member Since :</span>
                <span className="text-dark font-extrabold shrink-0">{memberSince}</span>
              </div>
            </div>

            {!hasActivePlan ? (
              <button
                onClick={() => navigate(ROUTES.Pricing)}
                className="w-full bg-blue-50 hover:bg-blue-100 text-primary font-bold text-xs py-2.5 sm:py-3 rounded-xl border border-blue-100 transition-colors flex items-center justify-center gap-2"
              >
                <Lock size={14} /> Buy Plan to Reveal Details
              </button>
            ) : (
              <Link to={ROUTES.Browse} className="text-primary hover:underline block text-center font-bold text-xs sm:text-sm transition-colors">
                View all Properties
              </Link>
            )}
          </div>

        </div>

      </div>

      {/* Related Properties Section */}
      {relatedProperties.length > 0 && (
        <div className="max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-16 mt-10 sm:mt-16 space-y-6 sm:space-y-8">
          <h2 className="text-xl sm:text-2xl font-extrabold text-dark">Related Properties</h2>

          {/* Responsive Scrolling container */}
          <div
            className="flex overflow-x-auto gap-4 sm:gap-5 pb-4 sm:pb-6 -mx-4 px-4 sm:mx-0 sm:px-0 snap-x snap-mandatory scroll-smooth no-scrollbar"
            style={{ scrollbarWidth: 'none', msOverflowStyle: 'none' }}
          >
            <style dangerouslySetInnerHTML={{
              __html: `
              .no-scrollbar::-webkit-scrollbar { display: none; }
            `}} />
            {relatedProperties.map((property) => (
              <div key={property.id} className="snap-center shrink-0 w-[260px] sm:w-[300px] md:w-[calc(33.33%-14px)] lg:w-[calc(25%-15px)] xl:w-[calc(20%-16px)]">
                <PropertyCard property={property} />
              </div>
            ))}
          </div>
        </div>
      )}
      {/* Send Enquiry Modal */}
      {showEnquiryModal && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4 z-[99999] animate-in fade-in duration-200">
          <div className="bg-white rounded-2xl max-w-lg w-[95%] sm:w-full p-4 sm:p-6 shadow-2xl relative border border-gray-100 space-y-4 sm:space-y-5 animate-in zoom-in-95 duration-200">
            
            {/* Modal Header */}
            <div className="flex items-start justify-between border-b border-gray-100 pb-4">
              <div>
                <h3 className="text-lg font-extrabold text-gray-900">
                  {isShortStay ? 'Send Property Enquiry' : 'Message Landlord'}
                </h3>
                <p className="text-xs text-gray-500 font-medium mt-0.5 line-clamp-1">
                  Property: <span className="font-bold text-gray-800">{title}</span>
                </p>
              </div>
              <button
                type="button"
                onClick={() => {
                  setShowEnquiryModal(false);
                  setEnquiryContent('');
                  setEnquiryFile(null);
                }}
                className="text-gray-400 hover:text-gray-600 p-1 rounded-full hover:bg-gray-100 transition-colors"
              >
                <X size={20} />
              </button>
            </div>

            {/* Modal Form */}
            <form onSubmit={handleEnquirySubmit} className="space-y-4">
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-1.5">
                  Your Message / Enquiry <span className="text-red-500">*</span>
                </label>
                <textarea
                  rows={4}
                  required
                  value={enquiryContent}
                  onChange={(e) => setEnquiryContent(e.target.value)}
                  placeholder={
                    isShortStay
                      ? "Hi, I'm interested in booking this short-stay property. I'd like to check availability and ask a few details..."
                      : "Hi, I am interested in your property for rental..."
                  }
                  className="w-full p-3.5 text-sm rounded-xl border border-gray-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none resize-none transition-all font-medium text-gray-800"
                />
              </div>

              {/* Optional File Attachment */}
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-1.5">
                  Attachment (Optional)
                </label>
                <div className="flex items-center gap-3">
                  <label className="flex items-center gap-2 px-4 py-2.5 bg-gray-50 hover:bg-gray-100 border border-gray-200 rounded-xl cursor-pointer text-xs font-bold text-gray-700 transition-colors">
                    <Paperclip size={15} className="text-gray-500" />
                    <span>{enquiryFile ? 'Change Attachment' : 'Attach Document/Image'}</span>
                    <input
                      type="file"
                      accept="image/*,.pdf,.doc,.docx"
                      onChange={(e) => {
                        if (e.target.files && e.target.files[0]) {
                          setEnquiryFile(e.target.files[0]);
                        }
                      }}
                      className="hidden"
                    />
                  </label>
                  {enquiryFile && (
                    <div className="flex items-center gap-2 text-xs font-bold text-blue-600 bg-blue-50 px-3 py-1.5 rounded-lg border border-blue-100 max-w-[220px] truncate">
                      <span className="truncate">{enquiryFile.name}</span>
                      <button
                        type="button"
                        onClick={() => setEnquiryFile(null)}
                        className="text-gray-400 hover:text-red-500"
                      >
                        <X size={14} />
                      </button>
                    </div>
                  )}
                </div>
              </div>

              {/* Action Buttons */}
              <div className="flex items-center justify-end gap-3 border-t border-gray-100 pt-4 mt-2">
                <button
                  type="button"
                  onClick={() => {
                    setShowEnquiryModal(false);
                    setEnquiryContent('');
                    setEnquiryFile(null);
                  }}
                  disabled={isSubmittingEnquiry}
                  className="px-5 py-2.5 text-xs font-bold text-gray-600 hover:bg-gray-100 rounded-xl transition-colors"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSubmittingEnquiry}
                  className="px-6 py-2.5 bg-primary text-white text-xs font-extrabold rounded-xl shadow-md hover:bg-blue-700 active:scale-98 transition-all flex items-center gap-2 disabled:opacity-50 cursor-pointer"
                >
                  {isSubmittingEnquiry ? (
                    <>
                      <Loader2 size={16} className="animate-spin" /> Sending...
                    </>
                  ) : (
                    <>
                      <Send size={15} /> Send Enquiry
                    </>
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

export default PropertyDetail;

