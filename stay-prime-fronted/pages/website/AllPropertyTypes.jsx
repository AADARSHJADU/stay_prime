import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ChevronLeft, Building2 } from 'lucide-react';
import propertyTypeService from '../../api/services/propertyTypeService';
import { ROUTES } from '../../routes/routeConstants';
import config from '../../config/env';

/* ── Resolve icon URL ── */
const resolveIconUrl = (icon) => {
  if (!icon) return null;
  if (icon.startsWith('http')) return icon;
  const cleaned = icon.startsWith('/uploads') ? icon.slice(8) : icon;
  return `${config.uploadsUrl}${cleaned}`;
};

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

/* ── Property Type Icon with fallback ── */
const PropertyTypeIcon = ({ icon, size = 32, fallbackColor = 'text-blue-600' }) => {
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

const SkeletonCard = () => (
  <div className="flex flex-col items-center justify-center p-8 rounded-2xl bg-gray-100 animate-pulse gap-3">
    <div className="w-20 h-20 rounded-full bg-gray-200" />
    <div className="h-4 w-20 bg-gray-200 rounded" />
  </div>
);

const AllPropertyTypes = () => {
  const { data: propertyTypes = [], isLoading } = usePropertyTypes();

  return (
    <div className="w-full min-h-screen bg-gray-50 font-sans">
      {/* Sticky Header */}
      <div className="w-full bg-white border-b border-gray-200 sticky top-0 z-10 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 md:px-8 lg:px-16 py-3.5 flex items-center gap-3">
          <Link
            to={ROUTES.Browse}
            onClick={() => window.scrollTo(0, 0)}
            className="flex items-center gap-1.5 text-gray-500 hover:text-gray-800 transition-colors text-sm font-medium"
          >
            <ChevronLeft size={16} strokeWidth={2.5} />
            <span className="hidden sm:inline">Back</span>
          </Link>
          <span className="text-gray-300 select-none">|</span>
          <h1 className="text-lg md:text-xl font-extrabold text-gray-900">All Property Types</h1>
          {!isLoading && propertyTypes.length > 0 && (
            <span className="ml-auto text-xs sm:text-sm font-semibold text-gray-400">
              {propertyTypes.length} {propertyTypes.length === 1 ? 'type' : 'types'}
            </span>
          )}
        </div>
      </div>

      {/* Content */}
      <div className="max-w-7xl mx-auto px-4 md:px-8 lg:px-16 py-8">
        <p className="text-sm text-gray-400 font-medium mb-6">
          Choose a property type to explore available listings.
        </p>

        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6 gap-4 md:gap-5">
          {isLoading
            ? Array.from({ length: 12 }).map((_, i) => <SkeletonCard key={i} />)
            : propertyTypes.map((item, i) => {
                const palette = PALETTES[i % PALETTES.length];
                const title = item.name || item.title;
                const searchParam = encodeURIComponent(title || '');
                const countText = item.propertiesCount !== undefined
                  ? `${item.propertiesCount} Properties`
                  : item.properties || (item.count !== undefined ? `${item.count} Properties` : '');

                return (
                  <Link
                    key={item.id || i}
                    to={`${ROUTES.Browse}?type=${searchParam}`}
                    onClick={() => window.scrollTo(0, 0)}
                    className={`flex flex-col items-center justify-center p-6 md:p-8 rounded-2xl cursor-pointer transition-all duration-200 hover:-translate-y-1 hover:shadow-md ${palette.bg}`}
                  >
                    <div className={`w-16 h-16 md:w-20 md:h-20 rounded-full flex items-center justify-center mb-4 ${palette.circle}`}>
                      <PropertyTypeIcon icon={item.icon} size={32} fallbackColor={palette.iconColor} />
                    </div>
                    <span className="font-bold text-gray-900 text-sm text-center leading-tight">
                      {title}
                    </span>
                    {countText && (
                      <span className="text-xs text-gray-500 mt-1">{countText}</span>
                    )}
                  </Link>
                );
              })}
        </div>

        {!isLoading && propertyTypes.length === 0 && (
          <div className="flex flex-col items-center justify-center py-24 text-center">
            <h2 className="text-xl font-bold text-gray-800 mb-2">No Property Types Found</h2>
            <p className="text-gray-500 text-sm max-w-xs">No property types are available right now.</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default AllPropertyTypes;
