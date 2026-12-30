import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Sparkles, CheckCircle2, ChevronRight } from 'lucide-react';
import amenitiesService from '../../api/services/amenitiesService';
import { ROUTES } from '../../routes/routeConstants';
import config from '../../config/env';

/* ── Resolve icon URL from backend path ── */
const resolveIconUrl = (icon) => {
  if (!icon) return null;
  if (icon.startsWith('http')) return icon;
  const cleaned = icon.startsWith('/uploads') ? icon.slice(8) : icon;
  return `${config.uploadsUrl}${cleaned}`;
};

/* ── Amenity Icon component ── */
const AmenityIcon = ({ icon, size = 24 }) => {
  const [hasError, setHasError] = useState(false);
  const url = resolveIconUrl(icon);

  if (!url || hasError) {
    return <Sparkles size={size} className="text-blue-600" strokeWidth={2} />;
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

/* ── Data hook ── */
const useAmenities = () =>
  useQuery({
    queryKey: ['amenitiesPublic'],
    queryFn: async () => {
      const res = await amenitiesService.getPublic(1, 100);
      const data = res?.data || {};
      return data.items || data || [];
    },
    staleTime: 10 * 60 * 1000,
  });

/* ── Skeleton loader ── */
const SkeletonCard = () => (
  <div className="flex items-center p-4 rounded-xl bg-gray-100 animate-pulse gap-3 shrink-0 w-44 sm:w-48">
    <div className="w-10 h-10 rounded-lg bg-gray-200" />
    <div className="h-4 w-24 bg-gray-200 rounded" />
  </div>
);

const ExploreByAmenitiesSection = () => {
  const { data: amenities = [], isLoading } = useAmenities();
  const displayed = amenities.slice(0, 10);
  const showViewAll = amenities.length > 8;

  return (
    <section className="w-full px-4 md:px-8 lg:px-16 font-sans bg-white overflow-hidden py-10">
      <div className="mx-auto ">
        {/* Header */}
        <div className="flex items-end justify-between mb-6 md:mb-10 gap-4">
          <div>
            <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900 mb-1">
              Explore by Top Amenities
            </h2>
            <p className="text-sm md:text-base text-gray-500 font-medium">
              Find homes packed with the exact lifestyle amenities you need
            </p>
          </div>
          {showViewAll && (
            <Link
              to={ROUTES.AllAmenities}
              onClick={() => window.scrollTo(0, 0)}
              className="text-[#2563EB] text-sm md:text-base font-bold flex items-center hover:text-blue-700 transition-colors shrink-0 pb-1"
            >
              <span className="hidden sm:inline mr-1">View all</span>
              <span className="sm:hidden mr-1">All</span>
              <ChevronRight size={18} strokeWidth={2.5} />
            </Link>
          )}
        </div>

        {/* Scrollable Amenities Row or Empty State */}
        {isLoading ? (
          <div className="flex items-center gap-4 overflow-x-auto no-scrollbar pb-8 pt-2 scroll-smooth">
            {Array.from({ length: 8 }).map((_, i) => <SkeletonCard key={i} />)}
          </div>
        ) : displayed.length === 0 ? (
          <div className="w-full py-12 px-6 rounded-2xl bg-gray-50/80 border border-gray-100 flex flex-col items-center justify-center text-center space-y-2 mb-6">
            <Sparkles className="w-10 h-10 text-gray-300 mb-1" />
            <h3 className="text-base font-extrabold text-gray-800">No Amenities Found</h3>
            <p className="text-xs font-semibold text-gray-500 max-w-sm">
              There are currently no top amenities listed. Check back soon!
            </p>
          </div>
        ) : (
          <div className="flex items-center gap-4 overflow-x-auto no-scrollbar pb-8 pt-2 scroll-smooth">
            {displayed.map((item, index) => {
              const title = item.name || item.title;
              const slug = encodeURIComponent((title || '').toLowerCase().replace(/\s+/g, '-'));

              return (
                <Link
                  key={item.id || index}
                  to={`/category/${slug}?amenityId=${item.id}`}
                  onClick={() => window.scrollTo(0, 0)}
                  className="flex items-center p-4 bg-gray-50 border border-gray-100 hover:border-blue-200 hover:bg-blue-50/50 rounded-2xl cursor-pointer transition-all duration-200 hover:-translate-y-1 hover:shadow-sm shrink-0 w-48 sm:w-52 gap-3.5 group"
                >
                  <div className="w-11 h-11 rounded-xl bg-white shadow-xs border border-gray-100 flex items-center justify-center shrink-0 group-hover:scale-105 transition-transform">
                    <AmenityIcon icon={item.icon} size={22} />
                  </div>
                  <div className="min-w-0 flex-1">
                    <h3 className="font-bold text-gray-900 text-sm leading-tight truncate group-hover:text-blue-600 transition-colors">
                      {title}
                    </h3>
                    <span className="text-[11px] font-medium text-gray-400">Verified Amenity</span>
                  </div>
                </Link>
              );
            })}
          </div>
        )}
      </div>
    </section>
  );
};

export default ExploreByAmenitiesSection;
