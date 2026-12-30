import React from 'react';
import { ChevronDown, Map, X } from 'lucide-react';

const SidebarFilter = ({ filters, setFilters, isMapView, setIsMapView }) => {
  
  const handleToggleArray = (key, value) => {
    setFilters(prev => {
      const current = prev[key];
      if (current.includes(value)) {
        return { ...prev, [key]: current.filter(item => item !== value) };
      } else {
        return { ...prev, [key]: [...current, value] };
      }
    });
  };

  const handleReset = () => {
    setFilters({
      priceMin: 0,
      priceMax: 5000,
      beds: [],
      baths: [],
      amenities: [],
      propertyType: [],
      availability: 'Anytime'
    });
  };

  return (
    <div className="w-full bg-white border border-gray-200 rounded-xl overflow-hidden shadow-[0_2px_15px_-3px_rgba(0,0,0,0.05)] flex flex-col font-sans">
      
      {/* Interactive Map Header */}
      {!isMapView && (
        <div className="w-full h-[150px] relative border-b border-gray-200 flex items-center justify-center overflow-hidden group bg-gray-100">
          <iframe
            width="100%"
            height="100%"
            frameBorder="0"
            scrolling="no"
            marginHeight="0"
            marginWidth="0"
            src="https://www.openstreetmap.org/export/embed.html?bbox=-122.4556%2C37.7370%2C-122.3963%2C37.7928&amp;layer=mapnik"
            className="absolute inset-0 z-0 pointer-events-auto"
            title="San Francisco Map"
          ></iframe>
          
          {/* Map View Overlay Button */}
          <div className="absolute inset-0 bg-black/5 flex items-center justify-center pointer-events-none transition-all">
            <button onClick={() => setIsMapView(true)} className="bg-[#2563EB] text-white px-5 py-2.5 rounded-md text-sm font-bold shadow-[0_4px_15px_rgba(37,99,235,0.4)] flex items-center gap-2 hover:bg-blue-700 hover:scale-105 transition-all pointer-events-auto">
              <Map size={16} /> Map View
            </button>
          </div>
        </div>
      )}

      <div className="p-5 flex flex-col gap-6">
        {/* Filter Header */}
        <div className="flex items-center justify-between">
          <h3 className="font-extrabold text-gray-900 text-[16px]">Filter</h3>
          <button onClick={handleReset} className="text-[#2563EB] text-xs font-bold hover:underline">Reset</button>
        </div>

        {/* Price Range */}
        <div className="flex flex-col gap-2">
          <h4 className="font-bold text-gray-900 text-[14px]">Price Range</h4>
          
          {/* Mock Graph */}
          <div className="w-full h-12 bg-transparent rounded-t-lg mt-2 relative overflow-hidden flex items-end">
             <div className="w-full h-10 bg-indigo-100 opacity-60" style={{ clipPath: 'polygon(0 100%, 0 80%, 20% 50%, 40% 10%, 50% 30%, 60% 60%, 80% 20%, 100% 90%, 100% 100%)' }}></div>
          </div>
          
          {/* Functional Dual Slider */}
          <div className="relative w-full h-1.5 bg-gray-200 rounded-full my-2 flex items-center">
             {/* Track Fill */}
             <div 
               className="absolute h-full bg-[#2563EB] rounded-full"
               style={{ 
                 left: `${(filters.priceMin / 5000) * 100}%`, 
                 right: `${100 - (filters.priceMax / 5000) * 100}%` 
               }}
             ></div>

             {/* Min Input */}
             <input 
               type="range" 
               min="0" max="5000" step="100" 
               value={filters.priceMin} 
               onChange={e => setFilters(prev => ({...prev, priceMin: Math.min(Number(e.target.value), prev.priceMax - 100)}))}
               className={`absolute w-full h-1.5 appearance-none bg-transparent pointer-events-none 
                           [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:w-4 [&::-webkit-slider-thumb]:h-4 
                           [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:bg-[#2563EB] 
                           [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:border-2 [&::-webkit-slider-thumb]:border-white 
                           [&::-webkit-slider-thumb]:shadow-sm [&::-webkit-slider-thumb]:cursor-pointer 
                           [&::-moz-range-thumb]:pointer-events-auto [&::-moz-range-thumb]:w-4 [&::-moz-range-thumb]:h-4 
                           [&::-moz-range-thumb]:bg-[#2563EB] [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border-2 
                           [&::-moz-range-thumb]:border-white [&::-moz-range-thumb]:shadow-sm [&::-moz-range-thumb]:cursor-pointer 
                           ${filters.priceMin > 2500 ? 'z-30' : 'z-20'}`}
             />
             
             {/* Max Input */}
             <input 
               type="range" 
               min="0" max="5000" step="100" 
               value={filters.priceMax} 
               onChange={e => setFilters(prev => ({...prev, priceMax: Math.max(Number(e.target.value), prev.priceMin + 100)}))}
               className={`absolute w-full h-1.5 appearance-none bg-transparent pointer-events-none 
                           [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:w-4 [&::-webkit-slider-thumb]:h-4 
                           [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:bg-[#2563EB] 
                           [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:border-2 [&::-webkit-slider-thumb]:border-white 
                           [&::-webkit-slider-thumb]:shadow-sm [&::-webkit-slider-thumb]:cursor-pointer
                           [&::-moz-range-thumb]:pointer-events-auto [&::-moz-range-thumb]:w-4 [&::-moz-range-thumb]:h-4 
                           [&::-moz-range-thumb]:bg-[#2563EB] [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border-2 
                           [&::-moz-range-thumb]:border-white [&::-moz-range-thumb]:shadow-sm [&::-moz-range-thumb]:cursor-pointer 
                           ${filters.priceMax < 2500 ? 'z-30' : 'z-20'}`}
             />
          </div>
          <div className="flex items-center justify-between text-[11px] text-gray-600 font-bold mt-1">
             <div className="flex flex-col"><span className="text-gray-400 font-medium">Min</span><span>${filters?.priceMin || 0}</span></div>
             <div className="flex flex-col text-right"><span className="text-gray-400 font-medium">Max</span><span>${filters?.priceMax === 5000 ? '5000+' : filters?.priceMax}</span></div>
          </div>
        </div>

        <hr className="border-gray-100" />

        {/* Bedrooms */}
        <div className="flex flex-col gap-4">
          <h4 className="font-bold text-gray-900 text-[14px]">Bedrooms</h4>
          <div className="flex flex-col gap-3">
            {[
              { label: 'Studio', count: '134' },
              { label: '1 Bedroom', count: '855' },
              { label: '2 Bedroom', count: '542' },
              { label: '3 Bedroom', count: '212' },
              { label: '4+ Bedroom', count: '201' },
            ].map((item, i) => {
              const isChecked = filters?.beds.includes(item.label);
              return (
                <label key={i} className="flex items-center justify-between cursor-pointer group" onClick={() => handleToggleArray('beds', item.label)}>
                  <div className="flex items-center gap-3">
                    <div className={`w-4 h-4 rounded border flex items-center justify-center ${isChecked ? 'bg-[#2563EB] border-[#2563EB]' : 'border-gray-300 group-hover:border-[#2563EB]'}`}>
                      {isChecked && <svg width="10" height="8" viewBox="0 0 10 8" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M1 4L3.5 6.5L9 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>}
                    </div>
                    <span className="text-[13px] font-medium text-gray-700">{item.label}</span>
                  </div>
                  <span className="text-[11px] font-medium text-gray-500">{item.count}</span>
                </label>
              );
            })}
          </div>
        </div>

        <hr className="border-gray-100" />

        {/* Bathrooms */}
        <div className="flex flex-col gap-4">
          <h4 className="font-bold text-gray-900 text-[14px]">Bathrooms</h4>
          <div className="flex flex-col gap-3">
            {[
              { label: '1 Bathroom', count: '655' },
              { label: '2 Bathrooms', count: '1,200' },
              { label: '3+ Bathroom', count: '233' },
            ].map((item, i) => {
              const isChecked = filters?.baths.includes(item.label);
              return (
                <label key={i} className="flex items-center justify-between cursor-pointer group" onClick={() => handleToggleArray('baths', item.label)}>
                  <div className="flex items-center gap-3">
                    <div className={`w-4 h-4 rounded border flex items-center justify-center ${isChecked ? 'bg-[#2563EB] border-[#2563EB]' : 'border-gray-300 group-hover:border-[#2563EB]'}`}>
                      {isChecked && <svg width="10" height="8" viewBox="0 0 10 8" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M1 4L3.5 6.5L9 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>}
                    </div>
                    <span className="text-[13px] font-medium text-gray-700">{item.label}</span>
                  </div>
                  <span className="text-[11px] font-medium text-gray-500">{item.count}</span>
                </label>
              );
            })}
          </div>
        </div>

        <hr className="border-gray-100" />

        {/* Amenities */}
        <div className="flex flex-col gap-4">
          <h4 className="font-bold text-gray-900 text-[14px]">Amenities</h4>
          <div className="flex flex-col gap-3">
            {[
              { label: 'In-Unit Laundry', count: '1,256' },
              { label: 'Parking', count: '1,102' },
              { label: 'Pet Friendly', count: '845' },
              { label: 'Air Conditioning', count: '1,543' },
              { label: 'Gym', count: '653' },
            ].map((item, i) => {
              const isChecked = filters?.amenities.includes(item.label);
              return (
                <label key={i} className="flex items-center justify-between cursor-pointer group" onClick={() => handleToggleArray('amenities', item.label)}>
                  <div className="flex items-center gap-3">
                    <div className={`w-4 h-4 rounded border flex items-center justify-center ${isChecked ? 'bg-[#2563EB] border-[#2563EB]' : 'border-gray-300 group-hover:border-[#2563EB]'}`}>
                      {isChecked && <svg width="10" height="8" viewBox="0 0 10 8" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M1 4L3.5 6.5L9 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>}
                    </div>
                    <span className="text-[13px] font-medium text-gray-700">{item.label}</span>
                  </div>
                  <span className="text-[11px] font-medium text-gray-500">{item.count}</span>
                </label>
              );
            })}
            <button className="flex items-center gap-1 text-[#2563EB] text-xs font-bold mt-1 self-start">
              Show More <ChevronDown size={14} strokeWidth={2.5} />
            </button>
          </div>
        </div>

        <hr className="border-gray-100" />

        {/* Property Type */}
        <div className="flex flex-col gap-4">
          <h4 className="font-bold text-gray-900 text-[14px]">Property Type</h4>
          <div className="flex flex-col gap-3">
            {[
              { label: 'Apartment', count: '1,245' },
              { label: 'Condo', count: '53' },
              { label: 'Loft', count: '120' },
              { label: 'Co-Living', count: '202' },
            ].map((item, i) => {
              const isChecked = filters?.propertyType.includes(item.label);
              return (
                <label key={i} className="flex items-center justify-between cursor-pointer group" onClick={() => handleToggleArray('propertyType', item.label)}>
                  <div className="flex items-center gap-3">
                    <div className={`w-4 h-4 rounded border flex items-center justify-center ${isChecked ? 'bg-[#2563EB] border-[#2563EB]' : 'border-gray-300 group-hover:border-[#2563EB]'}`}>
                      {isChecked && <svg width="10" height="8" viewBox="0 0 10 8" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M1 4L3.5 6.5L9 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>}
                    </div>
                    <span className="text-[13px] font-medium text-gray-700">{item.label}</span>
                  </div>
                  <span className="text-[11px] font-medium text-gray-500">{item.count}</span>
                </label>
              );
            })}
          </div>
        </div>

        <hr className="border-gray-100" />

        {/* Availability */}
        <div className="flex flex-col gap-4">
          <h4 className="font-bold text-gray-900 text-[14px]">Availability</h4>
          <div className="flex flex-col gap-3">
            {[
              { label: 'Anytime', count: '1,245' },
              { label: 'Within 7 days', count: '133' },
              { label: 'Within 15 days', count: '183' },
              { label: 'Within 30 days', count: '193' },
            ].map((item, i) => {
              const isChecked = filters?.availability === item.label;
              return (
                <label key={i} className="flex items-center justify-between cursor-pointer group" onClick={() => setFilters(prev => ({...prev, availability: item.label}))}>
                  <div className="flex items-center gap-3">
                    <div className={`w-4 h-4 rounded-full border-2 flex items-center justify-center ${isChecked ? 'border-[#2563EB]' : 'border-gray-300 group-hover:border-[#2563EB]'}`}>
                      {isChecked && <div className="w-2 h-2 rounded-full bg-[#2563EB]"></div>}
                    </div>
                    <span className="text-[13px] font-medium text-gray-700">{item.label}</span>
                  </div>
                  <span className="text-[11px] font-medium text-gray-500">{item.count}</span>
                </label>
              );
            })}
          </div>
        </div>

        {/* Apply Filters Button */}
        <button className="w-full bg-[#2563EB] text-white py-3.5 rounded-md font-bold text-[13px] hover:bg-blue-700 transition-colors shadow-sm mt-2">
          Apply Filters
        </button>

      </div>
    </div>
  );
};

export default SidebarFilter;
