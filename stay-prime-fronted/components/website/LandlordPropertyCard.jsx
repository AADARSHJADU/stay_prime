import React from 'react';
import { Link } from 'react-router-dom';
import { 
  MapPin, Eye, Heart, Archive, RefreshCw, CheckCircle, Clock, XCircle, CheckCircle2, BookmarkCheck, Pencil, Zap
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import dummyPic from '../../assets/images/dummy-pic.png';
import Select from 'react-select';
import { selectStyles } from './HeroSection';

const saleStatusOptions = [{ value: 'for_sale', label: 'For Sale' }, { value: 'under_offer', label: 'Under Offer' }, { value: 'sold', label: 'Sold' }];

const LandlordPropertyCard = ({ 
  property, 
  onToggleArchive, 
  isArchiving, 
  onToggleBooked,
  isBooking,
  onSaleStatusChange,
  activeFilter = 'all', 
  layout = 'list' 
}) => {
  const isList = layout === 'list';
  const isSale = property.purpose === 'sale';
  const targetId = property.listingId || property.id;
  const status = (property.status || 'AVAILABLE').toUpperCase();
  const isArchived = property.isArchived;
  const isBooked = property.isBooked;
  const isBoostedActive = Boolean(
    property.isActivelyBoosted !== undefined
      ? property.isActivelyBoosted
      : (property.boostExpiresAt && new Date(property.boostExpiresAt) > new Date())
  );
  const boostDaysLeft = isBoostedActive && property.boostExpiresAt
    ? Math.max(1, Math.ceil((new Date(property.boostExpiresAt) - new Date()) / (1000 * 60 * 60 * 24)))
    : 0;
  const canBoost = !isArchived && (status === 'APPROVED' || status === 'AVAILABLE') && (isSale ? property.saleStatus !== 'sold' : !isBooked) && !isBoostedActive;

  const getStatusBadge = () => {
    if (isBooked) {
      return (
        <span className="bg-purple-100 text-purple-800 border border-purple-300 text-[11px] font-extrabold px-2.5 py-0.5 rounded-full flex items-center gap-1">
          <BookmarkCheck size={11} className="text-purple-600" /> Booked
        </span>
      );
    }
    if (isArchived) {
      return (
        <span className="bg-gray-100 text-gray-700 border border-gray-300 text-[11px] font-bold px-2.5 py-0.5 rounded-full flex items-center gap-1">
          <Archive size={11} className="text-gray-500" /> Archived
        </span>
      );
    }
    if (status === 'APPROVED' || status === 'AVAILABLE') {
      return (
        <span className="bg-emerald-50 text-emerald-700 border border-emerald-200 text-[11px] font-bold px-2.5 py-0.5 rounded-full flex items-center gap-1">
          <CheckCircle size={11} className="text-emerald-600" /> Active
        </span>
      );
    }
    if (status === 'PENDING') {
      return (
        <span className="bg-amber-50 text-amber-700 border border-amber-200 text-[11px] font-bold px-2.5 py-0.5 rounded-full flex items-center gap-1">
          <Clock size={11} className="text-amber-600" /> Pending Approval
        </span>
      );
    }
    return (
      <span className="bg-red-50 text-red-700 border border-red-200 text-[11px] font-bold px-2.5 py-0.5 rounded-full flex items-center gap-1">
        <XCircle size={11} className="text-red-600" /> {status}
      </span>
    );
  };

  return (
    <div className={`bg-white rounded-2xl border border-gray-200 shadow-2xs hover:shadow-md transition-all duration-200 overflow-hidden ${
      isList ? 'flex flex-col md:flex-row items-stretch justify-between p-3.5 md:p-4 gap-4 md:min-h-[224px]' : 'flex flex-col justify-between h-full'
    }`}>
      <div className={`flex ${isList ? 'flex-col sm:flex-row gap-4 flex-1 items-start sm:items-center min-w-0' : 'flex-col'}`}>
        {/* Thumbnail */}
        <div className={`relative overflow-hidden bg-gray-100 shrink-0 ${
          isList ? 'w-full sm:w-48 md:w-52 h-36 rounded-xl' : 'h-48 w-full'
        }`}>
          <img
            src={property.image || dummyPic}
            alt={property.title}
            onError={(e) => {
              e.target.onerror = null;
              e.target.src = dummyPic;
            }}
            className="w-full h-full object-cover transition-transform duration-300 hover:scale-105"
          />
        </div>

        {/* Info Body */}
        <div className={`space-y-2.5 min-w-0 ${isList ? 'flex-1 py-0.5 pr-2' : 'p-5'}`}>
          {/* Status and property tags */}
          {(
            <div className="flex flex-wrap items-center gap-2">
              {getStatusBadge()}
              {isBoostedActive && (
                <span className="bg-amber-50 text-amber-700 border border-amber-300 text-[11px] font-extrabold px-2.5 py-0.5 rounded-full flex items-center gap-1">
                  <Zap size={11} className="text-amber-500 fill-amber-500" />
                  Boosted{boostDaysLeft > 0 ? ` • ${boostDaysLeft}d left` : ''}
                </span>
              )}
              <span className="bg-blue-50 text-blue-700 border border-blue-200 text-[11px] font-bold px-2.5 py-0.5 rounded-full">{isSale ? 'For Sale' : 'For Rent'}</span>
              {property.stayType && (
                <span className="bg-blue-50 text-blue-700 border border-blue-200 text-[11px] font-bold px-2.5 py-0.5 rounded-full capitalize">
                  {property.stayType.replace('_', ' ')}
                </span>
              )}
            </div>
          )}

          <div className={`flex gap-2 ${isList ? 'flex-wrap justify-between items-baseline' : 'flex-col items-start'}`}>
            <h3 className="font-extrabold text-gray-900 text-base leading-snug break-words min-w-0 w-full">
              {property.title}
            </h3>
            <span className="text-primary font-extrabold text-base sm:text-lg whitespace-nowrap shrink-0">
              {isSale ? property.currency || 'XAF' : 'XAF'} {Number(property.price).toLocaleString()}
              {!isSale && <span className="text-gray-400 text-xs font-semibold inline-block ml-0.5">/{({ per_day: 'day', per_week: 'week', per_month: 'month', per_year: 'year' })[property.rentPriceUnit] || 'month'}</span>}
            </span>
          </div>

          <div className="flex items-center gap-1.5 text-xs text-gray-500 font-semibold truncate">
            <MapPin size={14} className="text-gray-400 shrink-0" />
            <span className="truncate">{property.location}</span>
          </div>

          {isSale && property.rejectionReason && <p className="text-xs font-semibold text-red-600">Reason: {property.rejectionReason}</p>}
          {isSale && <div className="space-y-1"><div className="flex flex-wrap items-center gap-2 text-xs font-bold text-gray-600"><span>Sale status</span><Select aria-label={`Sale status for ${property.title}`} className="w-36" classNamePrefix="hero-filter-select" value={saleStatusOptions.find((option) => option.value === property.saleStatus) || saleStatusOptions[0]} isDisabled={status !== 'APPROVED'} onChange={(option) => onSaleStatusChange?.(targetId, option.value)} options={saleStatusOptions} styles={selectStyles} menuPortalTarget={document.body} isSearchable={false} /></div>{status !== 'APPROVED' && <p className="text-[11px] font-medium text-gray-500">Sale status can be changed after approval.</p>}</div>}

          {/* Performance Stats */}
          <div className="flex items-center gap-2.5 pt-2 border-t border-gray-100 text-xs font-bold text-gray-600">
            <div className="flex items-center gap-1.5 bg-gray-50 px-2.5 py-1 rounded-lg border border-gray-100">
              <Eye size={13} className="text-blue-500" />
              <span>{property.viewsCount || 0} Views</span>
            </div>
            <div className="flex items-center gap-1.5 bg-gray-50 px-2.5 py-1 rounded-lg border border-gray-100">
              <Heart size={13} className="text-red-500 fill-red-500" />
              <span>{property.favCount || 0} Favorites</span>
            </div>
          </div>
        </div>
      </div>

      {/* Action Footer */}
      <div className={`${isList ? 'flex flex-wrap md:flex-col justify-center gap-2 shrink-0 pt-2.5 md:pt-0 border-t md:border-t-0 md:border-l border-gray-100 md:pl-4 min-w-[120px] md:min-w-[140px]' : 'p-3 bg-gray-50/60 border-t border-gray-100 flex flex-wrap gap-2'}`}>
        <Link
          to={`${ROUTES.LandlordPropertyDetail.replace(':id', targetId)}?tab=${activeFilter}${isSale ? '&purpose=sale' : ''}`}
          title="View Details"
          className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] bg-white hover:bg-blue-50 text-primary font-semibold text-xs px-2.5 sm:px-3 rounded-xl border border-blue-200 text-center transition-colors shadow-2xs flex items-center justify-center gap-1.5 whitespace-nowrap cursor-pointer`}
        >
          <Eye size={14} className="shrink-0" />
          <span>View</span>
        </Link>

        <Link
          to={(isSale ? ROUTES.LandlordEditSale : ROUTES.LandlordEditProperty).replace(':id', encodeURIComponent(targetId))}
          title="Edit Listing"
          className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] bg-primary hover:bg-blue-700 text-white font-semibold text-xs px-2.5 sm:px-3 rounded-xl text-center transition-colors flex items-center justify-center gap-1.5 whitespace-nowrap`}
        >
          <Pencil size={14} className="shrink-0" />
          <span>Edit</span>
        </Link>

        {canBoost && (
          <Link
            to={`${ROUTES.Pricing}?tab=landlords&listingId=${encodeURIComponent(targetId)}`}
            title="Boost this property to appear first on website"
            className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] bg-amber-500 hover:bg-amber-600 text-white font-semibold text-xs px-2.5 sm:px-3 rounded-xl text-center transition-colors shadow-2xs flex items-center justify-center gap-1.5 whitespace-nowrap`}
          >
            <Zap size={14} className="shrink-0 fill-white" />
            <span>Boost</span>
          </Link>
        )}
        
        {/* Toggle Booked Status Button (Approved / Active listings only) */}
        {!isSale && (status === 'APPROVED' || status === 'AVAILABLE') && (
          <button
            onClick={() => onToggleBooked && onToggleBooked(targetId, !isBooked)}
            disabled={isBooking}
            title={isBooked ? 'Mark as Available' : 'Mark as Booked'}
            className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] font-semibold text-xs px-2.5 sm:px-3 rounded-xl text-center transition-colors flex items-center justify-center gap-1.5 cursor-pointer whitespace-nowrap ${
              isBooked
                ? 'bg-blue-50 hover:bg-blue-100 text-primary border border-blue-200'
                : 'bg-primary hover:bg-blue-700 text-white shadow-2xs'
            }`}
          >
            <BookmarkCheck size={14} className="shrink-0" />
            <span>{isBooked ? 'Booked' : 'Mark Booked'}</span>
          </button>
        )}

        {isSale && <>
          <Link to={ROUTES.MyConversations} className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] bg-white hover:bg-gray-100 text-gray-700 font-semibold text-xs px-3 rounded-xl border border-gray-200 flex items-center justify-center text-center transition-colors`}>Messages</Link>
        </>}

        {/* Toggle Archive Status Button */}
        <button
          onClick={() => onToggleArchive && onToggleArchive(targetId, !isArchived)}
          disabled={isArchiving}
          title={isArchived ? 'Unarchive Listing' : 'Archive Listing'}
          className={`flex-1 ${isList ? 'md:flex-none' : ''} h-10 min-w-[100px] font-semibold text-xs px-2.5 sm:px-3 rounded-xl text-center transition-colors flex items-center justify-center gap-1.5 cursor-pointer whitespace-nowrap ${
            isArchived 
              ? 'bg-emerald-50 hover:bg-emerald-100 text-emerald-700' 
              : 'bg-white hover:bg-gray-100 text-gray-700 border border-gray-200'
          }`}
        >
          <Archive size={14} className="shrink-0" />
          <span>{isArchived ? 'Unarchive' : 'Archive'}</span>
        </button>
      </div>
    </div>
  );
};

export default LandlordPropertyCard;
