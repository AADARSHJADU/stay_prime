import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { 
  ChevronRight, MapPin, Star, BedDouble, Bath, DoorClosed, Maximize, Heart, ChevronLeft, Building, Trash2 
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import { useFavorites } from '../../hooks/useFavorites';
import useAuth from '../../hooks/useAuth';
import dummyPic from '../../assets/images/dummy-pic.png';
import getImageUrl from '../../utils/imageUtils';
import { formatFurnishing } from '../../utils/propertyUtils';
import config from '../../config/env';

const FavoritesSkeleton = () => (
  <div className="space-y-4">
    {[1, 2, 3].map((i) => (
      <div key={i} className="bg-white border border-gray-200 rounded-xl p-4 flex flex-col md:flex-row gap-6 animate-pulse">
        <div className="w-full md:w-72 h-48 bg-gray-200 rounded-lg shrink-0"></div>
        <div className="flex-1 space-y-3 py-2">
          <div className="h-6 bg-gray-200 rounded w-2/3"></div>
          <div className="h-4 bg-gray-200 rounded w-1/3"></div>
          <div className="h-6 bg-gray-200 rounded w-1/4"></div>
          <div className="h-8 bg-gray-200 rounded w-full mt-4"></div>
        </div>
      </div>
    ))}
  </div>
);

const MyFavorites = () => {
  const navigate = useNavigate();
  const { isAuthenticated } = useAuth();
  const [currentPage, setCurrentPage] = useState(1);
  const limit = 6;

  const { items: favoritesList = [], pagination = { totalPages: 1, totalItems: 0, currentPage: 1 }, isLoading, isError, toggleFavorite, isToggling } = useFavorites(currentPage, limit);

  const handleRemoveFavorite = async (e, listingId) => {
    e.preventDefault();
    e.stopPropagation();
    try {
      await toggleFavorite(listingId);
    } catch (err) {
      console.error('Failed to remove favorite:', err);
    }
  };

  if (!isAuthenticated) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50 font-['Inter',sans-serif]">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md">
          <Heart className="w-16 h-16 text-red-400 mx-auto mb-4" />
          <h2 className="text-xl font-bold text-gray-900 mb-2">Please Login</h2>
          <p className="text-gray-500 text-sm mb-6">
            You need to be logged in to view and manage your favorite properties.
          </p>
          <button
            onClick={() => navigate(ROUTES.Login)}
            className="bg-primary text-white font-bold text-sm px-6 py-3 rounded-xl hover:bg-blue-700 transition-colors"
          >
            Go to Login
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-24 [&_.font-extrabold]:font-semibold [&_.font-bold]:font-semibold">
      {/* Top Navigation Breadcrumbs */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8 pt-8 mb-6">
        <div className="flex items-center text-sm font-semibold">
          <Link to={ROUTES.Entry} className="text-gray-600 hover:text-blue-600 transition-colors">Home</Link>
          <ChevronRight size={16} className="text-gray-400 mx-1" strokeWidth={2.5} />
          <span className="text-gray-600 cursor-default">Profile</span>
          <ChevronRight size={16} className="text-gray-400 mx-1" strokeWidth={2.5} />
          <span className="text-primary font-bold cursor-default">My Favorites</span>
        </div>
      </div>

      <div className="max-w-[1200px] mx-auto px-6 lg:px-8">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-gray-900 flex items-center gap-3">
              <Heart className="text-red-500 fill-red-500" size={28} /> My Favorites
            </h1>
            <p className="text-gray-500 text-sm mt-1">
              Properties you have saved to your wishlist
            </p>
          </div>
          {pagination.totalItems > 0 && (
            <span className="bg-blue-50 text-primary border border-blue-100 font-bold text-xs px-3 py-1.5 rounded-full">
              {pagination.totalItems} {pagination.totalItems === 1 ? 'Property' : 'Properties'}
            </span>
          )}
        </div>

        {/* Content Section */}
        {isLoading ? (
          <FavoritesSkeleton />
        ) : isError ? (
          <div className="bg-white rounded-2xl border border-gray-100 p-12 text-center shadow-sm">
            <Building className="w-16 h-16 text-gray-300 mx-auto mb-4" />
            <h3 className="text-lg font-bold text-gray-900 mb-2">Unable to Load Favorites</h3>
            <p className="text-gray-500 text-sm mb-6">Something went wrong while fetching your wishlist properties.</p>
            <button
              onClick={() => window.location.reload()}
              className="bg-primary text-white font-bold text-sm px-6 py-2.5 rounded-xl hover:bg-blue-700 transition-colors"
            >
              Retry
            </button>
          </div>
        ) : favoritesList.length === 0 ? (
          <div className="bg-white rounded-2xl border border-gray-100 p-12 text-center shadow-sm max-w-lg mx-auto my-8">
            <div className="w-20 h-20 bg-red-50 rounded-full flex items-center justify-center mx-auto mb-4">
              <Heart className="w-10 h-10 text-red-400" />
            </div>
            <h3 className="text-xl font-bold text-gray-900 mb-2">No Favorites Saved Yet</h3>
            <p className="text-gray-500 text-sm mb-6 leading-relaxed">
              Explore available properties and click the heart icon on any listing to save it to your favorites list for quick access!
            </p>
            <button
              onClick={() => navigate(ROUTES.Browse)}
              className="bg-primary text-white font-bold text-sm px-8 py-3 rounded-xl shadow-md hover:bg-blue-700 transition-colors"
            >
              Explore Properties
            </button>
          </div>
        ) : (
          <div className="space-y-6 mb-12">
            {favoritesList.map((item) => {
              const listingData = item.listing || item;
              const listingId = listingData.listingId || listingData.id || item.listingId || item.id;
              const isSale = listingData.purpose === 'sale';
              const title = listingData.title || item.title || 'Untitled Property';
              const location = [listingData.locality || item.locality, listingData.city || item.city, listingData.state || item.state].filter(Boolean).join(', ') || listingData.address1 || item.address1 || 'Location not specified';
              const price = isSale ? listingData.salePrice : listingData.rentPrice || listingData.price || item.rentPrice || item.price || 0;
              const rating = listingData.averageRating || listingData.rating || item.averageRating || item.rating || 5.0;
              const reviews = listingData.reviewsCount || listingData.reviews || item.reviewsCount || item.reviews || 0;
              const beds = isSale ? (listingData.bedrooms != null ? `${listingData.bedrooms} Beds` : 'Land') : listingData.roomDetails || item.roomDetails || '1 BHK';
              const baths = listingData.bathrooms != null ? `${listingData.bathrooms} Bath` : (isSale ? '—' : (item.bathrooms ? `${item.bathrooms} Bath` : '1 Bath'));
              const furnishingStatus = listingData.furnishingStatus || item.furnishingStatus;
              const furnished = formatFurnishing(furnishingStatus);
              const sqft = (listingData.propertyArea || item.propertyArea) ? `${listingData.propertyArea || item.propertyArea} sqft` : 'N/A';
              const rawImg = listingData.images || listingData.image || listingData.imageUrl || item.images || item.image || item.imageUrl;
              const imageUrl = getImageUrl(rawImg);

              return (
                <div 
                  key={listingId} 
                  className="bg-white border border-gray-200 rounded-2xl flex flex-col md:flex-row md:h-60 shadow-xs hover:shadow-md transition-all overflow-hidden group"
                >
                  {/* Image Container */}
                  <div className="w-full md:w-72 lg:w-80 h-52 md:h-full shrink-0 relative overflow-hidden">
                    <img 
                      src={imageUrl} 
                      alt={title} 
                      onError={(e) => {
                        e.target.onerror = null;
                        e.target.src = dummyPic;
                      }}
                      className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
                    />
                    <span className={`absolute top-3 left-3 rounded-md px-2.5 py-1 text-[10px] font-extrabold uppercase tracking-wide shadow-sm ${isSale ? 'bg-purple-600 text-white' : 'bg-blue-600 text-white'}`}>
                      {isSale ? 'For Sale' : 'For Rent'}
                    </span>
                    <button
                      onClick={(e) => handleRemoveFavorite(e, listingId)}
                      disabled={isToggling}
                      title="Remove from favorites"
                      className="absolute top-3 right-3 bg-white/90 backdrop-blur-xs p-2 rounded-full shadow-md text-red-500 hover:bg-red-500 hover:text-white transition-all z-10"
                    >
                      <Trash2 size={16} />
                    </button>
                  </div>

                  {/* Content Container */}
                  <div className="flex-1 flex flex-col justify-between p-5 md:p-6 min-w-0">
                    <div>
                      <div className="flex items-start justify-between gap-4 mb-1">
                        <Link 
                          to={isSale ? `/buy/${listingId}` : ROUTES.PropertyDetail.replace(':id', listingId)}
                          className="font-extrabold text-gray-900 text-lg hover:text-primary transition-colors line-clamp-1"
                        >
                          {title}
                        </Link>
                      </div>

                      <div className="flex items-center gap-1.5 text-xs text-gray-500 font-medium mb-2 truncate">
                        <MapPin size={14} className="text-gray-400 shrink-0" />
                        <span className="truncate">{location}</span>
                      </div>

                      <div className="flex items-baseline gap-1 mb-2">
                        <span className="font-extrabold text-gray-900 text-xl">{isSale ? listingData.currency : 'XAF'} {Number(price).toLocaleString()}</span>
                        {!isSale && <span className="text-gray-500 font-semibold text-xs">/Month</span>}
                      </div>

                      <div className="flex items-center gap-1.5 text-xs font-semibold mb-3">
                        <Star size={14} className="text-warning fill-warning" />
                        <span className="text-gray-900 font-bold">{rating}</span>
                        <span className="text-gray-400">({reviews} reviews)</span>
                      </div>
                    </div>

                    {/* Specs & Action Row */}
                    <div className="pt-3 border-t border-gray-100 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3">
                      <div className="flex flex-wrap items-center gap-3.5 text-xs font-semibold text-gray-600">
                        <div className="flex items-center gap-1.5">
                          <BedDouble size={15} className="text-gray-400 shrink-0" />
                          <span>{beds}</span>
                        </div>
                        <div className="flex items-center gap-1.5">
                          <Bath size={15} className="text-gray-400 shrink-0" />
                          <span>{baths}</span>
                        </div>
                        <div className="flex items-center gap-1.5">
                          <DoorClosed size={15} className="text-gray-400 shrink-0" />
                          <span>{furnished}</span>
                        </div>
                        <div className="flex items-center gap-1.5">
                          <Maximize size={15} className="text-gray-400 shrink-0" />
                          <span>{sqft}</span>
                        </div>
                      </div>

                      <Link
                        to={isSale ? `/buy/${listingId}` : ROUTES.PropertyDetail.replace(':id', listingId)}
                        className="w-full sm:w-auto bg-primary text-white font-bold text-xs px-6 py-2.5 rounded-xl shadow-sm hover:bg-blue-700 transition-colors text-center shrink-0"
                      >
                        View Details
                      </Link>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {/* Pagination */}
        {pagination.totalPages > 1 && (
          <div className="flex items-center justify-center gap-2 mb-12">
            <button 
              disabled={currentPage <= 1}
              onClick={() => setCurrentPage(prev => Math.max(prev - 1, 1))}
              className="w-9 h-9 flex items-center justify-center rounded-full text-gray-600 bg-white border border-gray-200 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors shadow-xs"
            >
              <ChevronLeft size={16} />
            </button>

            {Array.from({ length: pagination.totalPages }, (_, i) => i + 1).map((p) => (
              <button
                key={p}
                onClick={() => setCurrentPage(p)}
                className={`w-9 h-9 flex items-center justify-center rounded-xl font-bold text-sm transition-all ${
                  currentPage === p
                    ? 'bg-primary text-white shadow-sm'
                    : 'bg-white text-gray-700 border border-gray-200 hover:bg-gray-50'
                }`}
              >
                {p}
              </button>
            ))}

            <button 
              disabled={currentPage >= pagination.totalPages}
              onClick={() => setCurrentPage(prev => Math.min(prev + 1, pagination.totalPages))}
              className="w-9 h-9 flex items-center justify-center rounded-full text-gray-600 bg-white border border-gray-200 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors shadow-xs"
            >
              <ChevronRight size={16} />
            </button>
          </div>
        )}
      </div>
    </div>
  );
};

export default MyFavorites;
