import React, { useEffect, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { CheckCircle2, Eye, Flag, RefreshCw, Search, XCircle } from 'lucide-react';
import toast from 'react-hot-toast';
import api from '../../api/services/api';
import Pagination from '../../components/common/Pagination';
import Modal from '../../components/common/Modal';
import adminListingService from '../../api/services/adminListingService';
import amenitiesService from '../../api/services/amenitiesService';
import propertyTypeService from '../../api/services/propertyTypeService';
import getImageUrl from '../../utils/imageUtils';

const statusStyles = {
  open: 'bg-amber-50 text-amber-700 ring-amber-600/20',
  reviewed: 'bg-emerald-50 text-emerald-700 ring-emerald-600/20',
  dismissed: 'bg-slate-100 text-slate-600 ring-slate-500/20',
};
const controlClass = 'h-10 rounded-lg border border-slate-200 bg-white px-3 text-sm text-slate-700 outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100';

const displayValue = (value) => {
  if (value === null || value === undefined || value === '') return 'Not provided';
  if (Array.isArray(value)) return value.join(', ') || 'Not provided';
  if (typeof value === 'string' && value.trim().startsWith('[')) {
    try { return displayValue(JSON.parse(value)); } catch { return value; }
  }
  return String(value).replaceAll('_', ' ');
};

function ReportDetails({ report, onClose }) {
  const listingId = report?.listing?.id;
  const { data: listing, isLoading, isError } = useQuery({ queryKey: ['adminReportListing', listingId], queryFn: () => adminListingService.getListingDetails(listingId), enabled: Boolean(listingId) });
  const { data: amenities = [] } = useQuery({ queryKey: ['reportAmenities'], queryFn: async () => { const result = await amenitiesService.getPublic(1, 100); return result?.data?.items || result?.data || []; }, enabled: Boolean(listingId) });
  let amenityIds = listing?.amenityIds || [];
  if (typeof amenityIds === 'string') { try { amenityIds = JSON.parse(amenityIds); } catch { amenityIds = []; } }
  const amenityNames = Array.isArray(amenityIds) ? amenityIds.map((id) => amenities.find((item) => String(item.id) === String(id))?.name || `#${id}`) : [];
  const fields = listing ? [
    ['Listing ID', listing.listingId], ['Purpose', listing.purpose === 'sale' ? 'For Sale' : listing.purpose === 'rent' ? 'For Rent' : listing.purpose],
    ['Property Type', listing.propertyType?.name], ['Listing Type', listing.listingType?.name], ['Approval Status', listing.status], ['Visibility', listing.isActive ? 'Active' : 'Inactive'],
    ['Price', listing.purpose === 'sale' ? `${listing.currency || 'XAF'} ${listing.salePrice ?? 'Not provided'}` : listing.rentPrice != null ? `XAF ${listing.rentPrice} / ${displayValue(listing.rentPriceUnit)}` : null],
    ['Area', listing.propertyArea != null ? `${listing.propertyArea} ${listing.propertyUnit || ''}` : null], ['Bedrooms', listing.bedrooms], ['Bathrooms', listing.bathrooms],
    ...(listing.purpose === 'sale' ? [['Sale Status', listing.saleStatus], ['Seller Type', listing.sellerType], ['Land Use', listing.landUseType], ['Road Access', listing.roadAccess], ['Utilities', listing.utilities], ['Title / Survey Information', listing.titleSurveyInfo], ['Video Link', listing.videoUrl]] : [['Stay Type', listing.stayType], ['Room Details', listing.roomDetails], ['Furnishing', listing.furnishingStatus], ['Security Deposit', listing.securityDeposit], ['Available From', listing.availableFrom]]),
    ['Address', listing.address1], ['Address Line 2', listing.address2], ['City', listing.city], ['State / Region', listing.state], ['Postal Code', listing.pincode], ['Country', listing.country], ['Latitude', listing.latitude1], ['Longitude', listing.longitude1], ['Amenities', amenityNames],
    ['Owner', listing.owner?.name], ['Owner Email', listing.owner?.email], ['Owner Phone', listing.owner?.mobile],
  ] : [];
  return <Modal isOpen={Boolean(report)} onClose={onClose} title="Report & Property Details" subtitle={report ? `Report #${report.id}` : undefined} maxWidthClass="max-w-4xl">
    {report && <div className="space-y-6"><section className="rounded-lg border border-slate-200 bg-slate-50 p-4"><h4 className="text-sm font-bold text-slate-800">Report information</h4><div className="mt-3 grid gap-3 sm:grid-cols-2"><Detail label="Reason" value={report.reason} /><Detail label="Details" value={report.details} /><Detail label="Reported by" value={report.reporter?.name} /><Detail label="Report status" value={report.status} /><Detail label="Reported on" value={report.createdAt ? new Date(report.createdAt).toLocaleString() : null} /></div></section>
      {isLoading ? <p className="text-sm text-slate-500">Loading property details...</p> : isError || !listing ? <p role="alert" className="text-sm text-slate-500">Property details are unavailable. The listing may have been removed.</p> : <><div><h4 className="text-base font-bold text-slate-800">{listing.title || 'Property details'}</h4><span className="mt-2 inline-flex rounded-full bg-blue-50 px-3 py-1 text-xs font-bold text-blue-700">{listing.purpose === 'sale' ? 'For Sale' : listing.purpose === 'rent' ? 'For Rent' : 'Purpose not provided'}</span></div>{listing.images?.length > 0 && <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">{listing.images.map((image) => <img key={image.id} src={getImageUrl(image)} alt="Property" className="h-28 w-full rounded-lg border border-slate-200 object-cover" />)}</div>}<div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">{fields.map(([label, value]) => <Detail key={label} label={label} value={value} />)}</div><Detail label="Description" value={listing.about} /></>}
    </div>}
  </Modal>;
}

function Detail({ label, value }) {
  return <div className="min-w-0 rounded-lg border border-slate-100 bg-white p-3"><span className="block text-[11px] font-bold uppercase tracking-wide text-slate-400">{label}</span><span className="mt-1 block whitespace-pre-wrap break-words text-sm text-slate-700">{displayValue(value)}</span></div>;
}

export default function SaleReports() {
  const queryClient = useQueryClient();
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [status, setStatus] = useState('');
  const [propertyTypeId, setPropertyTypeId] = useState('');
  const [listingKind, setListingKind] = useState('');
  const [sort, setSort] = useState('newest');
  const [selectedReport, setSelectedReport] = useState(null);

  useEffect(() => {
    const timer = setTimeout(() => { setDebouncedSearch(search.trim()); setPage(1); }, 350);
    return () => clearTimeout(timer);
  }, [search]);

  const { data, isLoading, isFetching, isError, refetch } = useQuery({
    queryKey: ['adminSaleReports', page, limit, debouncedSearch, status, propertyTypeId, listingKind, sort],
    queryFn: async () => (await api.get('/admin/sale-reports', { params: { page, limit, search: debouncedSearch, status, propertyTypeId, listingKind, sort } })).data,
  });
  const { data: propertyTypes = [], isError: propertyTypesError } = useQuery({
    queryKey: ['adminReportPropertyTypes'],
    queryFn: async () => {
      const result = await propertyTypeService.getAll(1, 100);
      return result?.data?.items || [];
    },
  });
  const total = data?.totalItems ?? 0;
  const totalPages = Math.max(1, Math.ceil(total / limit));
  useEffect(() => { if (data && page > totalPages) setPage(totalPages); }, [data, page, totalPages]);

  const update = useMutation({
    mutationFn: ({ id, status: nextStatus }) => api.patch(`/admin/sale-reports/${id}`, { status: nextStatus }),
    onSuccess: (_, variables) => {
      toast.success(variables.status === 'reviewed' ? 'Report marked as reviewed' : 'Report dismissed');
      queryClient.invalidateQueries({ queryKey: ['adminSaleReports'] });
    },
    onError: (error) => toast.error(error.response?.data?.message || 'Could not update report'),
  });
  const resetFilters = () => { setSearch(''); setDebouncedSearch(''); setStatus(''); setPropertyTypeId(''); setListingKind(''); setSort('newest'); setPage(1); };

  return (
    <div className="-m-4 min-h-[calc(100vh-4rem)] bg-[#F8FAFC] p-4 font-sans sm:p-6">
      <div className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div><h1 className="text-2xl font-bold tracking-tight text-slate-900 sm:text-[28px]">Sale Reports &amp; Flags</h1><p className="mt-1 text-sm text-slate-500">Review and manage reports submitted for sale properties.</p></div>
        <button type="button" onClick={() => refetch()} disabled={isFetching} className="inline-flex items-center justify-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-50"><RefreshCw size={16} className={isFetching ? 'animate-spin' : ''} /> Refresh</button>
      </div>

      <div className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
        <div className="flex flex-col gap-4 border-b border-slate-100 p-4 sm:p-5">
          <div className="flex items-center gap-3"><span className="rounded-lg bg-blue-50 p-2.5 text-blue-600"><Flag size={19} /></span><div><h2 className="text-base font-bold text-slate-800">Reports List</h2><p className="text-xs text-slate-500">{isLoading ? 'Loading reports...' : `${total} ${total === 1 ? 'report' : 'reports'} found`}</p></div></div>
          <div className="flex flex-col gap-3 lg:flex-row lg:items-center">
            <div className="relative min-w-0 flex-1"><Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" /><input aria-label="Search reports" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search property, listing ID, reporter or reason" className={`${controlClass} w-full pl-9`} /></div>
            <div className="flex flex-wrap gap-3">
              <select aria-label="Filter by sale or rental type" className={controlClass} value={listingKind} onChange={(event) => { setListingKind(event.target.value); setPage(1); }}><option value="">All Sale / Rent Types</option><option value="sale">Sale</option><option value="rent">Rent</option><option value="short_stay">Short Stay</option><option value="long_stay">Long Stay</option></select>
              <select aria-label="Filter by property type" className={controlClass} value={propertyTypeId} onChange={(event) => { setPropertyTypeId(event.target.value); setPage(1); }}><option value="">{propertyTypesError ? 'Property types unavailable' : 'All Property Types'}</option>{propertyTypes.map((type) => <option key={type.id} value={type.id}>{type.name}</option>)}</select>
              <select aria-label="Filter by status" className={controlClass} value={status} onChange={(event) => { setStatus(event.target.value); setPage(1); }}><option value="">All Statuses</option><option value="open">Open</option><option value="reviewed">Reviewed</option><option value="dismissed">Dismissed</option></select>
              <select aria-label="Sort reports" className={controlClass} value={sort} onChange={(event) => { setSort(event.target.value); setPage(1); }}><option value="newest">Newest First</option><option value="oldest">Oldest First</option></select>
              <button type="button" onClick={resetFilters} className="rounded-lg border border-slate-200 px-3 py-2 text-sm font-semibold text-slate-600 hover:bg-slate-50">Reset</button>
            </div>
          </div>
        </div>

        {isLoading ? <div className="p-10 text-center text-sm text-slate-500"><RefreshCw size={16} className="mr-2 inline animate-spin" />Loading reports...</div> : isError ? <div role="alert" className="p-10 text-center text-sm text-red-700">Could not load reports. <button type="button" className="font-semibold underline" onClick={() => refetch()}>Try again</button></div> : data?.items?.length ? (
          <div className="overflow-x-auto"><table className="w-full min-w-[900px] text-left text-sm"><thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500"><tr><th className="px-5 py-3.5">Property</th><th className="px-5 py-3.5">Reason</th><th className="px-5 py-3.5">Reported By</th><th className="px-5 py-3.5">Date</th><th className="px-5 py-3.5">Status</th><th className="px-5 py-3.5">Actions</th></tr></thead><tbody className="divide-y divide-slate-100">{data.items.map((report) => <tr key={report.id} className="align-top hover:bg-slate-50/60"><td className="px-5 py-4"><p className="font-semibold text-slate-800">{report.listing?.title || 'Removed property'}</p><p className="mt-1 text-xs text-slate-400">{report.listing?.listingId || `Report #${report.id}`}</p>{report.listing?.purpose && <span className="mt-2 inline-flex rounded-full bg-blue-50 px-2 py-0.5 text-xs font-semibold text-blue-700">{report.listing.purpose === 'sale' ? 'For Sale' : report.listing.purpose === 'rent' ? 'For Rent' : report.listing.purpose}</span>}</td><td className="max-w-xs whitespace-normal break-words px-5 py-4 text-slate-700"><p>{report.reason}</p>{report.details && <p className="mt-1 text-xs text-slate-500">{report.details}</p>}</td><td className="px-5 py-4 text-slate-600">{report.reporter?.name || 'User'}</td><td className="whitespace-nowrap px-5 py-4 text-slate-600">{report.createdAt ? new Date(report.createdAt).toLocaleDateString() : '—'}</td><td className="px-5 py-4"><span className={`inline-flex rounded-full px-2.5 py-1 text-xs font-semibold capitalize ring-1 ring-inset ${statusStyles[report.status] || statusStyles.dismissed}`}>{report.status}</span></td><td className="px-5 py-4"><div className="flex flex-wrap gap-2"><button type="button" onClick={() => setSelectedReport(report)} className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-md border border-blue-200 px-3 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-50"><Eye size={14} /> View Details</button>{report.status === 'open' && <><button type="button" disabled={update.isPending} onClick={() => update.mutate({ id: report.id, status: 'reviewed' })} className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-md bg-blue-600 px-3 py-2 text-xs font-semibold text-white hover:bg-blue-700 disabled:opacity-50"><CheckCircle2 size={14} /> Mark reviewed</button><button type="button" disabled={update.isPending} onClick={() => update.mutate({ id: report.id, status: 'dismissed' })} className="inline-flex items-center gap-1.5 rounded-md border border-slate-200 px-3 py-2 text-xs font-semibold text-slate-600 hover:bg-slate-50 disabled:opacity-50"><XCircle size={14} /> Dismiss</button></>}</div></td></tr>)}</tbody></table></div>
        ) : <div className="p-12 text-center"><Flag size={24} className="mx-auto text-slate-300" /><p className="mt-3 text-sm font-semibold text-slate-700">No reports found</p><p className="mt-1 text-xs text-slate-500">Try changing your search or filters.</p></div>}

        {!isLoading && !isError && <div className="flex flex-col gap-2 border-t border-slate-100 px-5 py-4 sm:flex-row sm:items-center sm:justify-between"><div className="flex flex-wrap items-center gap-3 text-sm text-slate-500"><span>Showing {total ? (page - 1) * limit + 1 : 0}–{Math.min(page * limit, total)} of {total}</span><label className="flex items-center gap-2">Rows <select aria-label="Rows per page" value={limit} onChange={(event) => { setLimit(Number(event.target.value)); setPage(1); }} className="rounded-md border border-slate-200 bg-white px-2 py-1 text-sm text-slate-700"><option value={10}>10</option><option value={20}>20</option><option value={50}>50</option></select></label></div><Pagination currentPage={page} totalPages={totalPages} onPageChange={setPage} disabled={isFetching} /></div>}
      </div>
      <ReportDetails report={selectedReport} onClose={() => setSelectedReport(null)} />
    </div>
  );
}
