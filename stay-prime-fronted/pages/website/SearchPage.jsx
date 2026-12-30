import React, { useState, useEffect } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { 
  Search, SlidersHorizontal, Filter, X, 
  RotateCcw, Calendar
} from 'lucide-react';
import Select from 'react-select';
import listingService from '../../api/services/listingService';
import propertyTypeService from '../../api/services/propertyTypeService';
import listingTypeService from '../../api/services/listingTypeService';
import amenitiesService from '../../api/services/amenitiesService';
import PropertyCard from '../../components/website/PropertyCard';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';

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
  menuList: (base) => ({
    ...base,
    padding: '4px',
    msOverflowStyle: 'none',
    scrollbarWidth: 'none',
    '&::-webkit-scrollbar': {
      display: 'none'
    }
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

const SearchPage = () => {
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

  /* ── Helper to parse initial params from URL ── */
  const getInitialFilters = () => {
    const pTypeId = searchParams.get('propertyTypeId') || '';
    const pTypeName = searchParams.get('propertyType') || '';
    let resolvedPropTypeId = pTypeId;

    if (!resolvedPropTypeId && pTypeName && propertyTypes.length > 0) {
      const matched = propertyTypes.find(
        (pt) => pt.name.toLowerCase() === pTypeName.toLowerCase()
      );
      if (matched) resolvedPropTypeId = String(matched.id);
    }

    return {
      searchTerm: searchParams.get('search') || searchParams.get('where') || '',
      city: searchParams.get('city') || '',
      propertyTypeId: resolvedPropTypeId,
      listingTypeId: searchParams.get('listingTypeId') || '',
      stayType: searchParams.get('stayType') || '',
      furnishingStatus: searchParams.get('furnishingStatus') || '',
      roomDetails: searchParams.get('roomDetails') || '',
      bathrooms: searchParams.get('bathrooms') || '',
      minPrice: searchParams.get('minPrice') || '',
      maxPrice: searchParams.get('maxPrice') || '',
      availableFrom: searchParams.get('moveIn') || searchParams.get('availableFrom') || '',
      sort: searchParams.get('sort') || 'newest',
      isFeatured: searchParams.get('isFeatured') === 'true',
      isTrending: searchParams.get('isTrending') === 'true',
    };
  };

  /* ── Draft Filter States (Form UI inputs) ── */
  const [draftFilters, setDraftFilters] = useState(getInitialFilters);

  /* ── Active Applied Filter States (Passed to API) ── */
  const [appliedFilters, setAppliedFilters] = useState(getInitialFilters);
  const [showMobileFilters, setShowMobileFilters] = useState(false);
  const [page, setPage] = useState(1);

  // Sync when URL params or propertyTypes resolve initially (e.g. from Hero section redirect)
  useEffect(() => {
    const initial = getInitialFilters();
    setDraftFilters(initial);
    setAppliedFilters(initial);
  }, [searchParams, propertyTypes]);

  /* ── Handler to Apply Form Filters ── */
  const handleApplyFilters = () => {
    setAppliedFilters({ ...draftFilters });
    setPage(1);

    // Sync to URL params for refresh preservation
    const params = new URLSearchParams();
    if (draftFilters.searchTerm) params.set('search', draftFilters.searchTerm);
    if (draftFilters.city) params.set('city', draftFilters.city);
    if (draftFilters.propertyTypeId) params.set('propertyTypeId', draftFilters.propertyTypeId);
    if (draftFilters.listingTypeId) params.set('listingTypeId', draftFilters.listingTypeId);
    if (draftFilters.stayType) params.set('stayType', draftFilters.stayType);
    if (draftFilters.furnishingStatus) params.set('furnishingStatus', draftFilters.furnishingStatus);
    if (draftFilters.roomDetails) params.set('roomDetails', draftFilters.roomDetails);
    if (draftFilters.bathrooms) params.set('bathrooms', draftFilters.bathrooms);
    if (draftFilters.minPrice) params.set('minPrice', draftFilters.minPrice);
    if (draftFilters.maxPrice) params.set('maxPrice', draftFilters.maxPrice);
    if (draftFilters.availableFrom) params.set('moveIn', draftFilters.availableFrom);
    if (draftFilters.sort && draftFilters.sort !== 'newest') params.set('sort', draftFilters.sort);
    if (draftFilters.isFeatured) params.set('isFeatured', 'true');
    if (draftFilters.isTrending) params.set('isTrending', 'true');

    setSearchParams(params, { replace: true });
    setShowMobileFilters(false);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  /* ── Reset All Filters ── */
  const handleResetFilters = () => {
    const emptyFilters = {
      searchTerm: '',
      city: '',
      propertyTypeId: '',
      listingTypeId: '',
      stayType: '',
      furnishingStatus: '',
      roomDetails: '',
      bathrooms: '',
      minPrice: '',
      maxPrice: '',
      availableFrom: '',
      sort: 'newest',
      isFeatured: false,
      isTrending: false,
    };
    setDraftFilters(emptyFilters);
    setAppliedFilters(emptyFilters);
    setPage(1);
    setSearchParams({});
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

  /* ── Combined API Search Parameters ── */
  const queryApiParams = {
    page,
    limit: 12,
    sort: appliedFilters.sort,
    ...(appliedFilters.searchTerm && { search: appliedFilters.searchTerm }),
    ...(appliedFilters.city && { city: appliedFilters.city }),
    ...(appliedFilters.propertyTypeId && { propertyTypeId: appliedFilters.propertyTypeId }),
    ...(appliedFilters.listingTypeId && { listingTypeId: appliedFilters.listingTypeId }),
    ...(appliedFilters.stayType && { stayType: appliedFilters.stayType }),
    ...(appliedFilters.furnishingStatus && { furnishingStatus: appliedFilters.furnishingStatus }),
    ...(appliedFilters.roomDetails && { roomDetails: appliedFilters.roomDetails }),
    ...(appliedFilters.bathrooms && { bathrooms: appliedFilters.bathrooms }),
    ...(appliedFilters.minPrice && { minPrice: appliedFilters.minPrice }),
    ...(appliedFilters.maxPrice && { maxPrice: appliedFilters.maxPrice }),
    ...(appliedFilters.availableFrom && { availableFrom: appliedFilters.availableFrom }),
    ...(appliedFilters.isFeatured && { isFeatured: true }),
    ...(appliedFilters.isTrending && { isTrending: true }),
  };

  /* ── Fetch Filtered Listings ── */
  const { data: searchResults, isLoading, isFetching } = useQuery({
    queryKey: ['searchListings', queryApiParams],
    queryFn: async () => {
      const res = await listingService.getListings(queryApiParams);
      return res?.data || {};
    },
    keepPreviousData: true,
  });

  const listingsList = searchResults?.items || [];
  const pagination = searchResults?.pagination || {};

  return (
    <div className="w-full min-h-screen bg-gray-50 font-sans pb-16">
      
      {/* Search Header Banner */}
      <div className="bg-white border-b border-gray-200 py-6 px-4 md:px-8 lg:px-16 shadow-xs">
        <div className="mx-auto">
          <h1 className="text-2xl md:text-3xl font-extrabold text-gray-900 mb-4">
            Search Properties
          </h1>

          {/* Main Top Bar Input */}
          <div className="grid grid-cols-1 md:grid-cols-4 gap-3 bg-gray-50 p-3 rounded-2xl border border-gray-200">
            
            {/* Search / Location input */}
            <div className="relative md:col-span-2">
              <input
                type="text"
                value={draftFilters.searchTerm}
                onChange={(e) => setDraftFilters({ ...draftFilters, searchTerm: e.target.value })}
                onKeyDown={(e) => { if (e.key === 'Enter') handleApplyFilters(); }}
                placeholder="Search by city, area, or property name..."
                className="w-full pl-10 pr-4 py-2.5 bg-white border border-gray-200 rounded-xl text-sm outline-none focus:border-blue-500 font-medium"
              />
              <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400" size={18} />
              {draftFilters.searchTerm && (
                <button 
                  onClick={() => {
                    const updated = { ...draftFilters, searchTerm: '' };
                    setDraftFilters(updated);
                  }} 
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                >
                  <X size={16} />
                </button>
              )}
            </div>

            {/* Move-in Date */}
            <div className="relative">
              <input
                type="date"
                value={draftFilters.availableFrom}
                onChange={(e) => setDraftFilters({ ...draftFilters, availableFrom: e.target.value })}
                className="w-full pl-10 pr-4 py-2.5 bg-white border border-gray-200 rounded-xl text-sm outline-none focus:border-blue-500 font-medium text-gray-700"
              />
              <Calendar className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" size={18} />
            </div>

            {/* React Select Sort & Mobile Filter Toggle */}
            <div className="flex items-center gap-2">
              <div className="w-full">
                <Select
                  value={sortOptions.find((opt) => opt.value === draftFilters.sort)}
                  onChange={(option) => {
                    const newSort = option?.value || 'newest';
                    setDraftFilters({ ...draftFilters, sort: newSort });
                    setAppliedFilters({ ...appliedFilters, sort: newSort });
                  }}
                  options={sortOptions}
                  styles={topBarSortSelectStyles}
                  isSearchable={false}
                />
              </div>

              <button
                onClick={() => setShowMobileFilters(!showMobileFilters)}
                className="md:hidden flex items-center justify-center p-2.5 bg-blue-600 text-white rounded-xl font-bold shrink-0"
              >
                <Filter size={20} />
              </button>
            </div>

          </div>
        </div>
      </div>

      {/* Main Content Layout */}
      <div className="mx-auto px-4 md:px-8 lg:px-16 py-8 flex flex-col md:flex-row gap-8">
        
        {/* Sidebar Filters */}
        <aside 
          className={`w-full md:w-72 shrink-0 bg-white p-5 rounded-2xl border border-gray-200 shadow-xs h-fit max-h-[calc(100vh-6rem)] overflow-y-auto no-scrollbar md:sticky md:top-24 ${
            showMobileFilters ? 'block' : 'hidden md:block'
          }`}
        >
          <div className="flex items-center justify-between pb-4 border-b border-gray-100 mb-5">
            <div className="flex items-center gap-2 text-gray-900 font-bold text-base">
              <SlidersHorizontal size={18} className="text-blue-600" />
              <span>Filters</span>
            </div>
            <button
              onClick={handleResetFilters}
              className="text-xs font-semibold text-blue-600 hover:text-blue-800 flex items-center gap-1"
            >
              <RotateCcw size={13} /> Reset
            </button>
          </div>

          <div className="space-y-5">
            
            {/* React Select: Property Type Filter */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Property Type
              </label>
              <Select
                value={propertyTypeOptions.find((opt) => opt.value === String(draftFilters.propertyTypeId)) || propertyTypeOptions[0]}
                onChange={(option) => setDraftFilters({ ...draftFilters, propertyTypeId: option?.value || '' })}
                options={propertyTypeOptions}
                styles={customSelectStyles}
                isSearchable={true}
                placeholder="All Property Types"
              />
            </div>

            {/* React Select: Category / Listing Type Filter */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Category
              </label>
              <Select
                value={categoryOptions.find((opt) => opt.value === String(draftFilters.listingTypeId)) || categoryOptions[0]}
                onChange={(option) => setDraftFilters({ ...draftFilters, listingTypeId: option?.value || '' })}
                options={categoryOptions}
                styles={customSelectStyles}
                isSearchable={true}
                placeholder="All Categories"
              />
            </div>

            {/* Stay Type Buttons */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Stay Type
              </label>
              <div className="grid grid-cols-3 gap-1.5 p-1 bg-gray-100 rounded-xl">
                {[
                  { id: '', label: 'Any' },
                  { id: 'long_stay', label: 'Long' },
                  { id: 'short_stay', label: 'Short' },
                ].map((st) => (
                  <button
                    key={st.id}
                    type="button"
                    onClick={() => setDraftFilters({ ...draftFilters, stayType: st.id })}
                    className={`py-1.5 text-xs font-bold rounded-lg transition-all ${
                      draftFilters.stayType === st.id ? 'bg-white text-blue-600 shadow-xs' : 'text-gray-500'
                    }`}
                  >
                    {st.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Price Range */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Price Range (XAF)
              </label>
              <div className="flex items-center gap-2">
                <input
                  type="number"
                  placeholder="Min"
                  value={draftFilters.minPrice}
                  onChange={(e) => setDraftFilters({ ...draftFilters, minPrice: e.target.value })}
                  className="w-full py-2 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm outline-none focus:border-blue-500"
                />
                <span className="text-gray-400 font-bold">-</span>
                <input
                  type="number"
                  placeholder="Max"
                  value={draftFilters.maxPrice}
                  onChange={(e) => setDraftFilters({ ...draftFilters, maxPrice: e.target.value })}
                  className="w-full py-2 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm outline-none focus:border-blue-500"
                />
              </div>
            </div>

            {/* React Select: Furnishing Status */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Furnishing Status
              </label>
              <Select
                value={furnishingOptions.find((opt) => opt.value === draftFilters.furnishingStatus) || furnishingOptions[0]}
                onChange={(option) => setDraftFilters({ ...draftFilters, furnishingStatus: option?.value || '' })}
                options={furnishingOptions}
                styles={customSelectStyles}
                isSearchable={false}
                placeholder="Any Status"
              />
            </div>

            {/* Room Details / BHK */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Bedrooms / BHK
              </label>
              <input
                type="text"
                placeholder="e.g. 1 BHK, 2 BHK"
                value={draftFilters.roomDetails}
                onChange={(e) => setDraftFilters({ ...draftFilters, roomDetails: e.target.value })}
                className="w-full py-2 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm outline-none focus:border-blue-500"
              />
            </div>

            {/* React Select: Bathrooms */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Bathrooms
              </label>
              <Select
                value={bathroomOptions.find((opt) => opt.value === draftFilters.bathrooms) || bathroomOptions[0]}
                onChange={(option) => setDraftFilters({ ...draftFilters, bathrooms: option?.value || '' })}
                options={bathroomOptions}
                styles={customSelectStyles}
                isSearchable={false}
                placeholder="Any"
              />
            </div>

            {/* Special Badges / Collections */}
            <div>
              <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                Collections & Highlights
              </label>
              <div className="space-y-2 pt-0.5">
                <label className="flex items-center gap-2.5 text-sm font-semibold text-gray-700 cursor-pointer select-none">
                  <input
                    type="checkbox"
                    checked={!!draftFilters.isFeatured}
                    onChange={(e) => setDraftFilters({ ...draftFilters, isFeatured: e.target.checked })}
                    className="w-4 h-4 rounded text-blue-600 focus:ring-blue-500 border-gray-300 cursor-pointer"
                  />
                  <span>Featured Properties</span>
                </label>
                <label className="flex items-center gap-2.5 text-sm font-semibold text-gray-700 cursor-pointer select-none">
                  <input
                    type="checkbox"
                    checked={!!draftFilters.isTrending}
                    onChange={(e) => setDraftFilters({ ...draftFilters, isTrending: e.target.checked })}
                    className="w-4 h-4 rounded text-blue-600 focus:ring-blue-500 border-gray-300 cursor-pointer"
                  />
                  <span>Trending Properties</span>
                </label>
              </div>
            </div>

            {/* Apply Filters Button */}
            <div className="pt-2">
              <button
                type="button"
                onClick={handleApplyFilters}
                className="w-full bg-[#2563EB] hover:bg-blue-700 text-white font-bold py-2.5 px-4 rounded-xl transition-colors shadow-sm flex items-center justify-center gap-2"
              >
                <Filter size={16} />
                <span>Apply Filters</span>
              </button>
            </div>

          </div>
        </aside>

        {/* Results Grid */}
        <main className="flex-1 min-w-0">
          
          {/* Status Counter Bar */}
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-lg font-bold text-gray-800">
              {isLoading || isFetching ? (
                <span className="text-gray-400">Searching properties...</span>
              ) : (
                <span>
                  Showing{' '}
                  <span className="text-blue-600 font-extrabold">
                    {pagination.totalItems > 0
                      ? `${(pagination.currentPage - 1) * 12 + 1} - ${Math.min(
                          pagination.currentPage * 12,
                          pagination.totalItems
                        )}`
                      : listingsList.length}
                  </span>{' '}
                  of{' '}
                  <span className="text-gray-900 font-extrabold">
                    {pagination.totalItems ?? listingsList.length}
                  </span>{' '}
                  {pagination.totalItems === 1 ? 'Property' : 'Properties'}
                </span>
              )}
            </h2>
          </div>

          {/* Grid View */}
          {isLoading ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
              {Array.from({ length: 6 }).map((_, i) => (
                <PropertyCardShimmer key={i} />
              ))}
            </div>
          ) : listingsList.length > 0 ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
              {listingsList.map((item) => (
                <PropertyCard key={item.id} property={mapPropertyData(item)} />
              ))}
            </div>
          ) : (
            <div className="flex flex-col items-center justify-center py-20 bg-white border border-gray-200 rounded-3xl text-center px-4">
              <div className="w-16 h-16 bg-blue-50 rounded-full flex items-center justify-center mb-4 text-blue-600">
                <Search size={32} />
              </div>
              <h3 className="text-lg font-bold text-gray-900 mb-1">No Matching Properties Found</h3>
              <p className="text-sm text-gray-500 max-w-sm mb-6">
                Try adjusting your search criteria or resetting filters to explore all active listings.
              </p>
              <button
                onClick={handleResetFilters}
                className="px-6 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-bold rounded-xl text-sm transition-colors"
              >
                Reset All Filters
              </button>
            </div>
          )}

          {/* Pagination */}
          {pagination.totalPages > 1 && (
            <div className="flex items-center justify-center gap-2 mt-10">
              <button
                disabled={!pagination.hasPrevPage}
                onClick={() => {
                  setPage((prev) => Math.max(prev - 1, 1));
                  window.scrollTo({ top: 0, behavior: 'smooth' });
                }}
                className="px-4 py-2 border border-gray-200 rounded-xl text-sm font-semibold bg-white disabled:opacity-40"
              >
                Previous
              </button>
              <span className="text-sm font-bold text-gray-600 px-3">
                Page {pagination.currentPage} of {pagination.totalPages}
              </span>
              <button
                disabled={!pagination.hasNextPage}
                onClick={() => {
                  setPage((prev) => prev + 1);
                  window.scrollTo({ top: 0, behavior: 'smooth' });
                }}
                className="px-4 py-2 border border-gray-200 rounded-xl text-sm font-semibold bg-white disabled:opacity-40"
              >
                Next
              </button>
            </div>
          )}

        </main>
      </div>

    </div>
  );
};

export default SearchPage;
