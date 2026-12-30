import React from 'react';
import { Link } from 'react-router-dom';
import { MapPin, Star, BedDouble, Bath, DoorClosed, Maximize, Heart } from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import dummyPic from '../../assets/images/dummy-pic.png';
import { useFavorites } from '../../hooks/useFavorites';
import useAuth from '../../hooks/useAuth';

import getImageUrl from '../../utils/imageUtils';
import { formatFurnishing } from '../../utils/propertyUtils';

const PropertyCard = ({ property, layout = 'grid', badgeLabel = 'Featured' }) => {
  const isList = layout === 'list';
  const isSale = property.purpose === 'sale';
  const targetId = property.listingId || property.id || 1;

  const { isAuthenticated } = useAuth();
  const { isFavorited, toggleFavorite, isToggling } = useFavorites();
  const isFav = isAuthenticated ? (isFavorited(targetId) || property.isFavorited || property.isFavorite || false) : false;

  const handleFavoriteClick = async (e) => {
    e.preventDefault();
    e.stopPropagation();
    try {
      await toggleFavorite(targetId);
    } catch (err) {
      console.error('Error toggling favorite:', err);
    }
  };

  const resolvedImg = getImageUrl(property.image || property.images);

  return (
    <Link
      to={(isSale ? ROUTES.SalePropertyDetail : ROUTES.PropertyDetail).replace(':id', targetId)}
      className={`bg-white rounded-[10px] shadow-sm border border-gray-200 flex overflow-hidden w-full transition-all duration-300 hover:shadow-[0_8px_25px_rgba(0,0,0,0.1)] hover:-translate-y-1 ${isList ? 'flex-col sm:flex-row h-auto p-3 sm:p-4 gap-3 sm:gap-6' : 'flex-col h-full'} block`}
    >

      {/* Image Container */}
      <div className={`relative ${isList ? 'w-full sm:w-1/3 sm:min-w-[160px] h-[180px] sm:h-[160px] rounded-lg overflow-hidden shrink-0' : 'h-[200px] sm:h-[180px] md:h-[160px] w-full'}`}>
        <img
          src={resolvedImg}
          alt={property.title || 'Property'}
          onError={(e) => {
            e.target.onerror = null;
            e.target.src = dummyPic;
          }}
          className="w-full h-full object-contain bg-slate-100"
        />

        {/* Top Badges (Top Left) */}
        <div className="absolute top-2 left-2 flex flex-col gap-1 items-start z-10">
          {(property.isFeatured !== undefined ? property.isFeatured : (property.isTopListing && badgeLabel === 'Featured')) && (
            <div className="bg-[#2563EB] text-white text-[10px] font-extrabold px-2 py-0.5 shadow-xs rounded uppercase tracking-wider">
              Featured
            </div>
          )}
          {(property.isTrending !== undefined ? property.isTrending : (property.isTopListing && badgeLabel === 'Trending')) && (
            <div className="bg-gradient-to-r from-amber-500 to-orange-500 text-white text-[10px] font-extrabold px-2 py-0.5 shadow-xs rounded uppercase tracking-wider">
              Trending
            </div>
          )}
        </div>

        {/* Furnished Status Badge (Bottom Left) */}
        <div className="absolute bottom-2 left-2 bg-black/60 backdrop-blur-xs text-white text-[10px] font-bold px-2 py-0.5 rounded capitalize">
          {isSale ? (property.saleStatus || 'for_sale').replaceAll('_', ' ') : formatFurnishing(property.furnishingStatus ?? property.furnished)}
        </div>


        {/* Favorite Button */}
        <button
          onClick={handleFavoriteClick}
          disabled={isToggling}
          title={isFav ? "Remove from favorites" : "Add to favorites"}
          className="absolute top-2 right-2 bg-white/90 backdrop-blur-xs p-1.5 rounded-full shadow-sm hover:scale-110 transition-transform z-10 cursor-pointer"
        >
          <Heart 
            size={14} 
            className={`transition-colors ${isFav ? 'text-red-500' : 'text-gray-400 hover:text-red-500'}`}
            fill={isFav ? '#ef4444' : 'none'}
            strokeWidth={2} 
          />
        </button>
      </div>

      {/* Content */}
      <div className={`${isList ? 'flex min-w-0 flex-col justify-center flex-1 py-1 sm:py-2' : 'p-4 flex flex-col gap-1.5'}`}>
        {/* Title */}
        <h3 className={`font-['Inter',sans-serif] font-semibold text-gray-900 leading-snug break-words ${isList ? 'text-lg mb-1' : 'text-sm sm:text-base'}`}>{property.title}</h3>

        {/* Location */}
        <div className="flex items-center text-gray-600 gap-1">
          <MapPin size={12} className="text-gray-400 flex-shrink-0" />
          <span className="font-medium text-[11px] sm:text-xs text-gray-500 truncate">{property.location}</span>
        </div>

        {/* Price & Rating Row */}
        <div className="flex items-center justify-between gap-1 mt-1 min-w-0">
          {/* Price */}
          <div className="flex flex-wrap items-baseline gap-1 min-w-0">
            <span className="font-black text-gray-900 text-sm sm:text-base break-words">
              <span className="text-xs font-bold text-gray-600 mr-0.5">{isSale ? property.currency || 'XAF' : 'XAF'}</span>
              {Number(property.price || 0).toLocaleString()}
            </span>
            {!isSale && <span className="text-gray-500 font-medium text-[10px] sm:text-xs whitespace-nowrap">/{({ per_day: 'day', per_week: 'week', per_month: 'mo', per_year: 'yr' })[property.rentPriceUnit] || 'mo'}</span>}
          </div>

          {/* Rating */}
          {!isSale && <div className="flex items-center gap-0.5 shrink-0">
            <Star size={11} className="text-[#F59E0B]" fill="currentColor" strokeWidth={0} />
            <span className="font-bold text-gray-800 text-[11px]">
              {property.rating} <span className="text-gray-400 font-normal">({property.reviews})</span>
            </span>
          </div>}
        </div>

        {/* Beds & Baths & Sqft (Divider line + Row) */}
        <div className="mt-2 pt-2 border-t border-gray-100 flex items-center justify-between text-gray-500 text-[10px] sm:text-xs font-semibold w-full overflow-hidden">
          <div className="flex items-center gap-1 shrink-0 whitespace-nowrap">
            <BedDouble size={12} strokeWidth={2.5} className="text-gray-400 flex-shrink-0" />
            <span>{property.beds}</span>
          </div>
          <span className="text-gray-300 shrink-0 select-none">•</span>
          <div className="flex items-center gap-1 shrink-0 whitespace-nowrap">
            <Bath size={12} strokeWidth={2.5} className="text-gray-400 flex-shrink-0" />
            <span>{property.baths}</span>
          </div>
          <span className="text-gray-300 shrink-0 select-none">•</span>
          <div className="flex items-center gap-1 shrink-0 whitespace-nowrap">
            <Maximize size={12} strokeWidth={2.5} className="text-gray-400 flex-shrink-0" />
            <span>{Math.round(parseFloat(property.sqft || 0))} {property.propertyUnit || 'sqft'}</span>
          </div>
        </div>
      </div>
    </Link>
  );
};

export default PropertyCard;
