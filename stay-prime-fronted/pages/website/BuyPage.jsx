import React, { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { LayoutGrid, List, Map, House, SlidersHorizontal, RotateCcw, ArrowRight } from 'lucide-react';
import { usePublicPropertyAttributesData } from '../../hooks/usePublicPropertyAttributesData';
import listingService from '../../api/services/listingService';
import api from '../../api/services/api';
import HeroSection, { selectStyles } from '../../components/website/HeroSection';
import Select from 'react-select';
import ListingCard from '../../components/website/ListingCard';
import Pagination from '../../components/common/Pagination';
import PropertyResultsMap from '../../components/website/PropertyResultsMap';
import bgImage from '../../assets/images/bg-b.png';

const sortOptions = [
  { value: 'newest', label: 'Newest first' },
  { value: 'oldest', label: 'Oldest first' },
  { value: 'price_asc', label: 'Price: low to high' },
  { value: 'price_desc', label: 'Price: high to low' },
];
const pageSizeOptions = [10, 20, 30, 50].map((value) => ({ value, label: String(value) }));


export default function BuyPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const purpose = searchParams.get('purpose') === 'sale' ? 'sale' : 'rent';
  const initialSearch = searchParams.get('search') || '';
  const initialPropertyTypeId = searchParams.get('propertyTypeId') || '';
  const [filters, setFilters] = useState({ search: initialSearch, propertyTypeId: initialPropertyTypeId, country: '', city: '', listingTypeId: '', minPrice: '', maxPrice: '', minArea: '', maxArea: '', bedrooms: '', bathrooms: '', landUseType: '' });
  const [applied, setApplied] = useState(() => ({ ...(initialSearch && { search: initialSearch }), ...(initialPropertyTypeId && { propertyTypeId: initialPropertyTypeId }) }));
  const { propertyTypes = [], listingTypes = [] } = usePublicPropertyAttributesData();
  const [page, setPage] = useState(1);
  const [view, setView] = useState('grid');
  const [mobileFiltersOpen, setMobileFiltersOpen] = useState(false);
  const [pageSize, setPageSize] = useState(10);
  useEffect(() => {
    const search = searchParams.get('search') || '';
    const propertyTypeId = searchParams.get('propertyTypeId') || '';
    const listingTypeId = searchParams.get('listingTypeId') || '';
    const stayType = purpose === 'rent' ? searchParams.get('stayType') || '' : '';
    const availableFrom = purpose === 'rent' ? searchParams.get('moveIn') || '' : '';
    setFilters({ search, propertyTypeId, country: '', city: '', listingTypeId, minPrice: '', maxPrice: '', minArea: '', maxArea: '', bedrooms: '', bathrooms: '', landUseType: '', stayType, availableFrom });
    setApplied(Object.fromEntries(Object.entries({ search, propertyTypeId, listingTypeId, stayType, availableFrom }).filter(([, value]) => value !== '')));
    setPage(1);
  }, [searchParams, purpose]);
  const { data: saleOptions = {} } = useQuery({ queryKey: ['saleFilterOptions'], enabled: purpose === 'sale', queryFn: async () => (await api.get('/tenant/listings/sale/filter-options')).data || {} });
  const { data, isLoading, isError } = useQuery({ queryKey: ['propertyListings', purpose, applied, page, pageSize], queryFn: async () => (await listingService.getListings({ ...applied, purpose, limit: pageSize, page })).data });
  const items = data?.items || [];
  const hasActiveFilters = Object.keys(applied).some((key) => key !== 'sort');
  const applyFilter = (key, value) => {
    setFilters((current) => ({ ...current, [key]: value }));
    setApplied((current) => { const next = { ...current }; if (value === '') delete next[key]; else next[key] = value; return next; });
    setPage(1);
  };
  const filterSelect = (name, label, options) => {
    const inputId = `browse-filter-${name}`;
    return <div><label htmlFor={inputId} className="block text-xs font-extrabold uppercase tracking-wide text-gray-600">{label}</label><Select inputId={inputId} className="mt-2" classNamePrefix="hero-filter-select" value={options.find((option) => String(option.value) === String(filters[name] || '')) || options[0]} onChange={(option) => applyFilter(name, option.value)} options={options} styles={selectStyles} isSearchable={false} /></div>;
  };
  const clear = () => { setFilters({ search: '', propertyTypeId: '', country: '', city: '', listingTypeId: '', minPrice: '', maxPrice: '', minArea: '', maxArea: '', bedrooms: '', bathrooms: '', landUseType: '', stayType: '', furnishingStatus: '', availableFrom: '' }); setApplied({}); setPage(1); setSearchParams(purpose === 'sale' ? { purpose: 'sale' } : {}); };
  return <div className="min-h-screen bg-white pb-16 font-['Inter',sans-serif]">
    <HeroSection title={<>Find Your<br />Perfect <span className="text-blue-600">Property</span></>} subtitle="Explore properties for rent or sale and connect directly with property owners." bgImage={bgImage} key={purpose} initialPurpose={purpose} lockPurpose onPurposeChange={(value) => setSearchParams(value === 'sale' ? { purpose: 'sale' } : {})} overlayClassName="hidden" titleClassName="font-['Inter',sans-serif] text-4xl md:text-5xl lg:text-[52px] font-semibold tracking-tight text-gray-900 leading-tight mb-6" subtitleClassName="font-['Inter',sans-serif] text-base md:text-lg text-gray-600 leading-relaxed max-w-md" />
    <div id="sale-results" className="mx-auto max-w-[1400px] px-4 md:px-8 pt-4 lg:px-16">
      <div className="flex flex-col lg:flex-row gap-6 items-start">
        <aside className="w-full lg:w-72 lg:shrink-0 rounded-2xl border border-gray-200 bg-white p-5 shadow-sm">
          <div className="flex items-center justify-between gap-3 lg:mb-5 lg:border-b lg:border-gray-100 lg:pb-4"><button type="button" aria-expanded={mobileFiltersOpen} aria-controls="property-filter-fields" onClick={() => setMobileFiltersOpen((open) => !open)} className="flex flex-1 items-center gap-2 text-left font-extrabold text-gray-900 lg:pointer-events-none"><SlidersHorizontal size={18} className="text-primary" /> Filters <span className="ml-auto text-xs font-semibold text-primary lg:hidden">{mobileFiltersOpen ? 'Hide' : 'Show'}</span></button><button type="button" onClick={clear} className="flex items-center gap-1 text-xs font-bold text-primary"><RotateCcw size={13} /> Reset</button></div>
          <div id="property-filter-fields" className={`${mobileFiltersOpen ? 'block' : 'hidden'} mt-5 space-y-5 lg:mt-0 lg:block`}>
            {filterSelect('propertyTypeId', 'Property Type', [{ value: '', label: 'All Property Types' }, ...propertyTypes.map((item) => ({ value: String(item.id), label: item.name }))])}
            {filterSelect('listingTypeId', 'Category', [{ value: '', label: 'All Categories' }, ...listingTypes.map((item) => ({ value: String(item.id), label: item.name }))])}
            {purpose === 'rent' && <div><span className="text-xs font-extrabold uppercase tracking-wide text-gray-600">Stay Type</span><div className="mt-2 flex rounded-xl bg-gray-100 p-1">{[['', 'Any'], ['long_stay', 'Long'], ['short_stay', 'Short']].map(([value, label]) => <button key={value} type="button" aria-pressed={(filters.stayType || '') === value} onClick={() => applyFilter('stayType', value)} className={`flex-1 rounded-lg py-2 text-xs font-bold ${(filters.stayType || '') === value ? 'bg-white text-primary shadow-sm' : 'text-gray-500'}`}>{label}</button>)}</div></div>}
            <fieldset><legend className="text-xs font-extrabold uppercase tracking-wide text-gray-600">Price Range (XAF)</legend><div className="mt-2 flex items-center gap-2"><input type="text" inputMode="decimal" aria-label="Minimum price" placeholder="Min" value={filters.minPrice || ''} onChange={(e) => { if (/^(?:\d+(?:\.\d*)?)?$/.test(e.target.value)) applyFilter('minPrice', e.target.value); }} className="h-[42px] w-full min-w-0 rounded-lg border border-[#cbd5e1] bg-white px-3 text-sm text-[#374151] placeholder:text-[#9ca3af] hover:border-[#94a3b8] focus:border-[#2563eb] focus:outline-none focus:shadow-[0_0_0_2px_rgba(37,99,235,0.15)]" /><ArrowRight aria-hidden="true" size={16} className="shrink-0 text-gray-400" /><input type="text" inputMode="decimal" aria-label="Maximum price" placeholder="Max" value={filters.maxPrice || ''} onChange={(e) => { if (/^(?:\d+(?:\.\d*)?)?$/.test(e.target.value)) applyFilter('maxPrice', e.target.value); }} className="h-[42px] w-full min-w-0 rounded-lg border border-[#cbd5e1] bg-white px-3 text-sm text-[#374151] placeholder:text-[#9ca3af] hover:border-[#94a3b8] focus:border-[#2563eb] focus:outline-none focus:shadow-[0_0_0_2px_rgba(37,99,235,0.15)]" /></div></fieldset>
            {purpose === 'rent' && filterSelect('furnishingStatus', 'Furnishing Status', [{ value: '', label: 'Any Status' }, { value: 'furnished', label: 'Furnished' }, { value: 'semi-furnished', label: 'Semi-furnished' }, { value: 'unfurnished', label: 'Unfurnished' }])}
            {filterSelect(purpose === 'sale' ? 'bedrooms' : 'roomDetails', purpose === 'sale' ? 'Bedrooms' : 'Bedrooms / BHK', [{ value: '', label: 'Any' }, ...[1, 2, 3, 4, 5].map((n) => ({ value: purpose === 'sale' ? String(n) : `${n} BHK`, label: `${n} ${purpose === 'sale' ? 'Bedrooms' : 'BHK'}` }))])}
            {purpose === 'sale' && <>
              {[['country', 'Country', 'All Countries'], ['city', 'City', 'All Cities'], ['landUseType', 'Land Use', 'Any Land Use']].map(([name, label, placeholder]) => <React.Fragment key={name}>{filterSelect(name, label, [{ value: '', label: placeholder }, ...(saleOptions[name] || []).map((value) => ({ value, label: value }))])}</React.Fragment>)}
              <fieldset><legend className="text-xs font-extrabold uppercase tracking-wide text-gray-600">Area Range</legend><div className="mt-2 flex gap-2"><input type="text" inputMode="decimal" aria-label="Minimum area" placeholder="Min" value={filters.minArea || ''} onChange={(e) => { if (/^(?:\d+(?:\.\d*)?)?$/.test(e.target.value)) applyFilter('minArea', e.target.value); }} className="h-[42px] w-full min-w-0 rounded-lg border border-[#cbd5e1] bg-white px-3 text-sm text-[#374151] placeholder:text-[#9ca3af] hover:border-[#94a3b8] focus:border-[#2563eb] focus:outline-none focus:shadow-[0_0_0_2px_rgba(37,99,235,0.15)]" /><input type="text" inputMode="decimal" aria-label="Maximum area" placeholder="Max" value={filters.maxArea || ''} onChange={(e) => { if (/^(?:\d+(?:\.\d*)?)?$/.test(e.target.value)) applyFilter('maxArea', e.target.value); }} className="h-[42px] w-full min-w-0 rounded-lg border border-[#cbd5e1] bg-white px-3 text-sm text-[#374151] placeholder:text-[#9ca3af] hover:border-[#94a3b8] focus:border-[#2563eb] focus:outline-none focus:shadow-[0_0_0_2px_rgba(37,99,235,0.15)]" /></div></fieldset>
            </>}
            {filterSelect('bathrooms', 'Bathrooms', [{ value: '', label: 'Any' }, ...[1, 2, 3, 4, 5].map((n) => ({ value: String(n), label: String(n) }))])}
          </div>
        </aside>
        <div className="property-result-controls min-w-0 flex-1 w-full">
      <div className="mb-5 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-gray-200 bg-white p-5 shadow-sm"><div><h2 className="text-xl sm:text-2xl font-semibold tracking-tight text-gray-900">{hasActiveFilters ? 'Matching Properties' : purpose === 'sale' ? 'Properties for Sale' : 'Properties for Rent'}</h2><p className="mt-1 text-sm leading-relaxed text-gray-500">{hasActiveFilters ? (purpose === 'sale' ? 'Properties for sale matching your filters' : 'Properties for rent matching your filters') : (purpose === 'sale' ? 'Explore properties listed for sale' : 'Explore properties available for rent')}</p></div><div className="flex w-full flex-wrap items-center gap-2 sm:w-auto sm:gap-3"><label className="flex items-center gap-2 text-xs font-semibold text-gray-600">Sort <Select aria-label="Sort properties" className="w-40" classNamePrefix="hero-filter-select" value={sortOptions.find((option) => option.value === (filters.sort || 'newest'))} onChange={(option) => applyFilter('sort', option.value === 'newest' ? '' : option.value)} options={sortOptions} styles={selectStyles} isSearchable={false} /></label><label className="flex items-center gap-2 text-xs font-semibold text-gray-600">Show <Select aria-label="Properties per page" className="w-24" classNamePrefix="hero-filter-select" value={pageSizeOptions.find((option) => option.value === pageSize)} onChange={(option) => { setPageSize(option.value); setPage(1); }} options={pageSizeOptions} styles={selectStyles} isSearchable={false} /></label><div className="flex gap-1 rounded-lg border border-gray-200 bg-gray-50 p-1 text-sm" role="group" aria-label="Listing view"><button type="button" aria-pressed={view === 'list'} onClick={() => setView('list')} className={`flex items-center gap-1 rounded-md px-3 py-2 ${view === 'list' ? 'bg-white font-bold text-primary shadow-sm' : 'text-gray-500'}`}><List size={15} /> List</button><button type="button" aria-pressed={view === 'grid'} onClick={() => setView('grid')} className={`flex items-center gap-1 rounded-md px-3 py-2 ${view === 'grid' ? 'bg-white font-bold text-primary shadow-sm' : 'text-gray-500'}`}><LayoutGrid size={15} /> Grid</button><button type="button" aria-pressed={view === 'map'} onClick={() => setView('map')} className={`flex items-center gap-1 rounded-md px-3 py-2 ${view === 'map' ? 'bg-white font-bold text-primary shadow-sm' : 'text-gray-500'}`}><Map size={15} /> Map</button></div></div></div>
      {isLoading && <p className="py-16 text-center text-sm text-gray-500">Loading properties...</p>}{isError && <p role="alert" className="py-16 text-center text-sm text-red-600">Could not load properties.</p>}{!isLoading && !isError && items.length === 0 && <div className="my-6 flex flex-col items-center justify-center rounded-2xl border border-dashed border-gray-200 bg-gray-50/60 px-6 py-16 text-center sm:py-20"><span className="mb-4 flex h-14 w-14 items-center justify-center rounded-full bg-blue-50 text-primary"><House size={25} /></span><h3 className="text-lg font-bold text-gray-900">No properties found</h3><p className="mt-2 max-w-sm text-sm leading-6 text-gray-500">There are no matching properties right now. Try changing your filters or check back later.</p>{Object.keys(applied).length > 0 && <button type="button" onClick={clear} className="mt-5 rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-700">Clear filters</button>}</div>}
      {view === 'map' && !isLoading && !isError && items.length > 0 ? <PropertyResultsMap items={items} /> : view !== 'map' && <div className={view === 'grid' ? 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6' : 'space-y-4'}>{items.map((item) => <ListingCard key={item.id} item={item} layout={view} />)}</div>}
      {!isLoading && !isError && <Pagination currentPage={page} totalPages={data?.pagination?.totalPages || 1} onPageChange={(nextPage) => { setPage(nextPage); document.getElementById('sale-results')?.scrollIntoView({ behavior: 'smooth' }); }} />}
        </div>
      </div>
    </div>
  </div>;
}
