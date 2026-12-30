import React, { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import toast from 'react-hot-toast';
import { ChevronRight, Building, DollarSign, MapPin, UploadCloud, FileText, Check, X } from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import listingTypeService from '../../api/services/listingTypeService';
import propertyTypeService from '../../api/services/propertyTypeService';
import amenitiesService from '../../api/services/amenitiesService';
import config from '../../config/env';
import Select from 'react-select';
import { selectStyles } from '../../components/website/HeroSection';
import { validateListingForm } from '../../utils/listingFormValidation';
import LocationPicker from '../../components/website/LocationPicker';

const saleSelectStyles = {
  ...selectStyles,
  option: (base, state) => ({
    ...selectStyles.option(base, state),
    backgroundColor: state.isSelected || state.isFocused ? '#2563eb' : '#fff',
    color: state.isSelected || state.isFocused ? '#fff' : '#334155',
  }),
};

const initial = { title: '', about: '', listingTypeId: '', propertyTypeId: '', address1: '', city: '', state: '', pincode: '', country: '', latitude1: '', longitude1: '', propertyArea: '', propertyUnit: 'sqm', salePrice: '', currency: 'XAF', sellerType: 'owner', bedrooms: '', bathrooms: '', landUseType: '', roadAccess: '', utilities: '', titleSurveyInfo: '', videoUrl: '', amenityIds: [] };
const landUseOptions = ['Residential', 'Commercial', 'Agricultural', 'Industrial', 'Mixed Use', 'Recreational', 'Other'].map((value) => ({ value, label: value }));
export default function SaleListingForm() {
  const { id } = useParams();
  const navigate = useNavigate();
  const submitting = React.useRef(false);
  const queryClient = useQueryClient();
  const [data, setData] = useState(initial);
  const [images, setImages] = useState([]);
  const [existingImages, setExistingImages] = useState([]);
  const [formError, setFormError] = useState('');
  const [validationAttempted, setValidationAttempted] = useState(false);
  const [serverErrors, setServerErrors] = useState({});
  const validationErrors = validateListingForm(data, 'sale', images.length + existingImages.length, images);
  const numericFields = ['salePrice', 'propertyArea', 'bedrooms', 'bathrooms'];
  const liveNumericErrors = Object.fromEntries(numericFields.filter((name) => String(data[name] ?? '') !== '' && validationErrors[name]).map((name) => [name, validationErrors[name]]));
  const errors = { ...(validationAttempted ? validationErrors : liveNumericErrors), ...serverErrors };
  const fieldError = (name) => errors[name] ? <p id={`sale-error-${name}`} role="alert" className="mt-1.5 text-xs font-medium text-red-600">{errors[name]}</p> : null;
  const [authorityDocument, setAuthorityDocument] = useState(null);
  const [imagePreviews, setImagePreviews] = useState([]);
  const [documentPreview, setDocumentPreview] = useState(null);
  useEffect(() => {
    const urls = images.map((file) => URL.createObjectURL(file));
    setImagePreviews(urls);
    return () => urls.forEach((url) => URL.revokeObjectURL(url));
  }, [images]);
  useEffect(() => {
    if (!authorityDocument) { setDocumentPreview(null); return; }
    const url = URL.createObjectURL(authorityDocument);
    setDocumentPreview(url);
    return () => URL.revokeObjectURL(url);
  }, [authorityDocument]);
  const [saving, setSaving] = useState(false);
  const { data: existing, isLoading: isLoadingExisting, isError: isExistingError } = useQuery({ queryKey: ['saleEdit', id], enabled: Boolean(id), queryFn: async () => (await listingService.getLandlordListingDetails(id)).data });
  const { data: types = [] } = useQuery({ queryKey: ['saleListingTypes'], queryFn: async () => { const r = await listingTypeService.getPublic(1, 100); return r?.data?.items || r?.data || []; } });
  const { data: propertyTypes = [] } = useQuery({ queryKey: ['salePropertyTypes'], queryFn: async () => { const r = await propertyTypeService.getPublic(1, 100); return r?.data?.items || r?.data || []; } });
  const { data: amenities = [] } = useQuery({ queryKey: ['saleAmenities'], queryFn: async () => { const r = await amenitiesService.getPublic(1, 100); return r?.data?.items || r?.data || []; } });
  useEffect(() => {
    if (existing?.purpose !== 'sale') return;
    const parseArray = (value) => {
      if (Array.isArray(value)) return value;
      try { const parsed = JSON.parse(value); return Array.isArray(parsed) ? parsed : []; } catch { return []; }
    };
    setData((previous) => ({ ...previous, ...existing, utilities: parseArray(existing.utilities).join(', '), amenityIds: parseArray(existing.amenityIds) }));
    setExistingImages(existing.images || []);
  }, [existing]);
  const update = (e) => { const { name, value } = e.target; setData((previous) => ({ ...previous, [name]: value, ...(['address1', 'city', 'state', 'pincode', 'country'].includes(name) && value !== previous[name] ? { latitude1: '', longitude1: '' } : {}) })); setServerErrors((current) => { const next = { ...current }; delete next[name]; return next; }); };
  const submit = async () => {
    if (submitting.current) return;
    submitting.current = true;
    toast.loading('Submitting sale listing...', { id: 'sale-submit' });
    setSaving(true);
    try {
      const form = new FormData();
      for (const key of Object.keys(initial)) {
        const value = data[key];
        if (value === null || value === undefined || value === '') {
          if (id && (key === 'latitude1' || key === 'longitude1')) form.append(key, '');
          continue;
        }
        if (key === 'utilities') form.append(key, JSON.stringify(value.split(',').map((v) => v.trim()).filter(Boolean)));
        else if (key === 'amenityIds') form.append(key, value.join(','));
        else form.append(key, value);
      }
      form.append('purpose', 'sale');
      if (id) form.append('retainedImageIds', JSON.stringify(existingImages.map((image) => image.id)));
      images.forEach((image) => form.append('images', image));
      if (authorityDocument) form.append('authority_document', authorityDocument);
      if (id) await listingService.updateListing(id, form); else await listingService.createListing(form);
      queryClient.invalidateQueries({ queryKey: ['myLandlordListings'], refetchType: 'none' });
      queryClient.invalidateQueries({ queryKey: ['landlordOverview'], refetchType: 'none' });
      queryClient.invalidateQueries({ queryKey: ['landlordPropertyDetail', id] });
      queryClient.invalidateQueries({ queryKey: ['saleEdit', id] });
      toast.success(id ? 'Changes submitted for admin approval' : 'Sale listing submitted for approval', { id: 'sale-submit' });
      navigate(ROUTES.MyListings + '?purpose=sale', { replace: true });
    } catch (error) {
      const response = error.response?.data;
      const details = Array.isArray(response?.errors) ? response.errors : [];
      const fieldErrors = {};
      const messages = [];
      for (const detail of details) {
        const field = detail.field || detail.path || detail.param;
        const message = detail.message || detail.msg || 'Invalid value';
        if (field) fieldErrors[field] = message;
        messages.push(field ? `${field}: ${message}` : message);
      }
      const message = messages.length ? messages.join(' | ') : response?.message || error.message || 'Could not save listing. Please try again.';
      setServerErrors(fieldErrors);
      setValidationAttempted(true);
      setFormError(message);
      toast.error(messages.length ? 'Submission failed. See the error details below the form.' : message, { id: 'sale-submit' });
      requestAnimationFrame(() => document.getElementById('sale-submit-error')?.scrollIntoView({ behavior: 'smooth', block: 'center' }));
    }
    finally { submitting.current = false; setSaving(false); }
  };
  const control = 'w-full bg-white border border-gray-200 rounded-xl px-4 py-3 text-sm font-semibold text-gray-900 focus:outline-none focus:border-primary focus:bg-white';
  const labelClass = 'block text-xs font-extrabold text-gray-700 uppercase tracking-wider mb-2';
  const sectionClass = 'bg-white p-6 sm:p-8 rounded-2xl border border-gray-200 shadow-2xs space-y-6';
  const headingClass = 'text-lg font-extrabold text-gray-900 border-b pb-3 flex items-center gap-2';
  const input = (name, label, opts = {}) => <label className="block" data-field-error={errors[name] ? "true" : undefined}><span className={labelClass}>{label}{opts.required ? ' *' : ''}</span><input name={name} value={data[name] ?? ''} onChange={update} type={opts.type === 'number' ? 'text' : opts.type || 'text'} inputMode={opts.type === 'number' ? (['bedrooms', 'bathrooms'].includes(name) ? 'numeric' : 'decimal') : undefined} required={opts.required} aria-invalid={Boolean(errors[name])} aria-describedby={errors[name] ? `sale-error-${name}` : undefined} className={control} />{fieldError(name)}</label>;
  const select = (name, label, options, required = false) => <div data-field-error={errors[name] ? "true" : undefined}><label htmlFor={`sale-${name}`} className={labelClass}>{label}{required ? ' *' : ''}</label><Select inputId={`sale-${name}`} name={name} required={required} classNamePrefix="hero-filter-select" value={options.find((option) => String(option.value) === String(data[name])) || null} onChange={(option) => { setData((previous) => ({ ...previous, [name]: option?.value || '' })); setServerErrors((current) => { const next = { ...current }; delete next[name]; return next; }); }} options={options} styles={saleSelectStyles} isSearchable={false} placeholder={`Select ${label.toLowerCase()}`} aria-invalid={Boolean(errors[name])} aria-describedby={errors[name] ? `sale-error-${name}` : undefined} />{fieldError(name)}</div>;
  if (id && isLoadingExisting) return <p className="p-10">Loading listing...</p>;
  if (id && (isExistingError || !existing)) return <p className="p-10">Could not load this listing. Please return to My Listings and try again.</p>;
  if (id && existing.purpose !== 'sale') return <p className="p-10">This is not a sale listing.</p>;
  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-['Inter',sans-serif] pb-24 [&_.font-sans]:font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-black]:font-semibold [&_.font-bold]:font-semibold [&_label.uppercase]:normal-case [&_label.uppercase]:tracking-normal [&_label.uppercase]:text-sm [&_label_span.uppercase]:normal-case [&_label_span.uppercase]:tracking-normal [&_label_span.uppercase]:text-sm [&_input]:font-['Inter',sans-serif] [&_select]:font-['Inter',sans-serif] [&_textarea]:font-['Inter',sans-serif]">
      <div className="bg-white border-b border-gray-200 py-6 px-6 lg:px-16 shadow-2xs">
        <div className="max-w-[1400px] mx-auto">
          <nav aria-label="Breadcrumb" className="flex flex-wrap items-center gap-1.5 text-sm text-gray-500 mb-3">
            <Link to={ROUTES.Entry} className="hover:text-primary transition-colors">Home</Link>
            <ChevronRight size={15} aria-hidden="true" />
            <Link to={ROUTES.MyListings} className="hover:text-primary transition-colors">My Listings</Link>
            <ChevronRight size={15} aria-hidden="true" />
            <span aria-current="page" className="font-medium text-gray-900">{id ? 'Edit Sale Property' : 'Add Sale Property'}</span>
          </nav>
          <h1 className="text-2xl sm:text-3xl font-extrabold text-gray-900">{id ? 'Edit Sale Property' : 'Add New Property'}</h1>
          <p className="text-xs text-gray-500 mt-1">{id ? 'Edited listings require admin approval before they appear publicly.' : 'New sale listings are reviewed before appearing publicly.'}</p>
          {!id && <div className="mt-4 flex gap-3 text-sm"><Link className="rounded-full border px-4 py-2 text-blue-700" to={ROUTES.LandlordAddProperty}>For Rent</Link><span className="rounded-full bg-blue-700 px-4 py-2 text-white">For Sale</span></div>}
        </div>
      </div>
      <div className="max-w-[1400px] mx-auto px-6 lg:px-16 pt-8">
        <form noValidate className="space-y-8" onSubmit={(event) => { event.preventDefault(); setFormError(''); setValidationAttempted(true); const next = validateListingForm(data, 'sale', images.length + existingImages.length, images); if (Object.keys(next).length) { const form = event.currentTarget; requestAnimationFrame(() => form.querySelector('[data-field-error="true"]')?.scrollIntoView({ behavior: 'smooth', block: 'center' })); return; } submit(); }}>
          <section className={sectionClass}>
            <h3 className={headingClass}><Building className="text-primary" size={20} /> Basic Information</h3>
            {input('title', 'Property Title', { required: true })}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              {select('propertyTypeId', 'Property Type', propertyTypes.map((type) => ({ value: String(type.id), label: type.name })), true)}
              {select('listingTypeId', 'Listing Type', types.map((type) => ({ value: String(type.id), label: type.name })), true)}
              {select('sellerType', 'Seller Type', [{ value: 'owner', label: 'Owner' }, { value: 'agent', label: 'Estate agent' }, { value: 'developer', label: 'Developer' }, { value: 'representative', label: 'Authorised representative' }])}
            </div>
            <label className="block" data-field-error={errors.about ? "true" : undefined}><span className={labelClass}>About / Description *</span><textarea required name="about" value={data.about} onChange={update} aria-invalid={Boolean(errors.about)} aria-describedby={errors.about ? "sale-error-about" : undefined} className={control} rows="4" />{fieldError("about")}</label>
          </section>
          <section className={sectionClass}>
            <h3 className={headingClass}><DollarSign className="text-primary" size={20} /> Pricing &amp; Specifications</h3>
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
              {input('salePrice', 'Asking Price', { required: true, type: 'number', min: '0.01', step: 'any' })}
              {input('currency', 'Currency Code', { required: true })}
              {input('propertyArea', 'Property Area', { required: true, type: 'number', min: '0.01', step: 'any' })}
              {input('propertyUnit', 'Area Unit', { required: true })}
              {input('bedrooms', 'Bedrooms', { type: 'number', min: 0 })}{input('bathrooms', 'Bathrooms', { type: 'number', min: 0 })}
              {select('landUseType', 'Land Use', data.landUseType && !landUseOptions.some((option) => option.value === data.landUseType) ? [...landUseOptions, { value: data.landUseType, label: data.landUseType }] : landUseOptions)}{input('roadAccess', 'Road Access')}{input('utilities', 'Utilities (comma separated)')}{input('titleSurveyInfo', 'Public Title / Survey Information')}{input('videoUrl', 'Video Link', { type: 'url' })}
            </div>
          </section>
          <section className={sectionClass}>
            <h3 className={headingClass}><MapPin className="text-primary" size={20} /> Property Address &amp; Location</h3>
            {input('address1', 'Address Line 1', { required: true })}
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-4">{input('city', 'City', { required: true })}{input('state', 'State / Region', { required: true })}{input('pincode', 'Pincode / Zip', { required: true })}{input('country', 'Country', { required: true })}</div>
            <LocationPicker latitude={data.latitude1} longitude={data.longitude1} errors={errors} onChange={(coordinates) => setData((previous) => ({ ...previous, ...coordinates }))} onAddress={(address, coordinates) => { setData((previous) => previous.latitude1 === coordinates.latitude1 && previous.longitude1 === coordinates.longitude1 ? { ...previous, ...Object.fromEntries(Object.entries(address).filter(([, value]) => value)) } : previous); setServerErrors({}); }} />
          </section>
          <section className={sectionClass}>
            <h3 className={headingClass}>Select Available Amenities</h3>
            <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3">{amenities.map((item) => {
              const selected = data.amenityIds.map(String).includes(String(item.id));
              return <label key={item.id} className={`p-3 rounded-xl border text-sm font-medium transition-colors flex items-center gap-3 cursor-pointer ${selected ? 'border-primary bg-blue-50 text-primary' : 'border-gray-200 bg-white text-gray-700 hover:border-blue-300'}`}><input className="peer sr-only" type="checkbox" checked={selected} onChange={(e) => setData((previous) => ({ ...previous, amenityIds: e.target.checked ? [...previous.amenityIds, item.id] : previous.amenityIds.filter((value) => String(value) !== String(item.id)) }))} /><span aria-hidden="true" className={`flex h-5 w-5 shrink-0 items-center justify-center rounded border peer-focus-visible:ring-2 peer-focus-visible:ring-blue-400 peer-focus-visible:ring-offset-2 ${selected ? 'border-primary bg-primary text-white' : 'border-gray-300 bg-white'}`}>{selected && <Check size={14} strokeWidth={2.5} />}</span><span>{item.name}</span></label>;
            })}</div>
          </section>
          <section className={sectionClass}>
            <h3 className={`${headingClass} justify-between`}><span className="flex items-center gap-2"><UploadCloud className="text-primary" size={20} /> Property Photos</span><span className="text-xs font-semibold text-gray-400">{existingImages.length + images.length} photos selected</span></h3>
            {existingImages.length > 0 && <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-3">{existingImages.map((image) => <div key={image.id} className="relative h-28 overflow-hidden rounded-xl border border-gray-200 bg-gray-100"><img src={image.imageUrl?.startsWith('http') ? image.imageUrl : `${config.uploadsUrl}${image.imageUrl?.replace(/^\/uploads/, '')}`} alt="Current property" className="h-full w-full object-contain" /><button type="button" onClick={() => setExistingImages((current) => current.filter((item) => item.id !== image.id))} aria-label="Remove current photo" className="absolute top-1.5 right-1.5 rounded-full bg-red-500 p-1.5 text-white"><X size={14} /></button></div>)}</div>}
            <div data-field-error={errors.images ? "true" : undefined} onDragOver={(event) => event.preventDefault()} onDrop={(event) => { event.preventDefault(); setImages((current) => [...current, ...Array.from(event.dataTransfer.files)]); }} className="relative rounded-2xl border-2 border-dashed border-gray-300 bg-gray-50/50 p-8 text-center transition-colors hover:border-primary hover:bg-blue-50/20">
              <input aria-label="Upload property photos" type="file" accept="image/jpeg,image/png,image/webp" multiple onChange={(event) => { const files = Array.from(event.target.files); if (files.length) setImages((current) => [...current, ...files]); event.target.value = ''; }} className="absolute inset-0 z-10 h-full w-full cursor-pointer opacity-0" />
              <div className="mx-auto mb-3 flex h-14 w-14 items-center justify-center rounded-full bg-primary/10 text-primary"><UploadCloud size={28} /></div>
              <p className="text-sm font-semibold text-gray-900">Click or drag &amp; drop to upload new photos</p>
              <p className="mt-1 text-xs font-medium text-gray-500">Supports PNG, JPG, JPEG or WEBP (Up to 20 photos)</p>
            </div>
            {fieldError("images")}
            {images.length > 0 && <div className="space-y-3"><span className="block text-xs font-extrabold text-emerald-600 uppercase tracking-wider">Selected Photos</span><div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-3">{images.map((file, index) => <div key={`${file.name}-${file.lastModified}-${index}`} className="relative group h-28 rounded-xl overflow-hidden border-2 border-emerald-500 bg-gray-100 shadow-2xs"><img src={imagePreviews[index]} alt={`Selected property ${index + 1}: ${file.name}`} className="w-full h-full object-cover" /><button type="button" onClick={() => setImages((current) => current.filter((_, i) => i !== index))} aria-label={`Remove ${file.name}`} className="absolute top-1.5 right-1.5 rounded-full bg-red-500 hover:bg-red-600 text-white p-1.5 shadow-md"><X size={14} /></button></div>)}</div></div>}
          </section>
          <section className={sectionClass}>
            <h3 className={headingClass}><FileText className="text-primary" size={20} /> Ownership Document</h3>
            <div><span className={labelClass}>Authority or ownership document (private, optional)</span><div onDragOver={(event) => event.preventDefault()} onDrop={(event) => { event.preventDefault(); const file = event.dataTransfer.files?.[0]; if (file && ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'].includes(file.type)) setAuthorityDocument(file); else toast.error('Please choose a PDF, JPG, PNG or WEBP file.'); }} className="relative rounded-2xl border-2 border-dashed border-gray-300 bg-gray-50/50 p-8 text-center transition-colors hover:border-primary hover:bg-blue-50/20"><input aria-label="Upload ownership document" type="file" accept="application/pdf,image/jpeg,image/png,image/webp" onChange={(event) => { const file = event.target.files?.[0]; if (file) setAuthorityDocument(file); event.target.value = ''; }} className="absolute inset-0 z-10 h-full w-full cursor-pointer opacity-0" /><div className="mx-auto mb-3 flex h-14 w-14 items-center justify-center rounded-full bg-primary/10 text-primary"><UploadCloud size={28} /></div><p className="text-sm font-semibold text-gray-900">Click or drag &amp; drop to upload document</p><p className="mt-1 text-xs font-medium text-gray-500">Supports PDF, PNG, JPG, JPEG or WEBP</p></div></div>
            {authorityDocument && documentPreview && <div className="flex flex-wrap items-start gap-4 rounded-xl border border-gray-200 bg-gray-50 p-4">{authorityDocument.type.startsWith('image/') ? <img src={documentPreview} alt="Selected ownership document" className="max-h-40 max-w-full rounded-lg object-contain" /> : <FileText className="text-primary" size={32} />}<div className="min-w-0 flex-1"><p className="break-all text-sm font-semibold text-gray-800">{authorityDocument.name}</p><a href={documentPreview} target="_blank" rel="noreferrer" className="mt-2 inline-block text-xs font-bold text-primary underline">Open preview</a></div><button type="button" onClick={() => setAuthorityDocument(null)} className="text-xs font-bold text-red-600 hover:text-red-700">Remove</button></div>}
          </section>
          {formError && <p id="sale-submit-error" role="alert" className="text-sm font-medium text-red-600">{formError}</p>}
          <div className="flex justify-end gap-4 pt-4"><Link to={ROUTES.MyListings} className="bg-gray-100 text-gray-700 font-bold text-sm px-6 py-3 rounded-xl hover:bg-gray-200">Cancel</Link><button type="submit" className="bg-primary text-white font-bold text-sm px-8 py-3 rounded-xl shadow-md hover:bg-blue-700" disabled={saving}>{saving ? 'Submitting...' : 'Submit Property'}</button></div>
        </form>
      </div>

    </div>
  );
}
