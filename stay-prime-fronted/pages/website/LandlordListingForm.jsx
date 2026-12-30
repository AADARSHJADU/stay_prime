import React, { useState, useEffect } from 'react';
import { useNavigate, useParams, Link } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import Select from 'react-select';
import {
  Building, MapPin, DollarSign, UploadCloud, Trash2, Check, AlertCircle, Info, ChevronRight, Loader2
} from 'lucide-react';
import { toast } from 'react-hot-toast';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import propertyTypeService from '../../api/services/propertyTypeService';
import listingTypeService from '../../api/services/listingTypeService';
import amenitiesService from '../../api/services/amenitiesService';
import useAuth from '../../hooks/useAuth';
import dummyPic from '../../assets/images/dummy-pic.png';
import config from '../../config/env';
import { selectStyles } from '../../components/website/HeroSection';
import { validateListingForm } from '../../utils/listingFormValidation';
import LocationPicker from '../../components/website/LocationPicker';

/* ── Custom React Select Styling ── */
const STAY_TYPE_OPTIONS = [
  { value: 'long_stay', label: 'Long Stay' },
  { value: 'short_stay', label: 'Short Stay' },
];

const FURNISHING_OPTIONS = [
  { value: 'furnished', label: 'Furnished' },
  { value: 'semi-furnished', label: 'Semi-Furnished' },
  { value: 'unfurnished', label: 'Unfurnished' },
];
const RENT_PERIOD_OPTIONS = [
  { value: 'per_month', label: 'Per month' },
  { value: 'per_week', label: 'Per week' },
  { value: 'per_day', label: 'Per day' },
  { value: 'per_year', label: 'Per year' },
];

