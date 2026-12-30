import React, { useState, useRef, useEffect } from 'react';
import { MapPin, Calendar, ChevronDown, Check } from 'lucide-react';

// Custom Dropdown Component to preserve exact design
const CustomDropdown = ({ icon: Icon, title, value, options, onSelect, isMulti = false, selectedValues = [] }) => {
  const [isOpen, setIsOpen] = useState(false);
  const dropdownRef = useRef(null);

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  return (
    <div 
      ref={dropdownRef}
      className="flex-1 min-w-[140px] border border-gray-200 rounded-md px-4 py-2.5 bg-white flex items-center justify-between cursor-pointer hover:border-gray-300 shadow-sm relative"
      onClick={() => setIsOpen(!isOpen)}
    >
      <div className="flex items-center gap-2 text-gray-700">
        {Icon && <Icon size={18} />}
        <div className="flex flex-col justify-center">
          {title && <span className="text-[10px] text-gray-500 font-bold leading-none">{title}</span>}
          <span className={`font-semibold text-[13px] leading-none ${title ? 'mt-1' : ''}`}>{value}</span>
        </div>
      </div>
      <ChevronDown size={16} className={`text-gray-400 transition-transform ${isOpen ? 'rotate-180' : ''}`} />

      {isOpen && (
        <div className="absolute top-full left-0 mt-2 w-full bg-white border border-gray-200 rounded-md shadow-lg z-50 py-1 overflow-hidden" onClick={e => e.stopPropagation()}>
          {options.map((opt, i) => {
            const isSelected = isMulti ? selectedValues.includes(opt.value) : value === opt.label;
            return (
              <div 
                key={i} 
                className={`px-4 py-2 text-[13px] font-medium cursor-pointer flex items-center justify-between hover:bg-blue-50 ${isSelected ? 'text-[#2563EB] bg-blue-50/50' : 'text-gray-700'}`}
                onClick={() => {
                  onSelect(opt);
                  if (!isMulti) setIsOpen(false);
                }}
              >
                {opt.label}
                {isSelected && <Check size={14} />}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};

const TopFilterBar = ({ filters, setFilters }) => {

  const handlePriceSelect = (opt) => {
    setFilters(prev => ({ ...prev, priceMin: opt.min, priceMax: opt.max }));
  };

  const handleMultiSelect = (key, value) => {
    setFilters(prev => {
      const current = prev[key] || [];
      if (current.includes(value)) {
        return { ...prev, [key]: current.filter(item => item !== value) };
      } else {
        return { ...prev, [key]: [...current, value] };
      }
    });
  };

  return (
    <div className="w-full flex flex-wrap gap-3 items-center mb-6">
      
      {/* Location Dropdown */}
      <CustomDropdown
        icon={MapPin}
        value="Los Angeles, CA"
        options={[
          { label: 'Los Angeles, CA', value: 'la' },
          { label: 'San Francisco, CA', value: 'sf' },
          { label: 'New York, NY', value: 'ny' }
        ]}
        onSelect={() => {}}
      />

      {/* Move-in Date Dropdown */}
      <CustomDropdown
        icon={Calendar}
        title="Move-in Date"
        value={filters?.availability || 'Anytime'}
        options={[
          { label: 'Anytime', value: 'Anytime' },
          { label: 'Within 7 days', value: 'Within 7 days' },
          { label: 'Within 15 days', value: 'Within 15 days' },
          { label: 'Within 30 days', value: 'Within 30 days' }
        ]}
        onSelect={(opt) => setFilters(prev => ({ ...prev, availability: opt.value }))}
      />

      {/* Price Range Dropdown */}
      <CustomDropdown
        title="Price Range"
        value={`$${filters?.priceMin || 0}-$${filters?.priceMax === 5000 ? '5,000+' : filters?.priceMax}`}
        options={[
          { label: 'Any', min: 0, max: 50000 },
          { label: '$0 - $1,000', min: 0, max: 1000 },
          { label: '$1,000 - $2,500', min: 1000, max: 2500 },
          { label: '$2,500 - $5,000', min: 2500, max: 5000 },
          { label: '$5,000+', min: 5000, max: 50000 }
        ]}
        onSelect={handlePriceSelect}
      />

      {/* Beds Dropdown */}
      <CustomDropdown
        title="Beds"
        value={filters?.beds?.length > 0 ? `${filters.beds.length} Selected` : 'Any'}
        options={[
          { label: 'Studio', value: 'Studio' },
          { label: '1 Bedroom', value: '1 Bedroom' },
          { label: '2 Bedroom', value: '2 Bedroom' },
          { label: '3 Bedroom', value: '3 Bedroom' },
          { label: '4+ Bedroom', value: '4+ Bedroom' }
        ]}
        isMulti={true}
        selectedValues={filters?.beds || []}
        onSelect={(opt) => handleMultiSelect('beds', opt.value)}
      />

      {/* Baths Dropdown */}
      <CustomDropdown
        title="Baths"
        value={filters?.baths?.length > 0 ? `${filters.baths.length} Selected` : 'Any'}
        options={[
          { label: '1 Bathroom', value: '1 Bathroom' },
          { label: '2 Bathrooms', value: '2 Bathrooms' },
          { label: '3+ Bathroom', value: '3+ Bathroom' }
        ]}
        isMulti={true}
        selectedValues={filters?.baths || []}
        onSelect={(opt) => handleMultiSelect('baths', opt.value)}
      />

      {/* Apply Filter Button */}
      <button className="flex-1 min-w-[120px] bg-[#2563EB] text-white px-6 py-[14px] rounded-md font-bold text-sm hover:bg-blue-700 transition-colors shadow-sm whitespace-nowrap">
        Apply Filter
      </button>

    </div>
  );
};

export default TopFilterBar;
