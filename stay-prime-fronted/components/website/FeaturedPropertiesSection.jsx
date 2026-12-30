import React, { useState, useEffect } from 'react';
import { ChevronRight, MapPin, Building2 } from 'lucide-react';
import { Link } from 'react-router-dom';
import PropertyCard from './PropertyCard';
import dummyPic from '../../assets/images/dummy-pic.png';
import { useFeaturedProperties } from '../../hooks/useFeaturedProperties';
import config from '../../config/env';
import getImageUrl from '../../utils/imageUtils';
import { ROUTES } from '../../routes/routeConstants';

const FeaturedPropertiesSection = ({ detectedCity = '', purpose = 'all' }) => {
  const { featuredProperties, isLoading } = useFeaturedProperties(detectedCity, purpose);

  const mapPropertyData = (p) => {
    return {
      id: p.id,
      listingId: p.listingId || p.id,
      title: p.title,
      location: p.address1 ? `${p.address1}, ${p.city}` : p.city,
      purpose: p.purpose || 'rent',
      currency: p.currency || 'XAF',
      propertyUnit: p.propertyUnit || 'sqft',
      rentPriceUnit: p.rentPriceUnit,
      price: p.purpose === 'sale' ? p.salePrice : p.rentPrice || 0,
      rating: p.rating || 5.0,
      reviews: p.reviewsCount || 0,
      beds: p.purpose === 'sale' ? (p.bedrooms != null ? `${p.bedrooms} Beds` : 'Beds N/A') : p.roomDetails || '1 BHK',
      baths: p.bathrooms ? `${p.bathrooms} Bath` : '1 Bath',
      furnished: p.furnishingStatus || (p.furnished ? 'furnished' : 'unfurnished'),
      furnishingStatus: p.furnishingStatus,
      sqft: p.propertyArea || 0,
      isBoosted: p.isBoosted || false,
      isActivelyBoosted: p.isActivelyBoosted !== undefined ? Boolean(p.isActivelyBoosted) : Boolean(p.boostExpiresAt && new Date(p.boostExpiresAt) > new Date()),
      boostExpiresAt: p.boostExpiresAt || null,
      isTopListing: p.isFeatured || false,
      image: getImageUrl(p.images || p.image || p.imageUrl)
    };
  };

  const totalFeaturedCount = (featuredProperties || []).length;
  const displayedProperties = (featuredProperties || []).slice(0, 7).map(mapPropertyData);
  const isFiltered = !!detectedCity && displayedProperties.length > 0;
  const showViewAll = totalFeaturedCount > 7 && purpose === 'all';

  if (isLoading) {
    return (
      <section className="w-full px-4 md:px-8 lg:px-16 font-sans bg-white overflow-hidden py-10">
        <div className="mx-auto">
          {/* Header Shimmer */}
          <div className="flex flex-row items-end justify-between mb-6 md:mb-10 gap-2">
            <div>
              <div className="h-7 w-52 bg-gray-200 rounded animate-pulse mb-2" />
              <div className="h-4 w-36 bg-gray-100 rounded animate-pulse" />
            </div>
          </div>

          {/* Cards Shimmer Grid */}
          <div className="flex overflow-x-auto gap-4 pb-8 pt-2" style={{ scrollbarWidth: 'none' }}>
            {[1, 2, 3, 4].map((i) => (
              <div
                key={i}
                className="shrink-0 w-[calc(50%-8px)] md:w-[calc(33.333%-10.66px)] lg:w-[calc(25%-12px)] rounded-[10px] border border-gray-200 bg-white shadow-sm overflow-hidden"
              >
                {/* Image Shimmer with overlay badges */}
                <div className="relative h-[200px] sm:h-[180px] md:h-[160px] w-full bg-gray-200 animate-pulse">
                  {/* Top-left badge shimmer */}
                  <div className="absolute top-2 left-2 h-4 w-14 bg-gray-300 rounded animate-pulse" />
                  {/* Bottom-left badge shimmer */}
                  <div className="absolute bottom-2 left-2 h-4 w-16 bg-gray-300 rounded animate-pulse" />
                  {/* Top-right heart button shimmer */}
                  <div className="absolute top-2 right-2 h-7 w-7 bg-gray-300 rounded-full animate-pulse" />
                </div>

                {/* Content Shimmer */}
                <div className="p-4 flex flex-col gap-2">
                  {/* Title */}
                  <div className="h-4 w-3/4 bg-gray-200 rounded animate-pulse" />
                  {/* Location */}
                  <div className="h-3 w-1/2 bg-gray-100 rounded animate-pulse" />
                  {/* Price & Rating row */}
                  <div className="flex items-center justify-between mt-1">
                    <div className="h-5 w-20 bg-gray-200 rounded animate-pulse" />
                    <div className="h-3 w-12 bg-gray-100 rounded animate-pulse" />
                  </div>
                  {/* Divider + Beds/Baths/Sqft */}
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

  return (
    <section className="w-full px-4 md:px-8 lg:px-16 font-sans bg-white overflow-hidden">
      <div className="mx-auto">

        {/* Header Section */}
        <div className="flex flex-row items-end justify-between mb-6 md:mb-10 gap-2 md:gap-4">
          <div>
            <div className="flex flex-wrap items-center gap-2 mb-1 md:mb-2">
              <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Featured Properties</h2>
              {isFiltered && (
                <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-black bg-blue-50 text-blue-600 border border-blue-100 uppercase tracking-wide">
                  <MapPin size={11} strokeWidth={2.5} className="shrink-0" /> Near {detectedCity}
                </span>
              )}
            </div>
            <p className="text-sm md:text-base text-gray-600 font-medium">Handpicked properties you'll love</p>
          </div>
          {showViewAll && (
            <Link
              to={ROUTES.AllFeaturedProperties}
              onClick={() => window.scrollTo(0, 0)}
              className="text-[#2563EB] text-sm md:text-base font-bold flex items-center hover:text-blue-700 transition-colors w-fit pb-1 shrink-0"
            >
              <span className="hidden sm:inline mr-1">View all Properties</span>
              <span className="sm:hidden mr-1">View all</span>
              <ChevronRight size={18} strokeWidth={2.5} />
            </Link>
          )}
        </div>

        {/* Horizontal Scrolling Grid or Empty State */}
        {displayedProperties.length === 0 ? (
          <div className="w-full py-12 px-6 rounded-2xl bg-gray-50/80 border border-gray-100 flex flex-col items-center justify-center text-center space-y-2 mb-6">
            <Building2 className="w-10 h-10 text-gray-300 mb-1" />
            <h3 className="text-base font-extrabold text-gray-800">No Featured Properties Found</h3>
            <p className="text-xs font-semibold text-gray-500 max-w-sm">
              There are currently no featured properties available. Check back soon!
            </p>
          </div>
        ) : (
          <div
            className="featured-properties-scroll flex overflow-x-auto gap-4 pb-8 pt-2 -mx-4 px-4 md:mx-0 md:px-0 snap-x snap-mandatory scroll-smooth overscroll-x-contain"
            style={{ scrollbarWidth: 'none', msOverflowStyle: 'none', WebkitOverflowScrolling: 'touch' }}
          >
            <style dangerouslySetInnerHTML={{
              __html: `
              .featured-properties-scroll::-webkit-scrollbar { display: none; }
            `}} />

            {displayedProperties.map((property) => (
              <div key={property.id} className="snap-center md:snap-start shrink-0 w-full sm:w-[calc(50%-8px)] md:w-[calc(33.333%-10.66px)] lg:w-[calc(25%-12px)] xl:w-[calc(20%-12.8px)]">
                <PropertyCard property={property} />
              </div>
            ))}
          </div>
        )}

      </div>
    </section>
  );
};

export default FeaturedPropertiesSection;
