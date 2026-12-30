import React, { useState, useEffect } from 'react';
import { useParams, useSearchParams, Link, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { 
  Search, SlidersHorizontal, Filter, X, 
  RotateCcw, Calendar, ChevronRight, ChevronLeft, Building
} from 'lucide-react';
import Select from 'react-select';
import listingService from '../../api/services/listingService';
import propertyTypeService from '../../api/services/propertyTypeService';
import listingTypeService from '../../api/services/listingTypeService';
import PropertyCard from '../../components/website/PropertyCard';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';

import amenitiesService from '../../api/services/amenitiesService';

/* ── Custom React Select Styles ── */
const customSelectStyles = {
  control: (base, state) => ({
    ...base,
    backgroundColor: '#F9FAFB',
    border: '1px solid #E5E7EB',
    boxShadow: state.isFocused ? '0 0 0 2px #3B82F6' : 'none',
    borderColor: state.isFocused ? '#3B82F6' : '#E5E7EB',
    '&:hover': { borderColor: '#3B82F6' },
    borderRadius: '0.75rem',
    minHeight: '40px',
    fontSize: '0.875rem',
    cursor: 'pointer'
  }),
  singleValue: (base) => ({
    ...base,
    color: '#111827',
    fontWeight: '500'
  }),
  placeholder: (base) => ({
    ...base,
    color: '#9CA3AF',
    fontSize: '0.875rem'
  }),
  menu: (base) => ({
    ...base,
    borderRadius: '0.75rem',
    overflow: 'hidden',
    boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
    zIndex: 30
  }),
  option: (base, state) => ({
    ...base,
    backgroundColor: state.isSelected
      ? '#3B82F6'
      : state.isFocused
      ? '#EFF6FF'
      : 'transparent',
    color: state.isSelected ? '#FFFFFF' : '#1F2937',
    fontSize: '0.875rem',
    fontWeight: state.isSelected ? '600' : '400',
    cursor: 'pointer'
  })
};

const topBarSortSelectStyles = {
  ...customSelectStyles,
  control: (base, state) => ({
    ...base,
    backgroundColor: '#FFFFFF',
    border: '1px solid #E5E7EB',
    boxShadow: state.isFocused ? '0 0 0 2px #3B82F6' : 'none',
    borderColor: state.isFocused ? '#3B82F6' : '#E5E7EB',
    '&:hover': { borderColor: '#3B82F6' },
    borderRadius: '0.75rem',
    minHeight: '42px',
    fontSize: '0.875rem',
    cursor: 'pointer'
  })
};

/* ── Image Mapping ── */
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
    title: p.title,
    location: p.address1 ? `${p.address1}, ${p.city}` : p.city,
    price: p.rentPrice || 0,
    rating: p.rating || 5.0,
    reviews: p.reviewsCount || 0,
    beds: p.roomDetails || '1 BHK',
    baths: p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath',
    furnished: p.furnishingStatus || (p.furnished ? 'furnished' : 'unfurnished'),
    furnishingStatus: p.furnishingStatus,
    sqft: p.propertyArea || 0,
    isFeatured: p.isFeatured || false,
    isTrending: p.isTrending || false,
    isBoosted: p.isBoosted || false,
    isActivelyBoosted: p.isActivelyBoosted !== undefined ? Boolean(p.isActivelyBoosted) : Boolean(p.boostExpiresAt && new Date(p.boostExpiresAt) > new Date()),
    boostExpiresAt: p.boostExpiresAt || null,
    isTopListing: p.isFeatured || p.isTrending || false,
    image: imageUrl
  };
};

