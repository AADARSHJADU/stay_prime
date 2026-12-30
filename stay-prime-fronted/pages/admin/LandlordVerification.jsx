import React, { useState, useMemo, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { createPortal } from "react-dom";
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
  Filter,
  BookOpen,
  FileText,
  CreditCard,
  Check,
  XCircle,
  Clock,
  Sparkles,
  Flag,
  RotateCw,
  Maximize2,
  ArrowLeft,
  MapPin,
  Send,
  UploadCloud,
  ShieldCheck,
  Info,
  Briefcase
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import api from '../../api/services/api';

import { useGetAdminOnboardings, useUpdateOnboardingStatus } from "../../hooks/queries/useAdminOnboarding";
import TableSkeleton from "../../components/common/TableSkeleton";
import Pagination from "../../components/common/Pagination";
import { Loader2 } from "lucide-react";
// Helper to generate dynamic timeline events based on the request state
const getTimelineForRequest = (req) => {
  if (!req) return [];
  const name = req.name;
  const submittedOn = req.submittedOn;
  const time = req.submittedTime;

  if (req.status === "Approved") {
    return [
      {
        title: "Verification Submitted",
        date: `${submittedOn} ${time}`,
        user: "System",
        type: "system",
        desc: "Landlord submitted verification request."
      },
      {
        title: "Document Uploaded",
        date: `${submittedOn} 10:35 AM`,
        user: name,
        type: "user",
        desc: "Passport, Selfie, and Property Ownership Proof uploaded."
      },
      {
        title: "Request Viewed",
        date: `${submittedOn} 11:10 AM`,
        user: "Rajat Admin",
        type: "admin",
        desc: "Request opened and viewed."
      },
      {
        title: "Additional Information Requested",
        date: `${submittedOn} 11:25 AM`,
        user: "Rajat Admin",
        type: "admin",
        desc: "Requested clearer ownership proof document."
      },
      {
        title: "Landlord Responded",
        date: `${submittedOn} 01:40 PM`,
        user: name,
        type: "user",
        desc: "Uploaded new ownership proof document."
      },
      {
        title: "Request Viewed",
        date: `${submittedOn} 01:55 PM`,
        user: "Neha Admin",
        type: "admin",
        desc: "Request reopened and reviewed."
      },
      {
        title: "Fraud Check Completed",
        date: `${submittedOn} 02:05 PM`,
        user: "System",
        type: "system",
        desc: "No suspicious activity found."
      },
      {
        title: "Verification Approved",
        date: `${submittedOn} 02:15 PM`,
        user: "Super Admin",
        type: "admin",
        desc: "Verification approved and landlord verified successfully."
      }
    ];
  }

  // Base list for other request states
  const timeline = [
    {
      title: "Verification Submitted",
      date: `${submittedOn} ${time}`,
      user: "System",
      type: "system",
      desc: "Landlord submitted verification request."
    },
    {
      title: "Document Uploaded",
      date: `${submittedOn} 10:35 AM`,
      user: name,
      type: "user",
      desc: `${req.idType}, Selfie, Property Ownership Proof, and Utility Bill uploaded.`
    },
    {
      title: "Request Viewed",
      date: `${submittedOn} 11:10 AM`,
      user: "Rajat Admin",
      type: "admin",
      desc: "Request opened and viewed."
    }
  ];

  if (req.status === "Rejected") {
    timeline.push({
      title: "Fraud Check Completed",
      date: `${submittedOn} 02:05 PM`,
      user: "System",
      type: "system",
      desc: "Secondary review recommended."
    });
    timeline.push({
      title: "Verification Rejected",
      date: `${submittedOn} 02:15 PM`,
      user: "Neha Admin",
      type: "admin",
      desc: req.details?.notes || "Verification rejected due to invalid/blurry documents."
    });
  } else if (req.status === "Needs Review") {
    timeline.push({
      title: "Fraud Check Completed",
      date: `${submittedOn} 02:05 PM`,
      user: "System",
      type: "system",
      desc: "Secondary review recommended."
    });
    timeline.push({
      title: "Flagged: Needs Review",
      date: `${submittedOn} 02:10 PM`,
      user: "System",
      type: "system",
      desc: "Flagged for manual review."
    });
  } else {
    // Pending
    timeline.push({
      title: "Fraud Check Completed",
      date: `${submittedOn} 02:05 PM`,
      user: "System",
      type: "system",
      desc: "No suspicious activity found."
    });
  }

  return timeline;
};

// Helper to generate dynamic history records based on the request state
const getHistoryForRequest = (req) => {
  if (!req) return [];
  const submittedOn = req.submittedOn;

  const history = [
    {
      attempt: "Pre-Verification Check",
      date: `${submittedOn} 11:30 AM`,
      outcome: "Completed",
      reviewer: "System",
      details: "Type: Automated System Check"
    }
  ];

  if (req.status === "Rejected") {
    history.push({
      attempt: "Attempt #1 (Latest)",
      date: `${submittedOn} 11:45 AM`,
      outcome: "Rejected",
      reviewer: "Neha Admin (May 18, 2024 12:05 PM)",
      reason: req.details?.notes || "ID expiry date was invalid."
    });
  } else if (req.status === "Needs Review") {
    history.push({
      attempt: "Attempt #1",
      date: `May 18, 2024 11:45 AM`,
      outcome: "Rejected",
      reviewer: "Neha Admin",
      reason: "ID expiry date was invalid."
    });
    history.push({
      attempt: "Attempt #2 (Latest)",
      date: `${submittedOn} 02:15 PM`,
      outcome: "Needs Review",
      reviewer: "System",
      reason: "Automated fraud triggers detected. Flagged for review."
    });
  } else if (req.status === "Approved") {
    history.push({
      attempt: "Attempt #1",
      date: `May 18, 2024 11:45 AM`,
      outcome: "Rejected",
      reviewer: "Neha Admin",
      reason: "ID expiry date was invalid."
    });
    history.push({
      attempt: "Attempt #2",
      date: `May 22, 2024 02:15 PM`,
      outcome: "Needs More Info",
      reviewer: "Rajat Admin (May 22, 2024 02:30 PM)",
      reason: "Ownership proof was unclear. Requested clearer document."
    });
    history.push({
      attempt: "Attempt #3 (Latest)",
      date: `${submittedOn} 10:30 AM`,
      outcome: "Approved",
      reviewer: "Super Admin",
      details: "Documents: Passport, Selfie, Property Deed, Utility Bill"
    });
  } else {
    // Pending
    history.push({
      attempt: "Attempt #1",
      date: `May 18, 2024 11:45 AM`,
      outcome: "Rejected",
      reviewer: "Neha Admin",
      reason: "ID expiry date was invalid."
    });
    history.push({
      attempt: "Attempt #2",
      date: `May 22, 2024 02:15 PM`,
      outcome: "Needs More Info",
      reviewer: "Rajat Admin (May 22, 2024 02:30 PM)",
      reason: "Ownership proof was unclear. Requested clearer document."
    });
    history.push({
      attempt: "Attempt #3 (Latest)",
      date: `${submittedOn} 10:30 AM`,
      outcome: "Pending Review",
      reviewer: "--",
      details: "Documents: Passport, Selfie, Property Deed, Utility Bill"
    });
  }

  return [...history].reverse(); // Latest attempts first
};

const LandlordVerification = () => {
  const navigate = useNavigate();
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);

  // Filters State
  const [tabFilter, setTabFilter] = useState("All Requests"); // "All Requests" | "Pending" | "Deleted" | "Approved" | "Rejected"
  const [statusFilter, setStatusFilter] = useState("All Status");
  const [dateFilter, setDateFilter] = useState("");
  const [searchQuery, setSearchQuery] = useState("");
  const [sortBy, setSortBy] = useState("Newest First");

  // Reset page when filters change
  useEffect(() => {
    setPage(1);
  }, [tabFilter, statusFilter, dateFilter, searchQuery]);

  // API Hooks
  const { data: onboardingsData, isLoading, isFetching, refetch } = useGetAdminOnboardings({
    page,
    limit,
    tab: tabFilter,
    status: statusFilter,
    date: dateFilter,
    search: searchQuery
  });
  const updateStatusMutation = useUpdateOnboardingStatus();
  const [privateDocs, setPrivateDocs] = useState({});

  useEffect(() => {
    let active = true;
    const objectUrls = [];
    setPrivateDocs({});
    const fetchDocuments = async () => {
      const items = onboardingsData?.items || [];
      const entries = await Promise.all(items.map(async (item) => {
        const fields = ['governmentId', 'proofOfAddress'].filter((field) => item[field]);
        const docs = await Promise.all(fields.map(async (field) => {
          try {
            const blob = await api.get(`/admin/onboardings/${item.id}/documents/${field}`, { responseType: 'blob' });
            if (!active) return null;
            const url = URL.createObjectURL(blob); objectUrls.push(url); return url;
          } catch { return null; }
        }));
        return [item.id, docs.filter(Boolean)];
      }));
      if (active) setPrivateDocs(Object.fromEntries(entries));
    };
    fetchDocuments();
    return () => { active = false; objectUrls.forEach((url) => URL.revokeObjectURL(url)); };
  }, [onboardingsData]);

  // Master requests state (transformed from API)
  const requestsList = useMemo(() => {
    if (!onboardingsData?.items) return [];
    const IMG_BASE = import.meta.env.VITE_UPLOADS_URL ? import.meta.env.VITE_UPLOADS_URL.replace(/\/uploads\/?$/, '') : 'http://localhost:7000';

    return onboardingsData.items.map(req => {
      const name = req.fullName || req.user?.name || "Unknown";
      const submittedDate = new Date(req.createdAt || new Date());

      const safeUrl = (path) => path.startsWith('http') ? path : `${IMG_BASE}${path.startsWith('/') ? path : '/' + path}`;

      const docs = privateDocs[req.id] || [];

      const avatarUrl = req.profilePhoto
        ? safeUrl(req.profilePhoto)
        : `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=random`;

      return {
        rawId: req.id,
        id: `#REQ${String(req.id).padStart(3, '0')}`,
        name: name,
        isDeleted: !!req.deletedAt,
        email: req.user?.email || "No Email",
        phone: req.phoneNumber || req.user?.mobile || "No Phone",

        idType: "Government ID",
        idNumber: `UID-${req.userId || 0}`,
        submittedOn: submittedDate.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
        submittedTime: submittedDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }),
        listingsCount: req.numberOfProperties || 0,
        listingsStatus: req.user?.isActive ? "Active" : "Inactive",
        status: !!req.deletedAt ? 'Deleted' : req.status === 'pending' ? 'Pending' : req.status === 'approved' ? 'Approved' : 'Rejected',
        priority: "-",

        avatar: avatarUrl,
        docs: docs,
        docCountLabel: docs.length > 2 ? `+${docs.length - 2}` : "",

        businessName: req.businessName || "-",
        businessType: req.businessType?.name || "-",
        yearsInBusiness: req.yearsInBusiness || "-",
        city: req.city || "-",
        aboutYou: req.aboutYou || "-",

        details: {
          address: req.city || "-",
          joined: new Date(req.user?.createdAt || req.createdAt || new Date()).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
          notes: req.aboutYou || "No additional notes",
          businessName: req.businessName,
          businessType: req.businessType?.name
        },
        user: req.user
      };
    });
  }, [onboardingsData, privateDocs]);

  const [selectedRequestId, setSelectedRequestId] = useState(null);

  // Keep selected request updated
  const selectedRequest = useMemo(() => {
    if (selectedRequestId) {
      return requestsList.find(r => r.id === selectedRequestId) || requestsList[0] || null;
    }
    return requestsList[0] || null;
  }, [requestsList, selectedRequestId]);

  // UI state
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [sidebarTab, setSidebarTab] = useState("Documents"); // Documents or Details

  // Selection states
  const [checkedRequests, setCheckedRequests] = useState(new Set());
  const [openDropdownId, setOpenDropdownId] = useState(null);
  const [dropdownPosition, setDropdownPosition] = useState({ top: 0, left: 0 });

  useEffect(() => {
    if (!openDropdownId) return;
    const close = () => setOpenDropdownId(null);
    window.addEventListener('scroll', close, true);
    window.addEventListener('resize', close);
    return () => { window.removeEventListener('scroll', close, true); window.removeEventListener('resize', close); };
  }, [openDropdownId]);
  const [bulkDropdownOpen, setBulkDropdownOpen] = useState(false);

  // Document Zoom / Lightbox
  const [lightboxOpen, setLightboxOpen] = useState(false);
  const [activeLightboxImg, setActiveLightboxImg] = useState("");

  // Review details page states
  const [isReviewMode, setIsReviewMode] = useState(false);
  const [reviewTab, setReviewTab] = useState("Documents");
  const [rotationAngles, setRotationAngles] = useState([0, 0, 0, 0]);
  const [checklist, setChecklist] = useState([]);
  const [adminNotes, setAdminNotes] = useState("");

  // Sync state modifications when selectedRequest changes
  useEffect(() => {
    if (selectedRequest) {
      setRotationAngles([0, 0, 0, 0]);
      setAdminNotes(selectedRequest.details?.notes || "");

      if (selectedRequest.status === "Approved") {
        setChecklist([
          { id: 1, label: "Name matches with ID", verified: true },
          { id: 2, label: "Selfie matches with ID", verified: true },
          { id: 3, label: "Property ownership proof", verified: true },
          { id: 4, label: "Address proof valid", verified: true },
          { id: 5, label: "Documents are clear and valid", verified: true },
          { id: 6, label: "No suspicious activity found", verified: true }
        ]);
      } else {
        setChecklist([
          { id: 1, label: "Name matches with ID", verified: true },
          { id: 2, label: "Selfie matches with ID", verified: true },
          { id: 3, label: "Property ownership proof", verified: true },
          { id: 4, label: "Address proof valid", verified: true },
          { id: 5, label: "Documents are clear and valid", verified: true },
          { id: 6, label: "No suspicious activity found", verified: false }
        ]);
      }
    }
  }, [selectedRequest]);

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

  // Tabs stats counts mapped directly from backend
  const stats = useMemo(() => {
    return onboardingsData?.stats || { all: 0, pending: 0, deleted: 0, approved: 0, rejected: 0 };
  }, [onboardingsData]);

  // Derived filtered requests (now just returns requestsList because backend handles filtering)
  const filteredRequests = useMemo(() => {
    return [...requestsList].sort((a, b) => {
      if (sortBy === "Newest First") {
        return new Date(b.submittedOn) - new Date(a.submittedOn);
      }
      if (sortBy === "Oldest First") {
        return new Date(a.submittedOn) - new Date(b.submittedOn);
      }
      if (sortBy === "Name A-Z") return a.name.localeCompare(b.name);
      if (sortBy === "Name Z-A") return b.name.localeCompare(a.name);
      return 0;
    });
  }, [requestsList, sortBy]);

  // Checking handlers
  const handleCheckAll = (e) => {
    if (e.target.checked) {
      setCheckedRequests(new Set(filteredRequests.map((r) => r.id)));
    } else {
      setCheckedRequests(new Set());
    }
  };

  const handleCheckRequest = (id) => {
    const next = new Set(checkedRequests);
    if (next.has(id)) {
      next.delete(id);
    } else {
      next.add(id);
    }
    setCheckedRequests(next);
  };

  // Actions
  const handleApprove = (req) => {
    updateStatusMutation.mutate({ id: req.rawId, status: 'approved' });
  };

  const handleReject = (req) => {
    const reason = window.prompt(`Please provide a reason for rejecting ${req.name}'s verification request:`);
    if (reason === null) return; // user cancelled
    if (reason.trim() === "") {
      toast.error("A rejection reason is required.");
      return;
    }
    updateStatusMutation.mutate({ id: req.rawId, status: 'rejected', rejectReason: reason.trim() });
  };

  const handleBulkApprove = () => {
    if (checkedRequests.size === 0) {
      toast.error("No requests selected");
      return;
    }

    // In a real app, you'd use a bulk update API. Here we just call it individually.
    const promises = [];
    checkedRequests.forEach((id) => {
      const req = requestsList.find((r) => r.id === id);
      if (req && req.status !== "Approved") {
        promises.push(updateStatusMutation.mutateAsync({ id: req.rawId, status: 'approved' }));
      }
    });

    if (promises.length > 0) {
      Promise.allSettled(promises).then(() => {
        toast.success(`Successfully approved ${promises.length} selected landlords!`);
        setCheckedRequests(new Set());
      });
    }
  };

  const handleNeedsReview = (req) => {
    toast.error("Needs Review action not supported by backend yet.");
  };

  const handleDeleteRequest = (req) => {
    if (window.confirm(`Are you sure you want to delete ${req.name}'s verification request?`)) {
      toast.error(`Delete not supported in backend yet.`);
    }
  };

  const handleBulkReject = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    toast.error("Bulk reject not implemented via API yet.");
  };

  const handleBulkNeedsReview = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    toast.error("Bulk Needs Review not supported by backend yet.");
  };

  const handleBulkRequestInfo = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    const infoNeeded = window.prompt("What additional information/documents do you need from the selected landlords?", "Clear copy of Passport / selfie picture");
    if (infoNeeded === null) return;

    setCheckedRequests(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Request for more information sent to ${checkedRequests.size} landlords!`, { icon: "✉️" });
  };

  const handleBulkExport = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    let csvContent = "data:text/csv;charset=utf-8,";
    csvContent += "Request ID,Landlord Name,Email,Phone,ID Type,ID Number,Submitted On,Listings,Status,Priority\n";

    requestsList.forEach((req) => {
      if (checkedRequests.has(req.id)) {
        const row = `"${req.id}","${req.name}","${req.email}","${req.phone}","${req.idType}","${req.idNumber}","${req.submittedOn} ${req.submittedTime}","${req.listingsCount}","${req.status}","${req.priority}"`;
        csvContent += row + "\n";
      }
    });

    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `bulk_landlord_export_${new Date().toISOString().split("T")[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    setCheckedRequests(new Set());
    setBulkDropdownOpen(false);
    toast.success("CSV export for selected items downloaded successfully!", { icon: "📥" });
  };

  const handleBulkDownloadDocs = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    setBulkDropdownOpen(false);
    toast.success(`Downloading document zip archive for ${checkedRequests.size} selected landlords...`, { icon: "📁" });
    setCheckedRequests(new Set());
  };

  const handleBulkAssignPriority = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    const val = window.prompt("Assign priority to selected requests (Enter: High, Medium, Low):", "High");
    if (val === null) return;
    const priority = val.trim().charAt(0).toUpperCase() + val.trim().slice(1).toLowerCase();
    if (priority !== "High" && priority !== "Medium" && priority !== "Low") {
      toast.error("Invalid priority! Use High, Medium, or Low.");
      return;
    }

    const updated = requestsList.map((r) => {
      if (checkedRequests.has(r.id)) {
        return { ...r, priority };
      }
      return r;
    });
    setRequestsList(updated);
    setCheckedRequests(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Priority updated to ${priority} for selected requests.`);
  };

  const handleBulkDelete = () => {
    if (checkedRequests.size === 0) {
      toast.error("Please select checkboxes to apply bulk actions!");
      return;
    }
    if (window.confirm(`Are you sure you want to delete ${checkedRequests.size} selected verification requests?`)) {
      const nextList = requestsList.filter((r) => !checkedRequests.has(r.id));
      setRequestsList(nextList);
      setCheckedRequests(new Set());
      setBulkDropdownOpen(false);
      toast.success("Selected requests deleted successfully.");
    }
  };

  const handleResetFilters = () => {
    setSearchQuery("");
    setStatusFilter("All Status");
    setIdTypeFilter("All ID Types");
    setPriorityFilter("All Priorities");
    setDateFilter("");
    setSortBy("Newest First");
    toast.success("Filters reset successfully!");
  };

  const handleExportRequests = () => {
    let csvContent = "data:text/csv;charset=utf-8,";
    csvContent += "Request ID,Landlord Name,Email,Phone,ID Type,ID Number,Submitted On,Listings,Status,Priority\n";

    filteredRequests.forEach((req) => {
      const row = `"${req.id}","${req.name}","${req.email}","${req.phone}","${req.idType}","${req.idNumber}","${req.submittedOn} ${req.submittedTime}","${req.listingsCount}","${req.status}","${req.priority}"`;
      csvContent += row + "\n";
    });

    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `landlord_verification_export_${new Date().toISOString().split("T")[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    toast.success("CSV export downloaded successfully!", {
      icon: "📥"
    });
  };

  // Helper for ID Type Badge Rendering
  const renderIdIcon = (type) => {
    switch (type) {
      case "Passport":
        return <BookOpen size={14} className="text-slate-400 shrink-0" />;
      case "Driving License":
        return <FileText size={14} className="text-slate-400 shrink-0" />;
      default:
        return <CreditCard size={14} className="text-slate-400 shrink-0" />;
    }
  };

  if (isReviewMode && selectedRequest) {
    const formattedId = selectedRequest.id;
    const timeline = getTimelineForRequest(selectedRequest);
    const history = getHistoryForRequest(selectedRequest);

    const getTimelineStyle = (title, user) => {
      let bg = "bg-[#EFF6FF]";
      let text = "text-[#2563EB]";
      let icon = <UploadCloud size={16} />;

      const lowerTitle = title.toLowerCase();

      if (lowerTitle.includes("submitted")) {
        bg = "bg-[#ECFDF5]";
        text = "text-[#10B981]";
        icon = <Send size={15} />;
      } else if (lowerTitle.includes("uploaded")) {
        bg = "bg-[#EFF6FF]";
        text = "text-[#2563EB]";
        icon = <UploadCloud size={16} />;
      } else if (lowerTitle.includes("viewed")) {
        bg = "bg-[#F3E8FF]";
        text = "text-[#7C3AED]";
        icon = <Eye size={16} />;
      } else if (lowerTitle.includes("requested")) {
        bg = "bg-[#FFF7ED]";
        text = "text-[#F97316]";
        icon = <Info size={16} />;
      } else if (lowerTitle.includes("responded")) {
        bg = "bg-[#ECFDF5]";
        text = "text-[#10B981]";
        icon = <UploadCloud size={16} />;
      } else if (lowerTitle.includes("fraud")) {
        bg = "bg-[#EFF6FF]";
        text = "text-[#2563EB]";
        icon = <ShieldCheck size={16} />;
      } else if (lowerTitle.includes("approved")) {
        bg = "bg-[#ECFDF5]";
        text = "text-[#10B981]";
        icon = <CheckCircle size={16} />;
      } else if (lowerTitle.includes("rejected")) {
        bg = "bg-[#FEE2E2]";
        text = "text-[#EF4444]";
        icon = <XCircle size={16} />;
      } else if (lowerTitle.includes("flagged")) {
        bg = "bg-[#FFF7ED]";
        text = "text-[#F97316]";
        icon = <Flag size={15} />;
      }

      return { bg, text, icon };
    };

    return (
      <div className="-m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-slate-50">
        <Toaster position="top-right" />

        {/* HEADER SECTION */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
          <div>
            <div className="flex items-center gap-3">
              <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Landlord Verification Review</h1>
              <span className={`px-3 py-1 rounded-md text-[11px] font-extrabold uppercase tracking-wider ${
                selectedRequest.status === "Approved" ? "bg-[#DCFCE7] text-[#16A34A] border border-[#BBF7D0]" :
                selectedRequest.status === "Rejected" ? "bg-[#FEE2E2] text-[#EF4444] border border-[#FECACA]" :
                "bg-[#FFFBEB] text-[#D97706] border border-[#FEF3C7]"
              }`}>
                {selectedRequest.status}
              </span>
            </div>
            <p className="text-sm text-[#64748B] mt-1 flex flex-wrap items-center gap-1.5 font-semibold">
              <span className="text-[#2563EB] hover:underline cursor-pointer" onClick={() => setIsReviewMode(false)}>Landlord Verification</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#64748B]">Review Request</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#1E293B] font-bold">{formattedId}</span>
            </p>
          </div>

          <button
            onClick={() => setIsReviewMode(false)}
            className="flex items-center justify-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all shadow-xs cursor-pointer w-full sm:w-auto"
          >
            <ArrowLeft size={16} />
            <span>Back to Requests</span>
          </button>
        </div>

        {/* MAIN REVIEW CARD CONTAINER */}
        <div className="bg-white border border-[#E2E8F0] rounded-xl p-4 sm:p-6 md:p-8 shadow-3xs w-full min-w-0">

          {/* MAIN BODY SPLIT */}
          <div className="grid grid-cols-1 xl:grid-cols-3 gap-6 items-start w-full min-w-0">

            {/* LEFT 2 COLS: ACTIVE TAB CONTENT */}
            <div className="xl:col-span-2 space-y-6 w-full min-w-0">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">

                {/* Gov ID Card */}
                <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-3xs flex flex-col justify-between animate-fadeIn">
                  <div className="flex items-center justify-between mb-4">
                    <span className="text-sm font-bold text-[#1E293B]">1. Government ID ({selectedRequest.idType})</span>
                    <span className="px-2 py-0.5 rounded text-[10px] font-bold bg-[#DCFCE7] text-[#16A34A]">Uploaded</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md h-[220px] flex items-center justify-center p-3 overflow-hidden mb-4">
                    <img
                      src={selectedRequest.docs?.[0] || "https://images.unsplash.com/photo-1554774853-aae0a22c8aa4?auto=format&fit=crop&w=600&q=80"}
                      alt="Government ID"
                      className="max-h-full max-w-full object-contain rounded transition-transform duration-200"
                      style={{ transform: `rotate(${rotationAngles[0]}deg)` }}
                    />
                  </div>
                  <div className="flex items-center justify-between border-t border-slate-100 pt-3 text-[#475569]">
                    <button
                      onClick={() => {
                        setActiveLightboxImg(selectedRequest.docs?.[0] || "https://images.unsplash.com/photo-1554774853-aae0a22c8aa4?auto=format&fit=crop&w=600&q=80");
                        setLightboxOpen(true);
                      }}
                      className="flex items-center gap-1.5 text-[11px] font-bold hover:text-[#2563EB] cursor-pointer transition-colors"
                    >
                      <Maximize2 size={12} />
                      <span>View Full Size</span>
                    </button>
                    <a
                      href={selectedRequest.docs?.[0] || "https://images.unsplash.com/photo-1554774853-aae0a22c8aa4?auto=format&fit=crop&w=600&q=80"}
                      download={`${selectedRequest.name}_gov_id.jpg`}
                      target="_blank"
                      rel="noreferrer"
                      className="flex items-center gap-1.5 text-[11px] font-bold hover:text-[#2563EB] cursor-pointer transition-colors"
                    >
                      <Download size={12} />
                      <span>Download</span>
                    </a>

                  </div>
                </div>

                {/* Proof of Address Card */}
                <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-3xs flex flex-col justify-between animate-fadeIn">
                  <div className="flex items-center justify-between mb-4">
                    <span className="text-sm font-bold text-[#1E293B]">2. Proof of Address</span>
                    <span className="px-2 py-0.5 rounded text-[10px] font-bold bg-[#DCFCE7] text-[#16A34A]">Uploaded</span>
                  </div>
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] rounded-md h-[220px] flex items-center justify-center p-3 overflow-hidden mb-4">
                    <img
                      src={selectedRequest.docs?.[1] || "https://images.unsplash.com/photo-1568605114967-8130f3a36994?auto=format&fit=crop&w=600&q=80"}
                      alt="Proof of Address"
                      className="max-h-full max-w-full object-contain rounded transition-transform duration-200"
                      style={{ transform: `rotate(${rotationAngles[1]}deg)` }}
                    />
                  </div>
                  <div className="flex items-center justify-between border-t border-slate-100 pt-3 text-[#475569]">
                    <button
                      onClick={() => {
                        setActiveLightboxImg(selectedRequest.docs?.[1] || "https://images.unsplash.com/photo-1568605114967-8130f3a36994?auto=format&fit=crop&w=600&q=80");
                        setLightboxOpen(true);
                      }}
                      className="flex items-center gap-1.5 text-[11px] font-bold hover:text-[#2563EB] cursor-pointer transition-colors"
                    >
                      <Maximize2 size={12} />
                      <span>View Full Size</span>
                    </button>
                    <a
                      href={selectedRequest.docs?.[1] || "https://images.unsplash.com/photo-1568605114967-8130f3a36994?auto=format&fit=crop&w=600&q=80"}
                      download={`${selectedRequest.name}_proof_of_address.jpg`}
                      target="_blank"
                      rel="noreferrer"
                      className="flex items-center gap-1.5 text-[11px] font-bold hover:text-[#2563EB] cursor-pointer transition-colors"
                    >
                      <Download size={12} />
                      <span>Download</span>
                    </a>

                  </div>
                </div>

              </div>

              {/* Grid counts (Listings, Subs, Req ID) - MOVED HERE */}
              <div className=" gap-4 mt-6 animate-fadeIn">
               

                <div className="bg-white border border-[#E2E8F0] rounded-md p-4 text-center flex flex-col items-center justify-center shadow-3xs col-span-2 sm:col-span-1 w-full">
                  <span className="text-xs font-mono font-bold text-[#1E293B] truncate w-full">
                    {formattedId}
                  </span>
                  <span className="text-[10px] text-[#64748B] font-bold mt-1 uppercase tracking-wider">
                    Request ID
                  </span>
                </div>
              </div>

            </div>

            {/* RIGHT 1 COL: LANDLORD INFO & VERIFICATION CHECKLIST */}
            <div className="space-y-6 w-full min-w-0">

              {/* Landlord Info Card */}
              <div className="bg-white rounded-md border border-[#E2E8F0] p-6 shadow-3xs animate-fadeIn">
                <h2 className="text-sm font-extrabold text-[#0F172A] mb-5 uppercase tracking-wider text-slate-400">Landlord Information</h2>

                <div className="flex items-center gap-4 mb-6">
                  <img
                    src={selectedRequest.avatar}
                    alt={selectedRequest.name}
                    className="w-16 h-16 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
                  />
                  <div className="flex flex-col min-w-0">
                    <div className="flex items-center gap-2 flex-wrap">
                      <span className="text-base font-extrabold text-[#1E293B] truncate leading-tight">
                        {selectedRequest.name}
                      </span>
                      <span className={`px-2 py-0.5 rounded-full text-[9px] font-bold shrink-0 ${selectedRequest.status === "Approved"
                        ? "bg-[#DCFCE7] text-[#16A34A]"
                        : selectedRequest.status === "Pending"
                          ? "bg-[#FEF3C7] text-[#D97706]"
                          : selectedRequest.status === "Needs Review"
                            ? "bg-[#F3E8FF] text-[#7C3AED]"
                            : "bg-[#FEE2E2] text-[#DC2626]"
                        }`}>
                        {selectedRequest.status}
                      </span>
                    </div>
                    <span className="text-xs text-[#64748B] font-semibold mt-1.5 truncate flex items-center gap-1.5">
                      <Mail size={12} className="text-slate-400 shrink-0" />
                      <span>{selectedRequest.email}</span>
                    </span>
                    <span className="text-xs text-[#64748B] font-semibold mt-1 truncate flex items-center gap-1.5">
                      <Phone size={12} className="text-slate-400 shrink-0" />
                      <span>{selectedRequest.phone}</span>
                    </span>
                  </div>
                </div>

                {/* Extra details from checklist image */}
                <div className="space-y-2 border-t border-slate-100 pt-4 mb-6 text-xs font-semibold text-[#64748B]">
                  <div className="flex items-center gap-2">
                    <Calendar size={13} className="text-slate-400 shrink-0" />
                    <span>Joined on {selectedRequest.details?.joined || "May 20, 2024"}</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <MapPin size={13} className="text-slate-400 shrink-0" />
                    <span>{selectedRequest.details?.address || "Springfield, Illinois, USA"}</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <Briefcase size={13} className="text-slate-400 shrink-0" />
                    <span>{selectedRequest.businessName} &bull; {selectedRequest.businessType}</span>
                  </div>
                  {selectedRequest.aboutYou && selectedRequest.aboutYou !== "-" && (
                    <div className="flex gap-2">
                      <Info size={13} className="text-slate-400 shrink-0 mt-0.5" />
                      <span className="leading-relaxed line-clamp-3">{selectedRequest.aboutYou}</span>
                    </div>
                  )}
                </div>

                {/* Payout Information */}
                {selectedRequest.user && (
                  <div className="space-y-3 border-t border-slate-100 pt-5 mb-6 text-xs font-semibold text-[#64748B]">
                    <h3 className="text-[10px] font-extrabold text-[#0F172A] mb-1 uppercase tracking-wider text-slate-400">Payout Information</h3>
                    <div className="flex flex-col gap-2.5">
                      <div className="flex items-center gap-3">
                        <span className="text-[10px] font-bold text-[#D97706] bg-[#FEF3C7] px-2 py-0.5 rounded-sm border border-[#FDE68A] min-w-[50px] text-center shadow-3xs">MTN</span>
                        <span className="text-[12px] font-medium text-slate-700">{selectedRequest.user.verifiedMtnNumber || "-"}</span>
                      </div>
                      <div className="flex items-center gap-3">
                        <span className="text-[10px] font-bold text-[#EA580C] bg-[#FFEDD5] px-2 py-0.5 rounded-sm border border-[#FED7AA] min-w-[50px] text-center shadow-3xs">ORG</span>
                        <span className="text-[12px] font-medium text-slate-700">{selectedRequest.user.verifiedOrangeNumber || "-"}</span>
                      </div>
                      <div className="flex items-center gap-3">
                        <span className="text-[10px] font-bold text-[#4F46E5] bg-[#EEF2FF] px-2 py-0.5 rounded-sm border border-[#E0E7FF] min-w-[50px] text-center shadow-3xs">STRP</span>
                        <span className="text-[12px] font-medium text-slate-700">{selectedRequest.user.stripeAccountId || "-"}</span>
                      </div>
                    </div>
                  </div>
                )}

              </div>

            </div>

          </div>

          {/* BOTTOM ACTION BAR */}
          {/* BOTTOM ACTION BAR */}
          <div className="bg-white border border-[#E2E8F0] rounded-md p-4 mt-6 flex flex-col md:flex-row items-start md:items-center justify-between gap-4 shadow-3xs animate-fadeIn">
            <div className="flex flex-col text-left shrink-0">
              <span className="text-xs font-bold text-[#1E293B]">Request ID: {formattedId}</span>
              <span className="text-[10px] text-[#94A3B8] font-bold mt-1">Submitted on {selectedRequest.submittedOn} {selectedRequest.submittedTime}</span>
            </div>

            <div className="flex items-center gap-3 flex-wrap w-full md:w-auto">
              {selectedRequest.status !== "Approved" && selectedRequest.status !== "Rejected" && (
                <>


                  <button
                    onClick={() => {
                      handleReject(selectedRequest);
                    }}
                    className="px-4 py-2.5 bg-[#DC2626] hover:bg-[#B91C1C] text-white rounded-md text-xs font-bold flex flex-1 sm:flex-none justify-center items-center gap-1.5 transition-all shadow-sm hover:shadow-red-100 cursor-pointer min-w-max"
                  >
                    <XCircle size={13} />
                    <span>Reject Verification</span>
                  </button>

                  <button
                    onClick={() => {
                      handleApprove(selectedRequest);
                    }}
                    className="px-4 py-2.5 bg-[#16A34A] hover:bg-[#15803D] text-white rounded-md text-xs font-bold flex flex-1 sm:flex-none justify-center items-center gap-1.5 transition-all shadow-sm hover:shadow-emerald-100 cursor-pointer min-w-max"
                  >
                    <CheckCircle size={13} />
                    <span>Approve Verification</span>
                  </button>
                </>
              )}
            </div>
          </div>

        </div>

        {/* REUSED LIGHTBOX FROM MAIN PAGE FOR VIEW FULL SIZE */}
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
                <span>Viewing Document for {selectedRequest.name}</span>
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
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Landlord Verification</h1>
          <p className="text-sm text-[#64748B] mt-1">
            Review and verify landlord accounts. Check submitted documents and approve or reject requests.
          </p>
        </div>

        {/* Action controls matching top right exactly */}
        <div className="flex items-center gap-3 shrink-0 w-full sm:w-auto">

          {/* Refresh button */}
          <button
            onClick={() => {
              const tid = toast.loading("Refreshing data...");
              refetch().then(() => toast.success("Refreshed successfully!", { id: tid }));
            }}
            disabled={isFetching}
            className={`flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] text-[#334155] rounded-md text-sm font-semibold transition-all shadow-xs ${isFetching ? 'opacity-70 cursor-not-allowed' : 'hover:bg-[#F8FAFC] cursor-pointer'}`}
          >
            <RotateCw size={16} className={`text-[#64748B] ${isFetching ? 'animate-spin' : ''}`} />
            <span>{isFetching ? "Refreshing..." : "Refresh"}</span>
          </button>


        </div>
      </div>

      {/* TABS VIEW with badges exactly matching image */}
      <div className="flex border-b border-[#E2E8F0] mb-4 overflow-x-auto scrollbar-none">
        <button
          onClick={() => setTabFilter("All Requests")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === "All Requests"
            ? "border-[#2563EB] text-[#2563EB]"
            : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          <span>All Requests</span>
          <span className="px-2 py-0.5 rounded-md text-xs font-bold bg-[#EFF6FF] text-[#2563EB]">
            {stats.all}
          </span>
        </button>

        <button
          onClick={() => setTabFilter("Pending")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === "Pending"
            ? "border-[#2563EB] text-[#2563EB]"
            : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          <span>Pending</span>
          <span className="px-2 py-0.5 rounded-md text-xs font-bold bg-[#FEF3C7] text-[#D97706]">
            {stats.pending}
          </span>
        </button>

        <button
          onClick={() => setTabFilter("Deleted")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === "Deleted"
            ? "border-[#2563EB] text-[#2563EB]"
            : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          <span>Deleted</span>
          <span className="px-2 py-0.5 rounded-md text-xs font-bold bg-slate-100 text-slate-500 border border-slate-200">
            {stats.deleted}
          </span>
        </button>

        <button
          onClick={() => setTabFilter("Approved")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === "Approved"
            ? "border-[#2563EB] text-[#2563EB]"
            : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          <span>Approved</span>
          <span className="px-2 py-0.5 rounded-md text-xs font-bold bg-[#DCFCE7] text-[#16A34A]">
            {stats.approved}
          </span>
        </button>

        <button
          onClick={() => setTabFilter("Rejected")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === "Rejected"
            ? "border-[#2563EB] text-[#2563EB]"
            : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          <span>Rejected</span>
          <span className="px-2 py-0.5 rounded-md text-xs font-bold bg-[#FEE2E2] text-[#DC2626]">
            {stats.rejected}
          </span>
        </button>
      </div>

      <div className="space-y-6 w-full min-w-0">

        {/* FILTERS CONTAINER CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs">
          <div className="grid grid-cols-1 sm:grid-cols-12 gap-4 items-end">
            {/* STATUS FILTER */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-semibold text-[#64748B]">Status</span>
              <div className="relative">
                <select
                  value={statusFilter}
                  onChange={(e) => setStatusFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm font-['Inter',sans-serif] font-normal appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] cursor-pointer"
                >
                  <option value="All Status">All Status</option>
                  <option value="Pending">Pending</option>
                  <option value="Deleted">Deleted</option>
                  <option value="Approved">Approved</option>
                  <option value="Rejected">Rejected</option>
                </select>
                <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* DATE PICKER */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-3">
              <span className="text-xs font-semibold text-[#64748B]">Submitted Date</span>
              <div className="relative">
                <Calendar size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-[#64748B]" />
                <input
                  type="date"
                  value={dateFilter}
                  onChange={(e) => setDateFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md pl-10 pr-3.5 py-2.5 text-sm font-['Inter',sans-serif] font-normal outline-none focus:border-[#2563EB] text-[#1E293B] transition-all placeholder-[#94A3B8]"
                />
              </div>
            </div>


          </div>
        </div>

        {/* TABLE SUMMARY & CONTROLS */}
        <div className="flex items-center justify-between px-1">
          <div className="flex items-center gap-3">
            <span className="text-[15px] font-bold text-[#1E293B]">
              Total Requests: {filteredRequests.length}
            </span>
            <div className="relative hidden md:block">
              <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-[#94A3B8]" />
              <input
                type="text"
                placeholder="Quick search..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                className="bg-slate-100 hover:bg-slate-200/60 focus:bg-white border border-transparent focus:border-slate-200 rounded-md pl-8 pr-7 py-1 text-xs outline-none text-[#1E293B] transition-all w-48 font-semibold"
              />
              {searchQuery && (
                <button onClick={() => setSearchQuery("")} className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600">
                  <X size={10} />
                </button>
              )}
            </div>
          </div>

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

        {/* MAIN TABLE DATA CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-hidden flex flex-col w-full min-w-0">
          <div className="overflow-x-auto scrollbar-none w-full min-w-0">
            <table className="w-full text-left border-collapse min-w-[1100px] whitespace-nowrap">
              <thead>
                <tr className="bg-white border-b border-[#F1F5F9]">

                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Landlord</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Business</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">City</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Submitted On</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Documents</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Payout Info</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Status</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider text-center">Actions</th>
                </tr>
              </thead>

              <tbody className="divide-y divide-[#F1F5F9]">
                {isLoading ? (
                  <TableSkeleton rows={10} columns={8} />
                ) : filteredRequests.length === 0 ? (
                  <tr>
                    <td colSpan="9" className="py-12 text-center text-[#64748B] text-sm">
                      <div className="flex flex-col items-center justify-center gap-2">
                        <AlertCircle size={36} className="text-[#94A3B8]" />
                        <span>No requests match the search and filter criteria.</span>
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
                  filteredRequests.map((req) => {
                    const isSelected = selectedRequest && selectedRequest.id === req.id;
                    const isChecked = checkedRequests.has(req.id);

                    return (
                      <tr
                        key={req.id}
                        className="group hover:bg-[#F8FAFC]/80 transition-colors duration-150"
                      >


                        {/* LANDLORD EMAIL & PHONE */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <img
                              src={req.avatar}
                              alt={req.name}
                              className="w-10 h-10 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
                            />
                            <div className="flex flex-col min-w-0">
                              <span className="text-[13px] font-bold text-[#1E293B] truncate leading-tight flex items-center gap-1.5">
                                {req.name}
                                {req.isDeleted && <span className="bg-red-100 text-red-600 text-[9px] px-1.5 py-0.5 rounded font-bold uppercase tracking-wider shadow-sm">Deleted</span>}
                              </span>
                              <span className={`text-[11px] mt-0.5 truncate leading-tight ${req.isDeleted ? 'text-red-400 line-through' : 'text-[#64748B]'}`}>
                                {req.email}
                              </span>
                              {!req.isDeleted && (
                                <span className="text-[10px] text-[#94A3B8] font-semibold mt-0.5">
                                  {req.phone}
                                </span>
                              )}
                            </div>
                          </div>
                        </td>

                        {/* BUSINESS INFO */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col max-w-[150px]">
                            <span className="text-[13px] font-bold text-[#1E293B] truncate">
                              {req.businessName}
                            </span>
                            <span className="text-[11px] text-[#64748B] mt-0.5 truncate">
                              {req.businessType}
                            </span>
                            {req.yearsInBusiness !== "-" && (
                              <span className="text-[10px] text-[#94A3B8] font-semibold mt-0.5">
                                {req.yearsInBusiness} Yrs Exp.
                              </span>
                            )}
                          </div>
                        </td>

                        {/* CITY */}
                        <td className="py-4 px-4">
                          <span className="text-[13px] font-medium text-[#475569]">
                            {req.city}
                          </span>
                        </td>
                        {/* SUBMITTED DATE & TIME */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col">
                            <span className="text-[12px] font-bold text-[#1E293B]">
                              {req.submittedOn}
                            </span>
                            <span className="text-[10px] text-[#94A3B8] font-semibold mt-0.5">
                              {req.submittedTime}
                            </span>
                          </div>
                        </td>

                        {/* DOCUMENTS thumbs exact like image */}
                        <td className="py-4 px-4" onClick={(e) => e.stopPropagation()}>
                          <div className="flex items-center gap-1.5">
                            {req.docs.map((docImg, idx) => (
                              <img
                                key={idx}
                                src={docImg}
                                alt="doc preview"
                                onClick={() => {
                                  setSelectedRequestId(req.id);
                                  setActiveLightboxImg(docImg);
                                  setLightboxOpen(true);
                                }}
                                className="w-7 h-7 rounded border border-slate-200 object-cover hover:scale-110 transition-transform duration-100 cursor-pointer"
                              />
                            ))}
                            {req.docCountLabel && (
                              <div className="w-7 h-7 rounded bg-[#F1F5F9] border border-slate-200 flex items-center justify-center text-[10px] font-bold text-[#475569] select-none shadow-3xs">
                                {req.docCountLabel}
                              </div>
                            )}
                          </div>
                        </td>

                        {/* PAYOUT INFO */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col gap-1.5">
                            <div className="flex items-center gap-2" title="MTN Mobile Money">
                              <span className="text-[10px] font-bold text-[#D97706] bg-[#FEF3C7] px-1.5 py-0.5 rounded-sm border border-[#FDE68A] min-w-[42px] text-center">MTN</span>
                              <span className="text-[11px] font-medium text-slate-700">{req.user?.verifiedMtnNumber || "-"}</span>
                            </div>
                            <div className="flex items-center gap-2" title="Orange Money">
                              <span className="text-[10px] font-bold text-[#EA580C] bg-[#FFEDD5] px-1.5 py-0.5 rounded-sm border border-[#FED7AA] min-w-[42px] text-center">ORG</span>
                              <span className="text-[11px] font-medium text-slate-700">{req.user?.verifiedOrangeNumber || "-"}</span>
                            </div>
                            <div className="flex items-center gap-2" title="Stripe Account ID">
                              <span className="text-[10px] font-bold text-[#4F46E5] bg-[#EEF2FF] px-1.5 py-0.5 rounded-sm border border-[#E0E7FF] min-w-[42px] text-center">STRP</span>
                              <span className="text-[11px] font-medium text-slate-700">{req.user?.stripeAccountId || "-"}</span>
                            </div>
                          </div>
                        </td>

                        {/* STATUS dots badges */}
                        <td className="py-4 px-4">
                          <span
                            className={`px-2.5 py-1.5 rounded-md text-[11px] font-bold inline-flex items-center gap-1.5 ${req.status === "Approved"
                              ? "bg-[#DCFCE7] text-[#16A34A]"
                              : req.status === "Pending"
                                ? "bg-[#FEF3C7] text-[#D97706]"
                                : req.status === "Needs Review"
                                  ? "bg-[#F3E8FF] text-[#7C3AED]"
                                  : req.status === "Deleted"
                                    ? "bg-slate-100 text-slate-500 border border-slate-200"
                                    : "bg-[#FEE2E2] text-[#DC2626]"
                              }`}
                          >
                            <span className={`w-1.5 h-1.5 rounded-full ${req.status === "Approved"
                              ? "bg-[#16A34A]"
                              : req.status === "Pending"
                                ? "bg-[#D97706]"
                                : req.status === "Needs Review"
                                  ? "bg-[#7C3AED]"
                                  : req.status === "Deleted"
                                    ? "bg-slate-400"
                                    : "bg-[#DC2626]"
                              }`} />
                            <span>{req.status}</span>
                          </span>
                        </td>

                        {/* ACTIONS buttons */}
                        <td className="py-4 px-4 text-center relative" onClick={(e) => e.stopPropagation()}>
                          <div className="flex items-center justify-center gap-2.5">
                            <button
                              type="button"
                              aria-label={`Actions for ${req.name}`}
                              aria-expanded={openDropdownId === req.id}
                              onClick={(event) => {
                                if (openDropdownId === req.id) { setOpenDropdownId(null); return; }
                                const rect = event.currentTarget.getBoundingClientRect();
                                const menuHeight = req.status === "Pending" || req.status === "Needs Review" ? 130 : 50;
                                setDropdownPosition({
                                  top: Math.max(8, Math.min(rect.bottom + 8, window.innerHeight - menuHeight - 8)),
                                  left: Math.max(8, Math.min(rect.right - 192, window.innerWidth - 200)),
                                });
                                setOpenDropdownId(req.id);
                              }}
                              className={`p-1.5 rounded-md hover:bg-slate-100 transition-all ${openDropdownId === req.id ? "text-[#2563EB] bg-blue-50" : "text-slate-400 hover:text-slate-600"}`}
                            >
                              <MoreVertical size={14} />
                            </button>
                            {openDropdownId === req.id && createPortal(
                              <>
                                <div className="fixed inset-0 z-[9998]" onClick={() => setOpenDropdownId(null)} />
                                <div className="admin-portal fixed w-48 bg-white border border-slate-200 rounded-md shadow-lg py-1.5 z-[9999] text-left" style={dropdownPosition}>
                                  <button type="button" onClick={() => { setOpenDropdownId(null); setSelectedRequestId(req.id); setIsReviewMode(true); }} className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2.5 cursor-pointer">
                                    <Eye size={13} /> <span>{req.status === "Approved" || req.status === "Deleted" ? "View" : "Review"}</span>
                                  </button>
                                  {req.status !== "Deleted" && req.status !== "Approved" && req.status !== "Rejected" && <>
                                    <button type="button" onClick={() => { setOpenDropdownId(null); handleApprove(req); }} className="w-full px-3.5 py-2 text-xs font-semibold text-emerald-600 hover:bg-emerald-50 flex items-center gap-2.5 cursor-pointer">
                                      <CheckCircle size={13} /> <span>Approve Request</span>
                                    </button>
                                    <button type="button" onClick={() => { setOpenDropdownId(null); handleReject(req); }} className="w-full px-3.5 py-2 text-xs font-semibold text-rose-600 hover:bg-rose-50 flex items-center gap-2.5 cursor-pointer">
                                      <XCircle size={13} /> <span>Reject Request</span>
                                    </button>
                                  </>}
                                </div>
                              </>, document.body
                            )}
                          </div>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>

          {/* PAGINATION FOOTER */}
          <div className="flex flex-col sm:flex-row items-center justify-between gap-4 px-6 py-2 border-t border-[#F1F5F9] bg-white min-h-[70px]">
            <div className="text-xs font-semibold text-[#64748B] w-1/2">
              Showing {onboardingsData?.pagination?.totalItems ? ((page - 1) * limit) + 1 : 0} to {Math.min(page * limit, onboardingsData?.pagination?.totalItems || 0)} of {onboardingsData?.pagination?.totalItems || 0} requests
            </div>

            <div className="flex-1 flex justify-end [&>div]:mt-0 [&>div]:py-0 scale-[0.85] origin-right">
              <Pagination
                currentPage={page}
                totalPages={onboardingsData?.pagination?.totalPages || 1}
                onPageChange={(p) => setPage(p)}
              />
            </div>
          </div>
        </div>
      </div>

      {/* DOCUMENT LIGHTBOX MODAL */}
      {lightboxOpen && (
        <div
          className="fixed inset-0 bg-[#0F172A]/80 backdrop-blur-md flex items-center justify-center z-50 p-4 animate-fadeIn"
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
              <span>Viewing Document for {selectedRequest?.name}</span>
            </h3>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 max-h-[70vh] overflow-y-auto">
              <div className="flex flex-col gap-2">
                <span className="text-xs font-bold text-[#64748B]">Government ID</span>
                <div className="border border-slate-200 rounded-md overflow-hidden bg-slate-50 flex items-center justify-center p-2 min-h-[200px]">
                  {selectedRequest?.docs[0] ? (
                    <img
                      src={selectedRequest.docs[0]}
                      alt="Government ID"
                      onClick={() => window.open(selectedRequest.docs[0], '_blank')}
                      className="max-h-[50vh] object-contain rounded-md cursor-pointer hover:opacity-90 transition-opacity"
                    />
                  ) : (
                    <span className="text-sm text-slate-400 font-semibold">Not provided</span>
                  )}
                </div>
              </div>

              <div className="flex flex-col gap-2">
                <span className="text-xs font-bold text-[#64748B]">Address Proof</span>
                <div className="border border-slate-200 rounded-md overflow-hidden bg-slate-50 flex items-center justify-center p-2 min-h-[200px]">
                  {selectedRequest?.docs[1] ? (
                    <img
                      src={selectedRequest.docs[1]}
                      alt="Address Proof"
                      onClick={() => window.open(selectedRequest.docs[1], '_blank')}
                      className="max-h-[50vh] object-contain rounded-md cursor-pointer hover:opacity-90 transition-opacity"
                    />
                  ) : (
                    <span className="text-sm text-slate-400 font-semibold">Not provided</span>
                  )}
                </div>
              </div>
            </div>

          </div>
        </div>
      )}
    </div>
  );
};

export default LandlordVerification;
