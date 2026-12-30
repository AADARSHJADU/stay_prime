import React, { useState, useMemo, useEffect } from "react";
import {
  Search,
  Download,
  Calendar,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Eye,
  MoreVertical,
  X,
  Mail,
  Phone,
  CheckCircle,
  AlertCircle,
  Trash2,
  SlidersHorizontal,
  Plus,
  Shield,
  Clock,
  CheckSquare,
  AlertTriangle,
  RefreshCw,
  ExternalLink,
  ShieldAlert,
  Settings,
  Flag,
  UserCheck,
  Ban,
  FileText
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import MetricsCard from "../../components/common/MetricsCard.jsx";
import Badge from "../../components/common/Badge.jsx";

const INITIAL_REPORTS = [
  {
    id: "#RPT-12548",
    reportedItem: {
      id: "PRP-12584",
      title: "Modern 2BHK Apartment",
      image: "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "John Smith",
      landlordAvatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$2,500 /month"
    },
    reporter: {
      name: "Michael Johnson",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=100&h=100&q=80",
      email: "michael.johnson@email.com",
      phone: "+1 234 567 8901"
    },
    reason: "Fake Property",
    subReason: "Property details are fake",
    description: "The photos listed are copied from an Airbnb listing in another city. The landlord asked for a deposit before doing any viewings and refused video calls.",
    severity: "High",
    status: "Open",
    dateReported: "May 28, 2024",
    timeReported: "11:20 AM",
    assignedTo: {
      name: "Sarah Wilson",
      avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: true,
    isFraudRisk: true,
    evidenceImage: "https://images.unsplash.com/photo-1586075010923-2dd4570fb338?auto=format&fit=crop&w=600&q=80"
  },
  {
    id: "#RPT-12547",
    reportedItem: {
      id: "PRP-12531",
      title: "Luxury Villa with Pool",
      image: "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Sarah Johnson",
      landlordAvatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$5,200 /month"
    },
    reporter: {
      name: "Emily Davis",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=100&h=100&q=80",
      email: "emily.davis@email.com",
      phone: "+1 234 567 8902"
    },
    reason: "Scam / Fraud",
    subReason: "Asked for advance payment outside platform",
    description: "The host sent a private WhatsApp link demanding payment of $1,000 immediately, threatening to cancel the application if payment was not received in 15 minutes.",
    severity: "High",
    status: "Under Review",
    dateReported: "May 28, 2024",
    timeReported: "10:45 AM",
    assignedTo: {
      name: "David Brown",
      avatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: true,
    evidenceImage: "https://images.unsplash.com/photo-1554774853-aae0a22c8aa4?auto=format&fit=crop&w=600&q=80"
  },
  {
    id: "#RPT-12546",
    reportedItem: {
      id: "PRP-12532",
      title: "Cozy Studio Apartment",
      image: "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Michael Brown",
      landlordAvatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$1,200 /month"
    },
    reporter: {
      name: "James Anderson",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=100&h=100&q=80",
      email: "james.a@email.com",
      phone: "+1 234 567 8903"
    },
    reason: "Duplicate Listing",
    subReason: "This listing is duplicate",
    description: "This exact studio has already been listed on the site under ID PRP-12502 by another verified agent. This one seems to be a copy-paste attempt.",
    severity: "Medium",
    status: "Open",
    dateReported: "May 27, 2024",
    timeReported: "09:30 PM",
    assignedTo: {
      name: "Sarah Wilson",
      avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12545",
    reportedItem: {
      id: "PRP-12521",
      title: "Spacious 3BHK House",
      image: "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Emily Davis",
      landlordAvatar: "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$2,100 /month"
    },
    reporter: {
      name: "Olivia Martinez",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80",
      email: "olivia.martinez@email.com",
      phone: "+1 234 567 8904"
    },
    reason: "Inappropriate Images",
    subReason: "Images are not appropriate",
    description: "The uploaded images contain screenshots with clear personal information and watermark advertising of another rental site.",
    severity: "Low",
    status: "Resolved",
    dateReported: "May 27, 2024",
    timeReported: "04:15 PM",
    assignedTo: {
      name: "Michael Clark",
      avatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12544",
    reportedItem: {
      id: "PRP-12570",
      title: "Downtown Condo",
      image: "https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "David Wilson",
      landlordAvatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$2,800 /month"
    },
    reporter: {
      name: "Daniel Taylor",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&h=100&q=80",
      email: "daniel.taylor@email.com",
      phone: "+1 234 567 8905"
    },
    reason: "Wrong Pricing",
    subReason: "Price is misleading",
    description: "Listing price is shown as $2,800/month, but when you contact them, they say that price only applies for 24-month lease, otherwise it's $3,400/month.",
    severity: "Medium",
    status: "Under Review",
    dateReported: "May 26, 2024",
    timeReported: "02:50 PM",
    assignedTo: {
      name: "David Brown",
      avatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: true,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12543",
    reportedItem: {
      id: "PRP-12577",
      title: "Budget Single Room",
      image: "https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Daniel Martinez",
      landlordAvatar: "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$650 /month"
    },
    reporter: {
      name: "Sophia Thomas",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80",
      email: "sophia.t@email.com",
      phone: "+1 234 567 8906"
    },
    reason: "Spam / Irrelevant",
    subReason: "Irrelevant and spam content",
    description: "The listing is repeated multiple times using slightly different titles. It seems like the landlord is attempting to flood the student housing category.",
    severity: "Low",
    status: "Rejected",
    dateReported: "May 26, 2024",
    timeReported: "12:10 PM",
    assignedTo: {
      name: "Jessica Lee",
      avatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12542",
    reportedItem: {
      id: "PRP-12511",
      title: "Luxury Penthouse",
      image: "https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Olivia Anderson",
      landlordAvatar: "https://images.unsplash.com/photo-1488426862026-3ee34a7d66df?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$6,500 /month"
    },
    reporter: {
      name: "William Harris",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=100&h=100&q=80",
      email: "william.harris@email.com",
      phone: "+1 234 567 8907"
    },
    reason: "Unresponsive Landlord",
    subReason: "Landlord not responding",
    description: "Tried contacting the host through the platform and email multiple times over 8 days. Listing is still marked available but no replies received at all.",
    severity: "Medium",
    status: "Resolved",
    dateReported: "May 25, 2024",
    timeReported: "11:40 AM",
    assignedTo: {
      name: "Michael Clark",
      avatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12541",
    reportedItem: {
      id: "PRP-12584",
      title: "Modern 2BHK Apartment",
      image: "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "John Smith",
      landlordAvatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$2,500 /month"
    },
    reporter: {
      name: "Noah Smith",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=100&h=100&q=80",
      email: "noah.smith@email.com",
      phone: "+1 234 567 8908"
    },
    reason: "Wrong Pricing",
    subReason: "Stated rent is lower than actual",
    description: "The post lists the apartment for $2,500, but when they messaged back, they said the utility cost is $500 fixed extra monthly and mandatory, making it $3,000.",
    severity: "Low",
    status: "Open",
    dateReported: "May 24, 2024",
    timeReported: "03:15 PM",
    assignedTo: {
      name: "Sarah Wilson",
      avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: true,
    isFraudRisk: false,
    evidenceImage: null
  },
  {
    id: "#RPT-12540",
    reportedItem: {
      id: "PRP-12579",
      title: "Beautiful Duplex House",
      image: "https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "Jessica Taylor",
      landlordAvatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$3,000 /month"
    },
    reporter: {
      name: "Isabella Jones",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?auto=format&fit=crop&w=100&h=100&q=80",
      email: "isabella.jones@email.com",
      phone: "+1 234 567 8909"
    },
    reason: "Fake Property",
    subReason: "Landlord has no ownership rights",
    description: "Verified deed index shows property belongs to a developer corp, not Jessica Taylor. Jessica could not provide any sub-lease consent form.",
    severity: "High",
    status: "Open",
    dateReported: "May 23, 2024",
    timeReported: "09:15 AM",
    assignedTo: {
      name: "Michael Clark",
      avatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: false,
    isFraudRisk: true,
    evidenceImage: "https://images.unsplash.com/photo-1541462608141-2f52c6f1c7d2?auto=format&fit=crop&w=600&q=80"
  },
  {
    id: "#RPT-12539",
    reportedItem: {
      id: "PRP-12570",
      title: "Downtown Condo",
      image: "https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=150&h=150&q=80",
      landlord: "David Wilson",
      landlordAvatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80",
      price: "$2,800 /month"
    },
    reporter: {
      name: "Mia Miller",
      role: "Tenant",
      avatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80",
      email: "mia.m@email.com",
      phone: "+1 234 567 8910"
    },
    reason: "Spam / Irrelevant",
    subReason: "Same room listed 5 times",
    description: "The landlord has listed this condo as 5 separate properties on the portal, flooding the local listings page.",
    severity: "Low",
    status: "Resolved",
    dateReported: "May 22, 2024",
    timeReported: "04:30 PM",
    assignedTo: {
      name: "Jessica Lee",
      avatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80"
    },
    isRepeatOffender: true,
    isFraudRisk: false,
    evidenceImage: null
  }
];

const ReportsAndFlags = () => {
  // Master reports list state
  const [reportsList, setReportsList] = useState(() => {
    const saved = localStorage.getItem("stayprime_reports");
    return saved ? JSON.parse(saved) : INITIAL_REPORTS;
  });

  // Sync state to localstorage
  useEffect(() => {
    localStorage.setItem("stayprime_reports", JSON.stringify(reportsList));
  }, [reportsList]);

  // Selected report for detailed review console
  const [selectedReport, setSelectedReport] = useState(() => {
    const saved = localStorage.getItem("stayprime_reports");
    const currentList = saved ? JSON.parse(saved) : INITIAL_REPORTS;
    return currentList[0] || null;
  });

  // UI Interactive States
  const [isReviewMode, setIsReviewMode] = useState(false);
  const [reviewTab, setReviewTab] = useState("Details"); // "Details", "Item Info", "Evidence & History"
  const [checklist, setChecklist] = useState([]);
  const [moderatorNotes, setModeratorNotes] = useState("");

  // Filters State
  const [tabFilter, setTabFilter] = useState("All Reports");
  const [typeFilter, setTypeFilter] = useState("All Types");
  const [severityFilter, setSeverityFilter] = useState("All");
  const [relationFilter, setRelationFilter] = useState("All (Property & User)");
  const [dateFilter, setDateFilter] = useState("All Time");
  const [assignedFilter, setAssignedFilter] = useState("All Admins");

  const [searchQuery, setSearchQuery] = useState("");
  const [checkedReports, setCheckedReports] = useState(new Set());
  const [openDropdownId, setOpenDropdownId] = useState(null);
  const [bulkDropdownOpen, setBulkDropdownOpen] = useState(false);
  const [settingsModalOpen, setSettingsModalOpen] = useState(false);

  // Pagination states
  const [currentPage, setCurrentPage] = useState(1);
  const [rowsPerPage, setRowsPerPage] = useState(10);

  // Settings State
  const [settingsConfig, setSettingsConfig] = useState({
    autoSuspendThreshold: 3,
    autoSuspendEnabled: true,
    highPriorityEmailAlerts: true,
    autoAssignTo: "Sarah Wilson",
    moderateImagesFirst: false
  });

  // Reset page when filters change
  useEffect(() => {
    setCurrentPage(1);
  }, [tabFilter, typeFilter, severityFilter, relationFilter, dateFilter, assignedFilter, searchQuery]);

  // Sync checklist when selected report changes
  useEffect(() => {
    if (selectedReport) {
      setModeratorNotes(selectedReport.description || "");
      if (selectedReport.status === "Resolved") {
        setChecklist([
          { id: 1, label: "Confirm reporter has tenant identity status", verified: true },
          { id: 2, label: "Compare photos with GIS reverse lookup or Airbnb databases", verified: true },
          { id: 3, label: "Review duplicate listing ID correlation files", verified: true },
          { id: 4, label: "Cross-check phone records and payment routes", verified: true },
          { id: 5, label: "Add official regulatory suspension warning", verified: true }
        ]);
      } else {
        setChecklist([
          { id: 1, label: "Confirm reporter has tenant identity status", verified: true },
          { id: 2, label: "Compare photos with GIS reverse lookup or Airbnb databases", verified: false },
          { id: 3, label: "Review duplicate listing ID correlation files", verified: false },
          { id: 4, label: "Cross-check phone records and payment routes", verified: false },
          { id: 5, label: "Add official regulatory suspension warning", verified: false }
        ]);
      }
    }
  }, [selectedReport]);

  const handleToggleChecklistItem = (id) => {
    setChecklist(prev => prev.map(item => {
      if (item.id === id) {
        const nextVerified = !item.verified;
        if (nextVerified) {
          toast.success(`Verified: "${item.label}"`, {
            style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
          });
        } else {
          toast.error(`Marked for review: "${item.label}"`, {
            style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
          });
        }
        return { ...item, verified: nextVerified };
      }
      return item;
    }));
  };

  // Dynamic Statistics
  const stats = useMemo(() => {
    const all = reportsList.length;
    const open = reportsList.filter((r) => r.status === "Open").length;
    const underReview = reportsList.filter((r) => r.status === "Under Review").length;
    const resolved = reportsList.filter((r) => r.status === "Resolved").length;
    const rejected = reportsList.filter((r) => r.status === "Rejected" || r.status === "Dismissed").length;
    const highPriority = reportsList.filter((r) => r.severity === "High").length;
    const repeatOffenders = reportsList.filter((r) => r.isRepeatOffender).length;
    const fraudRisk = reportsList.filter((r) => r.isFraudRisk).length;

    return { all, open, underReview, resolved, rejected, highPriority, repeatOffenders, fraudRisk };
  }, [reportsList]);

  // Derived filtered reports
  const filteredReports = useMemo(() => {
    return reportsList.filter((rep) => {
      // 1. Text Search
      const matchSearch =
        rep.id.toLowerCase().includes(searchQuery.toLowerCase()) ||
        rep.reportedItem.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
        rep.reportedItem.id.toLowerCase().includes(searchQuery.toLowerCase()) ||
        rep.reporter.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
        rep.reason.toLowerCase().includes(searchQuery.toLowerCase());

      // 2. Tab Filter
      let matchTab = true;
      if (tabFilter === "Open") matchTab = rep.status === "Open";
      else if (tabFilter === "Under Review") matchTab = rep.status === "Under Review";
      else if (tabFilter === "Resolved") matchTab = rep.status === "Resolved";
      else if (tabFilter === "Rejected") matchTab = rep.status === "Rejected" || rep.status === "Dismissed";
      else if (tabFilter === "High Priority") matchTab = rep.severity === "High";

      // 3. Report Type Dropdown
      let matchType = true;
      if (typeFilter !== "All Types") {
        matchType = rep.reason.toLowerCase().includes(typeFilter.toLowerCase()) || 
                    (typeFilter === "Scam / Fraud" && rep.reason.includes("Fraud")) ||
                    (typeFilter === "Fake Property" && rep.reason.includes("Fake")) ||
                    (typeFilter === "Duplicate Listing" && rep.reason.includes("Duplicate")) ||
                    (typeFilter === "Inappropriate Images" && rep.reason.includes("Images")) ||
                    (typeFilter === "Wrong Pricing" && rep.reason.includes("Pricing")) ||
                    (typeFilter === "Spam / Irrelevant" && rep.reason.includes("Spam")) ||
                    (typeFilter === "Unresponsive Landlord" && rep.reason.includes("Unresponsive"));
      }

      // 4. Severity Dropdown
      let matchSeverity = true;
      if (severityFilter !== "All") {
        matchSeverity = rep.severity === severityFilter;
      }

      // 5. Related To Dropdown
      let matchRelation = true;
      if (relationFilter === "Property Only") {
        matchRelation = rep.reportedItem.id.startsWith("PRP");
      } else if (relationFilter === "User Only") {
        matchRelation = !rep.reportedItem.id;
      }

      // 6. Assigned To Dropdown
      let matchAssigned = true;
      if (assignedFilter !== "All Admins") {
        matchAssigned = rep.assignedTo?.name === assignedFilter;
      }

      return matchSearch && matchTab && matchType && matchSeverity && matchRelation && matchAssigned;
    });
  }, [reportsList, tabFilter, typeFilter, severityFilter, relationFilter, assignedFilter, searchQuery]);

  // Sliced reports for active page
  const paginatedReports = useMemo(() => {
    const startIdx = (currentPage - 1) * rowsPerPage;
    return filteredReports.slice(startIdx, startIdx + rowsPerPage);
  }, [filteredReports, currentPage, rowsPerPage]);

  const totalPages = Math.ceil(filteredReports.length / rowsPerPage);

  // Checkbox handlers
  const handleCheckAll = (e) => {
    if (e.target.checked) {
      setCheckedReports(new Set(filteredReports.map((r) => r.id)));
    } else {
      setCheckedReports(new Set());
    }
  };

  const handleCheckReport = (id) => {
    const next = new Set(checkedReports);
    if (next.has(id)) {
      next.delete(id);
    } else {
      next.add(id);
    }
    setCheckedReports(next);
  };

  // Actions
  const handleMarkResolved = (rep) => {
    const updated = reportsList.map((r) => {
      if (r.id === rep.id) {
        return { ...r, status: "Resolved" };
      }
      return r;
    });
    setReportsList(updated);
    if (selectedReport && selectedReport.id === rep.id) {
      setSelectedReport({ ...selectedReport, status: "Resolved" });
    }
    toast.success(`Report "${rep.id}" successfully resolved!`, {
      icon: "✅",
      style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
    });
  };

  const handleDismissReport = (rep) => {
    const updated = reportsList.map((r) => {
      if (r.id === rep.id) {
        return { ...r, status: "Rejected" };
      }
      return r;
    });
    setReportsList(updated);
    if (selectedReport && selectedReport.id === rep.id) {
      setSelectedReport({ ...selectedReport, status: "Rejected" });
    }
    toast.success(`Report "${rep.id}" has been dismissed.`, {
      icon: "ℹ️",
      style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
    });
  };

  const handleAssignAdmin = (rep) => {
    const adminName = window.prompt("Assign report to (Sarah Wilson, David Brown, Michael Clark, Jessica Lee):", rep.assignedTo?.name || "Sarah Wilson");
    if (!adminName) return;

    const avatars = {
      "Sarah Wilson": "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=100&h=100&q=80",
      "David Brown": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&h=100&q=80",
      "Michael Clark": "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&h=100&q=80",
      "Jessica Lee": "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&h=100&q=80"
    };

    const updated = reportsList.map((r) => {
      if (r.id === rep.id) {
        return {
          ...r,
          assignedTo: {
            name: adminName,
            avatar: avatars[adminName] || "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&h=100&q=80"
          }
        };
      }
      return r;
    });
    setReportsList(updated);
    if (selectedReport && selectedReport.id === rep.id) {
      setSelectedReport({
        ...selectedReport,
        assignedTo: {
          name: adminName,
          avatar: avatars[adminName] || "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&h=100&q=80"
        }
      });
    }
    toast.success(`Assigned report ${rep.id} to ${adminName}`);
  };

  const handleSuspendListing = (rep) => {
    const listingId = rep.reportedItem.id;
    if (window.confirm(`Are you sure you want to SUSPEND listing "${rep.reportedItem.title}" (${listingId})?`)) {
      // Sync suspension in dynamic state
      toast.error(`Listing ${listingId} is suspended. Landlord ${rep.reportedItem.landlord} notified.`, {
        icon: "🚨",
        duration: 4000
      });
    }
  };

  const handleWarnLandlord = (rep) => {
    const warningText = window.prompt(`Enter warning message to send to landlord "${rep.reportedItem.landlord}":`, "Your property listing has received multiple reports regarding inaccurate data. Please correct it immediately.");
    if (warningText === null) return;
    toast.success(`Warning email dispatched to ${rep.reportedItem.landlord} successfully.`, { icon: "✉️" });
  };

  const handleEscalateReport = (rep) => {
    const updated = reportsList.map((r) => {
      if (r.id === rep.id) {
        return { ...r, severity: "High" };
      }
      return r;
    });
    setReportsList(updated);
    if (selectedReport && selectedReport.id === rep.id) {
      setSelectedReport({ ...selectedReport, severity: "High" });
    }
    toast.error(`Report ${rep.id} escalated to HIGH severity.`, { icon: "🔥" });
  };

  const handleDeleteReport = (rep) => {
    if (window.confirm(`Permanently delete report record "${rep.id}"?`)) {
      const nextList = reportsList.filter((r) => r.id !== rep.id);
      setReportsList(nextList);
      if (selectedReport && selectedReport.id === rep.id) {
        setSelectedReport(nextList[0] || null);
      }
      toast.success(`Report "${rep.id}" has been deleted.`);
    }
  };

  const handleResetFilters = () => {
    setSearchQuery("");
    setTypeFilter("All Types");
    setSeverityFilter("All");
    setRelationFilter("All (Property & User)");
    setAssignedFilter("All Admins");
    setTabFilter("All Reports");
    toast.success("Filters reset successfully!", {
      style: { borderRadius: "6px", background: "#1E293B", color: "#fff" }
    });
  };

  // Bulk Actions
  const handleBulkMarkResolved = () => {
    if (checkedReports.size === 0) {
      toast.error("Select reports first!");
      return;
    }
    const updated = reportsList.map((r) => {
      if (checkedReports.has(r.id)) {
        return { ...r, status: "Resolved" };
      }
      return r;
    });
    setReportsList(updated);
    setCheckedReports(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Successfully resolved ${checkedReports.size} reports!`);
  };

  const handleBulkDismiss = () => {
    if (checkedReports.size === 0) {
      toast.error("Select reports first!");
      return;
    }
    const updated = reportsList.map((r) => {
      if (checkedReports.has(r.id)) {
        return { ...r, status: "Rejected" };
      }
      return r;
    });
    setReportsList(updated);
    setCheckedReports(new Set());
    setBulkDropdownOpen(false);
    toast.success(`Successfully dismissed ${checkedReports.size} reports.`);
  };

  const handleBulkDelete = () => {
    if (checkedReports.size === 0) {
      toast.error("Select reports first!");
      return;
    }
    if (window.confirm(`Are you sure you want to delete ${checkedReports.size} selected reports?`)) {
      const nextList = reportsList.filter((r) => !checkedReports.has(r.id));
      setReportsList(nextList);
      setCheckedReports(new Set());
      setBulkDropdownOpen(false);
      toast.success("Selected reports deleted successfully.");
    }
  };

  // Export CSV function
  const handleExportReports = () => {
    let csvContent = "data:text/csv;charset=utf-8,";
    csvContent += "Report ID,Property ID,Property Title,Reporter,Reason,Severity,Status,Date,Assigned To\n";

    filteredReports.forEach((r) => {
      const row = `"${r.id}","${r.reportedItem.id}","${r.reportedItem.title}","${r.reporter.name}","${r.reason}","${r.severity}","${r.status}","${r.dateReported} ${r.timeReported}","${r.assignedTo?.name || "Unassigned"}"`;
      csvContent += row + "\n";
    });

    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `reports_export_${new Date().toISOString().split("T")[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    toast.success("CSV export downloaded successfully!", { icon: "📥" });
  };

  // Save Settings Modal Configurations
  const handleSaveSettings = (e) => {
    e.preventDefault();
    setSettingsModalOpen(false);
    toast.success("Report settings updated successfully!", { icon: "⚙️" });
  };

  // Details Review split panel view
  if (isReviewMode && selectedReport) {
    return (
      <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-slate-50 animate-fadeIn">
        <Toaster position="top-right" />
        
        {/* HEADER SECTION */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
          <div>
            <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Reports & Flags Console</h1>
            <p className="text-sm text-[#64748B] mt-1 flex items-center gap-1.5 font-semibold">
              <span className="text-[#2563EB] hover:underline cursor-pointer" onClick={() => setIsReviewMode(false)}>Reports</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#64748B]">Review Case</span>
              <span className="text-slate-300">/</span>
              <span className="text-[#1E293B] font-bold">{selectedReport.id}</span>
            </p>
          </div>

          <button
            onClick={() => setIsReviewMode(false)}
            className="flex items-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all shadow-xs cursor-pointer"
          >
            <ChevronLeft size={16} />
            <span>Back to Reports List</span>
          </button>
        </div>

        {/* DETAILS SUB-PANELS */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
          {/* LEFT SIDE PANEL - REPORT CASE INFO */}
          <div className="lg:col-span-7 bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-hidden">
            <div className="border-b border-[#F1F5F9] px-6 py-4 flex items-center justify-between bg-slate-50/50">
              <div className="flex items-center gap-3">
                <span className="text-sm font-bold text-[#0F172A]">Case File: {selectedReport.id}</span>
                <Badge type="severity" value={selectedReport.severity} />
              </div>
              <Badge type="status" value={selectedReport.status} />
            </div>

            {/* TAB SELECTOR */}
            <div className="flex border-b border-[#E2E8F0] px-6">
              {["Details", "Reporter & Evidence", "Timeline"].map((tab) => (
                <button
                  key={tab}
                  onClick={() => setReviewTab(tab)}
                  className={`px-4 py-3.5 text-xs font-bold border-b-4 transition-all whitespace-nowrap ${reviewTab === tab
                    ? "border-[#2563EB] text-[#2563EB]"
                    : "border-transparent text-[#64748B] hover:text-[#334155]"
                    }`}
                >
                  {tab}
                </button>
              ))}
            </div>

            <div className="p-6">
              {reviewTab === "Details" && (
                <div className="space-y-5">
                  <div>
                    <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider">Report Category / Reason</h4>
                    <p className="text-[15px] font-bold text-[#1E293B] mt-1.5 flex items-center gap-2">
                      <span className="p-1 rounded bg-red-50 text-red-500"><Flag size={14} className="fill-red-500" /></span>
                      <span>{selectedReport.reason}</span>
                      {selectedReport.subReason && (
                        <>
                          <span className="text-slate-300">|</span>
                          <span className="text-[#64748B] font-semibold text-sm">{selectedReport.subReason}</span>
                        </>
                      )}
                    </p>
                  </div>

                  <div>
                    <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider">Complaint Detail Description</h4>
                    <p className="text-sm text-[#475569] mt-2 bg-slate-50 rounded-md p-4 leading-relaxed font-medium border border-slate-100 italic">
                      "{selectedReport.description}"
                    </p>
                  </div>

                  <div className="grid grid-cols-2 gap-4 pt-2">
                    <div>
                      <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider">Date Logged</h4>
                      <p className="text-xs font-bold text-[#334155] mt-1.5 flex items-center gap-1.5">
                        <Calendar size={13} className="text-[#64748B]" />
                        <span>{selectedReport.dateReported} at {selectedReport.timeReported}</span>
                      </p>
                    </div>

                    <div>
                      <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider">Current Case Assignment</h4>
                      <div className="flex items-center gap-2 mt-1.5">
                        <img
                          src={selectedReport.assignedTo?.avatar || "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=50&h=50&q=80"}
                          alt={selectedReport.assignedTo?.name}
                          className="w-6 h-6 rounded-full object-cover border border-slate-200"
                        />
                        <span className="text-xs font-bold text-[#334155]">{selectedReport.assignedTo?.name || "Unassigned"}</span>
                        <button
                          onClick={() => handleAssignAdmin(selectedReport)}
                          className="text-[10px] font-extrabold text-[#2563EB] hover:underline ml-1"
                        >
                          Reassign
                        </button>
                      </div>
                    </div>
                  </div>

                  <div className="border-t border-slate-100 pt-4 flex flex-wrap gap-2.5">
                    {selectedReport.isRepeatOffender && (
                      <span className="px-2.5 py-1 bg-amber-50 border border-amber-200 text-amber-700 text-[10px] font-extrabold rounded-md uppercase tracking-wider flex items-center gap-1">
                        <RefreshCw size={11} className="animate-spin" style={{ animationDuration: '6s' }} />
                        <span>Repeat Offender</span>
                      </span>
                    )}
                    {selectedReport.isFraudRisk && (
                      <span className="px-2.5 py-1 bg-red-50 border border-red-200 text-red-700 text-[10px] font-extrabold rounded-md uppercase tracking-wider flex items-center gap-1 animate-pulse">
                        <ShieldAlert size={11} />
                        <span>Fraud Risk Alert</span>
                      </span>
                    )}
                  </div>
                </div>
              )}

              {reviewTab === "Reporter & Evidence" && (
                <div className="space-y-6">
                  {/* Reporter Card */}
                  <div className="bg-slate-50 border border-slate-100 rounded-md p-4 flex items-start gap-4">
                    <img
                      src={selectedReport.reporter.avatar}
                      alt={selectedReport.reporter.name}
                      className="w-12 h-12 rounded-full object-cover border border-slate-200"
                    />
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center justify-between">
                        <h4 className="text-sm font-bold text-[#1E293B]">{selectedReport.reporter.name}</h4>
                        <span className="px-2 py-0.5 rounded bg-blue-50 text-blue-600 text-[10px] font-bold uppercase">{selectedReport.reporter.role}</span>
                      </div>
                      
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-2 mt-3">
                        <p className="text-xs text-[#64748B] flex items-center gap-1.5 font-semibold">
                          <Mail size={12} />
                          <span className="truncate">{selectedReport.reporter.email}</span>
                        </p>
                        <p className="text-xs text-[#64748B] flex items-center gap-1.5 font-semibold">
                          <Phone size={12} />
                          <span>{selectedReport.reporter.phone}</span>
                        </p>
                      </div>
                    </div>
                  </div>

                  {/* Evidence Media */}
                  <div>
                    <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider mb-2.5">Evidence / Attachment Proof</h4>
                    {selectedReport.evidenceImage ? (
                      <div className="border border-slate-200 rounded-md overflow-hidden bg-slate-50 p-2 max-w-md">
                        <img
                          src={selectedReport.evidenceImage}
                          alt="Evidence upload"
                          className="w-full h-48 object-cover rounded-sm hover:scale-[1.02] transition-transform duration-200 cursor-zoom-in"
                        />
                        <p className="text-[10px] font-bold text-[#64748B] mt-2 text-center">
                          Evidence attachment submitted by reporter
                        </p>
                      </div>
                    ) : (
                      <div className="border border-dashed border-slate-200 rounded-md p-6 text-center text-[#64748B] text-xs">
                        No image evidence uploaded for this report. Case relies on textual description and listing analysis.
                      </div>
                    )}
                  </div>
                </div>
              )}

              {reviewTab === "Timeline" && (
                <div className="space-y-4">
                  <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider mb-4">Case History Timeline</h4>
                  
                  <div className="relative border-l border-slate-200 pl-4 ml-2 space-y-5">
                    <div className="relative">
                      <span className="absolute -left-[21px] top-1 bg-red-500 w-2.5 h-2.5 rounded-full ring-4 ring-white" />
                      <div className="flex items-center justify-between text-xs">
                        <span className="font-bold text-[#1E293B]">Report Submitted</span>
                        <span className="text-[#94A3B8] font-medium">{selectedReport.dateReported} {selectedReport.timeReported}</span>
                      </div>
                      <p className="text-xs text-[#64748B] mt-0.5 font-medium">Logged by {selectedReport.reporter.name} ({selectedReport.reporter.role}) against property ID {selectedReport.reportedItem.id}.</p>
                    </div>

                    <div className="relative">
                      <span className="absolute -left-[21px] top-1 bg-[#2563EB] w-2.5 h-2.5 rounded-full ring-4 ring-white" />
                      <div className="flex items-center justify-between text-xs">
                        <span className="font-bold text-[#1E293B]">Assigned to Admin Team</span>
                        <span className="text-[#94A3B8] font-medium">{selectedReport.dateReported} 12:30 PM</span>
                      </div>
                      <p className="text-xs text-[#64748B] mt-0.5 font-medium">Automated routing designated the case to {selectedReport.assignedTo?.name || "System"}.</p>
                    </div>

                    {selectedReport.status !== "Open" && (
                      <div className="relative">
                        <span className="absolute -left-[21px] top-1 bg-purple-500 w-2.5 h-2.5 rounded-full ring-4 ring-white" />
                        <div className="flex items-center justify-between text-xs">
                          <span className="font-bold text-[#1E293B]">Status Altered: Under Review</span>
                          <span className="text-[#94A3B8] font-medium">{selectedReport.dateReported} 02:15 PM</span>
                        </div>
                        <p className="text-xs text-[#64748B] mt-0.5 font-medium">Moderator {selectedReport.assignedTo?.name} locked listing and initiated safety checks.</p>
                      </div>
                    )}

                    {selectedReport.status === "Resolved" && (
                      <div className="relative">
                        <span className="absolute -left-[21px] top-1 bg-emerald-500 w-2.5 h-2.5 rounded-full ring-4 ring-white" />
                        <div className="flex items-center justify-between text-xs">
                          <span className="font-bold text-emerald-600">Case Resolved Successfully</span>
                          <span className="text-[#94A3B8] font-medium">May 29, 2024 10:00 AM</span>
                        </div>
                        <p className="text-xs text-[#64748B] mt-0.5 font-medium">Verified case details and finalized listing actions.</p>
                      </div>
                    )}
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* RIGHT SIDE PANEL - MODERATION ACTION PANEL */}
          <div className="lg:col-span-5 space-y-6">
            
            {/* Target Property Card */}
            <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs p-5">
              <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider mb-3.5">Target Content Item</h4>
              
              <div className="flex gap-4">
                <img
                  src={selectedReport.reportedItem.image}
                  alt={selectedReport.reportedItem.title}
                  className="w-16 h-16 rounded border border-slate-100 object-cover shrink-0"
                />
                <div className="flex-1 min-w-0">
                  <span className="px-2 py-0.5 rounded bg-slate-100 text-slate-700 text-[9px] font-bold uppercase tracking-wider">Property Listing</span>
                  <h3 className="text-sm font-bold text-[#0F172A] truncate mt-1 leading-tight">{selectedReport.reportedItem.title}</h3>
                  <p className="text-[11px] text-[#64748B] font-bold mt-1">ID: {selectedReport.reportedItem.id} | {selectedReport.reportedItem.price}</p>
                  
                  <div className="flex items-center gap-1.5 mt-2.5 text-xs text-[#64748B]">
                    <img
                      src={selectedReport.reportedItem.landlordAvatar || "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=50&h=50&q=80"}
                      alt={selectedReport.reportedItem.landlord}
                      className="w-4 h-4 rounded-full object-cover"
                    />
                    <span className="font-semibold text-slate-700">Host: {selectedReport.reportedItem.landlord}</span>
                  </div>
                </div>
              </div>

              <div className="mt-4 pt-3 border-t border-slate-100 flex items-center justify-between">
                <span className="text-[10px] font-bold text-[#64748B]">Target Landlord: {selectedReport.reportedItem.landlord}</span>
                <button
                  onClick={() => toast.success("Opening listing detail popup...")}
                  className="text-xs font-bold text-[#2563EB] hover:underline flex items-center gap-1"
                >
                  <span>Analyze Listing</span>
                  <ExternalLink size={12} />
                </button>
              </div>
            </div>

            {/* Checklist */}
            <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs p-5">
              <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider mb-3">Moderation Safety Checklist</h4>
              
              <div className="space-y-2.5">
                {checklist.map((item) => (
                  <label
                    key={item.id}
                    className={`flex items-start gap-3 p-2.5 rounded border transition-colors cursor-pointer text-xs font-semibold ${item.verified ? "bg-[#EFF6FF] border-[#BFDBFE]/60 text-[#1E293B]" : "bg-white border-[#E2E8F0] hover:bg-slate-50 text-[#475569]"}`}
                  >
                    <input
                      type="checkbox"
                      checked={item.verified}
                      onChange={() => handleToggleChecklistItem(item.id)}
                      className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 mt-0.5 cursor-pointer shrink-0"
                    />
                    <span className="leading-tight">{item.label}</span>
                  </label>
                ))}
              </div>
            </div>

            {/* Internal notes and console controls */}
            <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs p-5 space-y-4">
              <div>
                <h4 className="text-xs font-extrabold text-[#64748B] uppercase tracking-wider">Administrative Decision Notes</h4>
                <textarea
                  value={moderatorNotes}
                  onChange={(e) => setModeratorNotes(e.target.value)}
                  placeholder="Record verification outcomes, correspondence summaries, or escalation reasons here..."
                  className="w-full mt-2.5 border border-[#E2E8F0] rounded-md p-3 text-xs focus:border-[#2563EB] outline-none font-medium h-24 resize-none bg-slate-50 hover:bg-slate-100/50 focus:bg-white text-slate-800 transition-colors"
                />
              </div>

              <div className="pt-2 border-t border-slate-100 flex flex-col gap-2">
                <div className="grid grid-cols-2 gap-2">
                  <button
                    onClick={() => handleMarkResolved(selectedReport)}
                    className="flex items-center justify-center gap-1.5 py-2.5 bg-emerald-600 hover:bg-emerald-700 text-white rounded-md text-xs font-bold transition-all shadow-xs cursor-pointer"
                  >
                    <CheckSquare size={13} />
                    <span>Approve & Resolve</span>
                  </button>

                  <button
                    onClick={() => handleDismissReport(selectedReport)}
                    className="flex items-center justify-center gap-1.5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-slate-50 text-[#334155] rounded-md text-xs font-bold transition-all shadow-xs cursor-pointer"
                  >
                    <X size={13} />
                    <span>Dismiss Report</span>
                  </button>
                </div>

                <div className="grid grid-cols-2 gap-2 mt-1">
                  <button
                    onClick={() => handleWarnLandlord(selectedReport)}
                    className="flex items-center justify-center gap-1.5 py-2 px-3 bg-amber-50 hover:bg-amber-100 border border-amber-200 text-amber-700 rounded-md text-xs font-bold transition-all cursor-pointer"
                  >
                    <Mail size={13} />
                    <span>Warn Landlord</span>
                  </button>

                  <button
                    onClick={() => handleSuspendListing(selectedReport)}
                    className="flex items-center justify-center gap-1.5 py-2 px-3 bg-red-50 hover:bg-red-100 border border-red-200 text-red-700 rounded-md text-xs font-bold transition-all cursor-pointer animate-pulse hover:animate-none"
                  >
                    <Ban size={13} />
                    <span>Suspend Listing</span>
                  </button>
                </div>

                <div className="border-t border-slate-100 my-1 pt-2 flex items-center justify-between">
                  <button
                    onClick={() => handleEscalateReport(selectedReport)}
                    className="text-xs font-bold text-orange-600 hover:underline flex items-center gap-1"
                  >
                    <AlertTriangle size={13} />
                    <span>Escalate Case</span>
                  </button>

                  <button
                    onClick={() => {
                      handleDeleteReport(selectedReport);
                      setIsReviewMode(false);
                    }}
                    className="text-xs font-bold text-red-600 hover:underline flex items-center gap-1"
                  >
                    <Trash2 size={13} />
                    <span>Delete Record</span>
                  </button>
                </div>
              </div>
            </div>

          </div>
        </div>
      </div>
    );
  }

  // Otherwise, render main dashboard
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
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Reports & Flags Management</h1>
          <p className="text-sm text-[#64748B] mt-1">
            Monitor and manage all reported content, flagged users and property listings.
          </p>
        </div>

        {/* Header Action Buttons */}
        <div className="flex items-center gap-3 shrink-0 w-full sm:w-auto">
          {/* Reset filters */}
          <button
            onClick={handleResetFilters}
            title="Reset Filters"
            className="p-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md transition-all shadow-xs cursor-pointer"
          >
            <SlidersHorizontal size={16} />
          </button>

          {/* Export Reports CSV */}
          <button
            onClick={handleExportReports}
            className="flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all shadow-xs cursor-pointer"
          >
            <Download size={16} className="text-[#64748B]" />
            <span>Export Reports</span>
          </button>

          {/* Report Settings Trigger */}
          <button
            onClick={() => setSettingsModalOpen(true)}
            className="flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-md text-sm font-semibold transition-all shadow-sm hover:shadow-blue-100 cursor-pointer"
          >
            <Plus size={16} />
            <span>Report Settings</span>
          </button>
        </div>
      </div>

      {/* METRICS CARDS ROW (5 CARDS) */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4 mb-6">
        <MetricsCard
          icon={Shield}
          title="Total Reports"
          value={stats.all}
          trendText="+12% this week"
          colorTheme="red"
        />
        <MetricsCard
          icon={Clock}
          title="Open Reports"
          value={stats.open}
          trendText="+8% this week"
          colorTheme="orange"
        />
        <MetricsCard
          icon={Eye}
          title="Under Review"
          value={stats.underReview}
          trendText="-5% this week"
          colorTheme="purple"
        />
        <MetricsCard
          icon={CheckCircle}
          title="Resolved"
          value={stats.resolved}
          trendText="+18% this week"
          colorTheme="green"
        />
        <MetricsCard
          icon={X}
          title="Rejected / Dismissed"
          value={stats.rejected}
          trendText="+4% this week"
          colorTheme="slate"
        />
      </div>

      {/* TABS SELECTOR ROW */}
      <div className="flex border-b border-[#E2E8F0] mb-4 overflow-x-auto scrollbar-none justify-between items-center bg-white rounded-t-md p-1 border-x border-t">
        <div className="flex overflow-x-auto scrollbar-none">
          {[
            { label: "All Reports", count: stats.all, bg: "bg-slate-100 text-slate-700" },
            { label: "Open", count: stats.open, bg: "bg-[#FEF3C7] text-[#D97706]" },
            { label: "Under Review", count: stats.underReview, bg: "bg-[#F3E8FF] text-[#7C3AED]" },
            { label: "Resolved", count: stats.resolved, bg: "bg-[#DCFCE7] text-[#16A34A]" },
            { label: "Rejected", count: stats.rejected, bg: "bg-slate-100 text-slate-500" },
            { label: "High Priority", count: stats.highPriority, bg: "bg-[#FEE2E2] text-[#DC2626]" }
          ].map((tab) => (
            <button
              key={tab.label}
              onClick={() => setTabFilter(tab.label)}
              className={`px-4 py-3 text-xs font-bold border-b-4 transition-all whitespace-nowrap flex items-center gap-2 ${tabFilter === tab.label
                ? "border-[#2563EB] text-[#2563EB]"
                : "border-transparent text-[#64748B] hover:text-[#334155]"
                }`}
            >
              <span>{tab.label}</span>
              <span className={`px-2 py-0.5 rounded-md text-[10px] font-extrabold ${tab.bg}`}>
                {tab.count}
              </span>
            </button>
          ))}
        </div>

        {/* BULK ACTIONS CONTROL */}
        {checkedReports.size > 0 && (
          <div className="relative mr-3 shrink-0">
            <button
              onClick={() => setBulkDropdownOpen(!bulkDropdownOpen)}
              className="flex items-center gap-1.5 px-3 py-1.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold rounded-md transition-all cursor-pointer"
            >
              <span>Bulk Actions ({checkedReports.size})</span>
              <ChevronDown size={12} />
            </button>

            {bulkDropdownOpen && (
              <>
                <div className="fixed inset-0 z-40" onClick={() => setBulkDropdownOpen(false)} />
                <div className="absolute right-0 mt-2 w-48 bg-white border border-slate-200 rounded-md shadow-lg py-1.5 z-50 text-left animate-slideIn">
                  <button
                    onClick={handleBulkMarkResolved}
                    className="w-full px-3.5 py-2 text-xs font-semibold text-emerald-600 hover:bg-emerald-50 flex items-center gap-2 transition-colors cursor-pointer"
                  >
                    <CheckSquare size={13} />
                    <span>Resolve Selected</span>
                  </button>
                  <button
                    onClick={handleBulkDismiss}
                    className="w-full px-3.5 py-2 text-xs font-semibold text-slate-600 hover:bg-slate-50 flex items-center gap-2 transition-colors cursor-pointer"
                  >
                    <X size={13} />
                    <span>Dismiss Selected</span>
                  </button>
                  <div className="border-t border-slate-100 my-1"></div>
                  <button
                    onClick={handleBulkDelete}
                    className="w-full px-3.5 py-2 text-xs font-bold text-red-600 hover:bg-red-50 flex items-center gap-2 transition-colors cursor-pointer"
                  >
                    <Trash2 size={13} />
                    <span>Delete Selected</span>
                  </button>
                </div>
              </>
            )}
          </div>
        )}
      </div>

      <div className="space-y-6 w-full min-w-0">
        
        {/* FILTERS CONTAINER CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs">
          <div className="grid grid-cols-1 sm:grid-cols-12 gap-4 items-end">
            
            {/* REPORT TYPE */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2.5">
              <span className="text-xs font-bold text-[#64748B]">Report Type</span>
              <div className="relative">
                <select
                  value={typeFilter}
                  onChange={(e) => setTypeFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All Types">All Types</option>
                  <option value="Fake Property">Fake Property</option>
                  <option value="Scam / Fraud">Scam / Fraud</option>
                  <option value="Duplicate Listing">Duplicate Listing</option>
                  <option value="Inappropriate Images">Inappropriate Images</option>
                  <option value="Wrong Pricing">Wrong Pricing</option>
                  <option value="Spam / Irrelevant">Spam / Irrelevant</option>
                  <option value="Unresponsive Landlord">Unresponsive Landlord</option>
                </select>
                <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* SEVERITY */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-bold text-[#64748B]">Severity</span>
              <div className="relative">
                <select
                  value={severityFilter}
                  onChange={(e) => setSeverityFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All">All</option>
                  <option value="High">High</option>
                  <option value="Medium">Medium</option>
                  <option value="Low">Low</option>
                </select>
                <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* RELATED TO */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-bold text-[#64748B]">Related To</span>
              <div className="relative">
                <select
                  value={relationFilter}
                  onChange={(e) => setRelationFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All (Property & User)">All (Property & User)</option>
                  <option value="Property Only">Property Only</option>
                  <option value="User Only">User Only</option>
                </select>
                <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* DATE RANGE */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-bold text-[#64748B]">Date Range</span>
              <div className="relative">
                <select
                  value={dateFilter}
                  onChange={(e) => setDateFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All Time">All Time</option>
                  <option value="Today">Today</option>
                  <option value="May 1 - May 31, 2024">May 1 - May 31, 2024</option>
                  <option value="Last 30 Days">Last 30 Days</option>
                </select>
                <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* ASSIGNED TO */}
            <div className="flex flex-col gap-1.5 sm:col-span-6 lg:col-span-2">
              <span className="text-xs font-bold text-[#64748B]">Assigned To</span>
              <div className="relative">
                <select
                  value={assignedFilter}
                  onChange={(e) => setAssignedFilter(e.target.value)}
                  className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                >
                  <option value="All Admins">All Admins</option>
                  <option value="Sarah Wilson">Sarah Wilson</option>
                  <option value="David Brown">David Brown</option>
                  <option value="Michael Clark">Michael Clark</option>
                  <option value="Jessica Lee">Jessica Lee</option>
                </select>
                <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
              </div>
            </div>

            {/* ACTION RESET */}
            <div className="flex gap-2 sm:col-span-12 lg:col-span-1.5 w-full">
              <button
                onClick={handleResetFilters}
                className="flex-1 px-4 py-2.5 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-xs font-bold transition-all cursor-pointer shadow-xs whitespace-nowrap text-center"
              >
                Reset
              </button>
            </div>
          </div>
        </div>

        {/* ALERTS ROW & VIEWS LINK */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 items-center">
          
          {/* High Priority Reports */}
          <div
            onClick={() => setTabFilter("High Priority")}
            className="md:col-span-1 p-4 bg-[#FFF5F5] border border-[#FEE2E2] rounded-md flex items-center justify-between cursor-pointer hover:border-red-300 transition-all shadow-3xs"
          >
            <div className="flex items-center gap-3">
              <div className="p-2 bg-red-100 text-[#DC2626] rounded-full shrink-0">
                <AlertTriangle size={18} />
              </div>
              <div>
                <h4 className="text-xs font-extrabold text-[#3F0F0F] uppercase">High Priority Reports</h4>
                <p className="text-[10px] text-[#A63A3A] font-semibold mt-0.5">Require immediate attention</p>
              </div>
            </div>
            <span className="text-2xl font-black text-[#DC2626]">{stats.highPriority}</span>
          </div>

          {/* Repeat Offenders */}
          <div
            onClick={() => {
              setSearchQuery("");
              setTabFilter("All Reports");
              toast.success("Filtered repeat offender accounts!");
              // Simply set query to john/david which represents the offender landlord in mock data
              setSearchQuery("Smith");
            }}
            className="md:col-span-1 p-4 bg-[#FFFBF0] border border-[#FEF3C7] rounded-md flex items-center justify-between cursor-pointer hover:border-amber-300 transition-all shadow-3xs"
          >
            <div className="flex items-center gap-3">
              <div className="p-2 bg-amber-100 text-[#D97706] rounded-full shrink-0">
                <RefreshCw size={18} />
              </div>
              <div>
                <h4 className="text-xs font-extrabold text-[#3B200A] uppercase">Repeat Offenders</h4>
                <p className="text-[10px] text-[#A15809] font-semibold mt-0.5">Users with multiple reports</p>
              </div>
            </div>
            <span className="text-2xl font-black text-[#D97706]">{stats.repeatOffenders}</span>
          </div>

          {/* Fraud Risk Alerts */}
          <div
            onClick={() => {
              setTabFilter("All Reports");
              setTypeFilter("Scam / Fraud");
              toast.success("Filtered to high-risk fraud cases!");
            }}
            className="md:col-span-1 p-4 bg-[#F0F7FF] border border-[#EFF6FF] rounded-md flex items-center justify-between cursor-pointer hover:border-blue-300 transition-all shadow-3xs"
          >
            <div className="flex items-center gap-3">
              <div className="p-2 bg-blue-100 text-[#2563EB] rounded-full shrink-0">
                <ShieldAlert size={18} />
              </div>
              <div>
                <h4 className="text-xs font-extrabold text-[#0B2154] uppercase">Fraud Risk Alerts</h4>
                <p className="text-[10px] text-[#1E40AF] font-semibold mt-0.5">Potential scam or fraud cases</p>
              </div>
            </div>
            <span className="text-2xl font-black text-[#2563EB]">{stats.fraudRisk}</span>
          </div>

          {/* View All Alerts Trigger */}
          <div className="md:col-span-1 text-right">
            <button
              onClick={() => {
                setTabFilter("High Priority");
                toast.success("Loaded all critical security cases");
              }}
              className="text-xs font-bold text-[#2563EB] hover:underline inline-flex items-center gap-1 px-4 py-2 hover:bg-blue-50/50 rounded-md transition-all cursor-pointer"
            >
              <span>View All Alerts</span>
              <ChevronRight size={14} className="mt-0.5" />
            </button>
          </div>
        </div>

        {/* MAIN DATA TABLE CARD */}
        <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-hidden flex flex-col w-full min-w-0">
          
          {/* Table Search & Total Count info bar */}
          <div className="flex flex-col md:flex-row items-center justify-between gap-4 p-5 border-b border-[#F1F5F9] bg-white">
            <div className="flex items-center gap-3 w-full md:w-auto">
              <span className="text-[15px] font-bold text-[#1E293B]">
                Showing {filteredReports.length > 0 ? (currentPage - 1) * rowsPerPage + 1 : 0} to {Math.min(currentPage * rowsPerPage, filteredReports.length)} of {filteredReports.length} reports
              </span>
            </div>

            <div className="relative w-full md:w-80">
              <Search size={14} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8]" />
              <input
                type="text"
                placeholder="Search reports, properties, landlords, reporters..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                className="bg-slate-50 hover:bg-slate-100/60 focus:bg-white border border-[#E2E8F0] focus:border-[#CBD5E1] rounded-md pl-9 pr-8 py-2 text-xs outline-none text-[#1E293B] transition-all w-full font-semibold shadow-3xs"
              />
              {searchQuery && (
                <button
                  onClick={() => setSearchQuery("")}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer"
                >
                  <X size={12} />
                </button>
              )}
            </div>
          </div>

          {/* Table element */}
          <div className="overflow-x-auto scrollbar-none w-full min-w-0">
            <table className="w-full text-left border-collapse min-w-[1100px] whitespace-nowrap">
              <thead>
                <tr className="bg-white border-b border-[#F1F5F9]">
                  <th className="py-4 px-5 w-12 text-center">
                    <input
                      type="checkbox"
                      onChange={handleCheckAll}
                      checked={filteredReports.length > 0 && checkedReports.size === filteredReports.length}
                      className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                    />
                  </th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Report ID</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Reported Item</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Reporter</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Reason</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Severity</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Status</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Date Reported</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Assigned To</th>
                  <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider text-center">Actions</th>
                </tr>
              </thead>

              <tbody className="divide-y divide-[#F1F5F9]">
                {paginatedReports.length === 0 ? (
                  <tr>
                    <td colSpan="10" className="py-12 text-center text-[#64748B] text-sm">
                      <div className="flex flex-col items-center justify-center gap-2">
                        <AlertCircle size={36} className="text-[#94A3B8]" />
                        <span>No reports match search and filter criteria.</span>
                        <button
                          onClick={handleResetFilters}
                          className="mt-2 text-xs font-semibold text-[#2563EB] hover:underline"
                        >
                          Clear filters
                        </button>
                      </div>
                    </td>
                  </tr>
                ) : (
                  paginatedReports.map((rep) => {
                    const isChecked = checkedReports.has(rep.id);

                    return (
                      <tr key={rep.id} className="group hover:bg-[#F8FAFC]/80 transition-colors duration-150">
                        <td className="py-4 px-5 text-center">
                          <input
                            type="checkbox"
                            checked={isChecked}
                            onChange={() => handleCheckReport(rep.id)}
                            className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                          />
                        </td>

                        {/* Report ID */}
                        <td className="py-4 px-4 text-xs font-bold text-[#0F172A]">
                          {rep.id}
                        </td>

                        {/* Reported Item Detail */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <img
                              src={rep.reportedItem.image}
                              alt={rep.reportedItem.title}
                              className="w-12 h-12 rounded border border-[#E2E8F0] object-cover shrink-0"
                            />
                            <div className="flex flex-col min-w-0">
                              <span className="text-[13px] font-bold text-[#1E293B] truncate leading-tight group-hover:text-[#2563EB] transition-colors max-w-[180px]">
                                {rep.reportedItem.title}
                              </span>
                              <span className="text-[11px] text-[#64748B] mt-1 font-bold">
                                ID: {rep.reportedItem.id}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Reporter details */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-2.5">
                            <img
                              src={rep.reporter.avatar}
                              alt={rep.reporter.name}
                              className="w-7 h-7 rounded-full object-cover shrink-0 border border-slate-200 shadow-3xs"
                            />
                            <div className="flex flex-col min-w-0">
                              <span className="text-[12px] font-bold text-[#334155] leading-tight truncate">
                                {rep.reporter.name}
                              </span>
                              <span className="text-[9px] font-extrabold text-[#64748B] leading-tight mt-0.5">
                                {rep.reporter.role}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Reason / SubReason */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col min-w-0">
                            <span className="text-[12.5px] font-bold text-[#1E293B]">
                              {rep.reason}
                            </span>
                            <span className="text-[10px] text-[#64748B] mt-0.5 truncate max-w-[180px] font-semibold">
                              {rep.subReason}
                            </span>
                          </div>
                        </td>

                        {/* Severity Badge */}
                        <td className="py-4 px-4">
                          <Badge type="severity" value={rep.severity} />
                        </td>

                        {/* Status Badge */}
                        <td className="py-4 px-4">
                          <Badge type="status" value={rep.status} />
                        </td>

                        {/* Date & Time Reported */}
                        <td className="py-4 px-4">
                          <div className="flex flex-col text-xs font-semibold">
                            <span className="text-[#1E293B]">{rep.dateReported}</span>
                            <span className="text-[#94A3B8] text-[10px] mt-0.5 font-bold">{rep.timeReported}</span>
                          </div>
                        </td>

                        {/* Assigned To Administrator */}
                        <td className="py-4 px-4">
                          {rep.assignedTo ? (
                            <div className="flex items-center gap-2">
                              <img
                                src={rep.assignedTo.avatar}
                                alt={rep.assignedTo.name}
                                className="w-6 h-6 rounded-full object-cover border border-slate-200"
                              />
                              <span className="text-[11.5px] font-bold text-[#334155]">{rep.assignedTo.name}</span>
                            </div>
                          ) : (
                            <span className="text-slate-400 font-bold text-xs">-</span>
                          )}
                        </td>

                        {/* Actions */}
                        <td className="py-4 px-4 text-center relative">
                          <div className="flex items-center justify-center gap-2">
                            <button
                              onClick={() => {
                                setSelectedReport(rep);
                                setIsReviewMode(true);
                              }}
                              className="flex items-center gap-1.5 px-2.5 py-1.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-xs font-bold transition-all shadow-3xs cursor-pointer"
                            >
                              <Eye size={12} />
                              <span>Review</span>
                            </button>

                            <div className="relative">
                              <button
                                onClick={() => setOpenDropdownId(openDropdownId === rep.id ? null : rep.id)}
                                className={`p-1.5 rounded-md hover:bg-slate-100 transition-all ${openDropdownId === rep.id ? "text-[#2563EB] bg-blue-50" : "text-slate-400 hover:text-slate-600"}`}
                              >
                                <MoreVertical size={14} />
                              </button>

                              {openDropdownId === rep.id && (
                                <>
                                  <div className="fixed inset-0 z-40" onClick={() => setOpenDropdownId(null)} />
                                  <div className="absolute right-0 mt-2 w-48 bg-white border border-slate-200 rounded-md shadow-lg py-1.5 z-50 text-left animate-slideIn">
                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        setSelectedReport(rep);
                                        setIsReviewMode(true);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <Eye size={13} className="text-slate-400" />
                                      <span>Review Report Details</span>
                                    </button>

                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        handleAssignAdmin(rep);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <UserCheck size={13} className="text-slate-400" />
                                      <span>Assign to Admin</span>
                                    </button>

                                    {rep.status !== "Resolved" && (
                                      <button
                                        onClick={() => {
                                          setOpenDropdownId(null);
                                          handleMarkResolved(rep);
                                        }}
                                        className="w-full px-3.5 py-2 text-xs font-semibold text-emerald-600 hover:bg-emerald-50 flex items-center gap-2 transition-colors cursor-pointer"
                                      >
                                        <CheckSquare size={13} className="text-emerald-500" />
                                        <span>Mark as Resolved</span>
                                      </button>
                                    )}

                                    {rep.status !== "Rejected" && (
                                      <button
                                        onClick={() => {
                                          setOpenDropdownId(null);
                                          handleDismissReport(rep);
                                        }}
                                        className="w-full px-3.5 py-2 text-xs font-semibold text-slate-600 hover:bg-slate-50 flex items-center gap-2 transition-colors cursor-pointer"
                                      >
                                        <X size={13} className="text-slate-400" />
                                        <span>Dismiss Report</span>
                                      </button>
                                    )}

                                    <div className="border-t border-slate-100 my-1"></div>

                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        handleSuspendListing(rep);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-orange-600 hover:bg-orange-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <Ban size={13} className="text-orange-500" />
                                      <span>Suspend Listing</span>
                                    </button>

                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        handleWarnLandlord(rep);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-amber-600 hover:bg-amber-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <Mail size={13} className="text-amber-500" />
                                      <span>Warn Landlord</span>
                                    </button>

                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        handleEscalateReport(rep);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <AlertTriangle size={13} className="text-red-500" />
                                      <span>Escalate Report</span>
                                    </button>

                                    <div className="border-t border-slate-100 my-1"></div>

                                    <button
                                      onClick={() => {
                                        setOpenDropdownId(null);
                                        handleDeleteReport(rep);
                                      }}
                                      className="w-full px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 flex items-center gap-2 transition-colors cursor-pointer"
                                    >
                                      <Trash2 size={13} className="text-red-500" />
                                      <span>Delete Report</span>
                                    </button>
                                  </div>
                                </>
                              )}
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

          {/* TABLE FOOTER / PAGINATION FOOTER */}
          <div className="flex flex-col sm:flex-row items-center justify-between gap-4 px-6 py-4 border-t border-[#F1F5F9] bg-white">
            <div className="text-xs font-semibold text-[#64748B]">
              Showing {filteredReports.length > 0 ? (currentPage - 1) * rowsPerPage + 1 : 0} to {Math.min(currentPage * rowsPerPage, filteredReports.length)} of {filteredReports.length} reports
            </div>

            <div className="flex items-center gap-1">
              <button
                disabled={currentPage === 1}
                onClick={() => setCurrentPage(prev => Math.max(prev - 1, 1))}
                className="p-1.5 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#64748B] rounded-md transition-colors disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer"
              >
                <ChevronLeft size={15} />
              </button>
              
              {Array.from({ length: totalPages }, (_, i) => i + 1).map((pg) => (
                <button
                  key={pg}
                  onClick={() => setCurrentPage(pg)}
                  className={`px-3 py-1 border text-xs font-bold rounded-md transition-colors ${
                    pg === currentPage
                      ? "border-[#2563EB] bg-[#EFF6FF] text-[#2563EB]"
                      : "border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#64748B] cursor-pointer"
                  }`}
                >
                  {pg}
                </button>
              ))}

              <button
                disabled={currentPage === totalPages || totalPages === 0}
                onClick={() => setCurrentPage(prev => Math.min(prev + 1, totalPages))}
                className="p-1.5 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#64748B] rounded-md transition-colors disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer"
              >
                <ChevronRight size={15} />
              </button>
            </div>

            <div className="flex items-center gap-2">
              <span className="text-xs font-semibold text-[#64748B]">Rows per page:</span>
              <div className="relative">
                <select
                  value={rowsPerPage}
                  onChange={(e) => {
                    setRowsPerPage(Number(e.target.value));
                    setCurrentPage(1);
                  }}
                  className="border border-[#E2E8F0] rounded-md pl-3 pr-8 py-1 text-xs font-semibold outline-none bg-white text-[#1E293B] cursor-pointer appearance-none"
                >
                  <option value={10}>10</option>
                  <option value={25}>25</option>
                  <option value={50}>50</option>
                </select>
                <ChevronDown size={12} className="absolute right-2.5 top-1/2 -translate-y-1/2 text-[#64748B] pointer-events-none" />
              </div>
            </div>
          </div>

        </div>
      </div>

      {/* REPORT SETTINGS MODAL */}
      {settingsModalOpen && (
        <div className="fixed inset-0 bg-[#0F172A]/70 backdrop-blur-sm flex items-center justify-center z-50 p-4 animate-fadeIn">
          <div className="relative bg-white rounded-md max-w-md w-full border border-slate-200 shadow-2xl p-6 overflow-hidden animate-slideIn">
            <button
              onClick={() => setSettingsModalOpen(false)}
              className="absolute top-4 right-4 p-2 text-slate-400 hover:text-slate-800 bg-slate-100 hover:bg-slate-200 rounded-md transition-colors cursor-pointer"
            >
              <X size={18} />
            </button>

            <h3 className="text-md font-bold text-slate-800 mb-4 flex items-center gap-2">
              <Settings size={18} className="text-[#2563EB]" />
              <span>Safety & Flagging Settings</span>
            </h3>

            <form onSubmit={handleSaveSettings} className="space-y-4">
              
              {/* Trigger Threshold */}
              <div className="space-y-2">
                <label className="text-xs font-bold text-slate-700 flex justify-between">
                  <span>Auto-Suspend Threshold</span>
                  <span className="text-[#2563EB]">{settingsConfig.autoSuspendThreshold} Reports</span>
                </label>
                <input
                  type="range"
                  min="2"
                  max="10"
                  value={settingsConfig.autoSuspendThreshold}
                  onChange={(e) => setSettingsConfig({ ...settingsConfig, autoSuspendThreshold: Number(e.target.value) })}
                  className="w-full accent-[#2563EB] cursor-pointer"
                />
                <p className="text-[10px] text-slate-500 leading-tight">
                  Automatically flags and suspends a property listing once it accumulates this number of distinct user complaints.
                </p>
              </div>

              {/* Toggles */}
              <div className="space-y-3 pt-2">
                <label className="flex items-center gap-3 cursor-pointer text-xs font-bold text-slate-700">
                  <input
                    type="checkbox"
                    checked={settingsConfig.autoSuspendEnabled}
                    onChange={(e) => setSettingsConfig({ ...settingsConfig, autoSuspendEnabled: e.target.checked })}
                    className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                  />
                  <span>Enable Auto-Suspension Moderation</span>
                </label>

                <label className="flex items-center gap-3 cursor-pointer text-xs font-bold text-slate-700">
                  <input
                    type="checkbox"
                    checked={settingsConfig.highPriorityEmailAlerts}
                    onChange={(e) => setSettingsConfig({ ...settingsConfig, highPriorityEmailAlerts: e.target.checked })}
                    className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                  />
                  <span>Send Immediate Emails for High Priority Reports</span>
                </label>

                <label className="flex items-center gap-3 cursor-pointer text-xs font-bold text-slate-700">
                  <input
                    type="checkbox"
                    checked={settingsConfig.moderateImagesFirst}
                    onChange={(e) => setSettingsConfig({ ...settingsConfig, moderateImagesFirst: e.target.checked })}
                    className="rounded border-[#CBD5E1] text-[#2563EB] focus:ring-[#2563EB] w-4 h-4 cursor-pointer"
                  />
                  <span>Force Image Pre-Moderation Pipeline</span>
                </label>
              </div>

              {/* Default Assignee */}
              <div className="space-y-2 pt-2">
                <label className="text-xs font-bold text-slate-700">Default Safety Admin Assignee</label>
                <div className="relative">
                  <select
                    value={settingsConfig.autoAssignTo}
                    onChange={(e) => setSettingsConfig({ ...settingsConfig, autoAssignTo: e.target.value })}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-xs appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="Sarah Wilson">Sarah Wilson</option>
                    <option value="David Brown">David Brown</option>
                    <option value="Michael Clark">Michael Clark</option>
                    <option value="Jessica Lee">Jessica Lee</option>
                  </select>
                  <ChevronDown size={14} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* Action buttons */}
              <div className="pt-4 flex items-center justify-end gap-3 border-t border-slate-100">
                <button
                  type="button"
                  onClick={() => setSettingsModalOpen(false)}
                  className="px-4 py-2 border border-slate-200 hover:bg-slate-50 text-slate-700 text-xs font-bold rounded-md transition-all cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-4 py-2 bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold rounded-md transition-all shadow-xs cursor-pointer"
                >
                  Save Configuration
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default ReportsAndFlags;