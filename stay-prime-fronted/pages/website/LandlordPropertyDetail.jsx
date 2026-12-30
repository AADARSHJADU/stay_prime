import React, { useState } from 'react';
import { useParams, Link, useNavigate, useSearchParams } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  ChevronRight, ChevronLeft, MapPin, Eye, Heart, Archive, RefreshCw, CheckCircle, Clock, XCircle, ArrowLeft, Calendar, ShieldCheck, DollarSign, Building, User, Mail, Phone, Star, Tag, Home, Bed, Bath, Maximize2, MessageSquare, Zap
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import useAuth from '../../hooks/useAuth';
import dummyPic from '../../assets/images/dummy-pic.png';
import config from '../../config/env';
import { toast } from 'react-hot-toast';
import { formatFurnishing } from '../../utils/propertyUtils';

const LandlordPropertyDetail = () => {
  const { id } = useParams();
  const [searchParams] = useSearchParams();
  const returnTab = searchParams.get('tab') || 'all';
  const returnPurpose = searchParams.get('purpose');
  const backToListings = `${ROUTES.MyListings}?tab=${encodeURIComponent(returnTab)}${returnPurpose === 'sale' ? '&purpose=sale' : ''}`;
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();
  const [activeImageIndex, setActiveImageIndex] = useState(0);

  const isLandlord = isAuthenticated && (user?.role === 'landlord' || user?.role === 'LANDLORD');

  // Fetch Landlord Listing Details from Landlord Endpoint GET /landlord/listings/:listingId
  const {
    data: listingData,
    isLoading,
    isError,
    error,
    refetch
  } = useQuery({
    queryKey: ['landlordPropertyDetail', id],
    queryFn: async () => {
      const res = await listingService.getLandlordListingDetails(id);
      return res?.data || res;
    },
    enabled: !!id && isLandlord,
    staleTime: 2 * 60 * 1000,
  });

  // Archive / Unarchive Mutation
  const archiveMutation = useMutation({
    mutationFn: async (isArchived) => {
      return await listingService.toggleArchiveListing(id, isArchived);
    },
    onSuccess: (res, isArchived) => {
      const statusText = isArchived ? 'archived' : 'unarchived';
      toast.success(`Property successfully ${statusText}!`);
      queryClient.invalidateQueries(['landlordPropertyDetail', id]);
      queryClient.invalidateQueries(['myLandlordListings']);
    },
    onError: (err) => {
      toast.error(err?.response?.data?.message || err?.message || 'Failed to update property archive status');
    }
  });

  // Fetch Recent Enquiries for this listing from GET /enquiries
  const { data: enquiriesRes, isLoading: isEnquiriesLoading } = useQuery({
    queryKey: ['landlordListingEnquiries', id],
    queryFn: async () => {
      const res = await listingService.getLandlordEnquiries({ listingId: id });
      return res?.data || res;
    },
    enabled: !!id && isLandlord,
    staleTime: 2 * 60 * 1000,
  });

  const enquiriesList = enquiriesRes?.items || enquiriesRes?.data?.items || (Array.isArray(enquiriesRes) ? enquiriesRes : []);

  // Fetch Reviews for this listing from GET /tenant/listings/:listingId/reviews
  const { data: reviewsRes, isLoading: isReviewsLoading } = useQuery({
    queryKey: ['landlordListingReviews', id],
    queryFn: async () => {
      const res = await listingService.getListingReviews(id);
      return res?.data || res;
    },
    enabled: !!id && isLandlord && listingData?.purpose !== 'sale',
    staleTime: 2 * 60 * 1000,
  });

  const reviewsList = reviewsRes?.items || reviewsRes?.reviews || (Array.isArray(reviewsRes) ? reviewsRes : []);

  if (!isAuthenticated || !isLandlord) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-16 px-4 bg-gray-50/50">
        <div className="bg-white p-6 sm:p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md w-full">
          <Building className="w-12 h-12 text-primary mx-auto mb-3" />
          <h2 className="text-lg sm:text-xl font-bold text-gray-900 mb-2">Landlord Access Only</h2>
          <p className="text-gray-500 text-xs sm:text-sm mb-4">Please log in with a landlord account to view listing details.</p>
          <button
            onClick={() => navigate(ROUTES.Login)}
            className="w-full bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 transition-colors shadow-md cursor-pointer"
          >
            Log In Now
          </button>
        </div>
      </div>
    );
  }

  if (isLoading) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center gap-3">
        <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-b-2 border-primary"></div>
        <span className="text-xs sm:text-sm font-semibold text-gray-500">Loading Property Details...</span>
      </div>
    );
  }

  if (isError || !listingData) {
    return (
      <div className="max-w-[1200px] mx-auto py-16 px-4 sm:px-6 text-center">
        <div className="bg-white p-8 rounded-2xl border border-gray-200 shadow-sm max-w-lg mx-auto space-y-4">
          <Building className="w-12 h-12 text-rose-500 mx-auto" />
          <h2 className="text-lg sm:text-2xl font-bold text-gray-900">Property Details Not Found</h2>
          <p className="text-gray-500 text-xs sm:text-sm">{error?.message || 'Could not load listing details.'}</p>
          <Link to={backToListings} className="inline-block bg-primary text-white font-bold text-xs sm:text-sm px-6 py-3 rounded-xl shadow-md hover:bg-blue-700 transition-colors">
            Back to My Listings
          </Link>
        </div>
      </div>
    );
  }

  const images = listingData.images && listingData.images.length > 0 ? listingData.images : [];
  const formatImgUrl = (img) => {
    if (!img) return dummyPic;
    const url = typeof img === 'string' ? img : (img.imageUrl || img.url);
    if (!url) return dummyPic;
    if (url.startsWith('http')) return url;
    const cleanPath = url.startsWith('/uploads') ? url.slice(8) : (url.startsWith('uploads') ? url.slice(7) : url);
    return `${config.uploadsUrl}${cleanPath.startsWith('/') ? '' : '/'}${cleanPath}`;
  };

  const currentImage = images[activeImageIndex] ? formatImgUrl(images[activeImageIndex]) : dummyPic;
  const status = (listingData.status || 'AVAILABLE').toUpperCase();
  const isArchived = listingData.isArchived;
  const isSale = listingData.purpose === 'sale';
  const isBooked = listingData.isBooked;
  const isActivelyBoosted = Boolean(
    listingData.isActivelyBoosted !== undefined
      ? listingData.isActivelyBoosted
      : (listingData.boostExpiresAt && new Date(listingData.boostExpiresAt) > new Date())
  );
  const boostDaysLeft = isActivelyBoosted && listingData.boostExpiresAt
    ? Math.max(1, Math.ceil((new Date(listingData.boostExpiresAt) - new Date()) / (1000 * 60 * 60 * 24)))
    : 0;
  const canBoost = !isArchived && (status === 'APPROVED' || status === 'AVAILABLE') && (isSale ? listingData.saleStatus !== 'sold' : !isBooked) && !isActivelyBoosted;
  const parseList = (value) => { if (Array.isArray(value)) return value; try { const parsed = JSON.parse(value); return Array.isArray(parsed) ? parsed : []; } catch { return []; } };
  const utilities = parseList(listingData.utilities);
  const downloadDocument = async (document) => {
    try {
      const blob = await listingService.getSaleDocument(listingData.listingId || id, document.id);
      const url = URL.createObjectURL(blob);
      const link = window.document.createElement('a');
      link.href = url;
      link.download = document.originalName || 'ownership-document';
      window.document.body.appendChild(link);
      link.click();
      link.remove();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (error) {
      toast.error('Could not download the ownership document.');
    }
  };

  const handleNextImage = () => {
    if (images.length > 1) {
      setActiveImageIndex((prev) => (prev + 1) % images.length);
    }
  };

  const handlePrevImage = () => {
    if (images.length > 1) {
      setActiveImageIndex((prev) => (prev - 1 + images.length) % images.length);
    }
  };

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-16 sm:pb-24">
      {/* Header Bar */}
      <div className="bg-white border-b border-gray-200 py-4 sm:py-6 px-4 sm:px-6 lg:px-12 shadow-2xs">
        <div className="max-w-[1200px] mx-auto flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div className="space-y-1.5 min-w-0">
            <Link to={backToListings} className="inline-flex items-center gap-1.5 text-xs font-bold text-gray-500 hover:text-primary transition-colors">
              <ArrowLeft size={14} className="shrink-0" />
              <span>Back to My Listings</span>
            </Link>
            <h1 className="text-lg sm:text-2xl md:text-3xl font-extrabold text-gray-900 tracking-tight leading-snug break-words">
              {listingData.title}
            </h1>
            <div className="flex items-center gap-2 text-xs text-gray-500 flex-wrap">
              <span>Listing ID: <span className="font-mono font-bold text-gray-800">#{listingData.listingId || id}</span></span>
              <span>•</span>
              <span className="flex items-center gap-1 text-gray-600 font-medium truncate">
                <MapPin size={13} className="text-gray-400 shrink-0" />
                {[listingData.address1, listingData.city, listingData.state].filter(Boolean).join(', ') || 'Location N/A'}
              </span>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2.5 shrink-0 self-start md:self-auto w-full sm:w-auto">
            {canBoost && (
              <Link
                to={`${ROUTES.Pricing}?tab=landlords&listingId=${encodeURIComponent(listingData.listingId || id)}`}
                className="font-bold text-xs sm:text-sm px-4 sm:px-5 py-2.5 rounded-xl bg-amber-500 text-white hover:bg-amber-600 inline-flex items-center gap-1.5"
              >
                <Zap size={15} className="fill-white" />
                <span>Boost Property</span>
              </Link>
            )}
            <Link to={(isSale ? ROUTES.LandlordEditSale : ROUTES.LandlordEditProperty).replace(':id', encodeURIComponent(listingData.listingId || id))} className="font-bold text-xs sm:text-sm px-4 sm:px-5 py-2.5 rounded-xl bg-primary text-white hover:bg-blue-700">Edit Listing</Link>
            <button
              onClick={() => archiveMutation.mutate(!isArchived)}
              disabled={archiveMutation.isPending}
              className={`flex-1 sm:flex-none font-bold text-xs sm:text-sm px-4 sm:px-5 py-2.5 rounded-xl border transition-all flex items-center justify-center gap-2 cursor-pointer whitespace-nowrap ${isArchived
                  ? 'bg-emerald-50 text-emerald-700 border-emerald-200 hover:bg-emerald-100'
                  : 'bg-gray-100 text-gray-700 border-gray-200 hover:bg-gray-200'
                }`}
            >
              <Archive size={16} className="shrink-0" />
              <span>{isArchived ? 'Unarchive Listing' : 'Archive Listing'}</span>
            </button>
          </div>
        </div>
      </div>

      <div className="max-w-[1200px] mx-auto px-4 sm:px-6 lg:px-12 pt-6 sm:pt-8 space-y-6 sm:space-y-8">
        {isActivelyBoosted && (
          <div className="bg-amber-50 border border-amber-200 rounded-2xl p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-amber-500 text-white flex items-center justify-center shrink-0">
                <Zap size={20} className="fill-white" />
              </div>
              <div>
                <p className="font-extrabold text-amber-950 text-sm">
                  Property Boost Active{listingData.boostPlan?.name ? ` — ${listingData.boostPlan.name}` : ''}
                </p>
                <p className="text-xs font-medium text-amber-800">
                  Showing first on website until{' '}
                  {new Date(listingData.boostExpiresAt).toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' })}
                  {boostDaysLeft > 0 ? ` (${boostDaysLeft} day${boostDaysLeft > 1 ? 's' : ''} remaining)` : ''}.
                </p>
              </div>
            </div>
            <span className="self-start sm:self-auto px-3 py-1 rounded-full bg-amber-500 text-white text-[11px] font-extrabold uppercase tracking-wide">
              Boosted
            </span>
          </div>
        )}
        {/* Main Stats Cards Grid */}
        <div className="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
          <div className="bg-white p-3.5 sm:p-4 rounded-2xl border border-gray-200 shadow-2xs space-y-1">
            <span className="text-[10px] sm:text-xs font-bold text-gray-400 uppercase tracking-wider block">Status</span>
            <span className={`text-sm sm:text-base md:text-lg font-extrabold block truncate ${
              isArchived ? 'text-gray-600' : status === 'APPROVED' || status === 'AVAILABLE' ? 'text-emerald-600' : status === 'PENDING' ? 'text-amber-600' : 'text-red-600'
            }`}>
              {isArchived ? 'ARCHIVED' : status}
            </span>
          </div>

          <div className="bg-white p-3.5 sm:p-4 rounded-2xl border border-gray-200 shadow-2xs space-y-1">
            <span className="text-[10px] sm:text-xs font-bold text-gray-400 uppercase tracking-wider block">{isSale ? 'Sale Price' : 'Rent Price'}</span>
            <span className="text-sm sm:text-base md:text-lg font-extrabold text-primary block truncate">
              {isSale ? (listingData.currency || 'XAF') : 'XAF'} {Number(isSale ? listingData.salePrice || 0 : listingData.rentPrice || 0).toLocaleString()}
              {!isSale && <span className="text-[10px] sm:text-xs text-gray-400 font-semibold ml-0.5">/{({ per_day: 'day', per_week: 'week', per_month: 'month', per_year: 'year' })[listingData.rentPriceUnit] || 'month'}</span>}
            </span>
          </div>

          <div className="bg-white p-3.5 sm:p-4 rounded-2xl border border-gray-200 shadow-2xs space-y-1">
            <span className="text-[10px] sm:text-xs font-bold text-gray-400 uppercase tracking-wider block">Views Count</span>
            <span className="text-sm sm:text-base md:text-lg font-extrabold text-blue-600 block truncate">
              {listingData.viewsCount || 0} Views
            </span>
          </div>

          <div className="bg-white p-3.5 sm:p-4 rounded-2xl border border-gray-200 shadow-2xs space-y-1">
            <span className="text-[10px] sm:text-xs font-bold text-gray-400 uppercase tracking-wider block">Enquiries</span>
            <span className="text-sm sm:text-base md:text-lg font-extrabold text-purple-600 block truncate">
              {enquiriesList.length} Received
            </span>
          </div>
        </div>

        {/* Image Gallery Showcase */}
        <section className="bg-white p-4 sm:p-6 rounded-2xl border border-gray-200 shadow-2xs space-y-4" aria-label="Property photo gallery">
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-gray-100 pb-3">
            <div><h2 className="text-base sm:text-lg font-extrabold text-gray-900">Property Photos</h2><p className="mt-1 text-xs text-gray-500">{images.length ? `${images.length} photo${images.length === 1 ? '' : 's'} uploaded. Select a photo to view it above.` : 'No photos have been uploaded for this property.'}</p></div>
            {images.length > 0 && <span className="rounded-full bg-blue-50 px-3 py-1.5 text-xs font-bold text-primary">{activeImageIndex + 1} / {images.length}</span>}
          </div>
          <div className="relative h-[220px] sm:h-[380px] md:h-[440px] w-full rounded-xl overflow-hidden bg-gray-100">
            <img src={currentImage} alt={images.length ? `${listingData.title} photo ${activeImageIndex + 1}` : 'Property image unavailable'} onError={(event) => { event.currentTarget.onerror = null; event.currentTarget.src = dummyPic; }} className="w-full h-full object-cover" />
            {images.length > 1 && <>
              <button type="button" onClick={handlePrevImage} aria-label="Previous photo" className="absolute left-3 top-1/2 -translate-y-1/2 rounded-full bg-black/50 p-2.5 text-white hover:bg-black/70"><ChevronLeft size={20} /></button>
              <button type="button" onClick={handleNextImage} aria-label="Next photo" className="absolute right-3 top-1/2 -translate-y-1/2 rounded-full bg-black/50 p-2.5 text-white hover:bg-black/70"><ChevronRight size={20} /></button>
            </>}
          </div>
          {images.length > 0 && <div className="space-y-2"><p className="text-xs font-extrabold uppercase tracking-wider text-gray-500">All Photos</p><div className="grid grid-cols-3 sm:grid-cols-4 md:grid-cols-6 lg:grid-cols-8 gap-2 sm:gap-3">
            {images.map((img, idx) => <button key={img.id || idx} type="button" onClick={() => setActiveImageIndex(idx)} aria-label={`View photo ${idx + 1}`} aria-pressed={activeImageIndex === idx} className={`relative aspect-square overflow-hidden rounded-xl border-2 transition-all focus-visible:outline-2 focus-visible:outline-primary ${activeImageIndex === idx ? 'border-primary ring-2 ring-primary/20' : 'border-transparent hover:border-blue-300'}`}><img src={formatImgUrl(img)} alt={`Property photo ${idx + 1}`} onError={(event) => { event.currentTarget.onerror = null; event.currentTarget.src = dummyPic; }} className="h-full w-full object-cover" />{activeImageIndex === idx && <span className="absolute inset-x-0 bottom-0 bg-primary/90 py-1 text-[10px] font-bold text-white">Selected</span>}</button>)}
          </div></div>}
        </section>

        {/* Detailed Info Section */}
        <div className="bg-white p-4 sm:p-6 rounded-2xl border border-gray-200 shadow-2xs space-y-5 sm:space-y-6">
          <h3 className="text-base sm:text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center gap-2">
            <Building size={18} className="text-primary shrink-0" />
            <span>Property Overview & Specifications</span>
          </h3>

          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-4 sm:gap-6 text-xs sm:text-sm">
            <div className="bg-gray-50/80 border border-gray-100 p-3.5 rounded-xl space-y-1">
              <span className="text-gray-400 font-semibold text-[11px] block uppercase tracking-wider">Address</span>
              <p className="font-bold text-gray-900 leading-snug break-words">
                {[listingData.address1, listingData.city, listingData.state, listingData.pincode].filter(Boolean).join(', ') || 'N/A'}
              </p>
            </div>

            {isSale ? <>
              {[['Sale Status', (listingData.saleStatus || 'for_sale').replaceAll('_', ' ')], ['Seller Type', listingData.sellerType], ['Bedrooms', listingData.bedrooms], ['Bathrooms', listingData.bathrooms], ['Property Area', listingData.propertyArea ? `${listingData.propertyArea} ${listingData.propertyUnit || ''}` : null], ['Land Use', listingData.landUseType], ['Road Access', listingData.roadAccess], ['Utilities', utilities.join(', ')]].map(([label, value]) => <div key={label} className="bg-gray-50/80 border border-gray-100 p-3.5 rounded-xl space-y-1"><span className="text-gray-400 font-semibold text-[11px] block uppercase tracking-wider">{label}</span><p className="font-bold text-gray-900 capitalize break-words">{value !== null && value !== undefined && value !== '' ? value : 'Not provided'}</p></div>)}
            </> : <>
            <div className="bg-gray-50/80 border border-gray-100 p-3.5 rounded-xl space-y-1">
              <span className="text-gray-400 font-semibold text-[11px] block uppercase tracking-wider">Stay Type</span>
              <p className="font-bold text-gray-900 capitalize">
                {listingData.stayType?.replace('_', ' ') || 'Long Stay'}
              </p>
            </div>

            <div className="bg-gray-50/80 border border-gray-100 p-3.5 rounded-xl space-y-1">
              <span className="text-gray-400 font-semibold text-[11px] block uppercase tracking-wider">Furnishing</span>
              <p className="font-bold text-gray-900">
                {formatFurnishing(listingData.furnishingStatus)}
              </p>
            </div>

            <div className="bg-gray-50/80 border border-gray-100 p-3.5 rounded-xl space-y-1">
              <span className="text-gray-400 font-semibold text-[11px] block uppercase tracking-wider">Room Configuration</span>
              <p className="font-bold text-gray-900">
                {listingData.roomDetails || '1 BHK'}
              </p>
            </div>
            </>}
          </div>

          <div className="pt-3 border-t border-gray-100 space-y-3">
            <h4 className="font-bold text-gray-900 text-sm">Listing Details</h4>
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-3 text-xs sm:text-sm">
              {[
                ['Listing Type', listingData.listingType?.name],
                ['Property Type', listingData.propertyType?.name],
                ['Country', listingData.country],
                ['Postal Code', listingData.pincode],
                ['Property Area', listingData.propertyArea != null ? `${listingData.propertyArea} ${listingData.propertyUnit || ''}` : null],
                ['Bathrooms', listingData.bathrooms],
                ['Latitude', listingData.latitude1],
                ['Longitude', listingData.longitude1],
                ...(!isSale ? [['Security Deposit', listingData.securityDeposit != null ? `XAF ${Number(listingData.securityDeposit).toLocaleString()}` : null], ['Available From', listingData.availableFrom], ['Rent Period', listingData.rentPriceUnit?.replaceAll('_', ' ')]] : []),
              ].map(([label, value]) => <div key={label} className="rounded-xl border border-gray-100 bg-gray-50/80 p-3.5"><span className="block text-[11px] font-semibold uppercase tracking-wider text-gray-400">{label}</span><p className="mt-1 break-words font-bold text-gray-900">{value !== null && value !== undefined && value !== '' ? value : 'Not provided'}</p></div>)}
            </div>
          </div>
          <div className="pt-3 border-t border-gray-100 space-y-3"><h4 className="font-bold text-gray-900 text-sm">Amenities</h4>{listingData.amenities?.length ? <div className="flex flex-wrap gap-2">{listingData.amenities.map((amenity) => <span key={amenity.id} className="rounded-full border border-blue-100 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-700">{amenity.name}</span>)}</div> : <p className="text-xs text-gray-500">No amenities selected.</p>}</div>
          {isSale && <div className="pt-3 border-t border-gray-100 space-y-3"><h4 className="font-bold text-gray-900 text-sm">Ownership Documents <span className="text-xs font-normal text-gray-500">(private)</span></h4>{listingData.saleDocuments?.length ? <div className="space-y-2">{listingData.saleDocuments.map((document) => <div key={document.id} className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-gray-200 bg-gray-50 p-3"><span className="break-all text-xs font-semibold text-gray-700">{document.originalName}</span><button type="button" onClick={() => downloadDocument(document)} className="rounded-lg bg-white px-3 py-2 text-xs font-bold text-primary border border-gray-200 hover:bg-blue-50">Download</button></div>)}</div> : <p className="text-xs text-gray-500">No ownership document uploaded.</p>}</div>}
          {isSale && listingData.titleSurveyInfo && <div className="pt-2 border-t border-gray-100"><h4 className="font-bold text-gray-900 text-xs sm:text-sm">Title / Survey Information</h4><p className="mt-2 text-sm text-gray-600 whitespace-pre-wrap">{listingData.titleSurveyInfo}</p></div>}
          {isSale && listingData.rejectionReason && <p className="text-sm font-semibold text-red-600">Rejection reason: {listingData.rejectionReason}</p>}
          {isSale && listingData.videoUrl && <a href={listingData.videoUrl} target="_blank" rel="noreferrer" className="text-sm font-bold text-primary underline">Watch property video</a>}
          <div className="pt-2 border-t border-gray-100 space-y-2">
            <h4 className="font-bold text-gray-900 text-xs sm:text-sm">Description</h4>
            <p className="text-gray-600 text-xs sm:text-sm leading-relaxed whitespace-pre-wrap break-words [overflow-wrap:anywhere] bg-gray-50/50 p-4 rounded-xl border border-gray-100">
              {listingData.about || 'No description provided for this listing.'}
            </p>
          </div>
        </div>

        {/* Recent Enquiries Received Section */}
        <div className="bg-white p-4 sm:p-6 rounded-2xl border border-gray-200 shadow-2xs space-y-4">
          <div className="flex items-center justify-between border-b pb-3">
            <h3 className="text-base sm:text-lg font-extrabold text-gray-900 flex items-center gap-2">
              <MessageSquare size={18} className="text-purple-600 shrink-0" />
              <span>Recent Enquiries Received ({enquiriesList.length})</span>
            </h3>
          </div>

          {isEnquiriesLoading ? (
            <div className="py-6 text-center text-gray-400 text-xs sm:text-sm">Loading enquiries...</div>
          ) : enquiriesList.length === 0 ? (
            <p className="text-gray-500 text-xs sm:text-sm py-4">No enquiries received for this property yet.</p>
          ) : (
            <div className="space-y-3">
              {enquiriesList.map((enq) => {
                const tenantInfo = enq.tenant || {};
                const latestMsg = enq.latestMessage?.content || enq.message || 'Interested in this property.';
                const enqStatus = (enq.status || 'PENDING').toUpperCase();

                return (
                  <div key={enq.id} className="p-3.5 sm:p-4 bg-gray-50/80 rounded-xl border border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-4">
                    <div className="flex items-start sm:items-center gap-3 min-w-0 flex-1">
                      <div className="w-9 h-9 sm:w-10 sm:h-10 rounded-full bg-primary/10 text-primary font-bold flex items-center justify-center text-xs sm:text-sm overflow-hidden shrink-0 mt-0.5 sm:mt-0">
                        {tenantInfo.profilePicUrl ? (
                          <img src={formatImgUrl(tenantInfo.profilePicUrl)} alt={tenantInfo.name} className="w-full h-full object-cover" />
                        ) : (
                          tenantInfo.name?.charAt(0).toUpperCase() || 'T'
                        )}
                      </div>
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center gap-2 flex-wrap">
                          <h4 className="font-bold text-gray-900 text-xs sm:text-sm truncate">{tenantInfo.name || 'Interested Renter'}</h4>
                          <span className={`text-[9px] sm:text-[10px] font-extrabold px-2 py-0.5 rounded uppercase shrink-0 ${enqStatus === 'PENDING' ? 'bg-amber-100 text-amber-700' : 'bg-emerald-100 text-emerald-700'}`}>
                            {enqStatus}
                          </span>
                        </div>
                        <p className="text-[11px] sm:text-xs text-gray-500 mt-0.5 truncate">{tenantInfo.email || 'N/A'} • {tenantInfo.mobile || 'No mobile'}</p>
                        <p className="text-xs text-gray-700 italic mt-1.5 bg-white p-2.5 rounded-lg border border-gray-100 break-words">"{latestMsg}"</p>
                      </div>
                    </div>
                    <span className="text-[11px] sm:text-xs text-gray-400 font-semibold self-end sm:self-center shrink-0">
                      {new Date(enq.createdAt).toLocaleDateString()}
                    </span>
                  </div>
                );
              })}
            </div>
          )}
        </div>

        {!isSale && <>
        {/* Property Reviews & Ratings Section */}
        <div className="bg-white p-4 sm:p-6 rounded-2xl border border-gray-200 shadow-2xs space-y-4">
          <div className="flex items-center justify-between border-b pb-3">
            <h3 className="text-base sm:text-lg font-extrabold text-gray-900 flex items-center gap-2">
              <Star size={18} className="text-amber-500 shrink-0" />
              <span>Tenant Reviews & Ratings ({reviewsList.length})</span>
            </h3>
          </div>

          {isReviewsLoading ? (
            <div className="py-6 text-center text-gray-400 text-xs sm:text-sm">Loading reviews...</div>
          ) : reviewsList.length === 0 ? (
            <p className="text-gray-500 text-xs sm:text-sm py-4">No reviews submitted for this property yet.</p>
          ) : (
            <div className="space-y-3 sm:space-y-4">
              {reviewsList.map((rev) => {
                const reviewer = rev.user || rev.tenant || {};
                const reviewerPic = formatImgUrl(reviewer.profilePicUrl);

                return (
                  <div key={rev.id} className="p-3.5 sm:p-4 bg-gray-50/80 rounded-xl border border-gray-200 space-y-2">
                    <div className="flex items-center justify-between gap-2">
                      <div className="flex items-center gap-2.5 sm:gap-3 min-w-0">
                        <div className="w-8 h-8 sm:w-9 sm:h-9 rounded-full bg-amber-500/10 text-amber-600 font-bold flex items-center justify-center text-xs overflow-hidden shrink-0">
                          {reviewer.profilePicUrl ? (
                            <img src={reviewerPic} alt={reviewer.name} className="w-full h-full object-cover" />
                          ) : (
                            reviewer.name?.charAt(0).toUpperCase() || 'U'
                          )}
                        </div>
                        <div className="min-w-0">
                          <h4 className="font-bold text-gray-900 text-xs sm:text-sm truncate">{reviewer.name || 'Anonymous Tenant'}</h4>
                          <span className="text-[10px] sm:text-[11px] text-gray-400 font-semibold">{new Date(rev.createdAt || Date.now()).toLocaleDateString()}</span>
                        </div>
                      </div>

                      <div className="flex items-center gap-1 bg-amber-50 border border-amber-200 px-2 py-0.5 sm:px-2.5 sm:py-1 rounded-lg shrink-0">
                        <span className="text-amber-500 text-xs font-black">★</span>
                        <span className="text-amber-700 text-xs font-bold">{rev.rating || 5.0}</span>
                      </div>
                    </div>

                    {rev.comment && <p className="text-xs text-gray-700 leading-relaxed pt-1 break-words">{rev.comment}</p>}
                  </div>
                );
              })}
            </div>
          )}
        </div>
        </>}
      </div>
    </div>
  );
};

export default LandlordPropertyDetail;
