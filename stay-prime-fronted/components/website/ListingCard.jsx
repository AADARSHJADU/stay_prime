import React from 'react';
import PropertyCard from './PropertyCard';

export default function ListingCard({ item, layout }) {
  return <PropertyCard layout={layout} property={{
    id: item.id,
    listingId: item.listingId,
    purpose: item.purpose || 'rent',
    title: item.title || 'Property for sale',
    location: [item.city, item.state, item.country].filter(Boolean).join(', ') || 'Location not specified',
    price: item.purpose === 'sale' ? item.salePrice : item.rentPrice,
    rentPriceUnit: item.rentPriceUnit,
    furnishingStatus: item.furnishingStatus,
    rating: item.averageRating || item.rating || 0,
    reviews: item.reviewsCount || 0,
    currency: item.currency || 'XAF',
    saleStatus: item.saleStatus || 'for_sale',
    image: item.images,
    beds: item.purpose === 'sale' ? (item.bedrooms != null ? `${item.bedrooms} Beds` : 'Beds N/A') : (item.roomDetails || 'Beds N/A'),
    baths: item.bathrooms != null ? `${item.bathrooms} Bath` : 'Baths N/A',
    isFeatured: item.isFeatured || false,
    isTrending: item.isTrending || false,
    isBoosted: item.isBoosted || false,
    isActivelyBoosted: item.isActivelyBoosted !== undefined ? Boolean(item.isActivelyBoosted) : Boolean(item.boostExpiresAt && new Date(item.boostExpiresAt) > new Date()),
    boostExpiresAt: item.boostExpiresAt || null,
    sqft: item.propertyArea,
    propertyUnit: item.propertyUnit,
  }} />;
}

