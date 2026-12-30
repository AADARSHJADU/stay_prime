import React, { useEffect, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { MapContainer, TileLayer, Marker } from 'react-leaflet';
import L from 'leaflet';
import { Bath, BedDouble, Flag, Heart, Lock, MapPin, Maximize, MessageSquare, PlayCircle, Sparkles, X } from 'lucide-react';
import toast from 'react-hot-toast';
import listingService from '../../api/services/listingService';
import enquiryService from '../../api/services/enquiryService';
import subscriptionService from '../../api/services/subscriptionService';
import { useFavorites } from '../../hooks/useFavorites';
import useAuth from '../../hooks/useAuth';
import getImageUrl from '../../utils/imageUtils';
import api from '../../api/services/api';
import ListingCard from '../../components/website/ListingCard';
import PropertyBreadcrumb from '../../components/website/PropertyBreadcrumb';
import dummyPic from '../../assets/images/dummy-pic.png';

const markerIcon = L.divIcon({ className: '', html: '<div style="background:#2563eb;border:3px solid white;border-radius:50%;width:20px;height:20px"></div>', iconSize: [20, 20] });

const formatUtilities = (value) => {
  if (typeof value === 'string') {
    try { value = JSON.parse(value); } catch { return value.trim(); }
  }
  if (typeof value === 'string') return value.trim();
  return Array.isArray(value) ? value.filter((item) => typeof item === 'string' && item.trim()).map((item) => item.trim()).join(', ') : '';
};

export default function SalePropertyDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user, isAuthenticated } = useAuth();
  const { data: activePlan, isLoading: planLoading } = useQuery({
    queryKey: ['myActiveSubscription', user?.id],
    queryFn: async () => (await subscriptionService.getMyActiveSubscription())?.data || null,
    enabled: Boolean(user?.id),
    staleTime: 5 * 60 * 1000,
    retry: false,
  });
  const hasActivePlan = Boolean(activePlan && String(activePlan.status).toLowerCase() === 'active');
  const { isFavorited, toggleFavorite, isToggling } = useFavorites();
  const [opening, setOpening] = useState(false);
  const [mapStyle, setMapStyle] = useState('street');
  const mapRef = useRef(null);
  const [showReport, setShowReport] = useState(false);
  const [reportReason, setReportReason] = useState('');
  const [reportDetails, setReportDetails] = useState('');
  const [reporting, setReporting] = useState(false);
  const reportSubmitting = useRef(false);
  const reportInput = useRef(null);
  useEffect(() => {
    if (!showReport) return undefined;
    reportInput.current?.focus();
    const closeOnEscape = (event) => { if (event.key === 'Escape' && !reportSubmitting.current) setShowReport(false); };
    document.addEventListener('keydown', closeOnEscape);
    return () => document.removeEventListener('keydown', closeOnEscape);
  }, [showReport]);
  const [activeImageIndex, setActiveImageIndex] = useState(0);
  useEffect(() => { setActiveImageIndex(0); }, [id]);
  const { data: property, isLoading, isError } = useQuery({ queryKey: ['saleProperty', id], queryFn: async () => (await listingService.getListingDetails(id)).data });
  const { data: recommended = [] } = useQuery({
    queryKey: ['saleRecommendations', property?.city, property?.id, id],
    enabled: property?.purpose === 'sale',
    queryFn: async () => {
      const matches = [];
      const addListings = (items) => {
        for (const item of items) {
          if (String(item.listingId) === String(id) || (property.id != null && String(item.id) === String(property.id))) continue;
          if (matches.some((existing) => String(existing.listingId || existing.id) === String(item.listingId || item.id))) continue;
          matches.push(item);
        }
      };
      if (property.city) {
        const response = await listingService.getListings({ purpose: 'sale', city: property.city, limit: 6 });
        addListings(response.data?.items || []);
      }
      if (matches.length < 5) {
        const response = await listingService.getListings({ purpose: 'sale', limit: 11 });
        addListings(response.data?.items || []);
      }
      return matches.slice(0, 5);
    },
  });
  useQuery({ queryKey: ['saleView', id, isAuthenticated], enabled: Boolean(id), queryFn: () => listingService.incrementViewsCount(id), staleTime: 600000, retry: false, refetchOnWindowFocus: false });
  const startChat = async () => {
    if (!isAuthenticated) { navigate('/login'); return; }
    if (!hasActivePlan) { navigate('/pricing'); return; }
    setOpening(true);
    try {
      const response = await enquiryService.openSaleConversation(property.listingId);
      navigate(`/my-conversations?enquiry=${encodeURIComponent(response.data.enquiryId)}`);
    } catch (error) { toast.error(error.response?.data?.message || 'Unable to open conversation'); }
    finally { setOpening(false); }
  };
  const openReport = () => {
    if (!isAuthenticated) { navigate('/login'); return; }
    setShowReport(true);
  };
  const reportListing = async (event) => {
    event.preventDefault();
    if (reportSubmitting.current) return;
    const reason = reportReason.trim();
    if (!reason) { toast.error('Please enter a reason for your report.'); return; }
    reportSubmitting.current = true;
    setReporting(true);
    try {
      await api.post('/common/sale-reports', { listingId: property.listingId, reason, details: reportDetails.trim() || undefined });
      setShowReport(false);
      setReportReason('');
      setReportDetails('');
      toast.success('Report sent to the moderation team');
    }
    catch (error) { toast.error(error.response?.data?.message || 'Could not send report'); }
    finally { reportSubmitting.current = false; setReporting(false); }
  };
  const shareListing = async () => {
    try {
      if (navigator.share) {
        await navigator.share({ title: property.title, url: window.location.href });
      } else if (navigator.clipboard?.writeText) {
        await navigator.clipboard.writeText(window.location.href);
        toast.success('Link copied');
      } else {
        window.prompt('Copy this property link:', window.location.href);
      }
    } catch (error) {
      if (error.name !== 'AbortError') toast.error('Could not share link');
    }
  };
  if (isLoading) return <div className="p-12">Loading property...</div>;
  if (isError || property?.purpose !== 'sale') return <div className="p-12">Sale property not found. <Link className="text-blue-700" to="/browse?purpose=sale">Browse properties</Link></div>;
  const location = [property.address1, property.address2, property.locality, property.city, property.state, property.country].filter(Boolean).join(', ') || 'Location not specified';
  const images = Array.isArray(property.images) && property.images.length ? property.images : [property.image || property.imageUrl || null];
  const lat = parseFloat(property.latitude1), lng = parseFloat(property.longitude1);
  const detailRows = [
    ['Listing ID', property.listingId],
    ['Property Type', property.propertyType?.name || property.propertyTypeName],
    ['Category', property.listingType?.name || property.listingTypeName],
    ['Land Use', property.landUseType],
    ['Road Access', property.roadAccess],
    ['Utilities', formatUtilities(property.utilities)],
    ['Title / Survey Information', property.titleSurveyInfo],
  ].filter(([, value]) => value != null && value !== '');
  const cardClass = 'rounded-2xl border border-gray-100 bg-white p-4 shadow-sm sm:p-6 lg:p-8';
  return <div className="min-h-screen bg-gray-50/50 pb-16 font-['Inter',sans-serif]">
    <PropertyBreadcrumb title={property.title} isSale />
    <div className="mx-auto mt-4 grid max-w-[1400px] sm:mt-6 grid-cols-1 items-start gap-6 px-4 sm:px-6 lg:grid-cols-12 lg:gap-8 lg:px-16">
      <main className="space-y-6 sm:space-y-8 lg:col-span-8">
        <div className="overflow-hidden rounded-2xl border border-gray-100 bg-white p-3 shadow-sm sm:p-4">
          <div className="relative aspect-[4/3] w-full overflow-hidden rounded-xl bg-slate-100 sm:aspect-[16/9]">
            <img src={getImageUrl(images[activeImageIndex] || images[0])} alt={property.title || 'Property'} onError={(e) => { e.currentTarget.onerror = null; e.currentTarget.src = dummyPic; }} className="h-full w-full object-contain" />
            <button type="button" onClick={() => toggleFavorite(property.listingId)} disabled={isToggling} aria-label={isFavorited(property.listingId) ? 'Remove from favorites' : 'Add to favorites'} className="absolute right-4 top-4 rounded-full bg-white/90 p-2.5 shadow-md"><Heart size={18} className={isFavorited(property.listingId) ? 'fill-red-500 text-red-500' : 'text-gray-400'} /></button>
          </div>
          {images.length > 1 && <div className="mt-4 grid grid-cols-3 gap-2 sm:grid-cols-6 sm:gap-3">{images.map((image, index) => <button type="button" key={image?.id || index} onClick={() => setActiveImageIndex(index)} aria-label={`View image ${index + 1}`} aria-pressed={activeImageIndex === index} className={`aspect-[4/3] overflow-hidden rounded-lg border-2 ${activeImageIndex === index ? 'border-primary' : 'border-transparent'}`}><img src={getImageUrl(image)} alt="" onError={(e) => { e.currentTarget.onerror = null; e.currentTarget.src = dummyPic; }} className="h-full w-full bg-slate-100 object-contain" /></button>)}</div>}
          {property.videoUrl && <a href={property.videoUrl} target="_blank" rel="noreferrer" className="mt-4 inline-flex items-center gap-2 rounded-xl border border-blue-100 bg-blue-50 px-4 py-2.5 text-sm font-semibold text-primary hover:bg-blue-100"><PlayCircle size={18} /> Watch property video</a>}
        </div>
        <section className={cardClass}>
          <div className="mb-3 flex flex-wrap gap-2"><span className="rounded-full border border-blue-100 bg-blue-50 px-3 py-1 text-xs font-semibold uppercase text-blue-700">{(property.saleStatus || 'for_sale').replaceAll('_', ' ')}</span>{(property.propertyType?.name || property.propertyTypeName) && <span className="rounded-full border border-purple-100 bg-purple-50 px-3 py-1 text-xs font-semibold text-purple-700">{property.propertyType?.name || property.propertyTypeName}</span>}</div>
          <div className="flex flex-col justify-between gap-4 md:flex-row"><div><h1 className="text-xl font-semibold text-gray-900 sm:text-3xl">{property.title}</h1><p className="mt-2 flex items-center gap-2 text-sm text-gray-500"><MapPin size={16} className="shrink-0" />{location}</p></div><p className="text-2xl font-semibold text-gray-900 sm:text-3xl">{property.currency || 'XAF'} {Number(property.salePrice || 0).toLocaleString()}</p></div>
          <div className="mt-6 grid grid-cols-2 gap-4 rounded-xl border border-gray-100 bg-gray-50/80 p-4 sm:grid-cols-4">{detailRows.map(([label, value]) => <div key={label}><span className="block text-[11px] font-semibold uppercase tracking-wider text-gray-400">{label}</span><span className="break-words text-sm font-semibold text-gray-900">{value}</span></div>)}</div>
          <div className="mt-6 flex flex-wrap gap-6 border-t border-gray-100 pt-6 text-sm font-semibold text-gray-500">{property.bedrooms != null && <span className="flex items-center gap-2"><BedDouble size={18} />{property.bedrooms} Bedrooms</span>}{property.bathrooms != null && <span className="flex items-center gap-2"><Bath size={18} />{property.bathrooms} Bathrooms</span>}{property.propertyArea != null && <span className="flex items-center gap-2"><Maximize size={18} />{property.propertyArea} {property.propertyUnit || ''}</span>}</div>
        </section>
        {property.about && <section className={cardClass}><h2 className="mb-4 text-lg font-semibold text-gray-900">Descriptions</h2><p className="whitespace-pre-wrap break-words text-sm leading-relaxed text-gray-600">{property.about}</p></section>}
        {property.amenities?.length > 0 && <section className={cardClass}><h2 className="mb-5 text-lg font-semibold text-gray-900">Amenities</h2><div className="grid grid-cols-2 gap-4 sm:grid-cols-3">{property.amenities.map((item, index) => <div key={item.id || index} className="flex items-center gap-3 text-sm font-semibold text-gray-700"><span className="rounded-lg border border-gray-100 bg-gray-50 p-2 text-gray-500"><Sparkles size={16} /></span>{typeof item === 'string' ? item : item.name}</div>)}</div></section>}
        <section className={cardClass}><h2 className="mb-5 text-lg font-semibold text-gray-900">Location</h2><div className="grid gap-6 md:grid-cols-2"><div className="relative h-60 overflow-hidden rounded-xl border border-gray-200">{Number.isFinite(lat) && Number.isFinite(lng) && Math.abs(lat) <= 90 && Math.abs(lng) <= 180 ? <><MapContainer key={`${lat},${lng}`} ref={mapRef} center={[lat, lng]} zoom={13} zoomControl={false} scrollWheelZoom className="h-full w-full" style={{ zIndex: 0 }}>{mapStyle === 'street' ? <TileLayer attribution="&copy; OpenStreetMap contributors" url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" maxZoom={19} /> : <TileLayer attribution="Tiles &copy; Esri" url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}" maxZoom={19} maxNativeZoom={18} />}<Marker position={[lat, lng]} icon={markerIcon} /></MapContainer><div className="absolute left-3 top-3 z-10 flex flex-col overflow-hidden rounded-lg border border-gray-200 bg-white shadow-md"><button type="button" aria-label="Zoom in" onClick={() => mapRef.current?.zoomIn()} className="h-9 w-9 text-xl font-semibold text-gray-700 hover:bg-gray-100">+</button><button type="button" aria-label="Zoom out" onClick={() => mapRef.current?.zoomOut()} className="h-9 w-9 border-t border-gray-200 text-xl font-semibold text-gray-700 hover:bg-gray-100">−</button></div><div className="absolute right-3 top-3 z-10 flex rounded-lg border border-gray-200 bg-white p-1 shadow-md" role="group" aria-label="Map style"><button type="button" aria-pressed={mapStyle === 'street'} onClick={() => setMapStyle('street')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'street' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Map</button><button type="button" aria-pressed={mapStyle === 'satellite'} onClick={() => setMapStyle('satellite')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'satellite' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Satellite</button></div></> : <div className="flex h-full items-center justify-center bg-gray-100 text-sm text-gray-500">Location Map Unavailable</div>}</div><p className="flex items-start gap-3 text-sm font-semibold text-gray-700"><MapPin size={18} className="shrink-0 text-gray-500" />{location}</p></div></section>
      </main>
      <aside className="space-y-6 lg:col-span-4">
        <div className="rounded-2xl border border-gray-100 bg-white p-4 shadow-sm sm:p-6">{planLoading && user?.id ? <p className="text-sm text-gray-500">Checking your plan...</p> : hasActivePlan ? <><h2 className="text-lg font-semibold text-gray-900">Contact Seller</h2><p className="mt-2 text-xs text-gray-500">Interested in this property? Send a message to the seller.</p><button type="button" disabled={opening} onClick={startChat} className="mt-5 flex w-full items-center justify-center gap-2 rounded-xl bg-primary px-4 py-3.5 text-sm font-semibold text-white shadow-md hover:bg-blue-700 disabled:opacity-50"><MessageSquare size={18} /> {opening ? 'Opening...' : 'Chat with Seller'}</button></> : <div className="flex flex-col items-center py-2 text-center"><span className="mb-3 rounded-full border border-blue-100 bg-blue-50 p-3 text-primary"><Lock size={20} /></span><h2 className="text-sm font-semibold text-gray-900">Contact Locked</h2><p className="mt-2 max-w-[240px] text-xs font-semibold leading-relaxed text-gray-500">Purchase an active plan to see seller details and send a message.</p><button type="button" onClick={() => navigate('/pricing')} className="mt-4 rounded-xl bg-primary px-5 py-2.5 text-xs font-semibold text-white hover:bg-blue-700">Unlock Plan</button></div>}</div>
        <div className="rounded-2xl border border-gray-100 bg-white p-4 shadow-sm sm:p-6"><h2 className="text-lg font-semibold text-gray-900">About the Seller</h2><p className="mt-4 text-sm font-semibold text-gray-700">{hasActivePlan ? (property.owner?.name || 'Property seller') : '????????'}</p><div className="mt-5 grid gap-3"><button type="button" onClick={shareListing} className="rounded-xl border border-gray-200 px-4 py-3 text-sm font-semibold text-primary">Share property</button><button type="button" onClick={openReport} className="text-sm text-gray-500">Report listing</button></div></div>
      </aside>
    </div>
    {recommended.length > 0 && <section className="mx-auto mt-10 max-w-[1400px] space-y-6 px-4 sm:mt-16 sm:space-y-8 sm:px-6 lg:px-16"><h2 className="text-xl font-semibold text-dark sm:text-2xl">Related Properties</h2><div className="no-scrollbar -mx-4 flex snap-x snap-mandatory gap-4 overflow-x-auto scroll-smooth px-4 pb-4 sm:mx-0 sm:gap-5 sm:px-0 sm:pb-6" style={{ scrollbarWidth: 'none', msOverflowStyle: 'none' }}>{recommended.map((item) => <div key={item.id || item.listingId} className="w-[260px] shrink-0 snap-center sm:w-[300px] md:w-[calc(33.33%-14px)] lg:w-[calc(25%-15px)] xl:w-[calc(20%-16px)]"><ListingCard item={item} layout="grid" /></div>)}</div></section>}
    {showReport && <div className="fixed inset-0 z-[9999] flex items-center justify-center bg-slate-900/60 p-4" onClick={() => { if (!reporting) setShowReport(false); }}>
      <div role="dialog" aria-modal="true" aria-labelledby="report-title" className="w-full max-w-lg rounded-2xl bg-white p-5 shadow-xl sm:p-6" onClick={(event) => event.stopPropagation()}>
        <div className="flex items-start justify-between gap-4"><div className="flex items-start gap-3"><span className="rounded-xl bg-blue-50 p-2.5 text-primary"><Flag size={20} /></span><div><h2 id="report-title" className="text-lg font-bold text-gray-900">Report listing</h2><p className="mt-1 text-sm text-gray-500">Tell us why you are reporting this property. Our team will review your report.</p></div></div><button type="button" aria-label="Close report form" disabled={reporting} onClick={() => setShowReport(false)} className="rounded-lg p-1 text-gray-400 hover:bg-gray-100 hover:text-gray-700 disabled:opacity-50"><X size={20} /></button></div>
        <form onSubmit={reportListing} className="mt-6 space-y-4"><div><label htmlFor="report-reason" className="mb-1.5 block text-sm font-semibold text-gray-700">Reason <span className="text-red-500">*</span></label><input ref={reportInput} id="report-reason" value={reportReason} onChange={(event) => setReportReason(event.target.value)} required maxLength={255} placeholder="Why are you reporting this listing?" className="w-full rounded-xl border border-gray-200 px-4 py-3 text-sm text-gray-900 outline-none focus:border-primary focus:ring-2 focus:ring-blue-100" /></div><div><label htmlFor="report-details" className="mb-1.5 block text-sm font-semibold text-gray-700">Additional details <span className="font-normal text-gray-400">(optional)</span></label><textarea id="report-details" value={reportDetails} onChange={(event) => setReportDetails(event.target.value)} maxLength={5000} rows={4} placeholder="Provide any details that may help us review the listing." className="w-full resize-y rounded-xl border border-gray-200 px-4 py-3 text-sm text-gray-900 outline-none focus:border-primary focus:ring-2 focus:ring-blue-100" /></div><div className="flex justify-end gap-3 pt-2"><button type="button" disabled={reporting} onClick={() => setShowReport(false)} className="rounded-xl border border-gray-200 px-5 py-2.5 text-sm font-semibold text-gray-600 hover:bg-gray-50 disabled:opacity-50">Cancel</button><button type="submit" disabled={reporting} className="rounded-xl bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-700 disabled:opacity-50">{reporting ? 'Sending...' : 'Submit report'}</button></div></form>
      </div>
    </div>}
  </div>;
}
