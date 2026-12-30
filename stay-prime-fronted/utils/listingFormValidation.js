export function validateListingForm(data, purpose, imageCount, files = []) {
  const errors = {};
  const lat = data.latitude1, lng = data.longitude1;
  const hasLat = lat !== '' && lat != null, hasLng = lng !== '' && lng != null;
  if (hasLat !== hasLng) errors[hasLat ? 'longitude1' : 'latitude1'] = 'Enter both latitude and longitude.';
  if (hasLat && (!Number.isFinite(Number(lat)) || Math.abs(Number(lat)) > 90)) errors.latitude1 = 'Latitude must be between -90 and 90.';
  if (hasLng && (!Number.isFinite(Number(lng)) || Math.abs(Number(lng)) > 180)) errors.longitude1 = 'Longitude must be between -180 and 180.';
  const required = {
    title: 'Property title', propertyTypeId: 'Property type', listingTypeId: 'Listing type',
    address1: 'Address line 1', city: 'City', state: 'State / region', pincode: 'Pincode / ZIP', country: 'Country',
    propertyArea: 'Property area',
    ...(purpose === 'sale' ? { about: 'Description', salePrice: 'Asking price', currency: 'Currency code', propertyUnit: 'Area unit' } : { rentPrice: 'Rent price', roomDetails: 'Room configuration', bathrooms: 'Bathrooms', availableFrom: 'Available from date' }),
  };
  for (const [key, label] of Object.entries(required)) {
    if (data[key] == null || String(data[key]).trim() === '') errors[key] = `${label} is required.`;
  }
  for (const [key, label] of Object.entries({ propertyArea: 'Property area', [purpose === 'sale' ? 'salePrice' : 'rentPrice']: purpose === 'sale' ? 'Asking price' : 'Rent price' })) {
    if (!errors[key] && !/^\d+(?:\.\d+)?$/.test(String(data[key]))) errors[key] = `${label} must be a valid number.`;
    else if (!errors[key] && (!Number.isFinite(Number(data[key])) || Number(data[key]) <= 0)) errors[key] = `${label} must be greater than zero.`;
  }
  for (const [key, label] of Object.entries({ bedrooms: 'Bedrooms', bathrooms: 'Bathrooms' })) {
    if (data[key] !== '' && data[key] != null && (!/^\d+$/.test(String(data[key])) || !Number.isSafeInteger(Number(data[key])))) errors[key] = `${label} must be a whole number of zero or more.`;
  }
  if (data.securityDeposit !== '' && data.securityDeposit != null && (!/^\d+(?:\.\d+)?$/.test(String(data.securityDeposit)) || !Number.isFinite(Number(data.securityDeposit)))) errors.securityDeposit = 'Security deposit must be zero or more.';
  if (data.title && data.title.length > 255) errors.title = 'Property title must be 255 characters or fewer.';
  if (data.videoUrl) { try { const url = new URL(data.videoUrl); if (!['http:', 'https:'].includes(url.protocol)) throw new Error(); } catch { errors.videoUrl = 'Enter a valid URL beginning with http:// or https://.'; } }
  if (purpose === 'sale' && !imageCount) errors.images = 'Add at least one property photo.';
  if (imageCount > 20) errors.images = 'Select up to 20 property photos.';
  if (files.some(file => !['image/jpeg', 'image/png', 'image/webp'].includes(file.type))) errors.images = 'Choose JPG, PNG or WebP property photos.';
  if (purpose === 'sale' && data.currency && !/^[A-Z]{3}$/.test(data.currency)) errors.currency = 'Use a three-letter uppercase currency code, such as XAF.';
  if (data.landUseType?.length > 100) errors.landUseType = 'Land use must be 100 characters or fewer.';
  if (data.roadAccess?.length > 255) errors.roadAccess = 'Road access must be 255 characters or fewer.';
  return errors;
}
