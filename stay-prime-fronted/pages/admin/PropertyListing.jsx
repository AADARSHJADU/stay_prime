import React, { useState, useMemo, useEffect } from "react";
import { createPortal } from "react-dom";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useQueryClient } from "@tanstack/react-query";
import envConfig from "../../config/env";
import api from "../../api/services/api";

const PrivateSaleDocuments = ({ listingId }) => {
  const [documents, setDocuments] = useState([]);
  const [error, setError] = useState('');
  useEffect(() => {
    let active = true;
    setDocuments([]); setError('');
    api.get(`/admin/listings/${listingId}/sale-documents`).then((response) => { if (active) setDocuments(response.data || []); }).catch(() => { if (active) setError('Could not load private documents'); });
    return () => { active = false; };
  }, [listingId]);
  const download = async (doc) => {
    try {
      const blob = await api.get(`/admin/listings/${listingId}/sale-documents/${doc.id}`, { responseType: 'blob' });
      const url = URL.createObjectURL(blob); const anchor = document.createElement('a'); anchor.href = url; anchor.download = doc.originalName; anchor.click(); setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch { setError('Could not download document'); }
  };
  return <section className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn"><h3 className="text-sm font-extrabold text-slate-400 uppercase tracking-wider">Private Authority Documents</h3><p className="mt-1 text-xs font-medium text-slate-500">Only administrators can access these files.</p>{error && <p role="alert" className="mt-3 text-xs text-red-600">{error}</p>}{!documents.length && !error && <p className="mt-4 rounded-md bg-slate-50 p-4 text-xs text-slate-500">No documents uploaded.</p>}{documents.map((doc) => <div key={doc.id} className="mt-3 flex flex-wrap items-center justify-between gap-3 rounded-md border border-slate-100 bg-slate-50 p-3"><span className="break-all text-xs font-semibold text-slate-700">{doc.originalName}</span><button type="button" onClick={() => download(doc)} className="rounded-md border border-blue-200 bg-white px-3 py-2 text-xs font-bold text-blue-600 hover:bg-blue-50">Download</button></div>)}</section>;
};
import {
  Search,
  Download,
  Calendar,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Eye,
  MessageSquare,
  MoreVertical,
  X,
  Mail,
  Phone,
  CheckCircle,
  AlertCircle,
  Trash2,
  SlidersHorizontal,
  Upload,
  BookOpen,
  Check,
  XCircle,
  RotateCw,
  Maximize2,
  ArrowLeft,
  MapPin,
  UploadCloud,
  Home,
  Plus,
  Star,
  EyeOff,
  UserCheck,
  TrendingUp,
  Copy,
  Zap
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import { useGetAdminListings, useGetAdminListingStats, useToggleFeaturedListing, useToggleTrendingListing, useApproveListing, useRejectListing, useDeleteListing } from "../../hooks/queries/useAdminListings";
import Pagination from "../../components/common/Pagination";
import TableSkeleton from "../../components/common/TableSkeleton";
import DeleteConfirmModal from "../../components/common/DeleteConfirmModal";
import { usePropertyAttributesData } from "../../hooks/usePropertyAttributesData";
import useDebounce from "../../hooks/useDebounce";
import { formatFurnishing } from "../../utils/propertyUtils";


const getTimelineForProperty = (prop) => {
  if (!prop) return [];
  const submittedOn = prop.postedOn;
  const time = prop.postedTime;

  const timeline = [
    {
      title: "Property Listing Created",
      date: `${submittedOn} ${time}`,
      user: prop.landlord.name,
      type: "user",
      desc: "Landlord created listing and uploaded photos."
    },
    {
      title: "Verification Proofs Uploaded",
      date: `${submittedOn} ${time}`,
      user: "System",
      type: "system",
      desc: "Ownership Certificate, Utility Bill, and Layout Blueprint uploaded."
    }
  ];

  if (prop.status === "Active") {
    timeline.push({
      title: "Property Approved & Published",
      date: `${submittedOn} 04:15 PM`,
      user: "Super Admin",
      type: "admin",
      desc: "Property successfully verified and published to platform search."
    });
  } else if (prop.status === "Rejected") {
    timeline.push({
      title: "Rejected by Moderation",
      date: `${submittedOn} 05:20 PM`,
      user: "Neha Admin",
      type: "admin",
      desc: "Listing rejected due to mismatch in ownership document name."
    });
  } else if (prop.status === "Reported") {
    timeline.push({
      title: "Flagged by Users",
      date: `${submittedOn} 11:30 AM`,
      user: "User Community",
      type: "system",
      desc: "3 users reported the listing for misleading pricing. Suspended pending review."
    });
  }

  return timeline;
};

const PropertyListing = () => {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [searchParams, setSearchParams] = useSearchParams();

  // Pagination state — server-side
  const [currentPage, setCurrentPage] = useState(1);
  const pageLimit = 10;

  // Filters State — declare BEFORE hook so hook can use them
  const [tabFilter, setTabFilter] = useState("All Listings");
  const [typeFilter, setTypeFilter] = useState("All Types");
  const [furnishingFilter, setFurnishingFilter] = useState("all");
  const [statusFilter, setStatusFilter] = useState("All Status");
  const [amenitiesFilter, setAmenitiesFilter] = useState([]);
  const [isAmenitiesDropdownOpen, setIsAmenitiesDropdownOpen] = useState(false);
  const [stayTypeFilter, setStayTypeFilter] = useState("all");
  const [saleStatusFilter, setSaleStatusFilter] = useState('');
  const [sellerTypeFilter, setSellerTypeFilter] = useState('');
  const [visibilityFilter, setVisibilityFilter] = useState('');
  const [saleCategoryFilter, setSaleCategoryFilter] = useState('');
  const purposeFilter = ['rent', 'sale'].includes(searchParams.get('purpose')) ? searchParams.get('purpose') : 'all';

  const { propertyTypes, listingTypes, amenities } = usePropertyAttributesData();

  useEffect(() => {
    setTabFilter('All Listings');
    setStayTypeFilter('all');
    setFurnishingFilter('all');
    setSaleStatusFilter('');
    setSellerTypeFilter('');
    setVisibilityFilter('');
    setSaleCategoryFilter('');
    setCurrentPage(1);
  }, [purposeFilter]);

  const [searchQuery, setSearchQuery] = useState("");
  const debouncedSearchQuery = useDebounce(searchQuery, 500);

  const [sortBy, setSortBy] = useState("Newest First");
  const [checkedProperties, setCheckedProperties] = useState(new Set());
  const [openDropdownId, setOpenDropdownId] = useState(null);
  const [actionPosition, setActionPosition] = useState({ top: 0, left: 0 });
  useEffect(() => {
    if (!openDropdownId) return;
    const close = () => setOpenDropdownId(null);
    window.addEventListener('scroll', close, true);
    window.addEventListener('resize', close);
    return () => { window.removeEventListener('scroll', close, true); window.removeEventListener('resize', close); };
  }, [openDropdownId]);
  const [bulkDropdownOpen, setBulkDropdownOpen] = useState(false);

  // Rejection Modal State
  const [rejectModalOpen, setRejectModalOpen] = useState(false);
  const [rejectProperty, setRejectProperty] = useState(null);
  const [rejectReason, setRejectReason] = useState("");

  // Deletion Modal State
  const [deleteModalOpen, setDeleteModalOpen] = useState(false);
  const [deleteProperty, setDeleteProperty] = useState(null);
  const [deleteReason, setDeleteReason] = useState("");

  // Server-side: pass search + status + page to the API
  const statusParam = tabFilter === "All Listings" ? undefined
    : tabFilter === "Pending Approval" ? "pending"
      : tabFilter === "Active" ? "approved"
        : tabFilter === "Rejected" ? "rejected"
          : tabFilter === "Deleted" ? "deleted"
            : tabFilter === "Booked" ? "booked"
            : undefined;

  const isFeaturedParam = tabFilter === "Featured" ? true : undefined;
  const isTrendingParam = tabFilter === "Trending" ? true : undefined;
  const isBoostedParam = tabFilter === "Boosted" ? true : undefined;

  const { data: adminListingsResponse, isLoading, isFetching } = useGetAdminListings({
    search: debouncedSearchQuery || undefined,
    status: statusParam,
    purpose: purposeFilter !== 'all' ? purposeFilter : undefined,
    saleStatus: purposeFilter === 'sale' ? saleStatusFilter || undefined : undefined,
    sellerType: purposeFilter === 'sale' ? sellerTypeFilter || undefined : undefined,
    visibility: purposeFilter === 'sale' ? visibilityFilter || undefined : undefined,
    listingTypeId: purposeFilter === 'sale' ? saleCategoryFilter || undefined : undefined,
    isFeatured: isFeaturedParam,
    isTrending: isTrendingParam,
    isBoosted: isBoostedParam,
    amenities: amenitiesFilter.length > 0 ? amenitiesFilter.join(',') : undefined,
    stayType: purposeFilter !== 'sale' && stayTypeFilter !== "all" ? stayTypeFilter : undefined,
    furnishingStatus: purposeFilter !== 'sale' && furnishingFilter !== "all" ? furnishingFilter : undefined,
    propertyType: typeFilter !== "All Types" ? typeFilter : undefined,
    sortBy,
    page: currentPage,
    limit: pageLimit
  });

  const { data: statsData } = useGetAdminListingStats(purposeFilter === 'all' ? undefined : purposeFilter);

  const toggleFeaturedMutation = useToggleFeaturedListing();
  const toggleTrendingMutation = useToggleTrendingListing();
  const approveListingMutation = useApproveListing();
  const rejectListingMutation = useRejectListing();
  const deleteListingMutation = useDeleteListing();

  // Pagination meta from server
  const pagination = adminListingsResponse?.pagination ?? { totalItems: 0, totalPages: 0, currentPage: 1 };

  // Local optimistic mutation overrides (for approve/reject/feature/delete without refetch)
  const [localMutations, setLocalMutations] = useState({});  // { [listingId]: { status, featured, ... } }
  const [deletedIds, setDeletedIds] = useState(new Set());

  // Compute propertiesList DIRECTLY from query data — no useEffect needed
  const propertiesList = useMemo(() => {
    if (!adminListingsResponse?.items?.length) return [];

    // Get the base URL by stripping /uploads from the config (since rawImage starts with /uploads)
    const IMG_BASE = envConfig.uploadsUrl ? envConfig.uploadsUrl.replace(/\/uploads\/?$/, '') : 'http://localhost:7000';

    return adminListingsResponse.items
      .filter(item => !deletedIds.has(item.listingId))
      .map(item => {
        const statusMap = { approved: 'Active', pending: 'Pending', rejected: 'Rejected' };
        let displayStatus = statusMap[item.status] || (item.status ? (item.status.charAt(0).toUpperCase() + item.status.slice(1)) : 'Pending');

        if (item.isBooked) {
          displayStatus = 'Booked';
        }

        // If deletedAt is set (soft deleted), override the status
        if (item.deletedAt) {
          displayStatus = 'Deleted';
        }

        const rawImage = item.images?.[0]?.imageUrl;
        const imageUrl = rawImage
          ? (rawImage.startsWith('http') ? rawImage : `${IMG_BASE}${rawImage}`)
          : 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=600&q=80';

        const rawAvatar = item.owner?.profilePicUrl;
        const avatarUrl = rawAvatar
          ? (rawAvatar.startsWith('http') ? rawAvatar : `${IMG_BASE}${rawAvatar}`)
          : `https://ui-avatars.com/api/?name=${encodeURIComponent(item.owner?.name || 'U')}&background=random`;

        const allImages = [...(item.images || [])].sort((a, b) => Number(b.isMain) - Number(a.isMain) || (a.sortOrder ?? 0) - (b.sortOrder ?? 0)).map(img => {
          const rawUrl = img.imageUrl;
          return rawUrl ? (rawUrl.startsWith('http') ? rawUrl : `${IMG_BASE}${rawUrl}`) : null;
        }).filter(Boolean);

        const base = {
          id: item.listingId,
          rawId: item.id,
          purpose: item.purpose,
          isActive: item.isActive,
          saleStatus: item.saleStatus,
          sellerType: item.sellerType,
          landUseType: item.landUseType,
          roadAccess: item.roadAccess,
          utilities: item.utilities,
          titleSurveyInfo: item.titleSurveyInfo,
          videoUrl: item.videoUrl,
          bedrooms: item.bedrooms,
          title: item.title || 'Untitled Property',
          description: item.about || 'No description provided.',
          image: imageUrl,
          allImages: allImages,
          city: item.city?.trim() || 'Unknown',
          address1: item.address1,
          address2: item.address2,
          state: item.state,
          pincode: item.pincode,
          country: item.country,
          latitude1: item.latitude1,
          longitude1: item.longitude1,
          latitude2: item.latitude2,
          longitude2: item.longitude2,
          rentPriceUnit: item.rentPriceUnit,
          location: `${item.city?.trim() || ''}, ${item.state || ''} ${item.country || ''}`,
          propertyType: {
            name: item.propertyType?.name || 'Unknown',
            icon: item.propertyType?.icon || 'https://cdn-icons-png.flaticon.com/512/1946/1946488.png'
          },
          listingType: {
            name: item.listingType?.name || 'Unknown',
            icon: item.listingType?.icon || 'https://cdn-icons-png.flaticon.com/512/1946/1946488.png'
          },
          stayType: item.purpose === 'sale' ? `For Sale · ${(item.saleStatus || 'for_sale').replaceAll('_', ' ')}` : item.stayType === 'short_stay' ? 'Short Stay' : item.stayType === 'long_stay' ? 'Long Stay' : (item.stayType || 'Unknown'),
          furnishing: formatFurnishing(item.furnishingStatus),
          subscription: 'Standard',
          verificationStatus: item.owner?.isVerified === 'approved' ? 'Verified' : 'Unverified',
          priceVal: Number(item.purpose === 'sale' ? item.salePrice : item.rentPrice || 0),
          price: item.purpose === 'sale' ? `${item.currency || 'XAF'} ${Number(item.salePrice || 0).toLocaleString()}` : `XAF ${Number(item.rentPrice || 0).toLocaleString()} /${({ per_day: 'day', per_week: 'week', per_month: 'month', per_year: 'year' })[item.rentPriceUnit] || 'month'}`,
          securityDeposit: item.securityDeposit != null ? `XAF ${Number(item.securityDeposit).toLocaleString()}` : 'Not provided',
          availableFrom: item.availableFrom ? new Date(item.availableFrom).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : 'Not provided',
          status: displayStatus,
          approvalStatus: item.status,
          rejectionReason: item.rejectionReason || '',
          featured: item.isFeatured || false,
          trending: item.isTrending || false,
          isBoosted: item.isBoosted || false,
          isActivelyBoosted: item.isActivelyBoosted !== undefined ? Boolean(item.isActivelyBoosted) : Boolean(item.boostExpiresAt && new Date(item.boostExpiresAt) > new Date()),
          boostStartedAt: item.boostStartedAt || null,
          boostExpiresAt: item.boostExpiresAt || null,
          boostPlanName: item.boostPlan?.name || null,
          views: item.viewsCount || 0,
          reviewsCount: item.reviewsCount || 0,
          favCount: item.favCount || 0,
          reviews: item.reviews || [],
          postedOn: new Date(item.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
          postedTime: new Date(item.createdAt).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }),
          landlord: {
            name: item.owner?.name || 'Unknown',
            avatar: avatarUrl,
            verified: item.owner?.isVerified === 'approved',
            email: item.owner?.email || 'N/A',
            phone: item.owner?.mobile || 'N/A',
            address: 'N/A',
            joined: new Date(item.owner?.createdAt || new Date()).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
            totalListings: item.owner?.totalListings || 0,
            subscription: item.owner?.subscription || 'No Active Boost'
          },
          docs: [],
          details: {
            bhk: item.roomDetails || 'N/A',
            bathrooms: item.bathrooms ?? 'Not provided',
            area: item.propertyArea != null ? `${item.propertyArea} ${item.propertyUnit || ''}` : 'Not provided',
            amenities: (() => {
              try {
                return Array.isArray(item.amenityIds) ? item.amenityIds : (typeof item.amenityIds === 'string' ? JSON.parse(item.amenityIds) : []);
              } catch (e) {
                return [];
              }
            })()
          }
        };

        // Apply any local optimistic overrides
        const mutation = localMutations[item.listingId];
        return mutation ? { ...base, ...mutation } : base;
      });
  }, [adminListingsResponse, localMutations, deletedIds]);

  // Keep selected property updated — pick first item when nothing selected
  const [selectedProperty, setSelectedProperty] = useState(null);
  useEffect(() => {
    if (!selectedProperty && propertiesList.length > 0) {
      setSelectedProperty(propertiesList[0]);
    }
  }, [propertiesList]);

  // UI state
  const [isReviewMode, setIsReviewMode] = useState(false);
  const [activeReviewImageIndex, setActiveReviewImageIndex] = useState(0);

  useEffect(() => {
    if (selectedProperty) setActiveReviewImageIndex(0);
  }, [selectedProperty?.id]);

  const [reviewTab, setReviewTab] = useState("Information"); // Information, Documents, Timeline
  const [rotationAngles, setRotationAngles] = useState([0, 0, 0]);
  const [lightboxOpen, setLightboxOpen] = useState(false);
  const [activeLightboxImg, setActiveLightboxImg] = useState("");
  const [checklist, setChecklist] = useState([]);
  const [adminNotes, setAdminNotes] = useState("");

  // Reset to page 1 whenever server-side filters change
  useEffect(() => {
    setCurrentPage(1);
  }, [debouncedSearchQuery, tabFilter, typeFilter, amenitiesFilter, stayTypeFilter, furnishingFilter, sortBy, purposeFilter, saleStatusFilter, sellerTypeFilter, visibilityFilter, saleCategoryFilter]);

  // Sync state modifications when selectedProperty changes
  useEffect(() => {
    if (selectedProperty) {
      setRotationAngles([0, 0, 0]);
      setAdminNotes(selectedProperty.description || "");

      if (selectedProperty.status === "Active") {
        setChecklist([
          { id: 1, label: "Title deed matches landlord info", verified: true },
          { id: 2, label: "Price lies in reasonable range", verified: true },
          { id: 3, label: "Amenities are true to details", verified: true },
          { id: 4, label: "Photos match Google street-view", verified: true },
          { id: 5, label: "Utility details are verified", verified: true }
        ]);
      } else {
        setChecklist([
          { id: 1, label: "Title deed matches landlord info", verified: true },
          { id: 2, label: "Price lies in reasonable range", verified: true },
          { id: 3, label: "Amenities are true to details", verified: false },
          { id: 4, label: "Photos match Google street-view", verified: false },
          { id: 5, label: "Utility details are verified", verified: false }
        ]);
      }
    }
  }, [selectedProperty]);

  const handleToggleChecklistItem = (id) => {
    setChecklist(prev => prev.map(item => {
      if (item.id === id) {
        const nextVerified = !item.verified;
        if (nextVerified) {
          toast.success(`"${item.label}" verified successfully!`, {
            style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
          });
        } else {
          toast.error(`"${item.label}" marked for review.`, {
            style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
          });
        }
        return { ...item, verified: nextVerified };
      }
      return item;
    }));
  };

  const handleRotateCard = (index) => {
    setRotationAngles(prev => {
      const next = [...prev];
      next[index] = (next[index] + 90) % 360;
      return next;
    });
    toast.success("Document image rotated 90°", {
      duration: 800,
      style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
    });
  };

  // Tabs stats counts matching image (fetch from backend stats)
  const stats = useMemo(() => {
    if (!statsData) return { all: 0, active: 0, pending: 0, rejected: 0, featured: 0, trending: 0 };
    return {
      all: statsData.all || 0,
      active: statsData.active || 0,
      pending: statsData.pending || 0,
      rejected: statsData.rejected || 0,
      featured: statsData.featured || 0,
      trending: statsData.trending || 0,
      deleted: statsData.deleted || 0,
      booked: statsData.booked || 0,
    };
  }, [statsData]);

  // filteredProperties — server already handles status/city/type filtering,
  // so here we only apply purely local filters (furnishing, price, subscription, search, sort)
  const filteredProperties = useMemo(() => {
    return propertiesList
      .filter((prop) => {
        // Safe search filter — guard against null values
        const search = searchQuery.toLowerCase();
        const matchSearch = !search ||
          (prop.title || '').toLowerCase().includes(search) ||
          (prop.id || '').toLowerCase().includes(search) ||
          (prop.landlord?.name || '').toLowerCase().includes(search) ||
          (prop.location || '').toLowerCase().includes(search);

        // Amenities filter (local only, array of IDs)
        const matchAmenities = amenitiesFilter.length === 0 || amenitiesFilter.every(id => prop.details.amenities.includes(id));

        return matchSearch && matchAmenities;
      });
  }, [propertiesList, amenitiesFilter, searchQuery]);

  // Checkbox handlers
  const handleCheckAll = (e) => {
    if (e.target.checked) {
      setCheckedProperties(new Set(filteredProperties.map((p) => p.id)));
    } else {
      setCheckedProperties(new Set());
    }
  };

  const handleCheckProperty = (id) => {
    const next = new Set(checkedProperties);
    if (next.has(id)) {
      next.delete(id);
    } else {
      next.add(id);
    }
    setCheckedProperties(next);
  };

  // Actions
  // Actions
  const handleApprove = (prop) => {
    // Optimistic UI Update
    setLocalMutations(prev => ({ ...prev, [prop.id]: { ...prev[prop.id], status: 'Active' } }));
    if (selectedProperty?.id === prop.id) setSelectedProperty(p => ({ ...p, status: 'Active' }));

    // API Call
    approveListingMutation.mutate(prop.rawId || prop.id, { onSuccess: () => { setSelectedProperty(current => current?.id === prop.id ? { ...current, approvalStatus: 'approved' } : current); } });
  };

  const handleReject = (prop) => {
    setRejectProperty(prop);
    setRejectReason("");
    setRejectModalOpen(true);
  };

  const submitReject = () => {
    if (!rejectReason.trim()) {
      toast.error("Please provide a reason for rejection.");
      return;
    }

    // Optimistic UI Update
    setLocalMutations(prev => ({ ...prev, [rejectProperty.id]: { ...prev[rejectProperty.id], status: 'Rejected' } }));
    if (selectedProperty?.id === rejectProperty.id) setSelectedProperty(p => ({ ...p, status: 'Rejected' }));

    // API Call
    rejectListingMutation.mutate({ id: rejectProperty.rawId || rejectProperty.id, reason: rejectReason.trim() });

    setRejectModalOpen(false);
    setRejectProperty(null);
    setRejectReason("");
  };

  const handleDeleteProperty = (prop) => {
    setDeleteProperty(prop);
    setDeleteReason("");
    setDeleteModalOpen(true);
  };

  const submitDelete = () => {
    // Optimistic UI Update - Mark as deleted
    setLocalMutations(prev => ({ ...prev, [deleteProperty.id]: { ...prev[deleteProperty.id], deletedAt: new Date().toISOString(), status: 'Deleted' } }));
    if (selectedProperty?.id === deleteProperty.id) setSelectedProperty(p => ({ ...p, deletedAt: new Date().toISOString(), status: 'Deleted' }));

    // API Call
    deleteListingMutation.mutate(deleteProperty.rawId || deleteProperty.id);

    setDeleteModalOpen(false);
    setDeleteProperty(null);
    setDeleteReason("");
  };

  const handleResetFilters = () => {
    setSearchQuery("");
    setTypeFilter("All Types");
    setFurnishingFilter("all");
    setSortBy("Newest First");
    toast.success("Filters reset successfully!");
  };



  // Bulk Actions
  const handleBulkApprove = () => {
    if (checkedProperties.size === 0) { toast.error('Please select checkboxes to apply bulk actions!'); return; }
    const updates = {};
    checkedProperties.forEach(id => { updates[id] = { ...localMutations[id], status: 'Active' }; });
    setLocalMutations(prev => ({ ...prev, ...updates }));
    setCheckedProperties(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Successfully approved ${checkedProperties.size} listings!`, { icon: '✅' });
  };

  const handleBulkReject = () => {
    if (checkedProperties.size === 0) { toast.error('Please select checkboxes to apply bulk actions!'); return; }
    const reason = window.prompt(`Please enter reject details for ${checkedProperties.size} selected properties:`, 'Ownership document issue');
    if (reason === null) return;
    const updates = {};
    checkedProperties.forEach(id => { updates[id] = { ...localMutations[id], status: 'Rejected' }; });
    setLocalMutations(prev => ({ ...prev, ...updates }));
    setCheckedProperties(new Set());
    setBulkDropdownOpen(false);
    toast.error(`Declined ${checkedProperties.size} selected properties.`, { icon: '❌' });
  };

  const handleBulkFeature = () => {
    if (checkedProperties.size === 0) { toast.error('Please select checkboxes to apply bulk actions!'); return; }
    const updates = {};
    checkedProperties.forEach(id => { updates[id] = { ...localMutations[id], featured: true }; });
    setLocalMutations(prev => ({ ...prev, ...updates }));
    setCheckedProperties(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Featured ${checkedProperties.size} selected properties!`, { icon: '⭐' });
  };

  const handleBulkDelete = () => {
    if (checkedProperties.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    if (window.confirm(`Are you sure you want to delete ${checkedProperties.size} selected property listings?`)) {
      setDeletedIds(prev => new Set([...prev, ...checkedProperties]));
      setCheckedProperties(new Set());
      setBulkDropdownOpen(false);
      toast.success("Selected properties deleted successfully.");
    }
  };

  // Export Listings CSV
  const handleExportListings = () => {
    let csvContent = "data:text/csv;charset=utf-8,";
    csvContent += "Property ID,Title,City,Location,Type,Price,Status,Featured,Views,Posted On,Landlord\n";

    filteredProperties.forEach((p) => {
      const row = `"${p.id}","${p.title}","${p.city}","${p.location}","${p.propertyType}","${p.price}","${p.status}","${p.featured ? "Yes" : "No"}","${p.views}","${p.postedOn} ${p.postedTime}","${p.landlord.name}"`;
      csvContent += row + "\n";
    });

    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `property_listings_export_${new Date().toISOString().split("T")[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    toast.success("CSV export downloaded successfully!", { icon: "📥" });
  };

  const renderModals = () => (
    <>
      {/* REJECT MODAL */}
      {rejectModalOpen && (
        <div className="fixed inset-0 bg-[#0F172A]/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="bg-white rounded-lg shadow-xl w-full max-w-md overflow-hidden animate-slideIn">
            <div className="flex items-center justify-between px-5 py-4 border-b border-slate-100">
              <h3 className="text-base font-bold text-slate-800">Reject Property</h3>
              <button
                onClick={() => {
                  setRejectModalOpen(false);
                  setRejectProperty(null);
                  setRejectReason("");
                }}
                className="text-slate-400 hover:text-slate-600 transition-colors p-1"
              >
                <X size={18} />
              </button>
            </div>
            <div className="p-5">
              <p className="text-sm font-semibold text-slate-600 mb-3">
                Please provide a reason for declining <span className="text-slate-800">"{rejectProperty?.title}"</span>. This will be sent to the landlord.
              </p>
              <textarea
                value={rejectReason}
                onChange={(e) => setRejectReason(e.target.value)}
                placeholder="e.g. Incomplete ownership proofs, low quality images..."
                className="w-full bg-slate-50 border border-slate-200 rounded-md p-3 text-sm font-semibold text-slate-700 outline-none focus:border-blue-500 focus:bg-white transition-all resize-none h-28"
              ></textarea>
            </div>
            <div className="px-5 py-4 border-t border-slate-100 flex items-center justify-end gap-3 bg-slate-50/50">
              <button
                onClick={() => {
                  setRejectModalOpen(false);
                  setRejectProperty(null);
                  setRejectReason("");
                }}
                className="px-4 py-2 text-xs font-bold text-slate-600 bg-white border border-slate-200 hover:bg-slate-50 rounded-md transition-colors cursor-pointer"
              >
                Cancel
              </button>
              <button
                onClick={submitReject}
                className="px-4 py-2 text-xs font-bold text-white bg-red-600 hover:bg-red-700 rounded-md transition-colors cursor-pointer"
              >
                Confirm Rejection
              </button>
            </div>
          </div>
        </div>
      )}

      {/* DELETE MODAL */}
      <DeleteConfirmModal
        isOpen={deleteModalOpen}
        onClose={() => {
          setDeleteModalOpen(false);
          setDeleteProperty(null);
          setDeleteReason("");
        }}
        onConfirm={submitDelete}
        title="Delete Property"
        message={`Are you sure you want to delete "${deleteProperty?.title}"? This action cannot be undone.`}
        isLoading={deleteListingMutation.isPending || deleteListingMutation.isLoading}
      />
    </>
  );

  // Sub-view Details Page
  if (isReviewMode && selectedProperty) {
    const timeline = getTimelineForProperty(selectedProperty);

    return (
      <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-slate-50">
        <Toaster position="top-right" />

        {/* HEADER SECTION */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
          <div>
            <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Property Listings Review</h1>
            <p className="text-sm text-[#64748B] mt-1 flex items-center gap-1.5 font-semibold">
              <span className="text-[#2563EB] hover:underline cursor-pointer" onClick={() => setIsReviewMode(false)}>Properties</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#64748B]">Review Listing</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#1E293B] font-bold">{selectedProperty.id}</span>
            </p>
          </div>

          <button
            onClick={() => setIsReviewMode(false)}
            className="flex items-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all shadow-xs cursor-pointer"
          >
            <ArrowLeft size={16} />
            <span>Back to Listings</span>
          </button>
        </div>

        {/* MAIN CONTAINER */}
        <div className="bg-white border border-[#E2E8F0] rounded-xl p-6 md:p-8 shadow-3xs w-full min-w-0">

          {/* PENDING ALERT BANNER */}
          {selectedProperty.status === "Pending" && (
            <div className="mb-6 bg-amber-50 border border-amber-200 rounded-lg p-4 flex items-start sm:items-center gap-4 shadow-3xs animate-fadeIn">
              <div className="p-2 bg-amber-100 text-amber-600 rounded-full shrink-0">
                <AlertCircle size={20} strokeWidth={2.5} />
              </div>
              <div>
                <h4 className="text-sm font-extrabold text-amber-900">Pending Approval</h4>
                <p className="text-xs font-semibold text-amber-700 mt-0.5">This listing requires your review. Please verify all details and compliance proofs before approving.</p>
              </div>
            </div>
          )}

          {/* REJECTED ALERT BANNER */}
          {selectedProperty.status === "Rejected" && (
            <div className="mb-6 bg-red-50 border border-red-200 rounded-lg p-4 flex items-start sm:items-center gap-4 shadow-3xs animate-fadeIn">
              <div className="p-2 bg-red-100 text-red-600 rounded-full shrink-0">
                <XCircle size={20} strokeWidth={2.5} />
              </div>
              <div>
                <h4 className="text-sm font-extrabold text-red-900">Listing Rejected</h4>
                <p className="text-xs font-semibold text-red-700 mt-0.5">
                  <span className="font-bold">Reason:</span> {selectedProperty.rejectionReason || 'No reason provided.'}
                </p>
              </div>
            </div>
          )}

          {/* DELETED ALERT BANNER */}
          {selectedProperty.status === "Deleted" && (
            <div className="mb-6 bg-slate-100 border border-slate-300 rounded-lg p-4 flex items-start sm:items-center gap-4 shadow-3xs animate-fadeIn">
              <div className="p-2 bg-slate-200 text-slate-600 rounded-full shrink-0">
                <Trash2 size={20} strokeWidth={2.5} />
              </div>
              <div>
                <h4 className="text-sm font-extrabold text-slate-800">Listing Deleted</h4>
                <p className="text-xs font-semibold text-slate-600 mt-0.5">
                  This listing has been deleted by an administrator and is no longer visible to users.
                </p>
              </div>
            </div>
          )}

          {/* MAIN BODY SPLIT */}
          <div className="grid grid-cols-1 xl:grid-cols-3 gap-6 items-start w-full min-w-0">

            {/* LEFT 2 COLS */}
            <div className="xl:col-span-2 space-y-6 w-full min-w-0">
              <div className="space-y-6">
                {/* Property Banner & Intro */}
                <div className="bg-white rounded-md border border-[#E2E8F0] overflow-hidden shadow-3xs animate-fadeIn flex flex-col">
                  {/* All listing photos */}
                  <div className="w-full bg-slate-100 border-b border-[#E2E8F0]">
                    <div className="relative h-[260px] sm:h-[400px] overflow-hidden bg-slate-200">
                      <img src={selectedProperty.allImages?.[activeReviewImageIndex] || dummyPic} alt={selectedProperty.allImages?.length ? `${selectedProperty.title} photo ${activeReviewImageIndex + 1}` : 'No property photo available'} onError={(event) => { event.currentTarget.onerror = null; event.currentTarget.src = dummyPic; }} className="h-full w-full object-contain" />
                      {selectedProperty.allImages?.length > 0 && <span className="absolute right-3 bottom-3 rounded-md bg-slate-900/70 px-3 py-1.5 text-xs font-bold text-white">{activeReviewImageIndex + 1} / {selectedProperty.allImages.length}</span>}
                    </div>
                    {selectedProperty.allImages?.length ? <div className="bg-white p-4"><p className="mb-3 text-[10px] font-extrabold uppercase tracking-wider text-slate-400">All Photos ({selectedProperty.allImages.length})</p><div className="grid grid-cols-3 sm:grid-cols-4 md:grid-cols-6 gap-3">{selectedProperty.allImages.map((img, i) => <button type="button" key={`${img}-${i}`} onClick={() => setActiveReviewImageIndex(i)} aria-label={`View property photo ${i + 1}`} aria-pressed={activeReviewImageIndex === i} className={`aspect-square overflow-hidden rounded-lg border-2 transition-all ${activeReviewImageIndex === i ? 'border-blue-600 ring-2 ring-blue-100' : 'border-transparent hover:border-blue-300'}`}><img src={img} alt={`Property photo ${i + 1}`} onError={(event) => { event.currentTarget.onerror = null; event.currentTarget.src = dummyPic; }} className="h-full w-full object-cover" /></button>)}</div></div> : <p className="bg-white p-4 text-xs text-slate-500">No photos uploaded.</p>}
                  </div>

                  <div className="p-6">
                    <div className="flex items-start justify-between flex-wrap gap-4">
                      <div>
                        <div className="flex items-center gap-3">
                          <h2 className="text-2xl font-black text-[#0F172A] tracking-tight">{selectedProperty.title}</h2>
                          <span className={`px-2.5 py-1 text-[10px] font-black uppercase tracking-wider rounded-md ${selectedProperty.status === 'Active' ? 'bg-[#ECFDF5] text-[#10B981]' :
                            selectedProperty.status === 'Pending' ? 'bg-[#FFFBEB] text-[#F59E0B]' :
                              selectedProperty.status === 'Rejected' ? 'bg-[#FEF2F2] text-[#EF4444]' :
                                selectedProperty.status === 'Deleted' ? 'bg-slate-800 text-white' :
                                  'bg-slate-100 text-slate-500'
                            }`}>
                            {selectedProperty.status}
                          </span>
                        </div>
                        <p className="text-sm font-semibold text-[#64748B] mt-1.5 flex items-center gap-1.5">
                          <MapPin size={15} className="text-[#3b82f6]" />
                          <span>{selectedProperty.location}</span>
                        </p>
                      </div>
                      <div className="text-right">
                        <span className="text-2xl font-black text-[#2563EB]">{selectedProperty.price}</span>
                        <span className="block text-xs font-bold text-slate-400 mt-1 uppercase tracking-wider">{selectedProperty.stayType}</span>
                      </div>
                    </div>
                    <p className="text-sm font-medium text-slate-700 mt-5 leading-relaxed bg-[#F8FAFC] border border-slate-100 p-4 rounded-lg whitespace-pre-wrap break-words [overflow-wrap:anywhere]">
                      {selectedProperty.description}
                    </p>
                  </div>
                </div>

                {/* Additional Details Grid */}
                <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                  <h3 className="text-sm font-extrabold text-[#0F172A] mb-4 uppercase tracking-wider text-slate-400">Overview</h3>
                  <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-4">
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Property Type</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1 flex items-center gap-1.5">
                        {selectedProperty.propertyType && selectedProperty.propertyType.icon && (
                          <img src={selectedProperty.propertyType.icon.startsWith('http') ? selectedProperty.propertyType.icon : `${envConfig.apiUrl}${selectedProperty.propertyType.icon}`} alt="" className="w-3.5 h-3.5 object-contain" />
                        )}
                        {selectedProperty.propertyType?.name || 'Unknown'}
                      </span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Listing Type</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1 flex items-center gap-1.5">
                        {selectedProperty.listingType && selectedProperty.listingType.icon && (
                          <img src={selectedProperty.listingType.icon.startsWith('http') ? selectedProperty.listingType.icon : `${envConfig.apiUrl}${selectedProperty.listingType.icon}`} alt="" className="w-3.5 h-3.5 object-contain" />
                        )}
                        {selectedProperty.listingType?.name || 'Unknown'}
                      </span>
                    </div>

                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">{selectedProperty.purpose === 'sale' ? 'Sale Status' : 'Available From'}</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.purpose === 'sale' ? (selectedProperty.saleStatus || 'for_sale').replaceAll('_', ' ') : selectedProperty.availableFrom}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">{selectedProperty.purpose === 'sale' ? 'Seller Type' : 'Security Deposit'}</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.purpose === 'sale' ? (selectedProperty.sellerType || 'Not provided') : selectedProperty.securityDeposit}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Total Views</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.views} Views</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Favorites</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.favCount} Favorites</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Reviews</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.reviewsCount} Reviews</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-[10px] text-[#64748B] font-bold uppercase tracking-wider">Posted On</span>
                      <span className="text-sm font-bold text-[#1E293B] mt-1">{selectedProperty.postedOn}</span>
                    </div>
                  </div>
                </div>



                <section className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn space-y-4">
                  <h3 className="text-sm font-extrabold text-slate-400 uppercase tracking-wider">Address &amp; Location</h3>
                  <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">{[['Address Line 1', selectedProperty.address1], ['Address Line 2', selectedProperty.address2], ['City', selectedProperty.city], ['State / Region', selectedProperty.state], ['Postal Code', selectedProperty.pincode], ['Country', selectedProperty.country], ['Latitude', selectedProperty.latitude1], ['Longitude', selectedProperty.longitude1], ['Secondary Latitude', selectedProperty.latitude2], ['Secondary Longitude', selectedProperty.longitude2]].map(([label, value]) => <div key={label} className="rounded-md border border-slate-100 bg-slate-50 p-3"><span className="block text-[10px] font-bold uppercase tracking-wider text-slate-400">{label}</span><span className="mt-1 block break-words text-sm font-bold text-slate-800">{value !== null && value !== undefined && value !== '' ? value : 'Not provided'}</span></div>)}</div>
                </section>

                {selectedProperty.purpose === 'sale' && <>
                  <section className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn space-y-5">
                    <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4"><div><h3 className="text-sm font-extrabold text-slate-400 uppercase tracking-wider">Sale Details</h3><p className="mt-1 text-xs text-slate-500">Details provided by the seller</p></div>{selectedProperty.approvalStatus === 'approved' && <button type="button" className="rounded-md border border-slate-200 bg-white px-3 py-2 text-xs font-bold text-slate-700 hover:bg-slate-50" onClick={async () => { try { const isActive = !selectedProperty.isActive; await api.patch(`/admin/listings/${selectedProperty.rawId}/sale-visibility`, { isActive }); setSelectedProperty((previous) => ({ ...previous, isActive })); queryClient.invalidateQueries({ queryKey: ['admin-listings'] }); toast.success(isActive ? 'Sale listing restored' : 'Sale listing suspended'); } catch (error) { toast.error(error.response?.data?.message || 'Could not update listing visibility'); } }}>{selectedProperty.isActive ? 'Suspend listing' : 'Restore listing'}</button>}</div>
                    <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">{[['Visibility', selectedProperty.isActive ? (selectedProperty.approvalStatus === 'approved' ? 'Visible' : 'Visible after approval') : 'Suspended'], ['Bedrooms', selectedProperty.bedrooms], ['Bathrooms', selectedProperty.details.bathrooms], ['Property Area', selectedProperty.details.area], ['Land Use', selectedProperty.landUseType], ['Road Access', selectedProperty.roadAccess], ['Utilities', (() => { const value = selectedProperty.utilities; if (Array.isArray(value)) return value.join(', '); try { const parsed = JSON.parse(value); return Array.isArray(parsed) ? parsed.join(', ') : ''; } catch { return ''; } })()]].map(([label, value]) => <div key={label} className="rounded-md border border-slate-100 bg-slate-50 p-3"><span className="block text-[10px] font-bold uppercase tracking-wider text-slate-400">{label}</span><span className="mt-1 block break-words text-sm font-bold text-slate-800">{value !== null && value !== undefined && value !== '' ? value : 'Not provided'}</span></div>)}</div>
                    {selectedProperty.titleSurveyInfo && <div><h4 className="text-xs font-bold text-slate-600">Title / Survey Information</h4><p className="mt-2 whitespace-pre-wrap break-words rounded-md border border-slate-100 bg-slate-50 p-3 text-sm text-slate-700">{selectedProperty.titleSurveyInfo}</p></div>}
                    {selectedProperty.videoUrl && <a href={selectedProperty.videoUrl} target="_blank" rel="noreferrer" className="inline-block text-xs font-bold text-blue-600 underline">Watch property video</a>}
                  </section>
                  <PrivateSaleDocuments listingId={selectedProperty.rawId} />
                </>}

                {/* Amenities */}
                <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                  <h3 className="text-sm font-extrabold text-[#0F172A] mb-4 uppercase tracking-wider text-slate-400">Amenities Uploaded</h3>
                  {selectedProperty.details.amenities.length === 0 && <p className="text-xs text-slate-500">No amenities selected.</p>}
                  <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
                    {selectedProperty.details.amenities.map((amenityId, i) => {
                      const amenityData = amenities?.find(a => String(a.id) === String(amenityId));
                      if (!amenityData) {
                        return <span key={amenityId} className="rounded-md border border-slate-100 bg-slate-50 px-3 py-2 text-xs font-semibold text-slate-500">Amenity #{amenityId}</span>;
                      }

                      const IMG_BASE = envConfig.uploadsUrl ? envConfig.uploadsUrl.replace(/\/uploads\/?$/, '') : 'http://localhost:7000';
                      const iconUrl = amenityData.icon ? (amenityData.icon.startsWith('http') ? amenityData.icon : `${IMG_BASE}${amenityData.icon}`) : null;

                      return (
                        <div key={i} className="flex items-center gap-2.5 px-3 py-2 bg-slate-50 border border-slate-100 rounded-md text-xs font-semibold text-slate-700 hover:border-slate-200 transition-colors">
                          {iconUrl ? (
                            <img src={iconUrl} alt={amenityData.name} className="w-4 h-4 object-contain opacity-70" />
                          ) : (
                            <CheckCircle size={15} className="text-[#16A34A] shrink-0" />
                          )}
                          <span className="truncate">{amenityData.name}</span>
                        </div>
                      );
                    })}
                  </div>
                </div>

                {/* Reviews List */}
                <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                  <h3 className="text-sm font-extrabold text-[#0F172A] mb-4 uppercase tracking-wider text-slate-400">Reviews ({selectedProperty.reviewsCount})</h3>
                  {selectedProperty.reviews && selectedProperty.reviews.length > 0 ? (
                    <div className="space-y-4">
                      {selectedProperty.reviews.map((review, i) => (
                        <div key={i} className="border-b border-slate-100 last:border-0 pb-4 last:pb-0">
                          <div className="flex items-center gap-3 mb-2">
                            <img
                              src={review.user?.profilePicUrl?.startsWith('http') ? review.user.profilePicUrl : (review.user?.profilePicUrl ? `${envConfig.uploadsUrl ? envConfig.uploadsUrl.replace(/\/uploads\/?$/, '') : 'http://localhost:7000'}${review.user.profilePicUrl}` : `https://ui-avatars.com/api/?name=${encodeURIComponent(review.user?.name || 'U')}&background=random`)}
                              alt={review.user?.name || 'User'}
                              className="w-8 h-8 rounded-full object-cover border border-slate-200"
                            />
                            <div>
                              <h4 className="text-xs font-bold text-slate-800">{review.user?.name || 'Anonymous'}</h4>
                              <div className="flex items-center gap-1 mt-0.5">
                                <Star size={10} className="fill-yellow-400 text-yellow-400" />
                                <span className="text-[10px] font-bold text-slate-600">{Number(review.rating).toFixed(1)}</span>
                              </div>
                            </div>
                          </div>
                          <p className="text-xs text-slate-600 font-semibold break-words whitespace-pre-wrap">{review.comment || 'No comment provided.'}</p>
                        </div>
                      ))}
                    </div>
                  ) : (
                    <div className="text-center py-6 bg-slate-50 border border-slate-100 rounded-lg">
                      <span className="text-xs font-semibold text-slate-500">No reviews yet for this listing.</span>
                    </div>
                  )}
                </div>

              </div>
            </div>

            {/* RIGHT 1 COL */}
            <div className="space-y-6 w-full min-w-0">
              {/* Listing ID Card */}
              <div className="bg-white rounded-md border border-[#E2E8F0] p-4 shadow-3xs animate-fadeIn flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3">
                <div className="flex flex-col items-start gap-1.5">
                  <h3 className="text-[10px] font-extrabold text-[#64748B] uppercase tracking-wider mb-0.5">Listing ID</h3>
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="text-sm font-black text-[#0F172A]">{selectedProperty.id}</span>
                    <span className={`px-2 py-0.5 text-[10px] font-black uppercase tracking-wider rounded-md ${selectedProperty.stayType === 'Short Stay' ? 'bg-[#EFF6FF] text-[#2563EB]' : 'bg-[#FEF2F2] text-[#DC2626]'}`}>
                      {selectedProperty.stayType}
                    </span>
                    {selectedProperty.listingType && selectedProperty.listingType.name !== 'Unknown' && (
                      <span className="flex items-center gap-1.5 px-2 py-0.5 bg-[#F8FAFC] border border-[#E2E8F0] text-[#475569] text-[10px] font-black uppercase tracking-wider rounded-md">
                        {selectedProperty.listingType.icon && (
                          <img src={selectedProperty.listingType.icon.startsWith('http') ? selectedProperty.listingType.icon : `${envConfig.apiUrl}${selectedProperty.listingType.icon}`} alt="" className="w-3 h-3 object-contain" />
                        )}
                        {selectedProperty.listingType.name}
                      </span>
                    )}
                  </div>
                </div>
                <button
                  onClick={() => {
                    navigator.clipboard.writeText(selectedProperty.id);
                    toast.success("Listing ID copied to clipboard!");
                  }}
                  className="p-2 bg-[#F8FAFC] hover:bg-[#EFF6FF] border border-[#E2E8F0] hover:border-[#BFDBFE] text-[#64748B] hover:text-[#2563EB] rounded transition-all cursor-pointer"
                  title="Copy ID"
                >
                  <Copy size={16} />
                </button>
              </div>

              {/* Landlord Card */}
              <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                <h3 className="text-sm font-extrabold text-[#0F172A] mb-5 uppercase tracking-wider text-slate-400">Landlord Details</h3>
                <div className="flex items-center gap-4 mb-4">
                  <img
                    src={selectedProperty.landlord.avatar}
                    alt={selectedProperty.landlord.name}
                    className="w-14 h-14 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
                  />
                  <div className="flex flex-col min-w-0">
                    <span className="text-base font-extrabold text-[#1E293B] truncate flex items-center gap-1.5">
                      {selectedProperty.landlord.name}
                      <UserCheck size={14} className="text-[#16A34A] shrink-0" />
                    </span>
                    <span className="text-xs text-[#64748B] font-semibold mt-1 truncate">{selectedProperty.landlord.email}</span>
                  </div>
                </div>
                <div className="text-xs font-semibold text-[#64748B] border-t border-slate-100 pt-4 space-y-2.5">
                  <p className="flex items-center gap-2.5">
                    <Phone size={14} className="text-slate-400 shrink-0" />
                    <span className="text-[#334155]">{selectedProperty.landlord.phone}</span>
                  </p>
                  <p className="flex items-center gap-2.5">
                    <MapPin size={14} className="text-slate-400 shrink-0" />
                    <span className="text-[#334155]">{selectedProperty.landlord.address}</span>
                  </p>
                </div>

                <div className="mt-4 pt-4 border-t border-slate-100 grid grid-cols-2 gap-3">
                  <div className="bg-[#F8FAFC] border border-slate-100 rounded-md p-3 text-center">
                    <span className="block text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Total Listings</span>
                    <span className="block text-lg font-black text-[#0F172A]">{selectedProperty.landlord.totalListings}</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-slate-100 rounded-md p-3 text-center">
                    <span className="block text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Boost / Plan</span>
                    <span className="block text-[13px] font-bold text-[#2563EB] mt-1.5">{selectedProperty.landlord.subscription}</span>
                  </div>
                </div>
                {selectedProperty.isActivelyBoosted && (
                  <div className="mt-3 p-3 rounded-md bg-amber-50 border border-amber-200 flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2 text-amber-800 text-xs font-bold">
                      <Zap size={14} className="fill-amber-500 text-amber-500 shrink-0" />
                      <span>
                        Boosted{selectedProperty.boostPlanName ? ` (${selectedProperty.boostPlanName})` : ''}
                      </span>
                    </div>
                    <span className="text-[11px] font-semibold text-amber-700">
                      Until {new Date(selectedProperty.boostExpiresAt).toLocaleDateString()}
                    </span>
                  </div>
                )}
              </div>

              {/* Specifications Grid */}
              <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                <h3 className="text-sm font-extrabold text-[#0F172A] mb-4 uppercase tracking-wider text-slate-400">Specifications</h3>
                <div className="grid grid-cols-2 gap-4">
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md p-3 text-center">
                    <span className="text-[10px] text-[#64748B] font-bold block uppercase tracking-wider">{selectedProperty.purpose === 'sale' ? 'Bedrooms' : 'BHK / Type'}</span>
                    <span className="text-[13px] font-bold text-[#1E293B] mt-1.5 block">{selectedProperty.purpose === 'sale' ? (selectedProperty.bedrooms ?? 'Not provided') : selectedProperty.details.bhk}</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md p-3 text-center">
                    <span className="text-[10px] text-[#64748B] font-bold block uppercase tracking-wider">Bathrooms</span>
                    <span className="text-[13px] font-bold text-[#1E293B] mt-1.5 block">{selectedProperty.details.bathrooms}</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md p-3 text-center">
                    <span className="text-[10px] text-[#64748B] font-bold block uppercase tracking-wider">Super Area</span>
                    <span className="text-[13px] font-bold text-[#1E293B] mt-1.5 block">{selectedProperty.details.area}</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md p-3 text-center">
                    <span className="text-[10px] text-[#64748B] font-bold block uppercase tracking-wider">{selectedProperty.purpose === 'sale' ? 'Seller Type' : 'Furnishing'}</span>
                    <span className="text-[13px] font-bold text-[#1E293B] mt-1.5 block">{selectedProperty.purpose === 'sale' ? (selectedProperty.sellerType || 'Not provided') : selectedProperty.furnishing}</span>
                  </div>
                </div>
              </div>



            </div>

          </div>

          {/* BOTTOM ACTION BAR */}
          <div className="bg-white border border-[#E2E8F0] rounded-md p-4 mt-6 flex flex-col md:flex-row items-center justify-between gap-4 shadow-3xs animate-fadeIn">
            <div className="flex flex-col text-left shrink-0">
              <span className="text-xs font-bold text-[#1E293B]">Listing ID: {selectedProperty.id}</span>
              <span className="text-[10px] text-[#94A3B8] font-bold mt-1">Submitted on {selectedProperty.postedOn}</span>
            </div>

            <div className="flex items-center gap-3 flex-wrap">
              {selectedProperty.status !== "Deleted" && selectedProperty.status !== "Rejected" && selectedProperty.status !== "Active" && (
                <button
                  onClick={() => handleReject(selectedProperty)}
                  className="px-4 py-2.5 bg-[#DC2626] hover:bg-[#B91C1C] text-white rounded-md text-xs font-bold flex items-center gap-1.5 transition-all shadow-sm hover:shadow-red-100 cursor-pointer"
                >
                  <XCircle size={13} />
                  <span>Decline Listing</span>
                </button>
              )}

              {selectedProperty.status !== "Active" && selectedProperty.status !== "Deleted" && selectedProperty.status !== "Rejected" && (
                <button
                  onClick={() => handleApprove(selectedProperty)}
                  className="px-4 py-2.5 bg-[#16A34A] hover:bg-[#15803D] text-white rounded-md text-xs font-bold flex items-center gap-1.5 transition-all shadow-sm hover:shadow-emerald-100 cursor-pointer"
                >
                  <CheckCircle size={13} />
                  <span>Approve & Publish</span>
                </button>
              )}

              {selectedProperty.status !== "Deleted" && (
                <button
                  onClick={() => handleDeleteProperty(selectedProperty)}
                  className="px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-red-50 text-[#DC2626] hover:text-[#B91C1C] hover:border-red-200 rounded-md text-xs font-bold flex items-center gap-1.5 transition-all shadow-3xs cursor-pointer"
                >
                  <Trash2 size={13} />
                  <span>Delete</span>
                </button>
              )}
            </div>
          </div>

        </div>

        {/* LIGHTBOX Preview */}
        {lightboxOpen && (
          <div
            className="fixed inset-0 bg-[#0F172A]/85 backdrop-blur-md flex items-center justify-center z-50 p-4 animate-fadeIn"
            onClick={() => setLightboxOpen(false)}
          >
            <div
              className="relative bg-white rounded-md max-w-4xl w-full border border-slate-200 shadow-2xl p-6 overflow-hidden animate-slideIn"
              onClick={(e) => e.stopPropagation()}
            >
              <button
                onClick={() => setLightboxOpen(false)}
                className="absolute top-4 right-4 p-2 text-slate-400 hover:text-slate-800 bg-slate-100 hover:bg-slate-200 rounded-md transition-colors cursor-pointer"
              >
                <X size={18} />
              </button>

              <h3 className="text-md font-bold text-slate-800 mb-4 flex items-center gap-2">
                <BookOpen size={18} className="text-[#2563EB]" />
                <span>Viewing Document Proof</span>
              </h3>

              <div className="flex items-center justify-center bg-slate-50 border border-slate-200 rounded p-4 max-h-[70vh] overflow-y-auto">
                <img
                  src={activeLightboxImg}
                  alt="Full size preview"
                  className="max-h-[60vh] object-contain rounded-md"
                />
              </div>

              <div className="mt-4 flex items-center justify-end gap-3 pt-3 border-t border-slate-100">
                <button
                  onClick={() => setLightboxOpen(false)}
                  className="px-4 py-2 bg-slate-800 hover:bg-slate-900 text-white text-xs font-bold rounded-md transition-all cursor-pointer"
                >
                  Close Preview
                </button>
              </div>
            </div>
          </div>
        )}
        {renderModals()}
      </div>
    );
  }

  return (
    <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-gray-50">
      <style>{`
        .scrollbar-none::-webkit-scrollbar {
          display: none !important;
        }
        .scrollbar-none {
          -ms-overflow-style: none !important;
          scrollbar-width: none !important;
        }
        @keyframes slideIn {
          from {
            opacity: 0;
            transform: translateY(-8px) scale(0.95);
          }
          to {
            opacity: 1;
            transform: translateY(0) scale(1);
          }
        }
        .animate-slideIn {
          animation: slideIn 0.15s cubic-bezier(0.16, 1, 0.3, 1) forwards !important;
          transform-origin: top right !important;
        }
      `}</style>
      <Toaster position="top-right" />

      {/* HEADER SECTION */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <div>
              <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Property Listings Management</h1>
              <div className="mt-4 inline-flex flex-wrap gap-1 rounded-lg border border-slate-200 bg-white p-1">{[['all', 'All Listings'], ['rent', 'For Rent'], ['sale', 'For Sale']].map(([value, label]) => <button key={value} type="button" onClick={() => { const next = new URLSearchParams(searchParams); value === 'all' ? next.delete('purpose') : next.set('purpose', value); setSearchParams(next); setCurrentPage(1); }} className={`rounded-md px-4 py-2 text-sm font-semibold transition-colors ${purposeFilter === value ? 'bg-blue-50 text-blue-700' : 'text-slate-600 hover:bg-slate-50'}`}>{label}</button>)}</div>
          <p className="text-sm text-[#64748B] mt-1">
            Manage, review and moderate all property listings on the platform.
          </p>
        </div>

        {/* Action controls */}
        <div className="flex flex-wrap items-center gap-3 shrink-0 w-full sm:w-auto">
          <Link to="/admin/sale-reports" className="flex-1 sm:flex-initial rounded-md border border-slate-200 bg-white px-4 py-2.5 text-center text-sm font-semibold text-slate-600 hover:bg-slate-50">Sale Reports</Link>

          {/* Add Property Button */}
          <button
            onClick={() => navigate("/admin/properties/add")}
            className="flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-md text-sm font-semibold transition-all shadow-sm hover:shadow-blue-100 cursor-pointer  "
          >
            <Plus size={16} />
            <span>Add Property</span>
          </button>
        </div>
      </div>

      {/* TABS VIEW */}
      <div className="flex border-b border-[#E2E8F0] mb-4 overflow-x-auto scrollbar-none">
        {[
          { label: "All Listings", count: stats.all, bg: "bg-[#EFF6FF] text-[#2563EB]" },
          { label: "Active", count: stats.active, bg: "bg-[#DCFCE7] text-[#16A34A]" },
          { label: "Pending Approval", count: stats.pending, bg: "bg-[#FEF3C7] text-[#D97706]" },
          { label: "Rejected", count: stats.rejected, bg: "bg-[#FEE2E2] text-[#DC2626]" },
          { label: "Booked", count: stats.booked, bg: "bg-[#F3E8FF] text-[#A855F7]" },
          { label: "Deleted", count: stats.deleted, bg: "bg-[#FEE2E2] text-[#B91C1C]" },
          { label: "Featured", count: stats.featured, bg: "bg-[#F3E8FF] text-[#7C3AED]" },
          { label: "Trending", count: stats.trending, bg: "bg-pink-100 text-pink-600" },
          { label: "Boosted", count: stats.boosted || 0, bg: "bg-amber-100 text-amber-700" }
        ].filter((tab) => purposeFilter !== 'sale' || tab.label !== 'Booked').map((tab) => (
          <button
            key={tab.label}
            onClick={() => setTabFilter(tab.label)}
            className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === tab.label
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
              }`}
          >
            <span>{tab.label}</span>
            <span className={`px-2 py-0.5 rounded-md text-xs font-bold ${tab.bg}`}>
              {tab.count}
            </span>
          </button>
        ))}
      </div>

      <div className="space-y-6 w-full min-w-0">
        {/* FILTERS CONTAINER CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs [&_select]:font-['Inter',sans-serif] [&_select]:font-normal">
          <div className="grid grid-cols-1 sm:grid-cols-12 gap-4 items-end">

            {/* STAY TYPE FILTER */}
            {purposeFilter !== 'sale' && <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-semibold text-[#64748B]">Stay Type</span>
              <div className="relative">
                <select
                  value={stayTypeFilter}
                  onChange={(e) => setStayTypeFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="all">All Stay</option>
                  <option value="long_stay">Long Stay</option>
                  <option value="short_stay">Short Stay</option>
                </select>
                <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>}

            {purposeFilter === 'sale' && <>
              {[
                { label: 'Sale Status', value: saleStatusFilter, set: setSaleStatusFilter, options: [['', 'All Sale Statuses'], ['for_sale', 'For Sale'], ['under_offer', 'Under Offer'], ['sold', 'Sold']] },
                { label: 'Seller Type', value: sellerTypeFilter, set: setSellerTypeFilter, options: [['', 'All Seller Types'], ['owner', 'Owner'], ['agent', 'Estate Agent'], ['developer', 'Developer'], ['representative', 'Representative']] },
                { label: 'Visibility', value: visibilityFilter, set: setVisibilityFilter, options: [['', 'All Visibility'], ['visible', 'Visible'], ['suspended', 'Suspended']] },
                { label: 'Sale Category', value: saleCategoryFilter, set: setSaleCategoryFilter, options: [['', 'All Categories'], ...listingTypes.map((type) => [String(type.id), type.name])] },
              ].map((filter) => <label key={filter.label} className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-3"><span className="text-xs font-semibold text-[#64748B]">{filter.label}</span><select value={filter.value} onChange={(event) => filter.set(event.target.value)} className="w-full rounded-md border border-[#E2E8F0] bg-white px-3.5 py-2.5 text-sm font-semibold text-[#1E293B] outline-none focus:border-[#2563EB]">{filter.options.map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>)}
            </>}

            {/* PROPERTY TYPE FILTER */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-semibold text-[#64748B]">Property Type</span>
              <div className="relative">
                <select
                  value={typeFilter}
                  onChange={(e) => setTypeFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All Types">All Types</option>
                  {propertyTypes.map(pt => (
                    <option key={pt.id} value={pt.name}>{pt.name}</option>
                  ))}
                </select>
                <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* AMENITIES MULTI-SELECT FILTER */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-3">
              <span className="text-xs font-semibold text-[#64748B]">Amenities</span>
              <div className="relative">
                <div
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm font-['Inter',sans-serif] font-normal outline-none focus:border-[#2563EB] text-[#1E293B] cursor-pointer flex justify-between items-center h-[42px]"
                  onClick={() => setIsAmenitiesDropdownOpen(!isAmenitiesDropdownOpen)}
                >
                  <span className="truncate">
                    {amenitiesFilter.length === 0
                      ? "All Amenities"
                      : `${amenitiesFilter.length} Selected`}
                  </span>
                  <ChevronDown size={16} className="text-[#94A3B8] flex-shrink-0 ml-2" />
                </div>

                {isAmenitiesDropdownOpen && (
                  <>
                    <div className="fixed inset-0 z-40" onClick={() => setIsAmenitiesDropdownOpen(false)} />
                    <div className="absolute top-full left-0 mt-1 w-full bg-white border border-[#E2E8F0] rounded-md shadow-lg z-50 max-h-60 overflow-y-auto">
                      <div className="p-2 flex flex-col gap-1">
                        {amenities.map(amenity => (
                          <label key={amenity.id} className="flex items-center gap-2 px-2 py-1.5 hover:bg-slate-50 rounded cursor-pointer">
                            <input
                              type="checkbox"
                              className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                              checked={amenitiesFilter.includes(amenity.id)}
                              onChange={(e) => {
                                if (e.target.checked) {
                                  setAmenitiesFilter([...amenitiesFilter, amenity.id]);
                                } else {
                                  setAmenitiesFilter(amenitiesFilter.filter(id => id !== amenity.id));
                                }
                              }}
                            />
                            <span className="text-sm font-medium text-[#334155] truncate">{amenity.name}</span>
                          </label>
                        ))}
                        {amenities.length === 0 && (
                          <div className="px-2 py-1 text-sm text-slate-500">No amenities found</div>
                        )}
                      </div>
                    </div>
                  </>
                )}
              </div>
            </div>

            {/* FURNISHING FILTER */}
            {purposeFilter !== 'sale' && <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-semibold text-[#64748B]">Furnishing</span>
              <div className="relative">
                <select
                  value={furnishingFilter}
                  onChange={(e) => setFurnishingFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="all">All</option>
                  <option value="furnished">Fully Furnished</option>
                  <option value="semi-furnished">Semi-Furnished</option>
                  <option value="unfurnished">Unfurnished</option>
                </select>
                <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>}

          </div>
        </div>

        {/* TABLE SUMMARY & CONTROLS */}
        <div className="flex items-center justify-between px-1">
          <div className="flex items-center gap-3">
            <span className="text-[15px] font-bold text-[#1E293B]">
              Showing{" "}
              {pagination.totalItems === 0 ? 0 : (currentPage - 1) * pageLimit + 1}
              {" "}–{" "}
              {Math.min(currentPage * pageLimit, pagination.totalItems)}{" "}of{" "}
              {pagination.totalItems} properties
            </span>
            <div className="relative hidden md:block">
              <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-[#94A3B8]" />
              <input
                type="text"
                placeholder="Search properties, landlords..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                className="bg-slate-100 hover:bg-slate-200/60 focus:bg-white border border-transparent focus:border-slate-200 rounded-md pl-8 pr-7 py-1 text-xs outline-none text-[#1E293B] transition-all w-60 font-semibold"
              />
              {searchQuery && (
                <button onClick={() => setSearchQuery("")} className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600">
                  <X size={10} />
                </button>
              )}
            </div>
          </div>

          <div className="flex items-center gap-3">
            <div className="flex items-center gap-2">
              <span className="text-xs font-semibold text-[#64748B]">Sort by:</span>
              <div className="relative">
                <select
                  value={sortBy}
                  onChange={(e) => setSortBy(e.target.value)}
                  className="bg-transparent text-sm font-['Inter',sans-serif] font-normal text-[#0F172A] py-1 pl-1 pr-6 outline-none cursor-pointer appearance-none"
                >
                  <option value="Newest First">Newest First</option>
                  <option value="Oldest First">Oldest First</option>
                  <option value="Name A-Z">Name A-Z</option>
                  <option value="Name Z-A">Name Z-A</option>
                </select>
                <ChevronDown size={14} className="absolute right-0 top-1/2 -translate-y-1/2 text-[#0F172A] pointer-events-none" />
              </div>
            </div>
          </div>
        </div>

        {/* MAIN TABLE DATA CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-hidden flex flex-col w-full min-w-0">
          <div className="overflow-x-auto scrollbar-none w-full min-w-0 min-h-[320px]">
            <table className="w-full text-left border-collapse min-w-[1100px] whitespace-nowrap">
              <thead>
                <tr className="bg-white border-b border-[#F1F5F9]">
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Property</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">{purposeFilter === 'sale' ? 'Sale Status' : 'Stay Type'}</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">{purposeFilter === 'sale' ? 'Seller' : 'Landlord'}</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Location</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Type</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Price</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Status</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Featured</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Trending</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Views</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Posted On</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider text-center">Actions</th>
                </tr>
              </thead>

              <tbody className="divide-y divide-[#F1F5F9]">
                {isLoading || searchQuery !== debouncedSearchQuery ? (
                  <TableSkeleton columns={12} rows={pageLimit} />
                ) : filteredProperties.length === 0 ? (
                  <tr>
                    <td colSpan="12" className="py-12 text-center text-[#64748B] text-sm">
                      <div className="flex flex-col items-center justify-center gap-2">
                        <AlertCircle size={36} className="text-[#94A3B8]" />
                        <span>No properties match the search and filter criteria.</span>
                        <button
                          onClick={handleResetFilters}
                          className="mt-2 text-xs font-semibold text-[#2563EB] hover:underline"
                        >
                          Clear all filters
                        </button>
                      </div>
                    </td>
                  </tr>
                ) : (
                  filteredProperties.map((prop, index) => {
                    const isChecked = checkedProperties.has(prop.id);

                    return (
                      <tr key={prop.id} className="group hover:bg-[#F8FAFC]/80 transition-colors duration-150">

                        {/* Property Details */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <img
                              src={prop.image}
                              alt={prop.title}
                              className="w-12 h-12 rounded border border-[#E2E8F0] object-cover shrink-0"
                            />
                            <div className="flex flex-col min-w-0">
                              <span className="text-[13px] font-bold text-[#1E293B] truncate leading-tight group-hover:text-[#2563EB] transition-colors">
                                {prop.title}
                              </span>
                              <div className="flex items-center gap-1.5 mt-1 flex-wrap">
                                <span className="text-[11px] text-[#64748B] font-bold">
                                  ID: {prop.id}
                                </span>
                                {prop.isActivelyBoosted && (
                                  <span
                                    title={`Boosted until ${new Date(prop.boostExpiresAt).toLocaleDateString()}`}
                                    className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-amber-100 text-amber-700 text-[9px] font-extrabold uppercase"
                                  >
                                    <Zap size={9} className="fill-amber-600 text-amber-600" />
                                    Boosted{prop.boostPlanName ? ` • ${prop.boostPlanName}` : ''} • {new Date(prop.boostExpiresAt).toLocaleDateString()}
                                  </span>
                                )}
                              </div>
                            </div>
                          </div>
                        </td>

                        {/* Stay Type */}
                        <td className="py-4 px-4 text-xs font-bold text-[#475569]">
                          {prop.stayType}
                        </td>

                        {/* Landlord Details */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-2">
                            <img
                              src={prop.landlord.avatar}
                              alt={prop.landlord.name}
                              className="w-7 h-7 rounded-full border border-slate-200 object-cover shrink-0"
                            />
                            <div className="flex flex-col min-w-0">
                              <div className="flex items-center gap-1.5">
                                <span className="text-[12px] font-bold text-[#334155] leading-tight truncate">
                                  {prop.landlord.name}
                                </span>
                                {prop.landlord.verified && (
                                  <span className="text-[9px] font-extrabold text-[#16A34A] leading-tight">
                                    Verified
                                  </span>
                                )}
                              </div>
                              <span className="text-[10px] text-[#64748B] truncate mt-0.5">
                                {prop.landlord.email}
                              </span>
                              <span className="text-[10px] text-[#64748B] truncate">
                                {prop.landlord.phone}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Location */}
                        <td className="py-4 px-4 text-xs font-semibold text-[#475569]">
                          <div className="flex items-center gap-1.5">
                            <MapPin size={13} className="text-[#64748B]" />
                            <span>{prop.location}</span>
                          </div>
                        </td>

                        {/* Property Type Icon */}
                        <td className="py-4 px-4 text-xs font-bold text-[#475569]">
                          <div className="flex items-center gap-1.5">
                            {prop.propertyType?.icon ? (
                              <img src={prop.propertyType.icon.startsWith('http') ? prop.propertyType.icon : `${envConfig.apiUrl}${prop.propertyType.icon}`} className="w-3.5 h-3.5 object-contain" alt="" />
                            ) : (
                              <Home size={13} className="text-slate-400" />
                            )}
                            <span>{prop.propertyType?.name || 'Unknown'} {prop.details.bhk}</span>
                          </div>
                        </td>

                        {/* Price */}
                        <td className="py-4 px-4 text-xs font-extrabold text-[#0F172A]">
                          {prop.price}
                        </td>

                        {/* Status Badges */}
                        <td className="py-4 px-4">
                          <span
                            className={`px-2.5 py-1.5 rounded-md text-[11px] font-bold inline-flex items-center gap-1.5 ${prop.status === "Active"
                              ? "bg-[#DCFCE7] text-[#16A34A]"
                              : prop.status === "Pending"
                                ? "bg-[#FEF3C7] text-[#D97706]"
                                : prop.status === "Rejected"
                                  ? "bg-[#FEE2E2] text-[#DC2626]"
                                  : "bg-[#FEE2E2] text-[#DC2626]"
                              }`}
                          >
                            <span className={`w-1.5 h-1.5 rounded-full ${prop.status === "Active"
                              ? "bg-[#16A34A]"
                              : prop.status === "Pending"
                                ? "bg-[#D97706]"
                                : "bg-[#DC2626]"
                              }`} />
                            <span>{prop.status}</span>
                          </span>
                          {prop.purpose === 'sale' && prop.isActive === false && <span className="ml-2 rounded-md bg-slate-100 px-2 py-1 text-[11px] font-bold text-slate-600">Suspended</span>}
                        </td>

                        {/* Featured */}
                        <td className="py-4 px-4">
                          {prop.featured ? (
                            <span className="px-2.5 py-1 rounded-md text-[11px] font-bold inline-flex items-center gap-1 bg-[#F3E8FF] text-[#7C3AED]">
                              <Star size={12} className="fill-[#7C3AED] text-[#7C3AED]" />
                              <span>Featured</span>
                            </span>
                          ) : (
                            <span className="text-slate-400 font-bold">-</span>
                          )}
                        </td>

                        {/* Trending */}
                        <td className="py-4 px-4">
                          {prop.trending ? (
                            <span className="px-2.5 py-1 rounded-md text-[11px] font-bold inline-flex items-center gap-1 bg-pink-100 text-pink-600">
                              <Star size={12} className="fill-pink-600 text-pink-600" />
                              <span>Trending</span>
                            </span>
                          ) : (
                            <span className="text-slate-400 font-bold">-</span>
                          )}
                        </td>

                        {/* Views */}
                        <td className="py-4 px-4 text-xs font-extrabold text-slate-700">
                          {prop.views.toLocaleString()}
                        </td>

                        {/* Posted On */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col">
                            <span className="text-[12px] font-bold text-[#1E293B]">
                              {prop.postedOn}
                            </span>
                            <span className="text-[10px] text-[#94A3B8] font-semibold mt-0.5">
                              {prop.postedTime}
                            </span>
                          </div>
                        </td>

                        {/* Actions */}
                        <td className="py-4 px-4 text-center relative">
                          <div className="flex items-center justify-center gap-2">
                            <div>
                              <button type="button" aria-label={`Actions for ${prop.title}`} aria-expanded={openDropdownId === prop.id} onClick={(event) => {
                                if (openDropdownId === prop.id) { setOpenDropdownId(null); return; }
                                const rect = event.currentTarget.getBoundingClientRect();
                                setActionPosition({ top: Math.max(8, Math.min(rect.bottom + 8, window.innerHeight - 190)), left: Math.max(8, Math.min(rect.right - 192, window.innerWidth - 200)) });
                                setOpenDropdownId(prop.id);
                              }} className={`p-1.5 rounded-md hover:bg-slate-100 transition-all ${openDropdownId === prop.id ? "text-[#2563EB] bg-blue-50" : "text-slate-400 hover:text-slate-600"}`}><MoreVertical size={14} /></button>
                              {openDropdownId === prop.id && createPortal(<>
                                <div className="fixed inset-0 z-[9998]" onClick={() => setOpenDropdownId(null)} />
                                <div className="admin-portal fixed w-48 bg-white border border-slate-200 rounded-md shadow-lg py-1.5 z-[9999] text-left" style={actionPosition}>
                                  <button type="button" onClick={() => { setOpenDropdownId(null); setSelectedProperty(prop); setIsReviewMode(true); }} className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2 cursor-pointer"><Eye size={13} /> Review</button>
                                  {prop.approvalStatus === 'approved' && prop.status !== 'Deleted' && <>
                                      <button
                                        onClick={() => {
                                          setOpenDropdownId(null);
                                          // Optimistic update
                                          setLocalMutations(prev => ({
                                            ...prev,
                                            [prop.rawId || prop.id]: {
                                              ...prev[prop.rawId || prop.id],
                                              featured: !prop.featured
                                            }
                                          }));
                                          toggleFeaturedMutation.mutate(prop.rawId || prop.id);
                                        }}
                                        className="w-full px-3.5 py-2 text-xs font-semibold text-purple-600 hover:bg-purple-50 flex items-center gap-2 transition-colors cursor-pointer"
                                      >
                                        <Star size={13} className="text-purple-500" />
                                        <span>{prop.featured ? "Remove from Featured" : "Add to Featured"}</span>
                                      </button>

                                      <button
                                        onClick={() => {
                                          setOpenDropdownId(null);
                                          // Optimistic update
                                          setLocalMutations(prev => ({
                                            ...prev,
                                            [prop.rawId || prop.id]: {
                                              ...prev[prop.rawId || prop.id],
                                              trending: !prop.trending
                                            }
                                          }));
                                          toggleTrendingMutation.mutate(prop.rawId || prop.id);
                                        }}
                                        className="w-full px-3.5 py-2 text-xs font-semibold text-pink-600 hover:bg-pink-50 flex items-center gap-2 transition-colors cursor-pointer"
                                      >
                                        <TrendingUp size={13} className="text-pink-500" />
                                        <span>{prop.trending ? "Remove from Trending" : "Add to Trending"}</span>
                                      </button>

                                  </>}
                                      {prop.approvalStatus === "pending" && prop.status !== "Deleted" && (
                                        <button
                                          onClick={() => {
                                            setOpenDropdownId(null);
                                            handleApprove(prop);
                                          }}
                                          className="w-full px-3.5 py-2 text-xs font-semibold text-emerald-600 hover:bg-emerald-50 flex items-center gap-2 transition-colors cursor-pointer"
                                        >
                                          <CheckCircle size={13} className="text-emerald-500" />
                                          <span>Approve Listing</span>
                                        </button>
                                      )}

                                      {prop.approvalStatus === "pending" && prop.status !== "Deleted" && (
                                        <button
                                          onClick={() => {
                                            setOpenDropdownId(null);
                                            handleReject(prop);
                                          }}
                                          className="w-full px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 flex items-center gap-2 transition-colors cursor-pointer"
                                        >
                                          <XCircle size={13} className="text-red-500" />
                                          <span>Reject Listing</span>
                                        </button>
                                      )}

                                      {prop.status !== "Deleted" && (
                                        <button
                                          onClick={() => {
                                            setOpenDropdownId(null);
                                            handleDeleteProperty(prop);
                                          }}
                                          className="w-full px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 flex items-center gap-2 transition-colors cursor-pointer"
                                        >
                                          <Trash2 size={13} className="text-red-500" />
                                          <span>Delete Listing</span>
                                        </button>
                                      )}
                                </div>
                              </>, document.body)}
                            </div>
                          </div>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>

          {/* TABLE FOOTER */}
          <div className="flex flex-col sm:flex-row items-center justify-between gap-4 px-6 py-4 border-t border-[#F1F5F9] bg-white">
            <div className="text-xs font-semibold text-[#64748B]">
              Showing{" "}
              {pagination.totalItems === 0 ? 0 : (currentPage - 1) * pageLimit + 1}
              {" "}–{" "}
              {Math.min(currentPage * pageLimit, pagination.totalItems)}{" "}of{" "}
              {pagination.totalItems} listings
            </div>

            <Pagination
              currentPage={currentPage}
              totalPages={pagination.totalPages}
              onPageChange={(page) => setCurrentPage(page)}
              disabled={isFetching}
            />
          </div>
        </div>
      </div>
      {renderModals()}
    </div>
  );
};

export default PropertyListing;
