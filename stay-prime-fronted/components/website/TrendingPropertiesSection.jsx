import React, { useState, useEffect } from 'react';
import { ChevronRight, TrendingUp } from 'lucide-react';
import { Link } from 'react-router-dom';
import PropertyCard from './PropertyCard';
import dummyPic from '../../assets/images/dummy-pic.png';
import { useTrendingProperties } from '../../hooks/useTrendingProperties';
import config from '../../config/env';
import getImageUrl from '../../utils/imageUtils';
import { ROUTES } from '../../routes/routeConstants';

const TrendingPropertiesSection = ({ detectedCity = '', detectedState = '' }) => {
  const { trendingProperties, isLoading } = useTrendingProperties(detectedCity);

  const mapPropertyData = (p) => {
    return {
      id: p.id,
      listingId: p.listingId || p.id,
      title: p.title,
      location: p.address1 ? `${p.address1}, ${p.city}` : p.city,
      price: p.rentPrice || 0,
      rating: p.rating || 5.0,
      reviews: p.reviewsCount || 0,
      beds: p.roomDetails || '1 BHK',
      baths: p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath',
      furnished: p.furnishingStatus || (p.furnished ? 'furnished' : 'unfurnished'),
      furnishingStatus: p.furnishingStatus,
      sqft: p.propertyArea || 0,
      isBoosted: p.isBoosted || false,
      isActivelyBoosted: p.isActivelyBoosted !== undefined ? Boolean(p.isActivelyBoosted) : Boolean(p.boostExpiresAt && new Date(p.boostExpiresAt) > new Date()),
      boostExpiresAt: p.boostExpiresAt || null,
      isTopListing: p.isTrending || false,
      image: getImageUrl(p.images || p.image || p.imageUrl),
    };
  };

  const totalCount = (trendingProperties || []).length;
  const displayedProperties = (trendingProperties || []).slice(0, 7).map(mapPropertyData);
  const showViewAll = totalCount > 7;

  /* ── Shimmer ── */
  if (isLoading) {
    return (
      <section className="w-full px-4 md:px-8 lg:px-16 font-sans bg-white overflow-hidden py-10">
        <div className="mx-auto">
          <div className="flex flex-row items-end justify-between mb-6 md:mb-10 gap-2">
            <div>
              <div className="h-7 w-52 bg-gray-200 rounded animate-pulse mb-2" />
              <div className="h-4 w-36 bg-gray-100 rounded animate-pulse" />
            </div>
          </div>
          <div className="flex overflow-x-auto gap-4 pb-8 pt-2" style={{ scrollbarWidth: 'none' }}>
            {[1, 2, 3, 4].map((i) => (
              <div key={i} className="shrink-0 w-[calc(50%-8px)] md:w-[calc(33.333%-10.66px)] lg:w-[calc(25%-12px)] rounded-[10px] border border-gray-200 bg-white shadow-sm overflow-hidden">
                <div className="relative h-[200px] sm:h-[180px] md:h-[160px] w-full bg-gray-200 animate-pulse">
                  <div className="absolute top-2 left-2 h-4 w-14 bg-gray-300 rounded animate-pulse" />
                  <div className="absolute bottom-2 left-2 h-4 w-16 bg-gray-300 rounded animate-pulse" />
                  <div className="absolute top-2 right-2 h-7 w-7 bg-gray-300 rounded-full animate-pulse" />
                </div>
                <div className="p-4 flex flex-col gap-2">
                  <div className="h-4 w-3/4 bg-gray-200 rounded animate-pulse" />
                  <div className="h-3 w-1/2 bg-gray-100 rounded animate-pulse" />
                  <div className="flex items-center justify-between mt-1">
                    <div className="h-5 w-20 bg-gray-200 rounded animate-pulse" />
                    <div className="h-3 w-12 bg-gray-100 rounded animate-pulse" />
                  </div>
                  <div className="mt-2 pt-2 border-t border-gray-100 flex items-center justify-between">
                    <div className="h-3 w-8 bg-gray-100 rounded animate-pulse" />
                    <div className="h-3 w-8 bg-gray-100 rounded animate-pulse" />
                    <div className="h-3 w-12 bg-gray-100 rounded animate-pulse" />
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>
    );
  }

  if (!displayedProperties.length) return null;

  return (
    <section className="w-full px-4 md:px-8 lg:px-16 font-sans bg-white overflow-hidden">
      <div className="mx-auto">

        {/* Header */}
        <div className="flex flex-row items-end justify-between mb-6 md:mb-10 gap-2 md:gap-4">
          <div>
            <div className="flex flex-wrap items-center gap-2 mb-1 md:mb-2">
              <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Trending Properties</h2>
              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-black bg-orange-50 text-orange-500 border border-orange-100 uppercase tracking-wide">
                <TrendingUp size={11} strokeWidth={2.5} className="shrink-0" /> Hot right now
              </span>
            </div>
            <p className="text-sm md:text-base text-gray-600 font-medium">Most searched &amp; booked properties this week</p>
          </div>
          {showViewAll && (
            <Link
              to={ROUTES.AllTrendingProperties}
              onClick={() => window.scrollTo(0, 0)}
              className="text-[#2563EB] text-sm md:text-base font-bold flex items-center hover:text-blue-700 transition-colors w-fit pb-1 shrink-0"
            >
              <span className="hidden sm:inline mr-1">View all Properties</span>
              <span className="sm:hidden mr-1">View all</span>
              <ChevronRight size={18} strokeWidth={2.5} />
            </Link>
          )}
        </div>

        {/* Horizontal Scrolling Grid */}
        <div
          className="trending-properties-scroll flex overflow-x-auto gap-4 pb-8 pt-2 -mx-4 px-4 md:mx-0 md:px-0 snap-x snap-mandatory scroll-smooth overscroll-x-contain"
          style={{ scrollbarWidth: 'none', msOverflowStyle: 'none', WebkitOverflowScrolling: 'touch' }}
        >
          <style dangerouslySetInnerHTML={{ __html: `.trending-properties-scroll::-webkit-scrollbar { display: none; }` }} />

          {displayedProperties.map((property) => (
            <div key={property.id} className="snap-center md:snap-start shrink-0 w-full sm:w-[calc(50%-8px)] md:w-[calc(33.333%-10.66px)] lg:w-[calc(25%-12px)] xl:w-[calc(20%-12.8px)]">
              <PropertyCard property={property} badgeLabel="Trending" />
            </div>
          ))}
        </div>

      </div>
    </section>
  );
};

export default TrendingPropertiesSection;
