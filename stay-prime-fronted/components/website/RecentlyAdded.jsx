import React from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Clock, MapPin, BedDouble, Bath } from 'lucide-react';
import dummyPic from '../../assets/images/dummy-pic.png';
import config from '../../config/env';
import getImageUrl from '../../utils/imageUtils';
import { formatFurnishing } from '../../utils/propertyUtils';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';

/* ── Fetch 3 most recently approved listings ── */
const useRecentlyAdded = () =>
  useQuery({
    queryKey: ['recentlyAdded'],
    queryFn: async () => {
      // api interceptor strips .data wrapper → response = { success, data, message }
      // data = { items, pagination }
      const res = await listingService.getListings({ sort: 'newest', limit: 3, page: 1 });
      const payload = res?.data || {};
      return payload.items || [];
    },
    staleTime: 3 * 60 * 1000,
  });

/* ── Image resolver ── */
const resolveImage = (images) => getImageUrl(images);

/* ── Shimmer skeleton ── */
const SkeletonCard = () => (
  <div className="flex flex-row bg-white border border-gray-200 rounded-xl overflow-hidden shadow-sm">
    <div className="w-2/5 h-36 bg-gray-200 animate-pulse shrink-0" />
    <div className="w-3/5 p-4 flex flex-col justify-center gap-2">
      <div className="h-4 w-3/4 bg-gray-200 rounded animate-pulse" />
      <div className="h-3 w-1/2 bg-gray-100 rounded animate-pulse" />
      <div className="h-5 w-20 bg-gray-200 rounded animate-pulse mt-1" />
      <div className="h-3 w-28 bg-gray-100 rounded animate-pulse" />
    </div>
  </div>
);

/* ── Main Component ── */
const RecentlyAdded = () => {
  const { data: properties = [], isLoading } = useRecentlyAdded();

  return (
    <section className="w-full py-10 px-4 md:px-8 lg:px-16 font-sans bg-white">
      {/* Header */}
      <div className="flex items-center gap-2 mb-6">
        <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Recently Added</h2>
        <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-black bg-green-50 text-green-600 border border-green-100 uppercase tracking-wide">
          <Clock size={11} strokeWidth={2.5} className="shrink-0" /> New
        </span>
      </div>

      {/* Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
        {isLoading
          ? [1, 2, 3].map((i) => <SkeletonCard key={i} />)
          : properties.map((p) => {
              const image = resolveImage(p.images);
              const location = [p.address1, p.city].filter(Boolean).join(', ') || p.city || 'Location N/A';
              const specs = `${p.roomDetails || '1 BHK'} • ${p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath'}`;
              const targetId = p.listingId || p.id;

              return (
                <Link
                  key={targetId}
                  to={ROUTES.PropertyDetail.replace(':id', targetId)}
                  onClick={() => window.scrollTo(0, 0)}
                  className="flex flex-row bg-white border border-gray-200 rounded-xl overflow-hidden shadow-sm hover:shadow-md hover:-translate-y-0.5 transition-all duration-200 cursor-pointer"
                >
                  {/* Image */}
                  <div className="w-2/5 h-36 shrink-0 relative overflow-hidden">
                    <img
                      src={image}
                      alt={p.title}
                      onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }}
                      className="w-full h-full object-cover"
                    />
                    {p.furnishingStatus && (
                      <div className="absolute bottom-1.5 left-1.5 bg-black/55 text-white text-[9px] font-bold px-1.5 py-0.5 rounded">
                        {formatFurnishing(p.furnishingStatus)}
                      </div>
                    )}
                  </div>

                  {/* Details */}
                  <div className="flex-1 p-3.5 flex flex-col justify-center gap-1 min-w-0">
                    <h3 className="font-bold text-sm text-gray-900 truncate">{p.title}</h3>

                    <div className="flex items-center gap-1 text-gray-500">
                      <MapPin size={10} className="shrink-0" />
                      <span className="text-[11px] truncate">{location}</span>
                    </div>

                    <div className="font-extrabold text-gray-900 text-base mt-0.5">
                      XAF {(p.rentPrice || 0).toLocaleString()}
                      <span className="text-[11px] font-medium text-gray-500"> /Month</span>
                    </div>

                    <div className="flex items-center gap-2 text-[11px] text-gray-500 font-semibold">
                      <span className="flex items-center gap-0.5">
                        <BedDouble size={11} className="shrink-0" /> {p.roomDetails || '1 BHK'}
                      </span>
                      <span className="text-gray-300">•</span>
                      <span className="flex items-center gap-0.5">
                        <Bath size={11} className="shrink-0" /> {p.bathrooms || 1} Bath
                      </span>
                    </div>
                  </div>
                </Link>
              );
            })}
      </div>
    </section>
  );
};

export default RecentlyAdded;
