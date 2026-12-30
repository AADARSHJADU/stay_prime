import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ChevronLeft, Sparkles } from 'lucide-react';
import amenitiesService from '../../api/services/amenitiesService';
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

/* ── Amenity Icon with fallback ── */
const AmenityIcon = ({ icon, size = 32, fallbackColor = 'text-blue-600' }) => {
  const [hasError, setHasError] = useState(false);
  const url = resolveIconUrl(icon);

  if (!url || hasError) {
    return <Sparkles size={size} className={fallbackColor} strokeWidth={2.5} />;
  }

  return (
    <img
      src={url}
      alt="amenity icon"
      onError={() => setHasError(true)}
      className="object-contain"
      style={{ width: size, height: size }}
    />
  );
};

const useAmenities = () =>
  useQuery({
    queryKey: ['amenitiesAllPublic'],
    queryFn: async () => {
      const res = await amenitiesService.getPublic(1, 100);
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

const AllAmenities = () => {
  const { data: amenities = [], isLoading } = useAmenities();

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
          <h1 className="text-lg md:text-xl font-extrabold text-gray-900">All Amenities</h1>
          {!isLoading && amenities.length > 0 && (
            <span className="ml-auto text-xs sm:text-sm font-semibold text-gray-400">
              {amenities.length} {amenities.length === 1 ? 'amenity' : 'amenities'}
            </span>
          )}
        </div>
      </div>

      {/* Content */}
      <div className="max-w-7xl mx-auto px-4 md:px-8 lg:px-16 py-8">
        <p className="text-sm text-gray-400 font-medium mb-6">
          Explore properties equipped with your preferred lifestyle features and services.
        </p>

        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6 gap-4 md:gap-5">
          {isLoading
            ? Array.from({ length: 12 }).map((_, i) => <SkeletonCard key={i} />)
            : amenities.map((item, i) => {
                const palette = PALETTES[i % PALETTES.length];
                const title = item.name || item.title;
                const searchParam = encodeURIComponent(title || '');

                return (
                  <Link
                    key={item.id || i}
                    to={`${ROUTES.Browse}?amenity=${searchParam}`}
                    onClick={() => window.scrollTo(0, 0)}
                    className={`flex flex-col items-center justify-center p-6 md:p-8 rounded-2xl cursor-pointer transition-all duration-200 hover:-translate-y-1 hover:shadow-md ${palette.bg}`}
                  >
                    <div className={`w-16 h-16 md:w-20 md:h-20 rounded-full flex items-center justify-center mb-4 ${palette.circle}`}>
                      <AmenityIcon icon={item.icon} size={32} fallbackColor={palette.iconColor} />
                    </div>
                    <span className="font-bold text-gray-900 text-sm text-center leading-tight">
                      {title}
                    </span>
                  </Link>
                );
              })}
        </div>

        {!isLoading && amenities.length === 0 && (
          <div className="flex flex-col items-center justify-center py-24 text-center">
            <div className="text-5xl mb-4">✨</div>
            <h2 className="text-xl font-bold text-gray-800 mb-2">No Amenities Found</h2>
            <p className="text-gray-500 text-sm max-w-xs">No listing amenities are available right now.</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default AllAmenities;
