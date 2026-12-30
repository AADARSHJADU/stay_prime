import React, { useState, useEffect } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  ChevronRight, MapPin, Eye, Heart, ChevronLeft, Building, Plus, Eye as ViewIcon, Archive, RefreshCw, CheckCircle, Clock, LayoutGrid, List, CheckCircle2, XCircle, User, Phone
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import bookingService from '../../api/services/bookingService';
import enquiryService from '../../api/services/enquiryService';
import getImageUrl from '../../utils/imageUtils';
import useAuth from '../../hooks/useAuth';
import dummyPic from '../../assets/images/dummy-pic.png';
import config from '../../config/env';

import LandlordPropertyCard from '../../components/website/LandlordPropertyCard';
import { toast } from 'react-hot-toast';
import Select from 'react-select';
import { selectStyles } from '../../components/website/HeroSection';

const listingFilterOptions = [
  { value: 'all', label: 'All Properties' },
  { value: 'boosted', label: 'Boosted' },
  { value: 'booked', label: 'Bookings' },
  { value: 'sale_enquiries', label: 'Sale Enquiries' },
  { value: 'approved', label: 'Active' },
  { value: 'pending', label: 'Pending' },
  { value: 'rejected', label: 'Rejected' },
  { value: 'archived', label: 'Archived' },
];
const saleFilterOptions = [
  { value: 'all', label: 'All Sale Statuses' },
  { value: 'for_sale', label: 'For Sale' },
  { value: 'under_offer', label: 'Under Offer' },
  { value: 'sold', label: 'Sold' },
];
const sortOptions = [{ value: 'newest', label: 'Newest first' }, { value: 'oldest', label: 'Oldest first' }];

const ListingsSkeleton = () => (
  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
    {[1, 2, 3, 4, 5, 6, 7, 8].map((i) => (
      <div key={i} className="bg-white border border-gray-200 rounded-2xl p-4 space-y-4 animate-pulse">
        <div className="w-full h-48 bg-gray-200 rounded-xl"></div>
        <div className="h-6 bg-gray-200 rounded w-3/4"></div>
        <div className="h-4 bg-gray-200 rounded w-1/2"></div>
        <div className="h-10 bg-gray-200 rounded-xl w-full"></div>
      </div>
    ))}
  </div>
);

const mapPropertyData = (p) => {
  let imageUrl = dummyPic;
  if (p.images && p.images.length > 0) {
    const img = p.images[0];
    const imgPath = typeof img === 'string' ? img : (img?.imageUrl || img?.url || '');
    if (imgPath) {
      if (imgPath.startsWith('http')) {
        imageUrl = imgPath;
      } else {
        const relativePath = imgPath.startsWith('/uploads') ? imgPath.slice(8) : imgPath;
        imageUrl = `${config.uploadsUrl}${relativePath}`;
      }
    }
  }
  return {
    id: p.id,
    listingId: p.listingId || p.id,
    title: p.title || 'Untitled Property',
    location: p.address1 ? `${p.address1}, ${p.city}` : (p.city || 'Location N/A'),
    purpose: p.purpose || 'rent',
    saleStatus: p.saleStatus || 'for_sale',
    rejectionReason: p.rejectionReason,
    currency: p.currency || 'XAF',
    price: p.purpose === 'sale' ? p.salePrice || 0 : p.rentPrice || 0,
    rentPriceUnit: p.rentPriceUnit || 'per_month',
    rating: p.rating || 5.0,
    reviews: p.reviewsCount || 0,
    beds: p.roomDetails || '1 BHK',
    baths: p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath',
    furnished: p.furnishingStatus || (p.furnished ? 'furnished' : 'unfurnished'),
    furnishingStatus: p.furnishingStatus,
    sqft: p.propertyArea || 0,
    status: p.status,
    isArchived: p.isArchived || false,
    isBooked: p.isBooked || false,
    isBoosted: p.isBoosted || false,
    isActivelyBoosted: p.isActivelyBoosted !== undefined ? Boolean(p.isActivelyBoosted) : Boolean(p.boostExpiresAt && new Date(p.boostExpiresAt) > new Date()),
    boostStartedAt: p.boostStartedAt || null,
    boostExpiresAt: p.boostExpiresAt || null,
    boostPlan: p.boostPlan || null,
    viewsCount: p.viewsCount || 0,
    favCount: p.favCount || 0,
    stayType: p.stayType,
    image: imageUrl
  };
};