const LandlordListingForm = () => {
  const { id } = useParams(); // present if editing
  const isEditMode = !!id;
  const navigate = useNavigate();
  const submitting = React.useRef(false);
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();
  const isLandlord = isAuthenticated && (user?.role === 'landlord' || user?.role === 'LANDLORD');

  // Form State
  const [formData, setFormData] = useState({
    title: '',
    about: '',
    propertyTypeId: '',
    listingTypeId: '',
    stayType: 'long_stay',
    furnishingStatus: 'unfurnished',
    rentPrice: '',
    rentPriceUnit: 'per_month',
    securityDeposit: '',
    propertyArea: '',
    propertyUnit: 'sqft',
    roomDetails: '1 BHK',
    bathrooms: 1,
    availableFrom: new Date().toISOString().split('T')[0],
    address1: '',
    address2: '',
    latitude1: '',
    longitude1: '',
    city: '',
    state: '',
    pincode: '',
    country: '',
    amenityIds: [],
  });

  // Images state
  const [existingImages, setExistingImages] = useState([]);
  const [newImageFiles, setNewImageFiles] = useState([]);
  const [imagePreviews, setImagePreviews] = useState([]);

  const [validationAttempted, setValidationAttempted] = useState(false);
  const [serverErrors, setServerErrors] = useState({});
  const validationErrors = validateListingForm(formData, 'rent', existingImages.length + newImageFiles.length, newImageFiles);
  const numericFields = ['rentPrice', 'securityDeposit', 'propertyArea', 'bathrooms'];
  const liveNumericErrors = Object.fromEntries(numericFields.filter((name) => String(formData[name] ?? '') !== '' && validationErrors[name]).map((name) => [name, validationErrors[name]]));
  const errors = { ...(validationAttempted ? validationErrors : liveNumericErrors), ...serverErrors };
  const fieldError = (name) => errors[name] ? <p id={`rent-error-${name}`} data-field-error="true" role="alert" className="mt-1.5 text-xs font-medium text-red-600">{errors[name]}</p> : null;

  // Fetch Master Attributes
  const { data: propertyTypes = [] } = useQuery({
    queryKey: ['publicPropertyTypes'],
    queryFn: async () => {
      const res = await propertyTypeService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  const { data: listingTypes = [] } = useQuery({
    queryKey: ['publicListingTypes'],
    queryFn: async () => {
      const res = await listingTypeService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  const { data: amenitiesList = [] } = useQuery({
    queryKey: ['publicAmenities'],
    queryFn: async () => {
      const res = await amenitiesService.getPublic(1, 100);
      return res?.data?.items || res?.data || [];
    }
  });

  // Fetch Existing Listing if Edit Mode
  const { data: existingListingData, isLoading: isFetchingListing, isError: isListingError } = useQuery({
    queryKey: ['landlordListingDetail', id],
    queryFn: async () => {
      const res = await listingService.getLandlordListingDetails(id);
      return res?.data || res;
    },
    enabled: isEditMode && isLandlord,
  });

  // Populate form fields reliably when existingListingData is fetched
  useEffect(() => {
    if (isEditMode && existingListingData) {
      const data = existingListingData;
      let parsedAmenityIds = [];
      if (Array.isArray(data.amenityIds)) {
        parsedAmenityIds = data.amenityIds.map(Number);
      } else if (typeof data.amenityIds === 'string') {
        try {
          parsedAmenityIds = JSON.parse(data.amenityIds).map(Number);
        } catch (e) {
          parsedAmenityIds = [];
        }
      } else if (data.amenities && Array.isArray(data.amenities)) {
        parsedAmenityIds = data.amenities.map((a) => Number(a.id));
      }

      setFormData({
        title: data.title || '',
        about: data.about || '',
        propertyTypeId: data.propertyTypeId ? String(data.propertyTypeId) : '',
        listingTypeId: data.listingTypeId ? String(data.listingTypeId) : '',
        stayType: data.stayType || 'long_stay',
        furnishingStatus: data.furnishingStatus || 'unfurnished',
        rentPrice: data.rentPrice || '',
        rentPriceUnit: data.rentPriceUnit || 'per_month',
        securityDeposit: data.securityDeposit || '',
        propertyArea: data.propertyArea || '',
        propertyUnit: data.propertyUnit || 'sqft',
        roomDetails: data.roomDetails || '1 BHK',
        bathrooms: data.bathrooms ?? 1,
        availableFrom: data.availableFrom ? new Date(data.availableFrom).toISOString().split('T')[0] : new Date().toISOString().split('T')[0],
        address1: data.address1 || '',
        address2: data.address2 || '',
        latitude1: data.latitude1 ?? '',
        longitude1: data.longitude1 ?? '',
        city: data.city || '',
        state: data.state || '',
        pincode: data.pincode || '',
        country: data.country || '',
        amenityIds: parsedAmenityIds,
      });

      if (data.images && data.images.length > 0) {
        setExistingImages(data.images);
      }
    }
  }, [isEditMode, existingListingData]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({ ...prev, [name]: value, ...(['address1', 'address2', 'city', 'state', 'pincode', 'country'].includes(name) && value !== prev[name] ? { latitude1: '', longitude1: '' } : {}) }));
    setServerErrors((current) => { const next = { ...current }; delete next[name]; return next; });
  };

  const handleAmenityToggle = (amenityId) => {
    const numId = Number(amenityId);
    setFormData((prev) => {
      const exists = prev.amenityIds.includes(numId);
      return {
        ...prev,
        amenityIds: exists
          ? prev.amenityIds.filter((aId) => aId !== numId)
          : [...prev.amenityIds, numId],
      };
    });
  };

  const handleImageFileChange = (e) => {
    const files = Array.from(e.target.files);
    if (!files.length) return;

    setNewImageFiles((prev) => [...prev, ...files]);
    const newPreviews = files.map((file) => URL.createObjectURL(file));
    setImagePreviews((prev) => [...prev, ...newPreviews]);
  };

  const removeNewImage = (index) => {
    setNewImageFiles((prev) => prev.filter((_, i) => i !== index));
    setImagePreviews((prev) => prev.filter((_, i) => i !== index));
  };

  // Submit Mutation
  const submitMutation = useMutation({
    mutationFn: async (payloadFormData) => {
      if (isEditMode) {
        return await listingService.updateListing(id, payloadFormData);
      } else {
        return await listingService.createListing(payloadFormData);
      }
    },
    onSettled: () => { submitting.current = false; },
    onSuccess: () => {
      toast.success(isEditMode ? 'Changes submitted for admin approval!' : 'Property submitted for approval!', { id: 'rent-submit' });
      queryClient.invalidateQueries({ queryKey: ['myLandlordListings'], refetchType: 'none' });
      queryClient.invalidateQueries({ queryKey: ['landlordOverview'], refetchType: 'none' });
      queryClient.invalidateQueries({ queryKey: ['landlordPropertyDetail', id] });
      queryClient.invalidateQueries({ queryKey: ['landlordListingDetail', id] });
      navigate(ROUTES.MyListings + '?purpose=rent', { replace: true });
    },
    onError: (err) => {
      const response = err?.response?.data;
      const fields = Array.isArray(response?.errors) ? response.errors : [];
      const fieldErrors = Object.fromEntries(fields.filter((item) => item.field).map((item) => [item.field, item.message]));
      const message = fields.length
        ? fields.map((item) => (item.field ? `${item.field}: ${item.message}` : item.message)).join(' | ')
        : response?.message || err?.message || 'Failed to save property listing.';
      setServerErrors(fieldErrors);
      setValidationAttempted(true);
      // Always tell the user why it failed, even when the field has no input on this form.
      toast.error(message, { id: 'rent-submit' });
      requestAnimationFrame(() => document.querySelector('[data-field-error="true"]')?.scrollIntoView({ behavior: 'smooth', block: 'center' }));
    }
  });

  const handleSubmit = (e) => {
    e.preventDefault();

    setValidationAttempted(true);
    const next = validateListingForm(formData, 'rent', existingImages.length + newImageFiles.length, newImageFiles);
    if (Object.keys(next).length) {
      const form = e.currentTarget;
      requestAnimationFrame(() => form.querySelector('[data-field-error="true"]')?.scrollIntoView({ behavior: 'smooth', block: 'center' }));
      return;
    }

    const payload = new FormData();
    payload.append('title', formData.title);
    payload.append('about', formData.about);
    payload.append('propertyTypeId', formData.propertyTypeId);
    payload.append('listingTypeId', formData.listingTypeId);
    payload.append('stayType', formData.stayType);
    payload.append('furnishingStatus', formData.furnishingStatus);
    payload.append('rentPrice', formData.rentPrice);
    payload.append('rentPriceUnit', formData.rentPriceUnit);
    if (formData.securityDeposit) payload.append('securityDeposit', formData.securityDeposit);
    payload.append('propertyArea', formData.propertyArea);
    payload.append('propertyUnit', formData.propertyUnit);
    payload.append('roomDetails', formData.roomDetails);
    payload.append('bathrooms', formData.bathrooms);
    payload.append('availableFrom', formData.availableFrom);
    payload.append('address1', formData.address1);
    payload.append('latitude1', formData.latitude1);
    payload.append('longitude1', formData.longitude1);
    if (formData.address2) payload.append('address2', formData.address2);
    payload.append('city', formData.city);
    payload.append('state', formData.state);
    payload.append('pincode', formData.pincode);
    payload.append('country', formData.country);
    payload.append('amenityIds', (formData.amenityIds || []).join(','));

    if (isEditMode) payload.append('retainedImageIds', JSON.stringify(existingImages.map((image) => image.id)));
    newImageFiles.forEach((file) => {
      payload.append('images', file);
    });

    if (submitting.current) return;
    submitting.current = true;
    toast.loading('Submitting rental listing...', { id: 'rent-submit' });
    submitMutation.mutate(payload);
  };

  if (!isAuthenticated || !isLandlord) {
    return (
      <div className="w-full min-h-[60vh] flex flex-col items-center justify-center py-20 px-4 bg-gray-50/50">
        <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100 text-center max-w-md">
          <Building className="w-16 h-16 text-primary mx-auto mb-4" />
          <h2 className="text-xl font-bold text-gray-900 mb-2">Landlord Access Only</h2>
          <p className="text-gray-500 text-sm mb-6">Please log in as a landlord to add or edit properties.</p>
        </div>
      </div>
    );
  }

  if (isEditMode && isFetchingListing) {
    return (
      <div className="w-full min-h-[60vh] flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
      </div>
    );
  }

  if (isEditMode && (isListingError || !existingListingData)) {
    return <div className="p-10">Could not load this listing. Please return to My Listings and try again.</div>;
  }

  if (isEditMode && existingListingData.purpose === 'sale') {
    return <div className="p-10">Please use the sale listing editor for this property.</div>;
  }

  const removeExistingImage = (index) => {
    setExistingImages((prev) => prev.filter((_, i) => i !== index));
  };

  const formatImgUrl = (img) => {
    if (!img) return dummyPic;
    const url = typeof img === 'string' ? img : (img.imageUrl || img.url);
    if (!url) return dummyPic;
    if (url.startsWith('http')) return url;
    const cleanPath = url.startsWith('/uploads') ? url.slice(8) : (url.startsWith('uploads') ? url.slice(7) : url);
    return `${config.uploadsUrl}${cleanPath.startsWith('/') ? '' : '/'}${cleanPath}`;
  };

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-24 [&_.font-sans]:font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-black]:font-semibold [&_.font-bold]:font-semibold [&_label.uppercase]:normal-case [&_label.uppercase]:tracking-normal [&_label.uppercase]:text-sm [&_label_span.uppercase]:normal-case [&_label_span.uppercase]:tracking-normal [&_label_span.uppercase]:text-sm [&_input]:font-['Inter',sans-serif] [&_select]:font-['Inter',sans-serif] [&_textarea]:font-['Inter',sans-serif]">
      {/* Header Bar */}
      <div className="bg-white border-b border-gray-200 py-6 px-6 lg:px-16 shadow-2xs">
        <div className="max-w-[1400px] mx-auto flex items-center justify-between">
          <div>
            <nav aria-label="Breadcrumb" className="flex flex-wrap items-center gap-1.5 text-sm text-gray-500 mb-3">
              <Link to={ROUTES.Entry} className="hover:text-primary transition-colors">Home</Link>
              <ChevronRight size={15} aria-hidden="true" />
              <Link to={ROUTES.MyListings} className="hover:text-primary transition-colors">My Listings</Link>
              <ChevronRight size={15} aria-hidden="true" />
              <span aria-current="page" className="font-medium text-gray-900">{isEditMode ? 'Edit Property' : 'Add Property'}</span>
            </nav>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-gray-900">
              {isEditMode ? 'Edit Property Listing' : 'Add New Property Listing'}
            </h1>
            <p className="text-xs text-gray-500 mt-1">
              {isEditMode ? 'Edited listings require admin approval before they appear publicly.' : 'Submit your property details for admin approval.'}
            </p>
            {!isEditMode && <div className="mt-4 flex gap-3 text-sm"><span className="rounded-full bg-blue-700 px-4 py-2 text-white">For Rent</span><Link className="rounded-full border px-4 py-2 text-blue-700" to={ROUTES.LandlordAddSale}>For Sale</Link></div>}
          </div>
        </div>
      </div>

      <div className="max-w-[1400px] mx-auto px-6 lg:px-16 pt-8">
        <form noValidate onSubmit={handleSubmit} className="space-y-8">
          {/* Basic Information */}
          <div className="bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6">
            <h3 className="text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center gap-2">
              <Building className="text-primary" size={20} /> Basic Information
            </h3>

            <div className="space-y-4">
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Property Title *</label>
                <input
                  type="text"
                  name="title"
                  value={formData.title}
                  onChange={handleChange}
                  placeholder="e.g. Modern Luxury 2BHK Apartment in Downtown"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.title)} aria-describedby={errors.title ? "rent-error-title" : undefined} />{fieldError("title")}
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Property Type *</label>
                  <Select
                    classNamePrefix="hero-filter-select"
                    options={propertyTypes.map((pt) => ({ value: String(pt.id), label: pt.name }))}
                    value={
                      formData.propertyTypeId
                        ? propertyTypes
                          .filter((pt) => String(pt.id) === String(formData.propertyTypeId))
                          .map((pt) => ({ value: String(pt.id), label: pt.name }))[0] || null
                        : null
                    }
                    onChange={(selected) => { setFormData((prev) => ({ ...prev, propertyTypeId: selected ? selected.value : '' })); setServerErrors((current) => { const next = { ...current }; delete next.propertyTypeId; return next; }); }} aria-invalid={Boolean(errors.propertyTypeId)} aria-describedby={errors.propertyTypeId ? 'rent-error-propertyTypeId' : undefined}
                    placeholder="Select Property Type"
                    styles={selectStyles}
                  />
                  {fieldError("propertyTypeId")}
                </div>

                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Listing Type *</label>
                  <Select
                    classNamePrefix="hero-filter-select"
                    options={listingTypes.map((lt) => ({ value: String(lt.id), label: lt.name }))}
                    value={
                      formData.listingTypeId
                        ? listingTypes
                          .filter((lt) => String(lt.id) === String(formData.listingTypeId))
                          .map((lt) => ({ value: String(lt.id), label: lt.name }))[0] || null
                        : null
                    }
                    onChange={(selected) => { setFormData((prev) => ({ ...prev, listingTypeId: selected ? selected.value : '' })); setServerErrors((current) => { const next = { ...current }; delete next.listingTypeId; return next; }); }} aria-invalid={Boolean(errors.listingTypeId)} aria-describedby={errors.listingTypeId ? 'rent-error-listingTypeId' : undefined}
                    placeholder="Select Listing Type"
                    styles={selectStyles}
                  />
                  {fieldError("listingTypeId")}
                </div>
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">About / Description</label>
                <textarea
                  name="about"
                  rows={4}
                  value={formData.about}
                  onChange={handleChange}
                  placeholder="Describe your property features, neighborhood, rules, etc."
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                />
              </div>
            </div>
          </div>

          {/* Pricing & Area Specifications */}
          <div className="bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6">
            <h3 className="text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center gap-2">
              <DollarSign className="text-primary" size={20} /> Pricing & Specifications
            </h3>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Monthly Rent *</label>
                <input
                  type="text" inputMode="decimal"
                  name="rentPrice"
                  value={formData.rentPrice}
                  onChange={handleChange}
                  placeholder="1500"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.rentPrice)} aria-describedby={errors.rentPrice ? "rent-error-rentPrice" : undefined} />{fieldError("rentPrice")}
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Security Deposit</label>
                <input
                  type="text" inputMode="decimal"
                  name="securityDeposit"
                  value={formData.securityDeposit}
                  onChange={handleChange}
                  placeholder="500"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                 aria-invalid={Boolean(errors.securityDeposit)} aria-describedby={errors.securityDeposit ? "rent-error-securityDeposit" : undefined} />{fieldError("securityDeposit")}
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Property Area (sqft) *</label>
                <input
                  type="text" inputMode="decimal"
                  name="propertyArea"
                  value={formData.propertyArea}
                  onChange={handleChange}
                  placeholder="850"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.propertyArea)} aria-describedby={errors.propertyArea ? "rent-error-propertyArea" : undefined} />{fieldError("propertyArea")}
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Stay Type *</label>
                <Select
                  classNamePrefix="hero-filter-select"
                  options={STAY_TYPE_OPTIONS}
                  value={STAY_TYPE_OPTIONS.find((opt) => opt.value === formData.stayType) || STAY_TYPE_OPTIONS[0]}
                  onChange={(selected) => setFormData((prev) => ({ ...prev, stayType: selected ? selected.value : 'long_stay' }))}
                  styles={selectStyles}
                />
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Furnishing Status *</label>
                <Select
                  classNamePrefix="hero-filter-select"
                  options={FURNISHING_OPTIONS}
                  value={FURNISHING_OPTIONS.find((opt) => opt.value === formData.furnishingStatus) || FURNISHING_OPTIONS[0]}
                  onChange={(selected) => setFormData((prev) => ({ ...prev, furnishingStatus: selected ? selected.value : 'unfurnished' }))}
                  styles={selectStyles}
                />
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Room Config *</label>
                <input
                  type="text"
                  name="roomDetails"
                  value={formData.roomDetails}
                  onChange={handleChange}
                  placeholder="2 BHK"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.roomDetails)} aria-describedby={errors.roomDetails ? "rent-error-roomDetails" : undefined} />{fieldError("roomDetails")}
              </div>

              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Available From *</label>
                <input
                  type="date"
                  name="availableFrom"
                  value={formData.availableFrom}
                  onChange={handleChange}
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.availableFrom)} aria-describedby={errors.availableFrom ? "rent-error-availableFrom" : undefined} />{fieldError("availableFrom")}
              </div>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <label><span className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Bathrooms *</span><input type="text" inputMode="numeric" name="bathrooms" value={formData.bathrooms} onChange={handleChange} required className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"  aria-invalid={Boolean(errors.bathrooms)} aria-describedby={errors.bathrooms ? "rent-error-bathrooms" : undefined} />{fieldError("bathrooms")}</label>
              <div><label htmlFor="rent-period" className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Rent Period *</label><Select inputId="rent-period" classNamePrefix="hero-filter-select" value={RENT_PERIOD_OPTIONS.find((option) => option.value === formData.rentPriceUnit)} onChange={(option) => setFormData((prev) => ({ ...prev, rentPriceUnit: option.value }))} options={RENT_PERIOD_OPTIONS} styles={selectStyles} isSearchable={false} /></div>
            </div>
          </div>

          {/* Address & Location */}
          <div className="bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6">
            <h3 className="text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center gap-2">
              <MapPin className="text-primary" size={20} /> Property Address & Location
            </h3>

            <div className="space-y-4">
              <div>
                <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Address Line 1 *</label>
                <input
                  type="text"
                  name="address1"
                  value={formData.address1}
                  onChange={handleChange}
                  placeholder="House / Flat No., Building Name, Street"
                  className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                  required
                 aria-invalid={Boolean(errors.address1)} aria-describedby={errors.address1 ? "rent-error-address1" : undefined} />{fieldError("address1")}
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-4">
                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">City *</label>
                  <input
                    type="text"
                    name="city"
                    value={formData.city}
                    onChange={handleChange}
                    placeholder="New York"
                    className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                    required
                   aria-invalid={Boolean(errors.city)} aria-describedby={errors.city ? "rent-error-city" : undefined} />{fieldError("city")}
                </div>

                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">State *</label>
                  <input
                    type="text"
                    name="state"
                    value={formData.state}
                    onChange={handleChange}
                    placeholder="NY"
                    className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                    required
                   aria-invalid={Boolean(errors.state)} aria-describedby={errors.state ? "rent-error-state" : undefined} />{fieldError("state")}
                </div>

                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Pincode / Zip *</label>
                  <input
                    type="text"
                    name="pincode"
                    value={formData.pincode}
                    onChange={handleChange}
                    placeholder="10001"
                    className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                    required
                   aria-invalid={Boolean(errors.pincode)} aria-describedby={errors.pincode ? "rent-error-pincode" : undefined} />{fieldError("pincode")}
                </div>

                <div>
                  <label className="block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2">Country *</label>
                  <input
                    type="text"
                    name="country"
                    value={formData.country}
                    onChange={handleChange}
                    placeholder="United States"
                    className="w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white"
                    required
                   aria-invalid={Boolean(errors.country)} aria-describedby={errors.country ? "rent-error-country" : undefined} />{fieldError("country")}
                </div>
              </div>
            </div>
            <LocationPicker latitude={formData.latitude1} longitude={formData.longitude1} errors={errors} onChange={(coordinates) => setFormData((previous) => ({ ...previous, ...coordinates }))} onAddress={(address, coordinates) => { setFormData((previous) => previous.latitude1 === coordinates.latitude1 && previous.longitude1 === coordinates.longitude1 ? { ...previous, ...Object.fromEntries(Object.entries(address).filter(([, value]) => value)) } : previous); setServerErrors({}); }} />
          </div>

          {/* Amenities Checklist */}
          <div className="bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6">
            <h3 className="text-lg font-extrabold text-gray-900 border-b pb-3">Select Available Amenities</h3>
            <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3">
              {amenitiesList.map((amenity) => {
                const isSelected = formData.amenityIds.includes(Number(amenity.id));
                return (
                  <label
                    key={amenity.id}
                    className={`p-3 rounded-xl border text-sm font-medium transition-colors flex items-center gap-3 cursor-pointer ${isSelected
                      ? 'border-primary bg-blue-50 text-primary'
                      : 'border-gray-200 bg-white text-gray-700 hover:border-blue-300'
                      }`}
                  >
                    <input className="peer sr-only" type="checkbox" checked={isSelected} onChange={() => handleAmenityToggle(amenity.id)} />
                    <span aria-hidden="true" className={`flex h-5 w-5 shrink-0 items-center justify-center rounded border peer-focus-visible:ring-2 peer-focus-visible:ring-blue-400 peer-focus-visible:ring-offset-2 ${isSelected ? 'border-primary bg-primary text-white' : 'border-gray-300 bg-white'}`}>
                      {isSelected && <Check size={14} strokeWidth={2.5} />}
                    </span>
                    <span>{amenity.name}</span>
                  </label>
                );
              })}
            </div>
          </div>

          {/* Property Photos Upload */}
          <div className="bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6">
            <h3 className="text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center justify-between">
              <span className="flex items-center gap-2">
                <UploadCloud className="text-primary" size={20} /> Property Photos
              </span>
              <span className="text-xs font-semibold text-gray-400">
                {existingImages.length + newImageFiles.length} photos selected
              </span>
            </h3>

            {/* Existing Images (Edit mode with delete option) */}
            {isEditMode && existingImages.length > 0 && (
              <div className="space-y-3">
                <span className="text-xs font-extrabold text-gray-500 uppercase tracking-wider block">
                  Current Uploaded Photos ({existingImages.length})
                </span>
                <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-3">
                  {existingImages.map((img, idx) => (
                    <div key={idx} className="relative group h-28 rounded-xl overflow-hidden border border-gray-200 bg-gray-100 shadow-2xs">
                      <img
                        src={formatImgUrl(img)}
                        alt="existing"
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.src = dummyPic;
                        }}
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-200"
                      />
                      <button
                        type="button"
                        onClick={() => removeExistingImage(idx)}
                        title="Remove photo"
                        className="absolute top-1.5 right-1.5 bg-red-500 hover:bg-red-600 text-white p-1.5 rounded-full shadow-md transition-transform hover:scale-110 cursor-pointer"
                      >
                        <Trash2 size={13} />
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {/* Upload Zone */}
            <div className="border-2 border-dashed border-gray-300 hover:border-primary rounded-2xl p-8 text-center transition-all bg-gray-50/50 hover:bg-blue-50/20 cursor-pointer relative group">
              <input
                type="file"
                multiple
                accept="image/jpeg,image/png,image/webp"
                onChange={handleImageFileChange}
                className="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-10"
              />
              <div className="w-14 h-14 rounded-full bg-primary/10 text-primary flex items-center justify-center mx-auto mb-3 group-hover:scale-110 transition-transform">
                <UploadCloud size={28} />
              </div>
              <p className="text-sm font-extrabold text-gray-900">Click or drag & drop to upload new photos</p>
              <p className="text-xs text-gray-500 mt-1 font-medium">Supports PNG, JPG, JPEG or WEBP (Up to 20 photos)</p>
            </div>

            {fieldError("images")}
            {/* New Upload Previews */}
            {imagePreviews.length > 0 && (
              <div className="space-y-3 pt-2">
                <span className="text-xs font-extrabold text-emerald-600 uppercase tracking-wider block">
                  New Photos to Upload ({imagePreviews.length})
                </span>
                <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-3">
                  {imagePreviews.map((src, idx) => (
                    <div key={idx} className="relative group h-28 rounded-xl overflow-hidden border-2 border-emerald-500 bg-gray-100 shadow-2xs">
                      <img src={src} alt="new preview" className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-200" />
                      <button
                        type="button"
                        onClick={() => removeNewImage(idx)}
                        title="Remove photo"
                        className="absolute top-1.5 right-1.5 bg-red-500 hover:bg-red-600 text-white p-1.5 rounded-full shadow-md transition-transform hover:scale-110 cursor-pointer"
                      >
                        <Trash2 size={13} />
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>

          {/* Submit Button */}
          <div className="flex justify-end gap-4 pt-4">
            <Link
              to={ROUTES.MyListings}
              className={`bg-gray-100 text-gray-700 font-bold text-sm px-6 py-3 rounded-xl hover:bg-gray-200 transition-colors ${(submitMutation.isPending || submitMutation.isLoading) ? 'pointer-events-none opacity-50' : ''}`}
            >
              Cancel
            </Link>
            <button
              type="submit"
              disabled={submitMutation.isPending || submitMutation.isLoading}
              className="bg-primary text-white font-bold text-sm px-8 py-3 rounded-xl shadow-md hover:bg-blue-700 transition-colors disabled:opacity-60 disabled:cursor-not-allowed flex items-center gap-2 cursor-pointer"
            >
              {(submitMutation.isPending || submitMutation.isLoading) ? (
                <>
                  <Loader2 size={16} className="animate-spin" />
                  <span>{isEditMode ? 'Updating Property...' : 'Submitting Property...'}</span>
                </>
              ) : (
                <span>{isEditMode ? 'Update Property' : 'Submit Property for Approval'}</span>
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default LandlordListingForm;
