import React, { useState, useEffect } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import Select from 'react-select';
import { LocateFixed, Calendar, Search } from 'lucide-react';
import toast from 'react-hot-toast';
import homeBanner from '../../assets/images/homeBanner.png';
import { usePublicPropertyAttributesData } from '../../hooks/usePublicPropertyAttributesData';
import { ROUTES } from '../../routes/routeConstants';
import './propertyFilters.css';

const propertyOptions = [
  { value: 'apartment', label: 'Apartment' },
  { value: 'house', label: 'House' },
  { value: 'villa', label: 'Villa' }
];

export const selectStyles = {
  control: (base, state) => ({
    ...base,
    border: '1px solid #cbd5e1',
    boxShadow: state.isFocused ? '0 0 0 2px rgba(37, 99, 235, 0.15)' : 'none',
    borderColor: state.isFocused ? '#2563eb' : '#cbd5e1',
    '&:hover': {
      borderColor: state.isFocused ? '#2563eb' : '#94a3b8'
    },
    minHeight: '42px',
    borderRadius: '0.5rem',
    backgroundColor: '#fff',
    fontFamily: 'Inter, sans-serif',
    fontWeight: 400,
    fontSize: '0.875rem'
  }),
  valueContainer: (base) => ({
    ...base,
    padding: '0 12px',
  }),
  placeholder: (base) => ({
    ...base,
    color: 'rgba(156, 163, 175, 1)',
    fontSize: '0.875rem'
  }),
  singleValue: (base) => ({
    ...base,
    color: '#374151',
    fontSize: '0.875rem'
  }),
  option: (base, state) => ({
    ...base,
    fontFamily: 'Inter, sans-serif',
    fontSize: '0.875rem',
    fontWeight: 400,
    padding: '10px 12px',
    color: state.isSelected ? '#fff' : '#334155',
    backgroundColor: state.isSelected ? '#2563eb' : state.isFocused ? '#eff6ff' : '#fff',
  }),
  indicatorSeparator: () => ({ display: 'none' }),
  menuPortal: (base) => ({ ...base, zIndex: 10000 }),
  dropdownIndicator: (base) => ({
    ...base,
    color: '#94a3b8',
    padding: '0 12px 0 0'
  })
};