/* ─── Shimmer skeleton matching real card ─── */
const PropertyCardShimmer = () => (
  <div className="rounded-[10px] border border-gray-200 bg-white shadow-sm overflow-hidden">
    <div className="relative h-[200px] w-full bg-gray-200 animate-pulse">
      <div className="absolute top-2 left-2 h-4 w-14 bg-gray-300 rounded animate-pulse" />
      <div className="absolute bottom-2 left-2 h-4 w-16 bg-gray-300 rounded animate-pulse" />
      <div className="absolute top-2 right-2 h-7 w-7 bg-gray-300 rounded-full animate-pulse" />
    </div>
    <div className="p-4 flex flex-col gap-2">
      <div className="h-4 w-3/4 bg-gray-200 rounded animate-pulse" />
      <div className="h-3 w-1/2 bg-gray-100 rounded animate-pulse" />
      <div className="flex items-center justify-between mt-1">
        <div className="h-5 w-20 bg-gray-200 rounded animate-pulse" />
        <div className="h-3 w-12 bg-gray-100 rounded animate-pulse" />
      </div>
      <div className="mt-2 pt-2 border-t border-gray-100 flex items-center justify-between">
        <div className="h-3 w-8 bg-gray-100 rounded animate-pulse" />
        <div className="h-3 w-8 bg-gray-100 rounded animate-pulse" />
        <div className="h-3 w-12 bg-gray-100 rounded animate-pulse" />
      </div>
    </div>
  </div>
);