const MyListings = () => {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();
  
  const currentTabFromUrl = searchParams.get('purpose') === 'sale' && searchParams.get('tab') === 'booked'
    ? 'sale_enquiries'
    : searchParams.get('tab') === 'sale_enquiries' && searchParams.get('purpose') !== 'sale'
      ? 'booked'
      : searchParams.get('tab') || 'all';
  const [currentPage, setCurrentPage] = useState(1);
  const [activeFilter, setActiveFilter] = useState(currentTabFromUrl);
  const [purpose, setPurpose] = useState(['rent', 'sale'].includes(searchParams.get('purpose')) ? searchParams.get('purpose') : 'all');
  const [saleStatus, setSaleStatus] = useState('all');
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [sort, setSort] = useState('newest');
  useEffect(() => { const timer = setTimeout(() => setDebouncedSearch(search.trim()), 300); return () => clearTimeout(timer); }, [search]);
  const [viewMode, setViewMode] = useState('list'); // 'list' is default
  const limit = 8;

  // Keep state in sync if searchParams change
  useEffect(() => {
    const nextPurpose = ['rent', 'sale'].includes(searchParams.get('purpose')) ? searchParams.get('purpose') : 'all';
    const requestedTab = searchParams.get('tab') || 'all';
    const tab = nextPurpose === 'sale' && requestedTab === 'booked' ? 'sale_enquiries' : nextPurpose !== 'sale' && requestedTab === 'sale_enquiries' ? 'booked' : requestedTab;
    if (nextPurpose !== purpose) { setPurpose(nextPurpose); setSaleStatus('all'); setCurrentPage(1); }
    if (tab !== activeFilter) {
      setActiveFilter(tab);
    }
  }, [searchParams]);

  const handleFilterChange = (filterKey) => {
    setActiveFilter(filterKey);
    setCurrentPage(1);
    const params = new URLSearchParams(searchParams);
    params.set('tab', filterKey);
    setSearchParams(params);
  };

  const isLandlord = isAuthenticated && (user?.role === 'landlord' || user?.role === 'LANDLORD');

  const handleAddListingClick = () => {
    navigate(purpose === 'sale' ? ROUTES.LandlordAddSale : ROUTES.LandlordAddProperty);
  };

  // TanStack Query to fetch landlord's own listings with filter param
  const {
    data: responseData,
    isLoading,
    isError,
    error,
    refetch,
    isFetching
  } = useQuery({
    queryKey: ['myLandlordListings', user?.id, currentPage, activeFilter, purpose, saleStatus, debouncedSearch, sort],
    queryFn: async () => {
      const params = { page: currentPage, limit, sort };
      if (purpose !== 'all') params.purpose = purpose;
      if (purpose === 'sale' && saleStatus !== 'all') params.saleStatus = saleStatus;
      if (debouncedSearch) params.search = debouncedSearch;
      if (activeFilter !== 'all' && activeFilter !== 'booked') {
        params.filter = activeFilter;
      }
      const res = await listingService.getMyListings(params);
      return res?.data || res;
    },
    enabled: isLandlord && !!user?.id && activeFilter !== 'booked' && activeFilter !== 'sale_enquiries',
    staleTime: 2 * 60 * 1000,
  });

  const { data: saleEnquiries, isLoading: isLoadingSaleEnquiries, isError: isSaleEnquiriesError, isFetching: isFetchingSaleEnquiries, refetch: refetchSaleEnquiries } = useQuery({
    queryKey: ['landlordSaleEnquiries', user?.id, currentPage],
    queryFn: async () => (await enquiryService.getConversations({ purpose: 'sale', asLandlord: true, page: currentPage, limit }))?.data,
    enabled: isLandlord && !!user?.id && activeFilter === 'sale_enquiries' && purpose === 'sale',
    staleTime: 30000,
  });

  const [bookedSubTab, setBookedSubTab] = useState('short_stay'); // 'short_stay' | 'long_stay'

  // TanStack Query for Landlord Short Stay Bookings (Paid Online)
  const {
    data: landlordShortBookingsRes,
    isLoading: isLoadingShortBookings,
    refetch: refetchShortBookings
  } = useQuery({
    queryKey: ['landlordShortBookings', user?.id, currentPage],
    queryFn: async () => {
      const res = await bookingService.getLandlordBookings({ page: currentPage, limit, stayType: 'short_stay' });
      return res?.data || res;
    },
    enabled: isLandlord && !!user?.id && activeFilter === 'booked' && bookedSubTab === 'short_stay',
    staleTime: 2 * 60 * 1000,
  });

  // TanStack Query for Landlord Long Stay Bookings (Pay at Property applications)
  const {
    data: landlordLongBookingsRes,
    isLoading: isLoadingLongBookings,
    refetch: refetchLongBookings
  } = useQuery({
    queryKey: ['landlordLongStayBookings', user?.id, currentPage],
    queryFn: async () => {
      const res = await bookingService.getLandlordLongStayBookings({ page: currentPage, limit });
      return res?.data || res;
    },
    enabled: isLandlord && !!user?.id && activeFilter === 'booked' && bookedSubTab === 'long_stay',
    staleTime: 2 * 60 * 1000,
  });

  // Archive / Unarchive Mutation
  const archiveMutation = useMutation({
    mutationFn: async ({ listingId, isArchived }) => {
      return await listingService.toggleArchiveListing(listingId, isArchived);
    },
    onSuccess: (res, variables) => {
      const statusText = variables.isArchived ? 'archived' : 'unarchived';
      toast.success(`Property successfully ${statusText}!`);
      queryClient.invalidateQueries(['myLandlordListings']);
      queryClient.invalidateQueries(['landlordOverview']);
    },
    onError: (err) => {
      toast.error(err?.response?.data?.message || err?.message || 'Failed to update property archive status');
    }
  });

  // Booked / Unbooked Status Toggle Mutation
  const bookedMutation = useMutation({
    mutationFn: async ({ listingId, isBooked }) => {
      return await listingService.toggleBookedListing(listingId, isBooked);
    },
    onSuccess: (res, variables) => {
      const statusText = variables.isBooked ? 'marked as booked' : 'marked as available';
      toast.success(`Property successfully ${statusText}!`);
      queryClient.invalidateQueries(['myLandlordListings']);
      queryClient.invalidateQueries(['landlordOverview']);
    },
    onError: (err) => {
      toast.error(err?.response?.data?.message || err?.message || 'Failed to update property booked status');
    }
  });

  // Status Update Mutation for Landlord Long Stay Booking
  const updateStatusMutation = useMutation({
    mutationFn: async ({ bookingId, status }) => {
      return await bookingService.updateLandlordLongStayStatus(bookingId, status);
    },
    onSuccess: () => {
      toast.success('Booking status updated successfully!');
      queryClient.invalidateQueries(['landlordLongStayBookings']);
    },
    onError: (err) => {
      toast.error(err?.response?.data?.message || err?.message || 'Failed to update status');
    }
  });

  const listingsList = responseData?.items || responseData?.data?.items || [];
  const pagination = responseData?.pagination || responseData?.data?.pagination || { totalPages: 1, totalItems: 0, currentPage: 1 };

  const landlordShortBookings = landlordShortBookingsRes?.items || landlordShortBookingsRes?.rows || (Array.isArray(landlordShortBookingsRes) ? landlordShortBookingsRes : []);
  const landlordLongBookings = landlordLongBookingsRes?.items || landlordLongBookingsRes?.rows || (Array.isArray(landlordLongBookingsRes) ? landlordLongBookingsRes : []);

  // TanStack Query to fetch landlord's overview metrics
  const { data: overviewRes, isLoading: isOverviewLoading } = useQuery({
    queryKey: ['landlordOverview'],
    queryFn: async () => {
      const res = await listingService.getLandlordOverview();
      return res?.data || res;
    },
    enabled: isLandlord,
    staleTime: 5 * 60 * 1000,
    refetchOnWindowFocus: false,
  });

  const overviewData = overviewRes || { totalListings: 0, profileVisits: 0, totalEnquiries: 0 };

  if (!isAuthenticated || !isLandlord) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50/50 font-['Inter',sans-serif]">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md">
          <Building className="w-16 h-16 text-primary mx-auto mb-4" />
          <h2 className="text-xl font-bold text-gray-900 mb-2">Landlord Access Only</h2>
          <p className="text-gray-500 text-sm mb-6">
            Please log in with a landlord account to view and manage your property listings.
          </p>
          <button
            onClick={() => navigate(ROUTES.Login)}
            className="bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 transition-colors shadow-md"
          >
            Log In Now
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-16 sm:pb-24 [&_.font-sans]:font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-black]:font-semibold [&_.font-bold]:font-semibold [&_input]:font-['Inter',sans-serif] [&_select]:font-['Inter',sans-serif] [&_textarea]:font-['Inter',sans-serif]">
      {/* Top Banner */}
      <div className="bg-white border-b border-gray-200 py-6 sm:py-8 px-4 sm:px-6 lg:px-16 shadow-2xs">
        <div className="max-w-[1400px] mx-auto space-y-4 sm:space-y-6">
          <div className="flex items-center gap-2 text-xs font-semibold text-gray-500 overflow-x-auto whitespace-nowrap pb-0.5 no-scrollbar">
            <Link to="/" className="hover:text-primary transition-colors">Home</Link>
            <ChevronRight size={14} className="text-gray-400 shrink-0" />
            <span className="text-primary font-bold">My Listings</span>
          </div>

          <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div className="space-y-1">
              <h1 className="text-xl sm:text-2xl md:text-3xl font-extrabold text-gray-900 tracking-tight">
                My Property Listings
              </h1>
              <p className="text-gray-500 text-xs sm:text-sm">
                Manage your active properties, booked applications, and archived listings in one place
              </p>
            </div>

            <div className="flex items-center gap-2 sm:gap-3 flex-wrap sm:flex-nowrap pt-2 md:pt-0 border-t md:border-t-0 border-gray-100">
              <button
                onClick={() => activeFilter === 'sale_enquiries' ? refetchSaleEnquiries() : activeFilter === 'booked' ? (bookedSubTab === 'short_stay' ? refetchShortBookings() : refetchLongBookings()) : refetch()}
                disabled={isFetching || isLoadingShortBookings || isLoadingLongBookings || isFetchingSaleEnquiries}
                className="p-2.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl transition-colors shrink-0 cursor-pointer disabled:opacity-50"
                title="Refresh"
              >
                <RefreshCw size={18} className={(isFetching || isLoadingShortBookings || isLoadingLongBookings || isFetchingSaleEnquiries) ? 'animate-spin' : ''} />
              </button>
              <button
                onClick={handleAddListingClick}
                className="flex-1 sm:flex-none font-bold text-xs sm:text-sm px-4 sm:px-5 py-2.5 sm:py-3 rounded-xl shadow-md transition-all flex items-center justify-center gap-2 cursor-pointer whitespace-nowrap bg-primary text-white hover:bg-blue-700"
              >
                <Plus size={18} className="shrink-0" /> 
                <span>Add New Listing</span>
              </button>
            </div>
          </div>

          {/* Landlord Overview Metrics Stats Cards */}
          <div className="grid grid-cols-2 lg:grid-cols-5 gap-3 sm:gap-4 pt-1 sm:pt-2">
            <div className="bg-blue-50/80 border border-blue-100 rounded-2xl p-3.5 sm:p-4 flex items-center justify-between">
              <div>
                <span className="text-[10px] sm:text-xs font-bold text-blue-600 uppercase tracking-wider block">Total Properties</span>
                <span className="text-xl sm:text-2xl font-extrabold text-gray-900 mt-0.5 sm:mt-1 block">
                  {isOverviewLoading ? '...' : (overviewData.totalListings ?? 0)}
                </span>
              </div>
              <div className="w-10 h-10 sm:w-12 sm:h-12 bg-white text-primary rounded-xl flex items-center justify-center shadow-2xs border border-blue-100 shrink-0">
                <Building className="w-5 h-5 sm:w-6 sm:h-6" />
              </div>
            </div>

            <div className="bg-cyan-50/80 border border-cyan-100 rounded-2xl p-3.5 sm:p-4 flex items-center justify-between"><div><span className="text-[10px] sm:text-xs font-bold text-cyan-700 uppercase tracking-wider block">For Rent</span><span className="text-xl sm:text-2xl font-extrabold text-gray-900 mt-0.5 sm:mt-1 block">{isOverviewLoading ? '...' : (overviewData.rentListings ?? 0)}</span></div><div className="w-10 h-10 sm:w-12 sm:h-12 bg-white text-cyan-600 rounded-xl flex items-center justify-center border border-cyan-100 shrink-0"><Building className="w-5 h-5 sm:w-6 sm:h-6" /></div></div>
            <div className="bg-amber-50/80 border border-amber-100 rounded-2xl p-3.5 sm:p-4 flex items-center justify-between"><div><span className="text-[10px] sm:text-xs font-bold text-amber-700 uppercase tracking-wider block">For Sale</span><span className="text-xl sm:text-2xl font-extrabold text-gray-900 mt-0.5 sm:mt-1 block">{isOverviewLoading ? '...' : (overviewData.saleListings ?? 0)}</span></div><div className="w-10 h-10 sm:w-12 sm:h-12 bg-white text-amber-600 rounded-xl flex items-center justify-center border border-amber-100 shrink-0"><Building className="w-5 h-5 sm:w-6 sm:h-6" /></div></div>

            <div className="bg-purple-50/80 border border-purple-100 rounded-2xl p-3.5 sm:p-4 flex items-center justify-between">
              <div>
                <span className="text-[10px] sm:text-xs font-bold text-purple-600 uppercase tracking-wider block">Profile Visits</span>
                <span className="text-xl sm:text-2xl font-extrabold text-gray-900 mt-0.5 sm:mt-1 block">
                  {isOverviewLoading ? '...' : (overviewData.profileVisits ?? 0)}
                </span>
              </div>
              <div className="w-10 h-10 sm:w-12 sm:h-12 bg-white text-purple-600 rounded-xl flex items-center justify-center shadow-2xs border border-purple-100 shrink-0">
                <ViewIcon className="w-5 h-5 sm:w-6 sm:h-6" />
              </div>
            </div>

            <div className="bg-emerald-50/80 border border-emerald-100 rounded-2xl p-3.5 sm:p-4 flex items-center justify-between">
              <div>
                <span className="text-[10px] sm:text-xs font-bold text-emerald-600 uppercase tracking-wider block">Total Enquiries</span>
                <span className="text-xl sm:text-2xl font-extrabold text-gray-900 mt-0.5 sm:mt-1 block">
                  {isOverviewLoading ? '...' : (overviewData.totalEnquiries ?? 0)}
                </span>
              </div>
              <div className="w-10 h-10 sm:w-12 sm:h-12 bg-white text-emerald-600 rounded-xl flex items-center justify-center shadow-2xs border border-emerald-100 shrink-0">
                <Clock className="w-5 h-5 sm:w-6 sm:h-6" />
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Listings / Bookings Section */}
      <div className="max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-16 pt-6 sm:pt-8 space-y-4 sm:space-y-6">
        <div className="flex flex-wrap items-center gap-2 rounded-2xl border border-gray-200 bg-white p-3 shadow-2xs">
          <div className="flex items-center gap-1 rounded-xl bg-gray-100 p-1 shrink-0" role="group" aria-label="Listing type">
            {[{ key: 'all', label: 'All' }, { key: 'rent', label: 'Rent' }, { key: 'sale', label: 'Sale' }].map((option) => <button key={option.key} type="button" aria-pressed={purpose === option.key} onClick={() => { setPurpose(option.key); setSaleStatus('all'); setCurrentPage(1); const params = new URLSearchParams(searchParams); if (option.key === 'all') params.delete('purpose'); else params.set('purpose', option.key); if (activeFilter === 'booked' && option.key === 'sale') { setActiveFilter('sale_enquiries'); params.set('tab', 'sale_enquiries'); } else if (activeFilter === 'sale_enquiries' && option.key !== 'sale') { setActiveFilter('booked'); params.set('tab', 'booked'); } setSearchParams(params); }} className={`rounded-lg px-3 py-2 text-xs font-bold transition-colors ${purpose === option.key ? 'bg-primary text-white shadow-sm' : 'text-gray-600 hover:bg-white'}`}>{option.label}</button>)}
          </div>
          {activeFilter !== 'booked' && activeFilter !== 'sale_enquiries' && <input aria-label="Search listings" value={search} onChange={(event) => { setSearch(event.target.value); setCurrentPage(1); }} placeholder="Search title, city or ID" className="property-filter-control min-w-[150px] flex-1 px-3" />}
          <Select aria-label="Filter by status" className="w-full sm:w-44" classNamePrefix="hero-filter-select" value={listingFilterOptions.find((option) => option.value === activeFilter)} onChange={(option) => handleFilterChange(option.value)} options={listingFilterOptions.filter((option) => purpose === 'sale' ? option.value !== 'booked' : option.value !== 'sale_enquiries')} styles={selectStyles} isSearchable={false} />
          {activeFilter !== 'booked' && activeFilter !== 'sale_enquiries' && <>
            {purpose === 'sale' && <Select aria-label="Filter by sale status" className="w-full sm:w-44" classNamePrefix="hero-filter-select" value={saleFilterOptions.find((option) => option.value === saleStatus)} onChange={(option) => { setSaleStatus(option.value); setCurrentPage(1); }} options={saleFilterOptions} styles={selectStyles} isSearchable={false} />}
            <Select aria-label="Sort listings" className="w-full sm:w-40" classNamePrefix="hero-filter-select" value={sortOptions.find((option) => option.value === sort)} onChange={(option) => { setSort(option.value); setCurrentPage(1); }} options={sortOptions} styles={selectStyles} isSearchable={false} />
            <div className="flex items-center gap-1 rounded-xl bg-gray-100 p-1 ml-auto" role="group" aria-label="View layout">
              <button type="button" aria-label="List view" aria-pressed={viewMode === 'list'} onClick={() => setViewMode('list')} className={`rounded-lg p-2 transition-colors ${viewMode === 'list' ? 'bg-white text-primary shadow-xs' : 'text-gray-500 hover:text-gray-900'}`} title="List View"><List size={16} /></button>
              <button type="button" aria-label="Grid view" aria-pressed={viewMode === 'grid'} onClick={() => setViewMode('grid')} className={`rounded-lg p-2 transition-colors ${viewMode === 'grid' ? 'bg-white text-primary shadow-xs' : 'text-gray-500 hover:text-gray-900'}`} title="Grid View"><LayoutGrid size={16} /></button>
            </div>
          </>}
        </div>

        {/* BOOKED PROPERTIES TAB VIEW */}
        {activeFilter === 'sale_enquiries' && purpose === 'sale' ? (
          <section className="space-y-4" aria-label="Sale enquiries">
            <div><h2 className="text-lg font-semibold text-gray-900">Sale Enquiries</h2><p className="mt-1 text-sm text-gray-500">Buyers who have contacted you about your sale properties.</p></div>
            {isLoadingSaleEnquiries ? <ListingsSkeleton /> : isSaleEnquiriesError ? <div className="rounded-2xl border border-gray-200 bg-white p-8 text-center"><p className="text-sm text-red-600">Could not load sale enquiries.</p><button type="button" onClick={() => refetchSaleEnquiries()} className="mt-3 text-sm font-semibold text-primary">Try again</button></div> : !(saleEnquiries?.items?.length) ? <div className="rounded-2xl border border-gray-200 bg-white p-10 text-center"><h3 className="font-semibold text-gray-900">No sale enquiries yet</h3><p className="mt-2 text-sm text-gray-500">Buyer enquiries for your sale properties will appear here.</p></div> : <>
              <div className="space-y-3">{saleEnquiries.items.map((enquiry) => <article key={enquiry.id} className="flex flex-col gap-4 rounded-2xl border border-gray-200 bg-white p-4 shadow-sm sm:flex-row sm:items-center">
                <img src={getImageUrl(enquiry.listing?.image)} alt="" onError={(event) => { event.currentTarget.onerror = null; event.currentTarget.src = dummyPic; }} className="h-24 w-full rounded-xl bg-gray-100 object-contain sm:w-32" />
                <div className="min-w-0 flex-1"><h3 className="font-semibold text-gray-900">{enquiry.listing?.title || 'Property'}</h3><p className="mt-1 text-sm text-gray-500">{[enquiry.listing?.city, enquiry.listing?.state, enquiry.listing?.country].filter(Boolean).join(', ')}</p><p className="mt-2 text-sm text-gray-700">Buyer: <span className="font-semibold">{enquiry.interlocutor?.name || 'Buyer'}</span></p><p className="mt-1 text-xs text-gray-500">{enquiry.latestMessage?.content || (enquiry.latestMessage ? 'Attachment sent' : 'Conversation opened')} ? {new Date(enquiry.latestMessage?.createdAt || enquiry.createdAt).toLocaleDateString()}</p></div>
                <div className="flex items-center gap-3">{enquiry.unreadCount > 0 && <span className="rounded-full bg-blue-50 px-2 py-1 text-xs font-semibold text-blue-700">{enquiry.unreadCount} unread</span>}<Link to={`${ROUTES.MyConversations}?enquiry=${encodeURIComponent(enquiry.id)}`} className="rounded-xl bg-primary px-4 py-2.5 text-center text-sm font-semibold text-white hover:bg-blue-700">View conversation</Link></div>
              </article>)}</div>
              {saleEnquiries.pagination?.totalPages > 1 && <div className="flex items-center justify-center gap-3 pt-4"><button type="button" disabled={currentPage === 1} onClick={() => setCurrentPage((page) => page - 1)} className="rounded-lg border bg-white p-2 disabled:opacity-40" aria-label="Previous page"><ChevronLeft size={16} /></button><span className="text-sm text-gray-600">Page {currentPage} of {saleEnquiries.pagination.totalPages}</span><button type="button" disabled={currentPage >= saleEnquiries.pagination.totalPages} onClick={() => setCurrentPage((page) => page + 1)} className="rounded-lg border bg-white p-2 disabled:opacity-40" aria-label="Next page"><ChevronRight size={16} /></button></div>}
            </>}
          </section>
        ) : activeFilter === 'booked' ? (
          <div className="space-y-6">
            {/* Sub Tab Switcher: Short Stay vs Long Stay */}
            <div className="flex items-center gap-2 bg-gray-200/70 p-1.5 rounded-2xl w-full sm:w-auto self-start inline-flex">
              <button
                onClick={() => { setBookedSubTab('short_stay'); setCurrentPage(1); }}
                className={`px-4 sm:px-5 py-2.5 rounded-xl text-xs font-extrabold transition-all cursor-pointer whitespace-nowrap ${
                  bookedSubTab === 'short_stay'
                    ? 'bg-primary text-white shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/50'
                }`}
              >
                Short Stay (Paid Online)
              </button>
              <button
                onClick={() => { setBookedSubTab('long_stay'); setCurrentPage(1); }}
                className={`px-4 sm:px-5 py-2.5 rounded-xl text-xs font-extrabold transition-all cursor-pointer whitespace-nowrap ${
                  bookedSubTab === 'long_stay'
                    ? 'bg-primary text-white shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/50'
                }`}
              >
                Long Stay (Pay at Property)
              </button>
            </div>

            {bookedSubTab === 'short_stay' ? (
              /* SHORT STAY BOOKINGS LIST */
              isLoadingShortBookings ? (
                <ListingsSkeleton />
              ) : landlordShortBookings.length === 0 ? (
                <div className="bg-white rounded-2xl border border-gray-100 p-8 sm:p-12 text-center shadow-xs space-y-3">
                  <Building className="w-12 h-12 sm:w-14 sm:h-14 text-gray-300 mx-auto" />
                  <h3 className="font-extrabold text-gray-900 text-base sm:text-lg">No Short Stay Bookings Yet</h3>
                  <p className="text-gray-500 text-xs font-medium max-w-sm mx-auto leading-relaxed">
                    No tenant has reserved or paid for short stay properties online yet.
                  </p>
                </div>
              ) : (
                <div className="space-y-4 sm:space-y-6 animate-in fade-in duration-200">
                  {landlordShortBookings.map((bk) => {
                    const listing = bk.listing || bk.Property || {};
                    const tenant = bk.tenant || bk.User || {};
                    const payment = bk.payment || {};
                    const gateway = String(payment.paymentGateway || 'Stripe').toUpperCase();
                    const payStatus = String(payment.status || 'pending').toLowerCase();
                    const payAmount = payment.amount || listing.rentPrice || 0;
                    const bookingStatus = bk.status || 'confirmed';

                    // Format Property image
                    let propertyImg = dummyPic;
                    if (listing.images && listing.images.length > 0) {
                      const imgPath = listing.images[0].imageUrl;
                      if (imgPath) {
                        propertyImg = imgPath.startsWith('http') ? imgPath : `${config.uploadsUrl}${imgPath}`;
                      }
                    }

                    return (
                      <div key={bk.id} className="bg-white border border-gray-200 rounded-2xl sm:rounded-3xl p-4 sm:p-6 shadow-sm hover:shadow-md transition-shadow space-y-4 sm:space-y-6">
                        
                        {/* Header Row */}
                        <div className="flex flex-col sm:flex-row gap-4 justify-between items-start sm:items-center border-b border-gray-100 pb-4">
                          {/* Left: Listing & Basic Info */}
                          <div className="flex items-center gap-3 sm:gap-4 min-w-0">
                            <img 
                              src={propertyImg} 
                              alt={listing.title || 'Property'} 
                              onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }}
                              className="w-14 h-12 sm:w-16 sm:h-12 rounded-xl object-cover border border-gray-100 shrink-0"
                            />
                            <div className="min-w-0">
                              <h3 className="font-extrabold text-gray-900 text-sm sm:text-base leading-tight truncate">
                                {listing.title || 'Booked Short Stay Property'}
                              </h3>
                              <p className="text-[11px] text-gray-500 font-semibold mt-0.5 sm:mt-1 truncate">
                                {[listing.address1, listing.city].filter(Boolean).join(', ') || 'Location N/A'}
                              </p>
                              <Link 
                                to={ROUTES.PropertyDetail.replace(':id', listing.listingId || bk.listingId || bk.id)}
                                className="text-[#2563EB] hover:text-[#1D4ED8] hover:underline font-bold text-xs flex items-center gap-0.5 mt-1.5 transition-colors"
                              >
                                View Details <ChevronRight size={13} />
                              </Link>
                            </div>
                          </div>

                          {/* Right: Booking ID & Date & Status Badge */}
                          <div className="flex flex-wrap items-center gap-2 self-start sm:self-auto">
                            <span className={`px-2.5 sm:px-3 py-1 font-extrabold text-[10px] uppercase rounded-full border ${
                              bookingStatus === 'confirmed'
                                ? 'bg-emerald-50 text-emerald-700 border-emerald-100'
                                : bookingStatus === 'completed'
                                ? 'bg-blue-50 text-blue-700 border-blue-100'
                                : 'bg-rose-50 text-rose-700 border-rose-100'
                            }`}>
                              Booking: {bookingStatus}
                            </span>
                            <div className="text-right text-[11px] text-gray-400 font-bold bg-gray-50 border border-gray-100 rounded-lg px-2.5 py-1">
                              Ref: {bk.bookingId || bk.id}
                            </div>
                          </div>
                        </div>

                        {/* Detailed Metadata Grid */}
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                          
                          {/* Col 1: Guest Information */}
                          <div className="space-y-2">
                            <span className="text-[10px] uppercase font-bold text-gray-400 tracking-wider block">Guest Information</span>
                            <div className="bg-slate-50 border border-slate-100 rounded-2xl p-3.5 sm:p-4 space-y-2 text-xs font-bold text-slate-700">
                              <div className="flex items-center gap-2 text-slate-900 truncate">
                                <User size={14} className="text-blue-500 shrink-0" />
                                <span className="truncate">{tenant.name || 'Anonymous Guest'}</span>
                              </div>
                              {tenant.mobile && (
                                <div className="flex items-center gap-2">
                                  <Phone size={14} className="text-emerald-500 shrink-0" />
                                  <span>{tenant.mobile}</span>
                                </div>
                              )}
                              <span className="text-slate-400 font-normal block pl-5 truncate">{tenant.email}</span>
                              <span className="text-[10px] text-slate-400 font-semibold block pl-5 mt-1">Tenant ID: #{tenant.id || 'N/A'}</span>
                            </div>
                          </div>

                          {/* Col 2: Collection Payment Details */}
                          <div className="space-y-2">
                            <span className="text-[10px] uppercase font-bold text-gray-400 tracking-wider block">Collection Payment Details</span>
                            <div className="bg-slate-50 border border-slate-100 rounded-2xl p-3.5 sm:p-4 space-y-2 text-xs font-bold text-slate-700">
                              <div className="flex justify-between items-center text-slate-900">
                                <span>Amount Received:</span>
                                <span className="text-xs sm:text-sm font-black">XAF {Number(payAmount).toLocaleString()}</span>
                              </div>
                              <div className="flex justify-between items-center">
                                <span>Gateway:</span>
                                <span className="bg-indigo-50 text-indigo-700 text-[10px] font-extrabold px-2 py-0.5 rounded border border-indigo-100 uppercase">{gateway}</span>
                              </div>
                              {payment.payerMobileNumber && payment.payerMobileNumber !== 'card' && (
                                <div className="flex justify-between items-center">
                                  <span>Payer Account:</span>
                                  <span className="text-slate-900">{payment.payerMobileNumber}</span>
                                </div>
                              )}
                              <div className="flex justify-between items-center">
                                <span>Status:</span>
                                <span className={`text-[10px] font-extrabold uppercase ${
                                  payStatus === 'successful' ? 'text-emerald-600' : payStatus === 'failed' ? 'text-red-600' : 'text-amber-600'
                                }`}>{payStatus}</span>
                              </div>
                              <div className="text-[10px] text-slate-400 font-normal pt-1 border-t border-slate-200/60 leading-none truncate">
                                System Pay ID: <span className="font-semibold">{payment.paymentId || 'N/A'}</span>
                              </div>
                            </div>
                          </div>

                        </div>

                        {/* Booking Date footer info */}
                        <div className="text-[10px] text-slate-400 font-semibold flex flex-col sm:flex-row justify-between items-start sm:items-center gap-1 border-t border-slate-100 pt-3">
                          <span>Booking created on: {new Date(bk.createdAt).toLocaleDateString()} at {new Date(bk.createdAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</span>
                          <span>Secure reservation slot verified</span>
                        </div>

                      </div>
                    );
                  })}
                </div>
              )
            ) : (
              /* LONG STAY APPLICATIONS LIST */
              isLoadingLongBookings ? (
                <ListingsSkeleton />
              ) : landlordLongBookings.length === 0 ? (
                <div className="bg-white rounded-2xl border border-gray-100 p-8 sm:p-12 text-center shadow-xs space-y-3">
                  <Building className="w-12 h-12 sm:w-14 sm:h-14 text-gray-300 mx-auto" />
                  <h3 className="font-extrabold text-gray-900 text-base sm:text-lg">No Long Stay Applications Yet</h3>
                  <p className="text-gray-500 text-xs font-medium max-w-sm mx-auto leading-relaxed">
                    No tenant has submitted applications for your long stay properties yet.
                  </p>
                </div>
              ) : (
                <div className="space-y-4 sm:space-y-6 animate-in fade-in duration-200">
                  {landlordLongBookings.map((bk) => {
                    const listing = bk.listing || bk.Property || {};
                    const tenant = bk.tenant || bk.User || {};
                    const bookingStatus = (bk.status || 'pending').toLowerCase();

                    // Format Property image
                    let propertyImg = dummyPic;
                    if (listing.images && listing.images.length > 0) {
                      const imgPath = typeof listing.images[0] === 'string' ? listing.images[0] : listing.images[0].imageUrl;
                      if (imgPath) {
                        propertyImg = imgPath.startsWith('http') ? imgPath : `${config.uploadsUrl}${imgPath}`;
                      }
                    }

                    return (
                      <div key={bk.id || bk.bookingId} className="bg-white border border-slate-200/80 rounded-3xl p-5 sm:p-6 shadow-2xs hover:shadow-md transition-all space-y-5">
                        
                        {/* Top Header Row */}
                        <div className="flex flex-col md:flex-row gap-4 justify-between items-start md:items-center border-b border-slate-100 pb-4">
                          {/* Left: Property Image & Info */}
                          <div className="flex items-center gap-4 min-w-0">
                            <div className="relative shrink-0">
                              <img 
                                src={propertyImg} 
                                alt={listing.title || 'Property'} 
                                onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }}
                                className="w-20 h-20 sm:w-24 sm:h-20 rounded-2xl object-cover border border-slate-100 shadow-2xs"
                              />
                              <span className="absolute -top-1.5 -left-1.5 bg-indigo-600 text-white text-[9px] font-extrabold px-2 py-0.5 rounded-full uppercase tracking-wider shadow-xs">
                                Long Stay
                              </span>
                            </div>

                            <div className="min-w-0 space-y-1">
                              <h3 className="font-extrabold text-slate-900 text-base sm:text-lg leading-tight truncate">
                                {listing.title || 'Long Stay Property Application'}
                              </h3>
                              <div className="flex items-center gap-1 text-xs text-slate-500 font-medium truncate">
                                <MapPin size={13} className="text-slate-400 shrink-0" />
                                <span className="truncate">{[listing.address1, listing.city, listing.state].filter(Boolean).join(', ') || 'Location N/A'}</span>
                              </div>
                              <div className="inline-flex items-center gap-1.5 bg-indigo-50 border border-indigo-100 text-indigo-700 font-extrabold text-xs px-2.5 py-0.5 rounded-lg">
                                <span>XAF {Number(listing.rentPrice || 0).toLocaleString()}</span>
                                <span className="text-[10px] text-indigo-400 font-semibold">/ Month (Pay at Property)</span>
                              </div>
                            </div>
                          </div>

                          {/* Right: Application Status & Ref ID */}
                          <div className="flex flex-wrap items-center gap-2 self-start md:self-auto">
                            <span className={`inline-flex items-center gap-1.5 px-3 py-1.5 font-black text-xs uppercase rounded-xl border shadow-2xs ${
                              bookingStatus === 'confirmed'
                                ? 'bg-emerald-50 text-emerald-700 border-emerald-200'
                                : bookingStatus === 'completed'
                                ? 'bg-blue-50 text-blue-700 border-blue-200'
                                : 'bg-amber-50 text-amber-700 border-amber-200 animate-pulse'
                            }`}>
                              {bookingStatus === 'confirmed' ? (
                                <CheckCircle2 size={14} className="shrink-0" />
                              ) : (
                                <Clock size={14} className="shrink-0" />
                              )}
                              <span>Application: {bookingStatus}</span>
                            </span>
                            <div className="text-right text-[11px] text-slate-400 font-bold bg-slate-50 border border-slate-100 rounded-xl px-3 py-1.5 font-mono">
                              Ref: #{bk.bookingId || bk.id}
                            </div>
                          </div>
                        </div>

                        {/* Middle Row: Tenant Card & Action Controls */}
                        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">
                          
                          {/* Tenant Info Card (7 Cols) */}
                          <div className="lg:col-span-7 bg-gradient-to-br from-slate-50 to-indigo-50/30 border border-slate-200/70 rounded-2xl p-4 space-y-3">
                            <div className="flex items-center justify-between">
                              <span className="text-[10px] uppercase font-extrabold text-slate-400 tracking-wider">Tenant Applicant Profile</span>
                              <span className="text-[10px] font-bold text-indigo-600 bg-indigo-50 px-2 py-0.5 rounded-md">Verified User</span>
                            </div>

                            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs font-bold text-slate-700">
                              <div className="flex items-center gap-2.5 text-slate-900 truncate">
                                <div className="w-8 h-8 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center shrink-0">
                                  <User size={16} />
                                </div>
                                <div className="truncate">
                                  <span className="text-[10px] text-slate-400 block font-semibold">Full Name</span>
                                  <span className="truncate block font-extrabold">{tenant.name || 'Tenant Applicant'}</span>
                                </div>
                              </div>

                              {tenant.mobile && (
                                <div className="flex items-center gap-2.5 text-slate-900 truncate">
                                  <div className="w-8 h-8 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center shrink-0">
                                    <Phone size={15} />
                                  </div>
                                  <div>
                                    <span className="text-[10px] text-slate-400 block font-semibold">Contact Phone</span>
                                    <a href={`tel:${tenant.mobile}`} className="hover:text-primary transition-colors block font-extrabold">
                                      {tenant.mobile}
                                    </a>
                                  </div>
                                </div>
                              )}
                            </div>

                            <div className="text-[11px] text-slate-500 font-medium pt-1 border-t border-slate-200/50 flex items-center justify-between">
                              <span>Email: <strong className="text-slate-800">{tenant.email || 'N/A'}</strong></span>
                              <span>Tenant ID: #{tenant.id || 'N/A'}</span>
                            </div>
                          </div>

                          {/* Decision Action Buttons (5 Cols) */}
                          <div className="lg:col-span-5 bg-white border border-slate-200 shadow-2xs rounded-2xl p-4 flex flex-col justify-center space-y-3">
                            <span className="text-[10px] uppercase font-extrabold text-slate-400 tracking-wider block">Application Action</span>
                            
                            {bookingStatus !== 'confirmed' && bookingStatus !== 'completed' ? (
                              <div>
                                <button
                                  onClick={() => updateStatusMutation.mutate({ bookingId: bk.bookingId, status: 'confirmed' })}
                                  disabled={updateStatusMutation.isPending}
                                  className="w-full bg-[#2563EB] hover:bg-blue-700 active:scale-[0.99] text-white font-extrabold text-sm py-3.5 px-5 rounded-xl transition-all shadow-md hover:shadow-lg flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
                                >
                                  <CheckCircle2 size={18} className="shrink-0 text-white" />
                                  <span>{updateStatusMutation.isPending ? 'Updating...' : 'Approve Application'}</span>
                                </button>
                              </div>
                            ) : (
                              <div className="bg-emerald-50/70 border border-emerald-200 rounded-xl p-3.5 text-center text-xs font-bold shadow-2xs">
                                <div className="text-emerald-800 space-y-1">
                                  <span className="flex items-center justify-center gap-1.5 text-sm font-black">
                                    <CheckCircle2 size={18} className="text-emerald-600 shrink-0" /> Application Approved
                                  </span>
                                  <p className="text-[11px] text-emerald-600 font-semibold">
                                    Property has been marked as booked for this tenant.
                                  </p>
                                </div>
                              </div>
                            )}
                          </div>

                        </div>

                        {/* Bottom Footer Details */}
                        <div className="text-[10px] text-slate-400 font-semibold flex flex-col sm:flex-row justify-between items-start sm:items-center gap-1 border-t border-slate-100 pt-3">
                          <span>Application Date: {new Date(bk.createdAt).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' })}</span>
                          <span className="text-indigo-600 font-bold">Direct Landlord Agreement</span>
                        </div>

                      </div>
                    );
                  })}
                </div>
              )
            )}
          </div>
        ) : (
          /* STANDARD PROPERTIES TAB VIEW */
          isLoading ? (
            <ListingsSkeleton />
          ) : isError ? (
            <div className="bg-white rounded-2xl border border-gray-200 p-8 sm:p-12 text-center max-w-lg mx-auto shadow-2xs">
              <Building className="w-14 h-14 sm:w-16 sm:h-16 text-red-400 mx-auto mb-4" />
              <h2 className="text-base sm:text-lg font-bold text-gray-900 mb-2">Failed to load property listings</h2>
              <p className="text-gray-500 text-xs sm:text-sm mb-6">
                {error?.response?.data?.message || error?.message || 'Something went wrong while fetching properties.'}
              </p>
              <button
                onClick={() => refetch()}
                className="bg-primary text-white font-bold text-xs sm:text-sm px-6 py-2.5 rounded-xl hover:bg-blue-700 transition-colors cursor-pointer"
              >
                Try Again
              </button>
            </div>
          ) : listingsList.length === 0 ? (
            <div className="bg-white rounded-2xl border border-gray-200 p-8 sm:p-12 text-center max-w-lg mx-auto shadow-2xs space-y-4">
              <Building className="w-14 h-14 sm:w-16 sm:h-16 text-gray-300 mx-auto" />
              <div>
                <h3 className="font-extrabold text-gray-900 text-base sm:text-lg">No Properties Found</h3>
                <p className="text-gray-500 text-xs mt-1">
                  {activeFilter === 'all'
                    ? `No ${purpose === 'all' ? '' : purpose + ' '}properties match your filters.`
                    : `No properties found in "${activeFilter}" state.`}
                </p>
              </div>
              <button
                onClick={handleAddListingClick}
                className="font-bold text-xs px-6 py-3 rounded-xl shadow-md transition-all inline-flex items-center gap-2 cursor-pointer bg-primary text-white hover:bg-blue-700"
              >
                <Plus size={16} /> Add Your First Property
              </button>
            </div>
          ) : (
            <>
              {/* Grid or List Display */}
              <div className={viewMode === 'grid' ? 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6' : 'space-y-3 sm:space-y-4'}>
                {listingsList.map((p) => {
                  const propertyCardData = mapPropertyData(p);
                  return (
                    <LandlordPropertyCard
                      key={propertyCardData.id}
                      property={propertyCardData}
                      layout={viewMode}
                      activeFilter={activeFilter}
                      onToggleArchive={(listingId, isArchived) => {
                        archiveMutation.mutate({ listingId, isArchived });
                      }}
                      isArchiving={archiveMutation.isPending}
                      onToggleBooked={(listingId, isBooked) => {
                        bookedMutation.mutate({ listingId, isBooked });
                      }}
                      isBooking={bookedMutation.isPending}
                      onSaleStatusChange={async (listingId, saleStatus) => {
                        try {
                          await listingService.updateSaleStatus(listingId, saleStatus);
                          toast.success('Sale status updated');
                          queryClient.invalidateQueries({ queryKey: ['myLandlordListings'] });
                        } catch (error) {
                          toast.error(error.response?.data?.message || 'Could not update sale status');
                        }
                      }}
                    />
                  );
                })}
              </div>

              {/* Pagination */}
              {pagination.totalPages > 1 && (
                <div className="flex items-center justify-center gap-2 pt-6">
                  <button
                    onClick={() => setCurrentPage((prev) => Math.max(prev - 1, 1))}
                    disabled={currentPage === 1}
                    className="p-2 rounded-xl border border-gray-200 bg-white hover:bg-gray-50 disabled:opacity-40 transition-colors cursor-pointer"
                  >
                    <ChevronLeft size={16} />
                  </button>
                  <span className="text-xs font-bold text-gray-700 px-3">
                    Page {currentPage} of {pagination.totalPages}
                  </span>
                  <button
                    onClick={() => setCurrentPage((prev) => Math.min(prev + 1, pagination.totalPages))}
                    disabled={currentPage === pagination.totalPages}
                    className="p-2 rounded-xl border border-gray-200 bg-white hover:bg-gray-50 disabled:opacity-40 transition-colors cursor-pointer"
                  >
                    <ChevronRight size={16} />
                  </button>
                </div>
              )}
            </>
          )
        )}
      </div>
    </div>
  );
};

export default MyListings;
