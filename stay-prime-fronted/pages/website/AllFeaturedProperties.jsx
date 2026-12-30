import React from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ChevronLeft } from 'lucide-react';
import { useAllFeaturedProperties } from '../../hooks/useAllFeaturedProperties';
import dummyPic from '../../assets/images/dummy-pic.png';
import config from '../../config/env';
import { ROUTES } from '../../routes/routeConstants';
import PropertyCard from '../../components/website/PropertyCard';
import Pagination from '../../components/common/Pagination';

/* ─── Shimmer skeleton matching real card ─── */
const PropertyCardShimmer = () => (
  <div className="rounded-[10px] border border-gray-200 bg-white shadow-sm overflow-hidden">
    <div className="relative h-[200px] w-full bg-gray-200 animate-pulse">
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
);

/* ─── Map raw API property to card-friendly shape ─── */
const mapPropertyData = (p) => {
  const rawImage = p.images?.[0];
  const imageUrl =
    typeof rawImage === 'string'
      ? rawImage.startsWith('http')
        ? rawImage
        : `${config.uploadsUrl}${rawImage}`
      : rawImage?.imageUrl
      ? rawImage.imageUrl.startsWith('http')
        ? rawImage.imageUrl
        : `${config.uploadsUrl}${rawImage.imageUrl}`
      : dummyPic;

  return {
    id: p.id,
    listingId: p.listingId || p.id,
    title: p.title || 'Untitled Property',
    location: [p.locality, p.city].filter(Boolean).join(', ') || 'Location not specified',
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
    image: imageUrl,
  };
};

/* ─── Main Page ─── */
const AllFeaturedProperties = () => {
  const [searchParams, setSearchParams] = useSearchParams();
  const page = parseInt(searchParams.get('page') || '1', 10);

  const { properties: rawProperties, totalItems, totalPages, currentPage, isLoading, isFetching } = useAllFeaturedProperties(page);
  const properties = rawProperties.map(mapPropertyData);

  const handlePageChange = (newPage) => {
    setSearchParams({ page: newPage });
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="w-full min-h-screen bg-gray-50 font-sans">

      {/* Sticky Page Header */}
      <div className="w-full bg-white border-b border-gray-200 sticky top-0 z-10 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 md:px-8 lg:px-16 py-3.5 flex items-center gap-3">
          <Link
            to={ROUTES.Entry}
            onClick={() => window.scrollTo(0, 0)}
            className="flex items-center gap-1.5 text-gray-500 hover:text-gray-800 transition-colors text-sm font-medium"
          >
            <ChevronLeft size={16} strokeWidth={2.5} />
            <span className="hidden sm:inline">Back to Home</span>
          </Link>
          <span className="text-gray-300 select-none">|</span>
          <h1 className="text-lg md:text-xl font-extrabold text-gray-900 leading-tight">
            Featured Properties
          </h1>
          {!isLoading && totalItems > 0 && (
            <span className="ml-auto text-xs sm:text-sm font-semibold text-gray-400">
              {totalItems} {totalItems === 1 ? 'property' : 'properties'}
            </span>
          )}
        </div>
      </div>

      {/* Main Content */}
      <div className="max-w-7xl mx-auto px-4 md:px-8 lg:px-16 py-8">
        <p className="text-sm text-gray-400 font-medium mb-6">
          Handpicked featured listings — curated for quality, comfort, and value.
        </p>

        {/* Loading shimmer */}
        {isLoading ? (
          <div className="grid grid-cols-2 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-4 md:gap-5">
            {Array.from({ length: 10 }).map((_, i) => <PropertyCardShimmer key={i} />)}
          </div>
        ) : properties.length === 0 ? (
          /* Empty state */
          <div className="flex flex-col items-center justify-center py-24 text-center">
            <h2 className="text-xl font-bold text-gray-800 mb-2">No Featured Properties</h2>
            <p className="text-gray-500 text-sm max-w-xs">
              There are no featured listings at the moment. Check back soon!
            </p>
            <Link
              to={ROUTES.Browse}
              onClick={() => window.scrollTo(0, 0)}
              className="mt-6 bg-[#2563EB] text-white text-sm font-bold px-5 py-2.5 rounded-lg hover:bg-blue-700 transition-colors"
            >
              Browse All Properties
            </Link>
          </div>
        ) : (
          <>
            {/* Faint fetch overlay when paginating */}
            <div className={`transition-opacity duration-200 ${isFetching && !isLoading ? 'opacity-60 pointer-events-none' : 'opacity-100'}`}>
              <div className="grid grid-cols-2 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-4 md:gap-5">
                {properties.map((property) => (
                  <PropertyCard key={property.id} property={property} />
                ))}
              </div>
            </div>

            {/* Pagination */}
            <Pagination
              currentPage={currentPage}
              totalPages={totalPages}
              onPageChange={handlePageChange}
              disabled={isFetching}
            />

            {/* Page info */}
            {totalPages > 1 && (
              <p className="text-center text-xs text-gray-400 mt-3 font-medium">
                Page {currentPage} of {totalPages} · {totalItems} total properties
              </p>
            )}
          </>
        )}
      </div>
    </div>
  );
};

export default AllFeaturedProperties;