const CategoryDetails = () => {
  const { categoryName } = useParams();
  const [searchParams, setSearchParams] = useSearchParams();

  /* ── Master Metadata Queries ── */
  const { data: propertyTypes = [] } = useQuery({
    queryKey: ['publicPropertyTypes'],
    queryFn: async () => {
      const res = await propertyTypeService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  const { data: listingTypes = [] } = useQuery({
    queryKey: ['publicListingTypes'],
    queryFn: async () => {
      const res = await listingTypeService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  const { data: amenitiesList = [] } = useQuery({
    queryKey: ['publicAmenities'],
    queryFn: async () => {
      const res = await amenitiesService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  // Resolve raw category / property type name and IDs from URL params
  const cleanCategoryName = categoryName
    ? decodeURIComponent(categoryName).replace(/-/g, ' ')
    : '';

  const matchedListingType = listingTypes.find(
    (lt) => lt.name.toLowerCase() === cleanCategoryName.toLowerCase()
  );

  const matchedPropertyType = propertyTypes.find(
    (pt) => pt.name.toLowerCase() === cleanCategoryName.toLowerCase()
  );

  const isAmenityParam = searchParams.has('amenityId');
  const isPropertyTypeParam = !isAmenityParam && (searchParams.has('propertyTypeId') || (!searchParams.has('listingTypeId') && matchedPropertyType));
  
  const activeAmenityId = searchParams.get('amenityId') || '';
  const activePropertyTypeId = searchParams.get('propertyTypeId') || (matchedPropertyType ? String(matchedPropertyType.id) : '');
  const activeListingTypeId = searchParams.get('listingTypeId') || (matchedListingType ? String(matchedListingType.id) : '');

  /* ── Helper to parse initial params from URL ── */
  const getInitialFilters = () => {
    return {
      searchTerm: '', // Removed search keyword when amenity is selected
      city: searchParams.get('city') || '',
      propertyTypeId: activePropertyTypeId,
      listingTypeId: activeListingTypeId,
      amenityId: activeAmenityId,
      stayType: searchParams.get('stayType') || '',
      furnishingStatus: searchParams.get('furnishingStatus') || '',
      roomDetails: searchParams.get('roomDetails') || '',
      bathrooms: searchParams.get('bathrooms') || '',
      minPrice: searchParams.get('minPrice') || '',
      maxPrice: searchParams.get('maxPrice') || '',
      availableFrom: searchParams.get('moveIn') || '',
      sort: searchParams.get('sort') || 'newest',
    };
  };

  /* ── Draft Filter States ── */
  const [draftFilters, setDraftFilters] = useState(getInitialFilters);
  const [appliedFilters, setAppliedFilters] = useState(getInitialFilters);
  const [showMobileFilters, setShowMobileFilters] = useState(false);
  const [page, setPage] = useState(1);

  useEffect(() => {
    const initial = getInitialFilters();
    setDraftFilters(initial);
    setAppliedFilters(initial);
  }, [searchParams, categoryName, listingTypes, propertyTypes]);

  const navigate = useNavigate();

  /* ── Handler to Apply Form Filters ── */
  const handleApplyFilters = () => {
    setAppliedFilters({ ...draftFilters });
    setPage(1);

    // If category dropdown was changed, update path slug dynamically
    let targetPathSlug = categoryName;
    if (draftFilters.listingTypeId) {
      const selectedCat = listingTypes.find(lt => String(lt.id) === String(draftFilters.listingTypeId));
      if (selectedCat?.name) {
        targetPathSlug = encodeURIComponent(selectedCat.name.toLowerCase().replace(/\s+/g, '-'));
      }
    }

    const params = new URLSearchParams();
    if (draftFilters.listingTypeId) params.set('listingTypeId', draftFilters.listingTypeId);
    if (draftFilters.propertyTypeId) params.set('propertyTypeId', draftFilters.propertyTypeId);
    if (draftFilters.amenityId) params.set('amenityId', draftFilters.amenityId);
    if (draftFilters.searchTerm) params.set('search', draftFilters.searchTerm);
    if (draftFilters.city) params.set('city', draftFilters.city);
    if (draftFilters.stayType) params.set('stayType', draftFilters.stayType);
    if (draftFilters.furnishingStatus) params.set('furnishingStatus', draftFilters.furnishingStatus);
    if (draftFilters.roomDetails) params.set('roomDetails', draftFilters.roomDetails);
    if (draftFilters.bathrooms) params.set('bathrooms', draftFilters.bathrooms);
    if (draftFilters.minPrice) params.set('minPrice', draftFilters.minPrice);
    if (draftFilters.maxPrice) params.set('maxPrice', draftFilters.maxPrice);
    if (draftFilters.availableFrom) params.set('moveIn', draftFilters.availableFrom);
    if (draftFilters.sort && draftFilters.sort !== 'newest') params.set('sort', draftFilters.sort);

    const targetUrl = `/category/${targetPathSlug}${params.toString() ? `?${params.toString()}` : ''}`;
    navigate(targetUrl, { replace: true });
    setShowMobileFilters(false);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  /* ── Reset All Filters ── */
  const handleResetFilters = () => {
    const emptyFilters = {
      searchTerm: '',
      city: '',
      propertyTypeId: activePropertyTypeId,
      listingTypeId: activeListingTypeId,
      amenityId: '',
      stayType: '',
      furnishingStatus: '',
      roomDetails: '',
      bathrooms: '',
      minPrice: '',
      maxPrice: '',
      availableFrom: '',
      sort: 'newest',
    };
    setDraftFilters(emptyFilters);
    setAppliedFilters(emptyFilters);
    setPage(1);
    if (activeListingTypeId) {
      setSearchParams({ listingTypeId: activeListingTypeId });
    } else if (activePropertyTypeId) {
      setSearchParams({ propertyTypeId: activePropertyTypeId });
    } else {
      setSearchParams({});
    }
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  /* ── React Select Dropdown Options ── */
  const propertyTypeOptions = [
    { value: '', label: 'All Property Types' },
    ...propertyTypes.map((pt) => ({ value: String(pt.id), label: pt.name }))
  ];

  const categoryOptions = [
    { value: '', label: 'All Categories' },
    ...listingTypes.map((lt) => ({ value: String(lt.id), label: lt.name }))
  ];

  const furnishingOptions = [
    { value: '', label: 'Any Status' },
    { value: 'furnished', label: 'Furnished' },
    { value: 'semi-furnished', label: 'Semi-Furnished' },
    { value: 'unfurnished', label: 'Unfurnished' }
  ];

  const bathroomOptions = [
    { value: '', label: 'Any' },
    { value: '1', label: '1+' },
    { value: '2', label: '2+' },
    { value: '3', label: '3+' },
    { value: '4', label: '4+' }
  ];

  const sortOptions = [
    { value: 'newest', label: 'Newest First' },
    { value: 'oldest', label: 'Oldest First' },
    { value: 'price_asc', label: 'Price: Low to High' },
    { value: 'price_desc', label: 'Price: High to Low' }
  ];

  const amenityOptions = [
    { value: '', label: 'All Amenities' },
    ...amenitiesList.map((am) => ({ value: String(am.id), label: am.name }))
  ];

  /* ── Combined API Search Parameters ── */
  const queryApiParams = {
    page,
    limit: 12,
    sort: appliedFilters.sort,
    ...(appliedFilters.searchTerm && { search: appliedFilters.searchTerm }),
    ...(appliedFilters.city && { city: appliedFilters.city }),
    ...(appliedFilters.propertyTypeId && { propertyTypeId: appliedFilters.propertyTypeId }),
    ...(appliedFilters.listingTypeId && { listingTypeId: appliedFilters.listingTypeId }),
    ...(appliedFilters.amenityId && { amenityId: appliedFilters.amenityId }),
    ...(appliedFilters.stayType && { stayType: appliedFilters.stayType }),
    ...(appliedFilters.furnishingStatus && { furnishingStatus: appliedFilters.furnishingStatus }),
    ...(appliedFilters.roomDetails && { roomDetails: appliedFilters.roomDetails }),
    ...(appliedFilters.bathrooms && { bathrooms: appliedFilters.bathrooms }),
    ...(appliedFilters.minPrice && { minPrice: appliedFilters.minPrice }),
    ...(appliedFilters.maxPrice && { maxPrice: appliedFilters.maxPrice }),
    ...(appliedFilters.availableFrom && { availableFrom: appliedFilters.availableFrom }),
  };

  /* ── Dynamic Listings Search Query ── */
  const { data: searchResults, isLoading, isFetching } = useQuery({
    queryKey: ['categorySearchResults', queryApiParams],
    queryFn: async () => {
      const res = await listingService.getListings(queryApiParams);
      return res?.data || res || {};
    },
    staleTime: 2 * 60 * 1000
  });

  const rawListings = searchResults?.items || [];
  const listings = rawListings.map(mapPropertyData);
  const pagination = searchResults?.pagination || { totalItems: 0, totalPages: 1, currentPage: 1 };

  // Dynamically resolve display title based on selected filters (Amenity, Category, or Property Type)
  const currentAmenityObj = amenitiesList.find(am => String(am.id) === String(draftFilters.amenityId));
  const currentCategoryObj = listingTypes.find(lt => String(lt.id) === String(draftFilters.listingTypeId));
  const currentPropertyTypeObj = propertyTypes.find(pt => String(pt.id) === String(draftFilters.propertyTypeId));

  let dynamicTitle = cleanCategoryName;
  if (currentAmenityObj?.name) {
    dynamicTitle = currentAmenityObj.name;
  } else if (currentCategoryObj?.name) {
    dynamicTitle = currentCategoryObj.name;
  } else if (currentPropertyTypeObj?.name) {
    dynamicTitle = currentPropertyTypeObj.name;
  }

  const formattedCategoryTitle = dynamicTitle
    ? dynamicTitle.charAt(0).toUpperCase() + dynamicTitle.slice(1)
    : 'Properties';

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-24">
      {/* Top Header Banner */}
      <div className="bg-white border-b border-gray-200 py-8 px-6 lg:px-16 shadow-2xs">
        <div className="max-w-[1400px] mx-auto">
          <div className="flex items-center gap-2 text-xs font-semibold text-gray-500 mb-3">
            <Link to="/" className="hover:text-primary transition-colors">Home</Link>
            <ChevronRight size={14} className="text-gray-400" />
            <Link to="/browse" className="hover:text-primary transition-colors">Browse</Link>
            <ChevronRight size={14} className="text-gray-400" />
            <span className="text-primary font-bold capitalize">{formattedCategoryTitle}</span>
          </div>

          <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div>
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-extrabold text-gray-900 tracking-tight capitalize">
                {formattedCategoryTitle} Listings
              </h1>
              <p className="text-gray-500 text-sm mt-1">
                Showing properties under {formattedCategoryTitle} category
              </p>
            </div>
            <span className="bg-blue-50 text-primary border border-blue-100 text-xs font-extrabold px-4 py-2 rounded-full w-fit">
              {pagination.totalItems} Properties Available
            </span>
          </div>
        </div>
      </div>

      <div className="max-w-[1400px] mx-auto px-6 lg:px-16 pt-8">
        {/* Main Grid: Sidebar Filters + Property Cards */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
          
          {/* Mobile Filter Toggle Button */}
          <div className="lg:hidden col-span-full flex items-center justify-between bg-white p-4 rounded-xl border border-gray-200 shadow-xs">
            <button
              onClick={() => setShowMobileFilters(true)}
              className="flex items-center gap-2 bg-primary text-white text-sm font-bold px-4 py-2.5 rounded-lg"
            >
              <SlidersHorizontal size={16} /> Filters
            </button>
            <span className="text-xs font-bold text-gray-500">
              {pagination.totalItems} Properties
            </span>
          </div>

          {/* Desktop Left Sidebar Filter Panel */}
          <aside className="hidden lg:block lg:col-span-3 bg-white rounded-2xl border border-gray-200 p-6 shadow-xs h-fit space-y-6">
            <div className="flex items-center justify-between pb-4 border-b border-gray-100">
              <h3 className="font-extrabold text-gray-900 text-base flex items-center gap-2">
                <Filter size={18} className="text-primary" /> Filter Properties
              </h3>
              <button
                onClick={handleResetFilters}
                className="text-xs font-bold text-gray-500 hover:text-red-500 flex items-center gap-1 transition-colors"
              >
                <RotateCcw size={12} /> Reset
              </button>
            </div>

            {/* Filter Item 1: Keyword Search */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Search Keyword</label>
              <div className="relative">
                <Search size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400" />
                <input
                  type="text"
                  placeholder="e.g. Modern, Luxury, Park"
                  value={draftFilters.searchTerm}
                  onChange={(e) => setDraftFilters({ ...draftFilters, searchTerm: e.target.value })}
                  className="w-full pl-10 pr-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-sm font-medium focus:border-primary outline-none transition-colors"
                />
              </div>
            </div>

            {/* Filter Item 2: City / Location */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">City / Location</label>
              <input
                type="text"
                placeholder="e.g. Mumbai, Delhi, Bangalore"
                value={draftFilters.city}
                onChange={(e) => setDraftFilters({ ...draftFilters, city: e.target.value })}
                className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-sm font-medium focus:border-primary outline-none transition-colors"
              />
            </div>

            {/* Filter Item 3: Property Type */}
            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Property Type</label>
                {isPropertyTypeParam && (
                  <span className="text-[10px] font-bold text-blue-600 bg-blue-50 px-2 py-0.5 rounded border border-blue-100">
                    Fixed Property Type
                  </span>
                )}
              </div>
              <Select
                options={propertyTypeOptions}
                styles={customSelectStyles}
                isDisabled={isPropertyTypeParam}
                value={propertyTypeOptions.find((opt) => opt.value === draftFilters.propertyTypeId) || propertyTypeOptions[0]}
                onChange={(opt) => setDraftFilters({ ...draftFilters, propertyTypeId: opt ? opt.value : '' })}
              />
            </div>

            {/* Filter Item 4: Category / Listing Type */}
            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Category</label>
                {!isPropertyTypeParam && !isAmenityParam && (
                  <span className="text-[10px] font-bold text-blue-600 bg-blue-50 px-2 py-0.5 rounded border border-blue-100">
                    Fixed Category
                  </span>
                )}
              </div>
              <Select
                options={categoryOptions}
                styles={customSelectStyles}
                isDisabled={!isPropertyTypeParam && !isAmenityParam}
                value={categoryOptions.find((opt) => opt.value === draftFilters.listingTypeId) || categoryOptions[0]}
                onChange={(opt) => setDraftFilters({ ...draftFilters, listingTypeId: opt ? opt.value : '' })}
              />
            </div>

            {/* Filter Item 4.5: Amenities */}
            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Amenities</label>
                {isAmenityParam && (
                  <span className="text-[10px] font-bold text-blue-600 bg-blue-50 px-2 py-0.5 rounded border border-blue-100">
                    Fixed Amenity
                  </span>
                )}
              </div>
              <Select
                options={amenityOptions}
                styles={customSelectStyles}
                isDisabled={isAmenityParam}
                value={amenityOptions.find((opt) => opt.value === draftFilters.amenityId) || amenityOptions[0]}
                onChange={(opt) => setDraftFilters({ ...draftFilters, amenityId: opt ? opt.value : '' })}
              />
            </div>

            {/* Filter Item 5: Stay Duration */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Stay Type</label>
              <div className="grid grid-cols-2 gap-2">
                {[
                  { value: '', label: 'All' },
                  { value: 'long_stay', label: 'Long Stay' },
                  { value: 'short_stay', label: 'Short Stay' }
                ].map((st) => (
                  <button
                    key={st.value}
                    type="button"
                    onClick={() => setDraftFilters({ ...draftFilters, stayType: st.value })}
                    className={`py-2 rounded-xl text-xs font-bold border transition-all ${
                      draftFilters.stayType === st.value
                        ? 'bg-primary text-white border-primary shadow-xs'
                        : 'bg-gray-50 text-gray-700 border-gray-200 hover:bg-gray-100'
                    }`}
                  >
                    {st.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Filter Item 6: Furnishing Status */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Furnishing</label>
              <Select
                options={furnishingOptions}
                styles={customSelectStyles}
                value={furnishingOptions.find((opt) => opt.value === draftFilters.furnishingStatus) || furnishingOptions[0]}
                onChange={(opt) => setDraftFilters({ ...draftFilters, furnishingStatus: opt ? opt.value : '' })}
              />
            </div>

            {/* Filter Item 7: Rooms / BHK */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Rooms / BHK</label>
              <input
                type="text"
                placeholder="e.g. 1 BHK, 2 BHK"
                value={draftFilters.roomDetails}
                onChange={(e) => setDraftFilters({ ...draftFilters, roomDetails: e.target.value })}
                className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-sm font-medium focus:border-primary outline-none transition-colors"
              />
            </div>

            {/* Filter Item 8: Bathrooms */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Bathrooms</label>
              <Select
                options={bathroomOptions}
                styles={customSelectStyles}
                value={bathroomOptions.find((opt) => opt.value === draftFilters.bathrooms) || bathroomOptions[0]}
                onChange={(opt) => setDraftFilters({ ...draftFilters, bathrooms: opt ? opt.value : '' })}
              />
            </div>

            {/* Filter Item 9: Price Range */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Price Range ($)</label>
              <div className="flex items-center gap-2">
                <input
                  type="number"
                  placeholder="Min"
                  value={draftFilters.minPrice}
                  onChange={(e) => setDraftFilters({ ...draftFilters, minPrice: e.target.value })}
                  className="w-1/2 px-3 py-2 bg-gray-50 border border-gray-200 rounded-xl text-xs font-medium focus:border-primary outline-none"
                />
                <span className="text-gray-400 font-bold">-</span>
                <input
                  type="number"
                  placeholder="Max"
                  value={draftFilters.maxPrice}
                  onChange={(e) => setDraftFilters({ ...draftFilters, maxPrice: e.target.value })}
                  className="w-1/2 px-3 py-2 bg-gray-50 border border-gray-200 rounded-xl text-xs font-medium focus:border-primary outline-none"
                />
              </div>
            </div>

            {/* Filter Item 10: Available From / Move-in Date */}
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-gray-700 uppercase tracking-wider">Available From</label>
              <div className="relative">
                <Calendar size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400" />
                <input
                  type="date"
                  value={draftFilters.availableFrom}
                  onChange={(e) => setDraftFilters({ ...draftFilters, availableFrom: e.target.value })}
                  className="w-full pl-10 pr-3 py-2 bg-gray-50 border border-gray-200 rounded-xl text-xs font-medium focus:border-primary outline-none"
                />
              </div>
            </div>

            {/* Apply Filters Button */}
            <button
              onClick={handleApplyFilters}
              className="w-full bg-primary text-white font-bold text-sm py-3 rounded-xl shadow-md hover:bg-blue-700 transition-all active:scale-98"
            >
              Apply Filters
            </button>
          </aside>

          {/* Right Column: Search Results Grid */}
          <main className="lg:col-span-9 space-y-6">
            
            {/* Toolbar: Sort & Count */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-white p-4 rounded-2xl border border-gray-200 shadow-2xs">
              <div className="text-sm font-semibold text-gray-600">
                Found <span className="font-extrabold text-gray-900">{pagination.totalItems}</span> properties
              </div>

              <div className="flex items-center gap-3 self-end sm:self-auto">
                <span className="text-xs font-bold text-gray-500 whitespace-nowrap">Sort by:</span>
                <div className="w-48">
                  <Select
                    options={sortOptions}
                    styles={topBarSortSelectStyles}
                    value={sortOptions.find((opt) => opt.value === draftFilters.sort) || sortOptions[0]}
                    onChange={(opt) => {
                      const newSort = opt ? opt.value : 'newest';
                      setDraftFilters({ ...draftFilters, sort: newSort });
                      setAppliedFilters({ ...appliedFilters, sort: newSort });
                    }}
                  />
                </div>
              </div>
            </div>

            {/* Grid Results */}
            {isLoading || isFetching ? (
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
                {[...Array(6)].map((_, i) => (
                  <PropertyCardShimmer key={i} />
                ))}
              </div>
            ) : listings.length === 0 ? (
              <div className="bg-white rounded-2xl border border-gray-200 p-12 text-center shadow-2xs max-w-lg mx-auto my-8">
                <Building className="w-16 h-16 text-gray-300 mx-auto mb-4" />
                <h3 className="text-xl font-bold text-gray-900 mb-2">No Category Properties Found</h3>
                <p className="text-gray-500 text-sm mb-6 leading-relaxed">
                  No properties match your current category or search criteria. Try adjusting your filters.
                </p>
                <button
                  onClick={handleResetFilters}
                  className="bg-primary text-white font-bold text-sm px-8 py-3 rounded-xl shadow-md hover:bg-blue-700 transition-colors"
                >
                  Reset All Filters
                </button>
              </div>
            ) : (
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
                {listings.map((property) => (
                  <PropertyCard key={property.id} property={property} />
                ))}
              </div>
            )}

            {/* Pagination Controls */}
            {pagination.totalPages > 1 && (
              <div className="flex items-center justify-center gap-2 pt-6">
                <button
                  disabled={page <= 1}
                  onClick={() => { setPage(prev => Math.max(prev - 1, 1)); window.scrollTo({ top: 0, behavior: 'smooth' }); }}
                  className="w-9 h-9 flex items-center justify-center rounded-full text-gray-600 bg-white border border-gray-200 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors shadow-2xs"
                >
                  <ChevronLeft size={16} />
                </button>

                {Array.from({ length: pagination.totalPages }, (_, i) => i + 1).map((p) => (
                  <button
                    key={p}
                    onClick={() => { setPage(p); window.scrollTo({ top: 0, behavior: 'smooth' }); }}
                    className={`w-9 h-9 flex items-center justify-center rounded-xl font-bold text-sm transition-all ${
                      page === p
                        ? 'bg-primary text-white shadow-sm'
                        : 'bg-white text-gray-700 border border-gray-200 hover:bg-gray-50'
                    }`}
                  >
                    {p}
                  </button>
                ))}

                <button
                  disabled={page >= pagination.totalPages}
                  onClick={() => { setPage(prev => Math.min(prev + 1, pagination.totalPages)); window.scrollTo({ top: 0, behavior: 'smooth' }); }}
                  className="w-9 h-9 flex items-center justify-center rounded-full text-gray-600 bg-white border border-gray-200 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors shadow-2xs"
                >
                  <ChevronRight size={16} />
                </button>
              </div>
            )}
          </main>

        </div>
      </div>

      {/* Mobile Slide-over Filters Drawer */}
      {showMobileFilters && (
        <div className="fixed inset-0 bg-black/50 z-50 flex justify-end lg:hidden">
          <div className="w-full max-w-xs bg-white h-full p-6 overflow-y-auto space-y-6 animate-in slide-in-from-right duration-200">
            <div className="flex items-center justify-between pb-4 border-b border-gray-100">
              <h3 className="font-extrabold text-gray-900 text-base">Filter Properties</h3>
              <button onClick={() => setShowMobileFilters(false)} className="p-1 text-gray-500 hover:text-gray-900">
                <X size={20} />
              </button>
            </div>

            {/* Mobile Filter Controls */}
            <div className="space-y-4">
              <div className="space-y-1">
                <label className="text-xs font-bold text-gray-700 uppercase">Search Keyword</label>
                <input
                  type="text"
                  placeholder="Keyword"
                  value={draftFilters.searchTerm}
                  onChange={(e) => setDraftFilters({ ...draftFilters, searchTerm: e.target.value })}
                  className="w-full px-3 py-2 bg-gray-50 border rounded-lg text-sm"
                />
              </div>

              <div className="space-y-1">
                <label className="text-xs font-bold text-gray-700 uppercase">City</label>
                <input
                  type="text"
                  placeholder="City"
                  value={draftFilters.city}
                  onChange={(e) => setDraftFilters({ ...draftFilters, city: e.target.value })}
                  className="w-full px-3 py-2 bg-gray-50 border rounded-lg text-sm"
                />
              </div>

              <div className="space-y-1">
                <div className="flex items-center justify-between">
                  <label className="text-xs font-bold text-gray-700 uppercase">Property Type</label>
                  {isPropertyTypeParam && <span className="text-[10px] font-bold text-blue-600">Fixed</span>}
                </div>
                <Select
                  options={propertyTypeOptions}
                  styles={customSelectStyles}
                  isDisabled={isPropertyTypeParam}
                  value={propertyTypeOptions.find((opt) => opt.value === draftFilters.propertyTypeId) || propertyTypeOptions[0]}
                  onChange={(opt) => setDraftFilters({ ...draftFilters, propertyTypeId: opt ? opt.value : '' })}
                />
              </div>

              <div className="space-y-1">
                <div className="flex items-center justify-between">
                  <label className="text-xs font-bold text-gray-700 uppercase">Category</label>
                  {!isPropertyTypeParam && <span className="text-[10px] font-bold text-blue-600">Fixed</span>}
                </div>
                <Select
                  options={categoryOptions}
                  styles={customSelectStyles}
                  isDisabled={!isPropertyTypeParam}
                  value={categoryOptions.find((opt) => opt.value === draftFilters.listingTypeId) || categoryOptions[0]}
                  onChange={(opt) => setDraftFilters({ ...draftFilters, listingTypeId: opt ? opt.value : '' })}
                />
              </div>

              <div className="space-y-1">
                <label className="text-xs font-bold text-gray-700 uppercase">Furnishing</label>
                <Select
                  options={furnishingOptions}
                  styles={customSelectStyles}
                  value={furnishingOptions.find((opt) => opt.value === draftFilters.furnishingStatus) || furnishingOptions[0]}
                  onChange={(opt) => setDraftFilters({ ...draftFilters, furnishingStatus: opt ? opt.value : '' })}
                />
              </div>

              <div className="pt-4 flex items-center gap-3">
                <button
                  onClick={handleResetFilters}
                  className="w-1/2 py-2.5 border border-gray-200 text-gray-700 text-xs font-bold rounded-xl"
                >
                  Reset
                </button>
                <button
                  onClick={handleApplyFilters}
                  className="w-1/2 py-2.5 bg-primary text-white text-xs font-bold rounded-xl"
                >
                  Apply
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default CategoryDetails;