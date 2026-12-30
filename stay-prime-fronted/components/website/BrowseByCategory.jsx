import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ChevronRight, Building2 } from 'lucide-react';
import listingTypeService from '../../api/services/listingTypeService';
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
  { bg: 'bg-indigo-50', circle: 'bg-indigo-100' },
  { bg: 'bg-orange-50', circle: 'bg-orange-100' },
  { bg: 'bg-green-50', circle: 'bg-green-100' },
  { bg: 'bg-blue-50', circle: 'bg-blue-100' },
  { bg: 'bg-yellow-50', circle: 'bg-yellow-100' },
  { bg: 'bg-red-50', circle: 'bg-red-100' },
  { bg: 'bg-purple-50', circle: 'bg-purple-100' },
  { bg: 'bg-pink-50', circle: 'bg-pink-100' },
];

/* ── Category Icon: img with fallback to Building2 ── */
const CategoryIcon = ({ icon, size = 28 }) => {
  const [hasError, setHasError] = useState(false);
  const url = resolveIconUrl(icon);

  if (!url || hasError) {
    return <Building2 size={size} className="text-gray-500" strokeWidth={2.5} />;
  }

  return (
    <img
      src={url}
      alt="category icon"
      onError={() => setHasError(true)}
      className="object-contain"
      style={{ width: size, height: size }}
    />
  );
};

/* ── Data hook ── */
const useListingTypes = () =>
  useQuery({
    queryKey: ['listingTypes'],
    queryFn: async () => {
      const res = await listingTypeService.getPublic(1, 100);
      const data = res?.data || {};
      return data.items || data || [];
    },
    staleTime: 10 * 60 * 1000,
  });

/* ── Shimmer skeleton ── */
const SkeletonCard = () => (
  <div className="flex flex-col items-center justify-center p-6 rounded-2xl bg-gray-100 animate-pulse gap-3">
    <div className="w-16 h-16 rounded-full bg-gray-200" />
    <div className="h-3 w-16 bg-gray-200 rounded" />
  </div>
);

/* ── Main Component ── */
const BrowseByCategory = ({ onSelect, purpose = 'rent' }) => {
  const { data: allCategories = [], isLoading } = useListingTypes();
  const displayed = allCategories.slice(0, 8);
  const showViewAll = allCategories.length > 8;

  return (
    <section className="w-full py-12 px-4 md:px-8 lg:px-16 font-sans bg-white">
      {/* Header */}
      <div className="flex items-end justify-between mb-8 gap-4">
        <div>
          <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Browse by Category</h2>
          <p className="text-sm md:text-base text-gray-500 font-medium mt-1">
            {purpose === 'sale' ? 'Explore properties for sale by category' : 'Find the perfect type of home for your lifestyle'}
          </p>
        </div>
        {showViewAll && !onSelect && (
          <Link
            to={ROUTES.AllCategories}
            onClick={() => window.scrollTo(0, 0)}
            className="text-[#2563EB] text-sm md:text-base font-bold flex items-center hover:text-blue-700 transition-colors shrink-0 pb-1"
          >
            <span className="hidden sm:inline mr-1">View all</span>
            <span className="sm:hidden mr-1">All</span>
            <ChevronRight size={18} strokeWidth={2.5} />
          </Link>
        )}
      </div>

      {/* Grid or Empty State */}
      {isLoading ? (
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-8 gap-4">
          {Array.from({ length: 8 }).map((_, i) => <SkeletonCard key={i} />)}
        </div>
      ) : displayed.length === 0 ? (
        <div className="w-full py-12 px-6 rounded-2xl bg-gray-50/80 border border-gray-100 flex flex-col items-center justify-center text-center space-y-2 mb-6">
          <Building2 className="w-10 h-10 text-gray-300 mb-1" />
          <h3 className="text-base font-extrabold text-gray-800">No Categories Found</h3>
          <p className="text-xs font-semibold text-gray-500 max-w-sm">
            There are currently no property categories available. Check back later!
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-8 gap-4">
          {displayed.map((cat, i) => {
            const palette = PALETTES[i % PALETTES.length];
            const slug = encodeURIComponent(cat.name.toLowerCase().replace(/\s+/g, '-'));
            return (
              <Link
                key={cat.id}
                to={`/category/${slug}?listingTypeId=${cat.id}`}
                onClick={(event) => { if (onSelect) { event.preventDefault(); onSelect(cat); } else window.scrollTo(0, 0); }}
                className={`flex flex-col items-center justify-center p-6 rounded-2xl cursor-pointer transition-all duration-200 hover:-translate-y-1 hover:shadow-md ${palette.bg}`}
              >
                <div className={`w-16 h-16 rounded-full flex items-center justify-center mb-4 ${palette.circle}`}>
                  <CategoryIcon icon={cat.icon} size={28} />
                </div>
                <span className="font-bold text-gray-900 text-sm text-center leading-tight">
                  {cat.name}
                </span>
              </Link>
            );
          })}
        </div>
      )}
    </section>
  );
};

export default BrowseByCategory;
