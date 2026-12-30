import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ChevronRight, Building2 } from 'lucide-react';
import propertyTypeService from '../../api/services/propertyTypeService';
import { ROUTES } from '../../routes/routeConstants';
import config from '../../config/env';

import getImageUrl from '../../utils/imageUtils';

/* ── Resolve icon URL from backend path ── */
const resolveIconUrl = (icon) => {
  if (!icon) return null;
  return getImageUrl(icon, null);
};

/* ── Color palettes cycling ── */
const PALETTES = [
  { bg: 'bg-blue-50',   circle: 'bg-blue-100',   iconColor: 'text-blue-600' },
  { bg: 'bg-green-50',  circle: 'bg-green-100',  iconColor: 'text-green-600' },
  { bg: 'bg-yellow-50', circle: 'bg-yellow-100', iconColor: 'text-yellow-600' },
  { bg: 'bg-purple-50', circle: 'bg-purple-100', iconColor: 'text-purple-600' },
  { bg: 'bg-red-50',    circle: 'bg-red-100',    iconColor: 'text-red-600' },
  { bg: 'bg-indigo-50', circle: 'bg-indigo-100', iconColor: 'text-indigo-600' },
  { bg: 'bg-orange-50', circle: 'bg-orange-100', iconColor: 'text-orange-600' },
  { bg: 'bg-pink-50',   circle: 'bg-pink-100',   iconColor: 'text-pink-600' },
];

/* ── Property Type Icon: img with fallback to Building2 ── */
const PropertyTypeIcon = ({ icon, size = 24, fallbackColor = 'text-blue-600' }) => {
  const [hasError, setHasError] = useState(false);
  const url = resolveIconUrl(icon);

  if (!url || hasError) {
    return <Building2 size={size} className={fallbackColor} strokeWidth={2.5} />;
  }

  return (
    <img
      src={url}
      alt="property type icon"
      onError={() => setHasError(true)}
      className="object-contain"
      style={{ width: size, height: size }}
    />
  );
};

/* ── Data hook ── */
const usePropertyTypes = () =>
  useQuery({
    queryKey: ['propertyTypesPublic'],
    queryFn: async () => {
      const res = await propertyTypeService.getPublic(1, 100);
      const data = res?.data || {};
      return data.items || data || [];
    },
    staleTime: 10 * 60 * 1000,
  });

/* ── Skeleton Card ── */
const SkeletonCard = () => (
  <div className="flex items-center p-3 md:p-4 bg-gray-100 rounded-xl animate-pulse">
    <div className="w-10 h-10 md:w-12 md:h-12 rounded-full bg-gray-200 shrink-0 mr-3 md:mr-4" />
    <div className="flex-1">
      <div className="h-4 w-24 bg-gray-200 rounded mb-2" />
      <div className="h-3 w-16 bg-gray-200 rounded" />
    </div>
  </div>
);

const BrowseByPropertyType = () => {
  const { data: allTypes = [], isLoading } = usePropertyTypes();
  const displayed = allTypes.slice(0, 8);
  const showViewAll = allTypes.length > 8;

  return (
    <section className="w-full py-10 px-6 lg:px-16 mx-auto font-sans">
      {/* Header */}
      <div className="flex items-end justify-between mb-6 gap-4">
        <div>
          <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Browse by Property Type</h2>
          <p className="text-sm md:text-base text-gray-500 font-medium mt-1">
            Explore listings by your preferred property structure
          </p>
        </div>
        {showViewAll && (
          <Link
            to={ROUTES.AllPropertyTypes}
            onClick={() => window.scrollTo(0, 0)}
            className="text-[#2563EB] text-sm md:text-base font-bold flex items-center hover:text-blue-700 transition-colors shrink-0 pb-1"
          >
            <span className="hidden sm:inline mr-1">View all</span>
            <span className="sm:hidden mr-1">All</span>
            <ChevronRight size={18} strokeWidth={2.5} />
          </Link>
        )}
      </div>

      {/* Scrollable Row */}
      <div className="flex items-center gap-4 overflow-x-auto no-scrollbar pb-2 pt-1 scroll-smooth">
        {isLoading
          ? Array.from({ length: 8 }).map((_, i) => (
              <div key={i} className="shrink-0 w-56 md:w-60">
                <SkeletonCard />
              </div>
            ))
          : displayed.map((item, index) => {
              const palette = PALETTES[index % PALETTES.length];
              const title = item.name || item.title;
              const countText = item.propertiesCount !== undefined
                ? `${item.propertiesCount} Properties`
                : item.properties || (item.count !== undefined ? `${item.count} Properties` : '');
              const slug = encodeURIComponent((title || '').toLowerCase().replace(/\s+/g, '-'));

              return (
                <Link
                  key={item.id || index}
                  to={`/category/${slug}?propertyTypeId=${item.id}`}
                  onClick={() => window.scrollTo(0, 0)}
                  className={`flex items-center p-3.5 md:p-4 bg-white border border-gray-100 shadow-sm rounded-xl cursor-pointer transition-all duration-200 hover:border-gray-200 hover:shadow-md hover:-translate-y-1 shrink-0 w-56 md:w-60`}
                >
                  <div
                    className={`w-10 h-10 md:w-12 md:h-12 rounded-full flex items-center justify-center shrink-0 mr-3 md:mr-4 ${palette.circle}`}
                  >
                    <PropertyTypeIcon icon={item.icon} size={22} fallbackColor={palette.iconColor} />
                  </div>
                  <div className="min-w-0 flex-1">
                    <h3 className="font-bold text-gray-900 text-sm md:text-base leading-tight md:leading-normal mb-0.5 truncate">
                      {title}
                    </h3>
                    {countText && (
                      <p className="text-[11px] md:text-xs text-gray-500 truncate">{countText}</p>
                    )}
                  </div>
                </Link>
              );
            })}
      </div>
    </section>
  );
};

export default BrowseByPropertyType;