const HeroSection = ({
  title,
  subtitle,
  bgImage,
  hideSearchBar = false,
  initialPurpose = 'rent',
  lockPurpose = false,
  onPurposeChange,
  onLocationChange,
  overlayClassName = "absolute inset-0 bg-black/40 z-0",
  titleClassName = "text-4xl md:text-5xl lg:text-6xl font-bold text-white mb-6 leading-tight",
  subtitleClassName = "text-lg text-gray-200 mb-8 max-w-xl",
}) => {
  const navigate = useNavigate();
  const location = useLocation();
  const currentParams = new URLSearchParams(location.search);
  const currentBg = bgImage || homeBanner;
  const { propertyTypes } = usePublicPropertyAttributesData();
  const [where, setWhere] = useState(() => currentParams.get('search') || '');
  const [purpose, setPurpose] = useState(initialPurpose);
  const [locating, setLocating] = useState(false);
  const detectLocation = () => {
    if (!navigator.geolocation) { toast.error('Location is not supported by your browser.'); return; }
    setLocating(true);
    navigator.geolocation.getCurrentPosition(async ({ coords }) => {
      try {
        const params = new URLSearchParams({ format: 'jsonv2', lat: String(coords.latitude), lon: String(coords.longitude), addressdetails: '1', zoom: '10' });
        const response = await fetch(`https://nominatim.openstreetmap.org/reverse?${params}`);
        if (!response.ok) throw new Error('Location lookup failed');
        const address = (await response.json()).address || {};
        const city = address.city || address.town || address.village || address.municipality;
        if (!city) throw new Error('City not found');
        setWhere(city);
        onLocationChange?.(city);
      } catch { toast.error('Could not find your city. Please try again.'); }
      finally { setLocating(false); }
    }, () => { setLocating(false); toast.error('Location access was denied or unavailable.'); }, { timeout: 10000 });
  };
  const [stayType, setStayType] = useState(() => { const value = currentParams.get('stayType') || ''; return { value, label: value === 'long_stay' ? 'Long Stay' : value === 'short_stay' ? 'Short Stay' : 'All' }; });
  const [propertyType, setPropertyType] = useState({ value: '', label: 'Any Type' });
  const [moveIn, setMoveIn] = useState(() => currentParams.get('moveIn') || '');
  const [category, setCategory] = useState(() => currentParams.get('listingTypeId') || '');
  const { listingTypes = [] } = usePublicPropertyAttributesData();
  useEffect(() => { const params = new URLSearchParams(location.search); setWhere(params.get('search') || ''); setMoveIn(params.get('moveIn') || ''); setCategory(params.get('listingTypeId') || ''); const value = params.get('stayType') || ''; setStayType({ value, label: value === 'long_stay' ? 'Long Stay' : value === 'short_stay' ? 'Short Stay' : 'All' }); const id = params.get('propertyTypeId'); const found = propertyTypes?.find((item) => String(item.id) === id); setPropertyType(found ? { value: found.name, label: found.name, id: found.id } : { value: '', label: 'Any Type' }); }, [location.search, propertyTypes]);

  const dynamicPropertyOptions = [
    { value: '', label: 'Any Type', id: '' },
    ...(propertyTypes && propertyTypes.length > 0
      ? propertyTypes.map(pt => ({ value: pt.name, label: pt.name, id: pt.id }))
      : propertyOptions.map(po => ({ ...po, id: '' })))
  ];

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    const queryParams = new URLSearchParams();
    if (where?.trim()) queryParams.set('search', where.trim());
    if (propertyType?.id) {
      queryParams.set('propertyTypeId', propertyType.id);
    } else if (propertyType?.value) {
      queryParams.set('propertyType', propertyType.value);
    }
    if (purpose === 'rent' && stayType?.value) queryParams.set('stayType', stayType.value);
    if (purpose === 'rent' && moveIn) queryParams.set('moveIn', moveIn);
    if (purpose === 'sale' && category) queryParams.set('listingTypeId', category);

    if (purpose === 'sale') queryParams.set('purpose', 'sale');
    navigate(`${ROUTES.Browse}?${queryParams.toString()}`);
  };

  return (
    <div className="relative font-sans">
      {/* Background & Text */}
      <div className="relative w-full h-[360px] sm:h-[420px] lg:h-[480px] flex flex-col justify-center px-4 sm:px-6 lg:px-16 overflow-hidden">
        {/* Background Image */}
        <img
          src={currentBg}
          alt="Banner"
          className="absolute inset-0 w-full h-full object-cover z-0"
        />
        <div className={overlayClassName}></div>

        <div className="relative z-10 max-w-3xl">
          <h1 className={titleClassName}>
            {title || (
              <>
                Find Your <span className="text-[#3b82f6]">Perfect</span> <br />
                Place to Live
              </>
            )}
          </h1>
          <p className={subtitleClassName}>
            {subtitle || "Discovered verified rental properties for long or short stay. connect with trusted landlords"}
          </p>
        </div>
      </div>

      {/* Search Bar - Overlapping */}
      {!hideSearchBar && (
        <form onSubmit={handleSearchSubmit} className="px-4 md:px-8 lg:px-16 relative -mt-10 sm:-mt-16 z-20 pb-4 font-['Inter',sans-serif] [&_label]:font-medium [&_button]:font-semibold"><div className="max-w-[1400px] mx-auto">
          {lockPurpose && onPurposeChange && <div className="inline-flex rounded-t-xl border border-b-0 border-gray-200 bg-white p-1" role="group" aria-label="Property purpose">{[['rent', 'For Rent'], ['sale', 'For Sale']].map(([value, label]) => <button key={value} type="button" aria-pressed={purpose === value} onClick={() => { if (purpose !== value) onPurposeChange(value); }} className={`rounded-lg px-6 py-2.5 text-sm font-bold transition-colors ${purpose === value ? 'bg-primary text-white shadow-sm' : 'text-gray-600 hover:bg-gray-50'}`}>{label}</button>)}</div>}
          <div className="bg-white rounded-2xl rounded-tl-none border border-gray-200 shadow-sm p-4 sm:p-6 grid grid-cols-1 sm:grid-cols-2 lg:flex lg:flex-row items-end gap-3 sm:gap-4">

            <div className="w-full lg:flex-1">
              <label className="block text-sm font-bold text-gray-900 mb-2">Where</label>
              <div className="relative">
                <input
                  type="text"
                  value={where}
                  onChange={(e) => { setWhere(e.target.value); onLocationChange?.(''); }}
                  placeholder="City, Area, Address"
                  className="property-filter-control w-full pl-3 pr-10"
                />
                <button type="button" onClick={detectLocation} disabled={locating} aria-label="Use current location" title="Use current location" className="absolute right-2 top-1/2 -translate-y-1/2 rounded-md p-1 text-slate-400 hover:text-primary hover:bg-blue-50 disabled:opacity-50"><LocateFixed size={16} className={locating ? 'animate-pulse' : ''} /></button>
              </div>
            </div>

            {!lockPurpose && <div className="w-full lg:flex-1"><label htmlFor="hero-purpose" className="block text-sm font-bold text-gray-900 mb-2">Listing Purpose</label><Select inputId="hero-purpose" classNamePrefix="hero-filter-select" value={{ value: purpose, label: purpose === 'sale' ? 'For Sale' : 'For Rent' }} onChange={(option) => setPurpose(option.value)} options={[{ value: 'rent', label: 'For Rent' }, { value: 'sale', label: 'For Sale' }]} styles={selectStyles} isSearchable={false} /></div>}

            <div className="w-full lg:flex-1">
              <label className="block text-sm font-bold text-gray-900 mb-2">Property Type</label>
              <Select
                classNamePrefix="hero-filter-select"
                value={propertyType}
                onChange={(option) => setPropertyType(option)}
                options={dynamicPropertyOptions}
                styles={selectStyles}
                placeholder="Any Type"
                isSearchable={false}
              />
            </div>

            {purpose === 'sale' && <div className="w-full lg:flex-1"><label htmlFor="hero-category" className="block text-sm font-bold text-gray-900 mb-2">Category</label><Select inputId="hero-category" classNamePrefix="hero-filter-select" value={category ? { value: String(category), label: listingTypes.find((item) => String(item.id) === String(category))?.name || 'All Categories' } : { value: '', label: 'All Categories' }} onChange={(option) => setCategory(option.value)} options={[{ value: '', label: 'All Categories' }, ...listingTypes.map((item) => ({ value: String(item.id), label: item.name }))]} styles={selectStyles} isSearchable={false} /></div>}

            {purpose === 'rent' && <>
            <div className="w-full lg:flex-1">
              <label className="block text-sm font-bold text-gray-900 mb-2">Stay Type</label>
              <Select
                classNamePrefix="hero-filter-select"
                value={stayType}
                onChange={(option) => setStayType(option)}
                options={[
                  { value: 'long_stay', label: 'Long Stay' },
                  { value: 'short_stay', label: 'Short Stay' },
                  { value: '', label: 'All' }
                ]}
                styles={selectStyles}
                placeholder="All"
                isSearchable={false}
              />
            </div>

            <div className="w-full lg:flex-1">
              <label className="block text-sm font-bold text-gray-900 mb-2">Move In</label>
              <div className="relative">
                <input
                  id="hero-move-in-date"
                  value={moveIn}
                  onChange={(event) => setMoveIn(event.target.value)}
                  type={moveIn ? 'date' : 'text'}
                  onFocus={(e) => {
                    e.target.type = "date";
                    try { e.target.showPicker(); } catch (err) { }
                  }}
                  onBlur={(e) => {
                    if (!e.target.value) e.target.type = "text";
                  }}
                  placeholder="Select Date"
                  className="property-filter-control w-full pl-3 pr-10 [&::-webkit-calendar-picker-indicator]:opacity-0 [&::-webkit-calendar-picker-indicator]:absolute [&::-webkit-calendar-picker-indicator]:inset-0 [&::-webkit-calendar-picker-indicator]:w-full [&::-webkit-calendar-picker-indicator]:h-full [&::-webkit-calendar-picker-indicator]:cursor-pointer"
                />
                <Calendar className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 pointer-events-none" size={16} />
              </div>
            </div>

            </>}

            <div className="w-full lg:w-auto">
              <button type="submit" className="w-full h-[42px] bg-[#2563EB] hover:bg-blue-700 text-white text-sm font-semibold px-8 rounded-lg transition-colors flex items-center justify-center gap-2">
                <Search size={18} />
                <span>Search</span>
              </button>
            </div>

          </div>
          </div>
        </form>
      )}
    </div>
  );
};

export default HeroSection;
