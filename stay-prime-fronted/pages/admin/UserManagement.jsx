import React, { useState, useMemo, useEffect } from "react";
import { createPortal } from "react-dom";
import { useNavigate } from "react-router-dom";
import {
  Search,
  Plus,
  Download,
  Calendar,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Eye,
  EyeOff,
  MessageSquare,
  MoreVertical,
  X,
  Mail,
  Phone,
  Ban,
  CheckCircle,
  AlertCircle,
  Trash2,
  Edit2,
  Lock,
  Building,
  BadgeCheck,
  RefreshCw
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import config from "../../config/env";

const getAvatarUrl = (avatar) => {
  if (!avatar) return "";
  if (avatar.startsWith("http")) return avatar;
  if (avatar.startsWith("/uploads")) {
    return `${config.apiUrl.replace('/api/v1', '')}${avatar}`;
  }
  return avatar;
};

import useDebounce from "../../hooks/useDebounce";
import { useUsers, useCreateUser, useUpdateUser, useDeleteUser, useSubscriptionPlans, useResetUserPassword } from "../../hooks/queries/useUsers";
import Pagination from "../../components/common/Pagination";
import TableSkeleton from "../../components/common/TableSkeleton";

const UserManagement = () => {
  const navigate = useNavigate();

  const [selectedUser, setSelectedUser] = useState(null);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [sidebarTab, setSidebarTab] = useState("Overview"); // Overview or Activity

  // Filter States
  const [searchQuery, setSearchQuery] = useState("");
  const [tabFilter, setTabFilter] = useState("All Status"); // Kept name for compatibility, but acts as statusFilter
  const [roleFilter, setRoleFilter] = useState("All Roles");
  const [subscriptionFilter, setSubscriptionFilter] = useState("All Plans");
  const [statusFilter, setStatusFilter] = useState("All Status");
  const [dateFilter, setDateFilter] = useState("");
  const [sortBy, setSortBy] = useState("Newest First");

  // Selection States
  const [checkedUsers, setCheckedUsers] = useState(new Set());

  // Modals
  const [addUserModalOpen, setAddUserModalOpen] = useState(false);
  const [editUserModalOpen, setEditUserModalOpen] = useState(false);
  const [dropdownConfig, setDropdownConfig] = useState({ user: null, top: 0, left: 0 });

  // New User Form State
  const [newUser, setNewUser] = useState({
    name: "",
    email: "",
    phone: "",
    role: "Tenant",
    subscription: "Basic",
    status: "Active",
    verification: "Verified",
    propertiesCount: 0,
    favoritesCount: 0,
    reportsCount: 0,
    messagesCount: 0,
  });

  // Edit User Form State
  const [userToEdit, setUserToEdit] = useState(null);

  const [currentPage, setCurrentPage] = useState(1);
  const debouncedSearch = useDebounce(searchQuery, 500);

  const backendStatus = statusFilter === "All Status" ? "All" : statusFilter;
  const backendRole = roleFilter !== "All Roles" ? roleFilter : "All";

  // Use TanStack Query
  const { data: usersData, isLoading: loading, refetch, isFetching } = useUsers(
    currentPage,
    10,
    debouncedSearch,
    backendRole,
    backendStatus,
    sortBy,
    subscriptionFilter,
    "All Status", // verification filter (not in UI)
    dateFilter
  );

  const users = usersData?.items || [];
  const pagination = usersData?.pagination || { totalItems: 0, totalPages: 1, currentPage: 1, itemsPerPage: 10 };

  const createUserMutation = useCreateUser();
  const updateUserMutation = useUpdateUser();
  const deleteUserMutation = useDeleteUser();
  const { data: plansResponse } = useSubscriptionPlans();
  const rawPlans = plansResponse?.data?.items || plansResponse?.items || plansResponse?.data || [];

  // Reset Password State
  const [resetPasswordModalOpen, setResetPasswordModalOpen] = useState(false);
  const [userToReset, setUserToReset] = useState(null);
  const [resetPasswordData, setResetPasswordData] = useState({ password: "", confirmPassword: "" });
  const [showNewPassword, setShowNewPassword] = useState(false);
  const [showConfirmNewPassword, setShowConfirmNewPassword] = useState(false);
  const resetPasswordMutation = useResetUserPassword();

  // Use raw plans directly to have access to pricing
  const uniquePlans = Array.from(new Map(rawPlans.map(plan => [plan.name, plan])).values()).filter(Boolean);

  // Reset pagination when filters change
  useEffect(() => {
    setCurrentPage(1);
  }, [debouncedSearch, backendRole, backendStatus, sortBy, subscriptionFilter, statusFilter, dateFilter]);

  // Sync selected user with fresh data on refresh
  useEffect(() => {
    if (selectedUser && usersData?.items) {
      const freshUser = usersData.items.find(u => u.id === selectedUser.id);
      if (freshUser) {
        // Only update if data changed (to prevent unnecessary re-renders)
        setSelectedUser(prev => JSON.stringify(prev) !== JSON.stringify(freshUser) ? freshUser : prev);
      }
    }
  }, [usersData, selectedUser?.id]);

  // Derived metrics matching standard stats
  const activeCount = usersData?.metadata?.active || 0;
  const inactiveCount = usersData?.metadata?.inactive || 0;
  const totalCount = pagination.totalItems;

  const filteredUsers = users;

  // Bulk checking helper functions
  const handleCheckAll = (e) => {
    if (e.target.checked) {
      const allIds = filteredUsers.map((u) => u.id);
      setCheckedUsers(new Set(allIds));
    } else {
      setCheckedUsers(new Set());
    }
  };



  // Toggle user suspension from sidebar
  const handleToggleSuspend = async (user) => {
    const newStatus = user.status === "Inactive" ? true : false;
    try {
      await updateUserMutation.mutateAsync({ id: user.rawId, data: { isActive: newStatus } });
      const updatedStatus = newStatus ? "Active" : "Inactive";

      if (selectedUser && selectedUser.id === user.id) {
        setSelectedUser({ ...selectedUser, status: updatedStatus });
      }

      toast.success(`User ${user.name} is now ${updatedStatus}!`, {
        icon: updatedStatus === "Active" ? "✅" : "🚫",
        style: { borderRadius: "10px", background: "#333", color: "#fff" }
      });
    } catch (err) {
      toast.error("Failed to update user status");
    }
  };

  // Delete single user
  const handleDeleteUser = async (userToDelete) => {
    if (window.confirm(`Are you sure you want to delete ${userToDelete.name}?`)) {
      try {
        await deleteUserMutation.mutateAsync(userToDelete.rawId);
        if (selectedUser && selectedUser.id === userToDelete.id) {
          setSelectedUser(null);
        }
        toast.success(`${userToDelete.name} deleted successfully!`);
      } catch (err) {
        toast.error("Failed to delete user");
      }
    }
  };

  const handleVerifyUser = async (user) => {
    try {
      await updateUserMutation.mutateAsync({ id: user.rawId, data: { isVerified: 'approved' } });
      if (selectedUser && selectedUser.id === user.id) {
        setSelectedUser({ ...selectedUser, verification: "Verified" });
      }
      toast.success(`${user.name}'s account verified successfully!`, {
        icon: "✅",
        style: { borderRadius: "10px", background: "#333", color: "#fff" },
      });
    } catch (err) {
      toast.error("Failed to verify user");
    }
  };

  const handleResetPassword = (user) => {
    setUserToReset(user);
    setResetPasswordData({ password: "", confirmPassword: "" });
    setShowNewPassword(false);
    setShowConfirmNewPassword(false);
    setResetPasswordModalOpen(true);
  };

  const submitResetPassword = async (e) => {
    e.preventDefault();
    const { password, confirmPassword } = resetPasswordData;
    if (!password) return toast.error("Please enter a new password");
    if (password !== confirmPassword) return toast.error("Passwords do not match");

    const passwordRegex = /^(?=.*[a-zA-Z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&#]{8,}$/;
    if (!passwordRegex.test(password)) {
      return toast.error("Password must be at least 8 chars with letters, numbers, and symbols.");
    }

    try {
      await resetPasswordMutation.mutateAsync({ id: userToReset.rawId, password });
      toast.success(`Password for ${userToReset.name} reset successfully!`, {
        icon: "🔑",
        style: { borderRadius: "10px", background: "#333", color: "#fff" },
      });
      setResetPasswordModalOpen(false);
      setUserToReset(null);
    } catch (err) {
      const errorMsg = err?.response?.data?.message || err?.message || "Failed to reset password";
      toast.error(errorMsg);
    }
  };


  // Open Edit Dialog
  const openEditModal = (user) => {
    setUserToEdit({ ...user });
    setEditUserModalOpen(true);
  };

  // Handle Edit Submit
  const handleEditUserSubmit = async (e) => {
    e.preventDefault();
    if (!userToEdit.name || !userToEdit.email) {
      toast.error("Name and Email are required");
      return;
    }

    try {
      const data = {
        name: userToEdit.name,
        email: userToEdit.email,
        mobile: userToEdit.phone,
        role: userToEdit.role,
        isActive: userToEdit.status === "Active",
        isVerified: userToEdit.verification === "Verified" ? "approved" : userToEdit.verification === "Pending" ? "pending" : "rejected"
      };
      await updateUserMutation.mutateAsync({ id: userToEdit.rawId, data });

      setSelectedUser(userToEdit);
      setEditUserModalOpen(false);
      toast.success("User updated successfully!");
    } catch (err) {
      toast.error("Failed to update user details");
    }
  };

  // Add User Form Submission
  const handleAddUserSubmit = async (e) => {
    e.preventDefault();
    if (!newUser.name || !newUser.email) {
      toast.error("Please fill in Name and Email!");
      return;
    }

    try {
      const data = {
        name: newUser.name,
        email: newUser.email,
        mobile: newUser.phone,
        role: newUser.role,
        password: "defaultPassword123!", // Required by model
        isActive: newUser.status === "Active",
        isVerified: newUser.verification === "Verified" ? "approved" : newUser.verification === "Pending" ? "pending" : "rejected"
      };

      await createUserMutation.mutateAsync(data);

      setAddUserModalOpen(false);
      // Reset form
      setNewUser({
        name: "",
        email: "",
        phone: "",
        role: "Tenant",
        subscription: "Basic",
        status: "Active",
        verification: "Verified",
        propertiesCount: 0,
        favoritesCount: 0,
        reportsCount: 0,
        messagesCount: 0,
      });

      setCurrentPage(1);

      toast.success("New user added successfully!", {
        style: { borderRadius: "8px", background: "#1E293B", color: "#F8FAFC" }
      });
    } catch (err) {
      toast.error(typeof err === 'string' ? err : "Failed to create user");
    }
  };

  // Export Data to CSV
  const handleExportData = () => {
    let csvContent = "data:text/csv;charset=utf-8,";
    csvContent += "ID,Name,Email,Phone,Role,Subscription,Status,Joined On,Verification\n";

    filteredUsers.forEach((user) => {
      const row = `"${user.id}","${user.name}","${user.email}","${user.phone}","${user.role}","${user.subscription}","${user.status}","${user.joined}","${user.verification}"`;
      csvContent += row + "\n";
    });

    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `users_export_${new Date().toISOString().split('T')[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    toast.success("CSV export downloaded successfully!");
  };

  return (
    <div className=" -m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans">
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
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">User Management</h1>
          <p className="text-sm text-[#64748B] ">
            Manage all users on the platform. View, edit and take action on user accounts.
          </p>
        </div>

        {/* ACTION BUTTONS (Header matches the screenshot) */}
        <div className="flex items-center gap-3 shrink-0 w-full sm:w-auto">
          <button
            onClick={() => refetch()}
            disabled={isFetching}
            className={`flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all duration-200 shadow-sm cursor-pointer ${isFetching ? 'opacity-70 cursor-not-allowed' : ''}`}
          >
            <RefreshCw size={16} className={`text-[#64748B] ${isFetching ? 'animate-spin' : ''}`} />
            <span>Refresh</span>
          </button>

          <button
            onClick={() => navigate("/admin/users/add")}
            className="flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-md text-sm font-semibold transition-all duration-200 shadow-sm hover:shadow-blue-100 cursor-pointer"
          >
            <Plus size={18} />
            <span>Add User</span>
          </button>
        </div>
      </div>

      {/* TABS VIEW (Exactly Matches the Screenshot with brackets) */}
      <div className="flex border-b border-[#E2E8F0] mb-4">
        <button
          onClick={() => setStatusFilter("All Status")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${statusFilter === "All Status"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          All Users <span className="text-[12px]  ml-1 font-medium">({usersData?.metadata?.total || 0})</span>
        </button>

        <button
          onClick={() => setStatusFilter("Active")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${statusFilter === "Active"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          Active <span className="text-[12px] ml-1 font-medium">({activeCount})</span>
        </button>

        <button
          onClick={() => setStatusFilter("Inactive")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${statusFilter === "Inactive"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          Inactive <span className="text-[12px] ml-1 font-medium">({inactiveCount})</span>
        </button>

        <button
          onClick={() => setStatusFilter("Deleted")}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${statusFilter === "Deleted"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
            }`}
        >
          Deleted <span className="text-[12px] ml-1 font-medium">({usersData?.metadata?.deleted || 0})</span>
        </button>
      </div>


      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 items-start flex-1">

        {/* LEFT COLUMN: FILTERS + TABLE CARD (Takes 3 of 4 columns) */}
        <div className={`space-y-6 ${sidebarOpen && selectedUser ? "lg:col-span-3" : "lg:col-span-4"} w-full min-w-0`}>

          {/* FILTERS CONTAINER CARD */}
          <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs [&_select]:font-['Inter',sans-serif] [&_select]:font-normal [&_input]:font-['Inter',sans-serif] [&_input]:font-normal">
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-5">

              {/* ROLE FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Role</span>
                <div className="relative">
                  <select
                    value={roleFilter}
                    onChange={(e) => setRoleFilter(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="All Roles">All Roles</option>
                    <option value="Tenant">Tenant</option>
                    <option value="Landlord">Landlord</option>
                  </select>
                  <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* SUBSCRIPTION PLAN FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Subscription</span>
                <div className="relative">
                  <select
                    value={subscriptionFilter}
                    onChange={(e) => setSubscriptionFilter(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="All Plans">All Plans</option>
                    <option value="No Plan">No Plan</option>
                    {uniquePlans.map((plan) => (
                      <option key={plan.name} value={plan.name}>{plan.name} (XAF {plan.price})</option>
                    ))}
                  </select>
                  <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* ACCOUNT STATUS FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Account Status</span>
                <div className="relative">
                  <select
                    value={statusFilter}
                    onChange={(e) => setStatusFilter(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="All Status">All Status</option>
                    <option value="Active">Active</option>
                    <option value="Inactive">Inactive</option>
                    <option value="Deleted">Deleted</option>
                  </select>
                  <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* DATE FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Date Joined</span>
                <div className="relative">
                  <input
                    type="date"
                    value={dateFilter}
                    onChange={(e) => setDateFilter(e.target.value)}
                    onClick={(e) => {
                      try {
                        e.target.showPicker();
                      } catch (err) {
                        // Fallback for older browsers
                      }
                    }}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold transition-all cursor-pointer relative"
                  />
                </div>
              </div>
            </div>
          </div>

          {/* TABLE CONTROLS (Total Users on left, Sort on right) */}
          <div className="flex items-center justify-between px-1">
            <div className="flex items-center gap-3">
              <span className="text-[15px] font-bold text-[#1E293B]">
                Total Users: {totalCount}
              </span>

              {/* Subtle Search Input aligned inside the table controls for professional functionality */}
              <div className="relative hidden md:block">
                <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-[#94A3B8]" />
                <input
                  type="text"
                  placeholder="Quick search..."
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  className="bg-slate-100 hover:bg-slate-200/60 focus:bg-white border border-transparent focus:border-slate-200 rounded-lg pl-8 pr-7 py-1 text-xs outline-none text-[#1E293B] transition-all w-48"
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

          {/* TABLE DATA CARD */}
          <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-visible flex flex-col w-full min-w-0">
            <div className="overflow-x-auto overflow-y-visible scrollbar-none w-full min-w-0 min-h-[250px]">
              <table className="w-full text-left border-collapse min-w-[1100px] whitespace-nowrap">
                <thead>
                  <tr className="bg-white border-b border-[#F1F5F9]">
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">User</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Email</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Phone</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Role</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Subscription</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Status</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Joined On</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider text-center">Actions</th>
                  </tr>
                </thead>

                <tbody className="divide-y divide-[#F1F5F9]">
                  {loading ? (
                    <TableSkeleton columns={8} rows={10} />
                  ) : filteredUsers.length === 0 ? (
                    <tr>
                      <td colSpan="8" className="py-12 text-center text-[#64748B] text-sm">
                        <div className="flex flex-col items-center justify-center gap-2">
                          <AlertCircle size={36} className="text-[#94A3B8]" />
                          <span className="font-semibold text-[14px]">No users found</span>
                        </div>
                      </td>
                    </tr>
                  ) : (
                    filteredUsers.map((user) => {
                      const isSelected = selectedUser && selectedUser.id === user.id;
                      const isChecked = checkedUsers.has(user.id);

                      return (
                        <tr
                          key={user.id}
                          onClick={() => {
                            setSelectedUser(user);
                            setSidebarOpen(true);
                          }}
                          className={`group hover:bg-[#F8FAFC]/80 transition-colors duration-150 cursor-pointer ${isSelected ? "bg-[#F1F5F9]/60 font-medium" : ""
                            }`}
                        >
                          <td className="py-4 px-4">
                            <div className="flex items-center gap-3">
                              <img
                                src={getAvatarUrl(user.avatar)}
                                alt={user.name}
                                className="w-9 h-9 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
                              />
                              <div className="flex flex-col min-w-0">
                                <span className="text-[13px] font-bold text-[#1E293B] truncate leading-tight flex items-center gap-1">
                                  {user.name}
                                  {user.verification === "Verified" && (
                                    <BadgeCheck size={14} className="text-white fill-[#38BDF8] shrink-0" title="Verified User" />
                                  )}
                                </span>
                                <span className="text-[10px] text-[#94A3B8] font-mono mt-0.5 tracking-wider font-semibold">
                                  ID: {user.id}
                                </span>
                              </div>
                            </div>
                          </td>

                          <td className="py-4 px-4 text-[#475569] text-[13px] font-medium break-all">
                            {user.email}
                          </td>

                          <td className="py-4 px-4 text-[#475569] text-[13px]">
                            {user.phone || "-"}
                          </td>

                          <td className="py-4 px-4">
                            <span
                              className={`px-2.5 py-0.5 rounded text-[11px] font-bold inline-block transition-transform duration-100 ${user.role === "Landlord"
                                  ? "bg-[#FAF5FF] text-[#A855F7]"
                                  : "bg-[#EFF6FF] text-[#3B82F6]"
                                }`}
                            >
                              {user.role}
                            </span>
                          </td>

                          <td className="py-4 px-4">
                            <span
                              className={`px-2.5 py-0.5 rounded text-[11px] font-bold inline-block ${user.subscription === "Premium"
                                  ? "bg-[#FFFBEB] text-[#D97706]"
                                  : user.subscription === "Standard"
                                    ? "bg-[#EFF6FF] text-[#4F46E5]"
                                    : "bg-[#F1F5F9] text-[#475569]"
                                }`}
                            >
                              {user.subscription || "-"}
                            </span>
                          </td>

                          <td className="py-4 px-4">
                            <span
                              className={`px-2.5 py-0.5 rounded text-[11px] font-bold inline-flex items-center gap-1 ${user.status === "Active"
                                  ? "bg-[#ECFDF5] text-[#10B981]"
                                  : "bg-[#FEF2F2] text-[#EF4444]"
                                }`}
                            >
                              {user.status}
                            </span>
                          </td>

                          <td className="py-4 px-4 text-[#475569] text-[13px]">
                            {user.joined}
                          </td>

                          <td className="py-4 px-4 text-center relative overflow-visible" onClick={(e) => e.stopPropagation()}>
                            <div className="flex items-center justify-center gap-3">
                              <button
                                onClick={() => {
                                  setSelectedUser(user);
                                  setSidebarOpen(true);
                                  setSidebarTab("Overview");
                                }}
                                title="Quick Overview"
                                className="p-1 text-slate-400 hover:text-slate-600 rounded hover:bg-slate-100 transition-all duration-150"
                              >
                                <Eye size={15} />
                              </button>

                              {user.status !== "Deleted" && (
                                <div className="relative">
                                  <button
                                    onClick={(e) => {
                                      e.stopPropagation();
                                      if (dropdownConfig.user?.id === user.id) {
                                        setDropdownConfig({ user: null, top: 0, left: 0 });
                                        return;
                                      }
                                      const rect = e.currentTarget.getBoundingClientRect();

                                      // Approximate height of the dropdown menu (reduced since options were removed)
                                      const dropdownHeight = 140;
                                      const spaceBelow = window.innerHeight - rect.bottom;

                                      let calculatedTop;
                                      // If not enough space below AND enough space above, open upwards
                                      if (spaceBelow < dropdownHeight && rect.top > dropdownHeight) {
                                        // Subtract the exact dropdown height so it sits perfectly above the button
                                        calculatedTop = rect.top + window.scrollY - dropdownHeight - 4;
                                      } else {
                                        // Open downwards
                                        calculatedTop = rect.bottom + window.scrollY + 4;
                                      }

                                      setDropdownConfig({
                                        user,
                                        top: calculatedTop,
                                        left: rect.right - 192,
                                      });
                                    }}
                                    title="Actions"
                                    className={`p-1 rounded hover:bg-slate-100 transition-all duration-150 outline-none focus:outline-none ${dropdownConfig.user?.id === user.id ? "text-[#2563EB] bg-blue-50" : "text-slate-400 hover:text-slate-600"
                                      }`}
                                  >
                                    <MoreVertical size={15} />
                                  </button>
                                </div>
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

            {/* TABLE FOOTER / PAGINATION */}
            <Pagination
              currentPage={currentPage}
              totalPages={pagination?.totalPages || 1}
              onPageChange={(page) => setCurrentPage(page)}
              totalItems={pagination?.totalItems || 0}
              itemsPerPage={pagination?.itemsPerPage || 10}
            />
          </div>
        </div>

        {/* ============================================================== */}
        {/* RIGHT COLUMN: DETAILS SIDEBAR CARD (Starts beside filters matching screenshot!) */}
        {/* ============================================================== */}
        {sidebarOpen && selectedUser && (
          <div className="lg:col-span-1 w-full bg-white rounded-md border border-[#E2E8F0] shadow-xs shrink-0 overflow-hidden flex flex-col sticky top-6 animate-slideIn">

            {/* CLOSE BUTTON */}
            <div className="flex justify-end p-4 pb-0">
              <button
                onClick={() => setSidebarOpen(false)}
                className="p-1.5 text-[#94A3B8] hover:text-[#475569] hover:bg-[#F1F5F9] rounded-lg transition-all"
              >
                <X size={16} />
              </button>
            </div>

            {/* AVATAR & NAME */}
            <div className="px-6 pb-6 text-center relative border-b border-[#F1F5F9]">
              <div className="relative inline-block mx-auto">
                <img
                  src={getAvatarUrl(selectedUser.avatar)}
                  alt={selectedUser.name}
                  className="w-20 h-20 rounded-full mx-auto border border-slate-100 object-cover"
                />

                {/* Active/Suspended floating badge matching top right of avatar perfectly */}
                <span
                  className={`absolute top-0 -right-6 px-2 py-0.5 rounded-full text-[10px] font-bold border border-white shadow-xs ${selectedUser.status === "Active"
                      ? "bg-[#ECFDF5] text-[#10B981] border-emerald-200"
                      : "bg-[#FEF2F2] text-[#EF4444] border-red-200"
                    }`}
                >
                  {selectedUser.status}
                </span>
              </div>

              <h2 className="text-[19px] font-bold text-[#0F172A] mt-4 tracking-tight flex items-center justify-center gap-1">
                {selectedUser.name}
                {selectedUser.verification === "Verified" && (
                  <BadgeCheck size={20} className="text-white fill-[#38BDF8] shrink-0" title="Verified User" />
                )}
              </h2>
              <span className="text-[11px] text-[#94A3B8] font-mono mt-1 block tracking-wider font-bold">
                ID: {selectedUser.id}
              </span>
            </div>

            {/* SIDEBAR TABS */}
            <div className="flex border-b border-[#F1F5F9] bg-white text-center">
              <button
                onClick={() => setSidebarTab("Overview")}
                className={`flex-1 py-3 text-xs font-bold border-b-2 transition-all ${sidebarTab === "Overview"
                    ? "border-[#2563EB] text-[#2563EB]"
                    : "border-transparent text-[#64748B] hover:text-[#334155]"
                  }`}
              >
                Overview
              </button>

              <button
                onClick={() => setSidebarTab("Subscriptions")}
                className={`flex-1 py-3 text-xs font-bold border-b-2 transition-all ${sidebarTab === "Subscriptions"
                    ? "border-[#2563EB] text-[#2563EB]"
                    : "border-transparent text-[#64748B] hover:text-[#334155]"
                  }`}
              >
                Subscriptions
              </button>
            </div>

            {/* TAB CONTENTS */}
            <div className="p-5 flex-1 flex flex-col justify-between gap-5">
              {sidebarTab === "Overview" ? (
                <div className="space-y-5">
                  {/* DETAIL ROWS */}
                  <div className="space-y-3">
                    {/* EMAIL */}
                    <div className="flex items-center gap-2.5 text-slate-700">
                      <Mail size={15} className="text-[#94A3B8] shrink-0" />
                      <a href={`mailto:${selectedUser.email}`} className="text-xs font-semibold break-all hover:text-[#2563EB] hover:underline transition-colors">
                        {selectedUser.email}
                      </a>
                    </div>

                    {/* PHONE */}
                    <div className="flex items-center gap-2.5 text-slate-700">
                      <Phone size={15} className="text-[#94A3B8] shrink-0" />
                      {selectedUser.phone ? (
                        <a href={`tel:${selectedUser.phone}`} className="text-xs font-semibold hover:text-[#2563EB] hover:underline transition-colors">
                          {selectedUser.phone}
                        </a>
                      ) : (
                        <span className="text-xs font-semibold text-[#94A3B8]">N/A</span>
                      )}
                    </div>

                    {/* JOINED */}
                    <div className="flex items-center gap-2.5 text-slate-700">
                      <Calendar size={15} className="text-[#94A3B8] shrink-0" />
                      <span className="text-xs font-semibold">
                        Joined on {selectedUser.joined}
                      </span>
                    </div>
                  </div>

                  {/* ROLES / DETAILS TABLET METADATA */}
                  <div className="bg-white rounded-lg space-y-2.5 pt-1.5">
                    <div className="flex items-start justify-between text-xs font-semibold gap-3">
                      <span className="text-[#64748B] shrink-0 pt-0.5">Role</span>
                      <span
                        className={`px-2 py-0.5 rounded text-[11px] font-bold text-right leading-tight ${selectedUser.role === "Landlord"
                            ? "bg-[#FAF5FF] text-[#A855F7]"
                            : "bg-[#EFF6FF] text-[#3B82F6]"
                          }`}
                        title={selectedUser.role}
                      >
                        {selectedUser.role}
                      </span>
                    </div>

                    <div className="flex items-start justify-between text-xs font-semibold gap-3">
                      <span className="text-[#64748B] shrink-0 pt-0.5">Subscription Plan</span>
                      <span
                        className="px-2 py-0.5 bg-[#F1F5F9] text-[#475569] rounded text-[11px] font-bold text-right leading-tight"
                        title={selectedUser.subscription || "-"}
                      >
                        {selectedUser.subscription || "-"}
                      </span>
                    </div>

                    <div className="flex items-start justify-between text-xs font-semibold gap-3">
                      <span className="text-[#64748B] shrink-0 pt-0.5">Verification Status</span>
                      <span
                        className={`px-2 py-0.5 rounded text-[11px] font-bold text-right leading-tight ${selectedUser.verification === "Verified"
                            ? "bg-[#ECFDF5] text-[#10B981]"
                            : "bg-[#FFFBEB] text-[#D97706]"
                          }`}
                        title={selectedUser.verification}
                      >
                        {selectedUser.verification}
                      </span>
                    </div>

                    <div className="flex items-start justify-between text-xs font-semibold gap-3">
                      <span className="text-[#64748B] shrink-0 pt-0.5">Account Status</span>
                      <span
                        className={`px-2 py-0.5 rounded text-[11px] font-bold text-right leading-tight ${selectedUser.status === "Active"
                            ? "bg-[#ECFDF5] text-[#10B981]"
                            : "bg-[#FEF2F2] text-[#EF4444]"
                          }`}
                        title={selectedUser.status}
                      >
                        {selectedUser.status}
                      </span>
                    </div>

                    <div className="flex items-start justify-between text-xs font-semibold gap-3">
                      <span className="text-[#64748B] shrink-0 pt-0.5">Last Login</span>
                      <span
                        className={`px-2 py-0.5 border rounded text-[11px] font-bold tracking-wide text-right leading-tight ${!selectedUser.lastLogin || selectedUser.lastLogin === 'Never'
                            ? 'bg-[#FEF2F2] border-red-100 text-[#EF4444]'
                            : 'bg-[#F8FAFC] border-[#E2E8F0] text-[#475569]'
                          }`}
                        title={selectedUser.lastLogin || 'Never'}
                      >
                        {selectedUser.lastLogin || 'Never'}
                      </span>
                    </div>
                  </div>

                  {/* 4 STATS GRID BOXES (Exactly matches the screenshot) */}
                  <div className="grid grid-cols-2 gap-3.5 pt-2">
                    <div className="bg-white border border-[#E2E8F0] p-4 rounded-md text-left">
                      <div className="text-xl font-bold text-[#0F172A]">
                        {selectedUser.propertiesCount}
                      </div>
                      <div className="text-[11px] font-semibold text-[#64748B] mt-0.5">Properties</div>
                    </div>

                    <div className="bg-white border border-[#E2E8F0] p-4 rounded-md text-left">
                      <div className="text-xl font-bold text-[#0F172A]">
                        {selectedUser.favoritesCount}
                      </div>
                      <div className="text-[11px] font-semibold text-[#64748B] mt-0.5">Favorites</div>
                    </div>

                  </div>
                </div>
              ) : (
                /* SUBSCRIPTIONS TAB */
                <div className="space-y-4 flex-1">
                  <h4 className="text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Current Plan</h4>
                  <div className="bg-gradient-to-br from-blue-50 to-indigo-50 border border-blue-100 rounded-lg p-4 shadow-xs">
                    <div className="flex items-center justify-between mb-2">
                      <span className="text-[15px] font-bold text-[#1E293B]">{selectedUser.subscription || "No Plan"}</span>
                      {selectedUser.subscription && (
                        <span className="px-2 py-0.5 bg-blue-100 text-blue-700 rounded text-[10px] font-bold uppercase tracking-wide">Active</span>
                      )}
                    </div>
                    <p className="text-[#64748B] text-[11px] font-medium leading-relaxed">
                      {selectedUser.subscription
                        ? `This user is currently subscribed to the ${selectedUser.subscription} tier.`
                        : "This user does not have an active subscription."}
                    </p>
                  </div>

                  <h4 className="text-[11px] font-bold text-[#64748B] uppercase tracking-wider mt-6">Subscription History</h4>

                  {selectedUser.subscriptionHistory && selectedUser.subscriptionHistory.length > 0 ? (
                    <div className="space-y-3 relative before:absolute before:left-2 before:top-2 before:bottom-2 before:w-0.5 before:bg-[#E2E8F0]">
                      {selectedUser.subscriptionHistory.map((sub, idx) => (
                        <div key={sub.id || idx} className="flex gap-2.5 pl-6 relative">
                          <div className={`w-4 h-4 bg-white border-2 rounded-full absolute left-0 top-1 shrink-0 shadow-xs ${sub.status === 'active' ? 'border-[#10B981]' : 'border-[#94A3B8]'}`} />
                          <div className="min-w-0 flex-1 bg-white border border-[#E2E8F0] rounded-md p-3 hover:border-blue-200 transition-colors">
                            <div className="flex items-center justify-between mb-1">
                              <p className="text-[13px] font-bold text-[#334155]">{sub.planName}</p>
                              <span className={`text-[10px] font-bold px-2 py-0.5 rounded uppercase ${sub.status === 'active' ? 'bg-emerald-50 text-emerald-600' : sub.status === 'expired' ? 'bg-slate-100 text-slate-500' : 'bg-red-50 text-red-600'}`}>
                                {sub.status}
                              </span>
                            </div>
                            <span className="text-[11px] text-[#64748B] font-medium block">
                              <span className="font-bold text-[#475569]">XAF {sub.price}</span> • {sub.startDate} - {sub.endDate}
                            </span>
                          </div>
                        </div>
                      ))}
                    </div>
                  ) : (
                    <div className="py-8 text-center text-[#94A3B8] text-xs italic bg-[#F8FAFC] rounded-lg border border-dashed border-[#E2E8F0]">
                      No subscription history found.
                    </div>
                  )}
                </div>
              )}

              {/* SIDEBAR ACTION BUTTON */}
              {selectedUser.status !== "Deleted" && (
                <div className="mt-4 border-t border-[#F1F5F9] pt-4">
                  <button
                    onClick={() => handleToggleSuspend(selectedUser)}
                    className={`w-full py-2.5 border rounded-md text-xs font-bold transition-all duration-200 flex items-center justify-center gap-2 cursor-pointer ${selectedUser.status === "Inactive"
                        ? "border-emerald-200 hover:bg-emerald-50 text-[#10B981] hover:border-emerald-300 bg-white"
                        : "border-red-200 hover:bg-red-50 text-[#EF4444] hover:border-red-300 bg-white"
                      }`}
                  >
                    {selectedUser.status === "Inactive" ? <CheckCircle size={14} /> : <Ban size={14} />}
                    <span>
                      {selectedUser.status === "Inactive" ? "Activate User" : "Deactivate User"}
                    </span>
                  </button>
                </div>
              )}

            </div>
          </div>
        )}
      </div>

      {/* Reset Password Modal */}
      {resetPasswordModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-slate-900/40 backdrop-blur-sm" onClick={() => setResetPasswordModalOpen(false)}></div>
          <div className="relative bg-white rounded-2xl shadow-xl w-full max-w-md overflow-hidden transform transition-all">
            <div className="px-6 py-4 border-b border-slate-100 flex items-center justify-between bg-slate-50">
              <h3 className="text-lg font-bold text-slate-800 flex items-center gap-2">
                <Lock size={20} className="text-[#2563EB]" /> Reset Password
              </h3>
              <button
                onClick={() => setResetPasswordModalOpen(false)}
                className="text-slate-400 hover:text-slate-600 transition-colors bg-white hover:bg-slate-100 p-1.5 rounded-full shadow-xs"
              >
                <X size={18} />
              </button>
            </div>
            <form onSubmit={submitResetPassword} className="p-6">
              <p className="text-sm text-slate-600 mb-6">
                Enter a new password for <span className="font-bold">{userToReset?.name}</span> ({userToReset?.email}).
              </p>

              <div className="space-y-4">
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">New Password</label>
                  <div className="relative flex items-center">
                    <input
                      type={showNewPassword ? "text" : "password"}
                      value={resetPasswordData.password}
                      onChange={(e) => setResetPasswordData({ ...resetPasswordData, password: e.target.value })}
                      placeholder="Enter new password"
                      className="w-full pl-3.5 pr-10 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-md text-sm text-[#0F172A] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs"
                    />
                    <button
                      type="button"
                      onClick={() => setShowNewPassword(!showNewPassword)}
                      className="absolute right-3.5 text-slate-400 hover:text-slate-600 transition-colors"
                    >
                      {showNewPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                    </button>
                  </div>
                </div>

                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Confirm Password</label>
                  <div className="relative flex items-center">
                    <input
                      type={showConfirmNewPassword ? "text" : "password"}
                      value={resetPasswordData.confirmPassword}
                      onChange={(e) => setResetPasswordData({ ...resetPasswordData, confirmPassword: e.target.value })}
                      placeholder="Confirm new password"
                      className="w-full pl-3.5 pr-10 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-md text-sm text-[#0F172A] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs"
                    />
                    <button
                      type="button"
                      onClick={() => setShowConfirmNewPassword(!showConfirmNewPassword)}
                      className="absolute right-3.5 text-slate-400 hover:text-slate-600 transition-colors"
                    >
                      {showConfirmNewPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                    </button>
                  </div>
                </div>
              </div>

              <div className="mt-8 flex gap-3">
                <button
                  type="button"
                  onClick={() => setResetPasswordModalOpen(false)}
                  className="flex-1 px-4 py-2 bg-white border border-slate-200 text-slate-700 text-sm font-semibold rounded-lg hover:bg-slate-50 transition-colors shadow-xs"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={resetPasswordMutation.isPending}
                  className="flex-1 px-4 py-2 bg-[#2563EB] text-white text-sm font-semibold rounded-lg hover:bg-[#1D4ED8] transition-colors shadow-md shadow-blue-500/20 disabled:opacity-70 flex items-center justify-center"
                >
                  {resetPasswordMutation.isPending ? "Resetting..." : "Reset Password"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ➕ ADD NEW USER MODAL DIALOG */}
      {addUserModalOpen && (
        <div className="fixed inset-0 bg-[#0F172A]/40 backdrop-blur-xs flex items-center justify-center z-50 p-4 font-sans">
          <div className="bg-white rounded-md shadow-xl w-full max-w-lg border border-[#E2E8F0] overflow-hidden animate-slideIn">
            <div className="flex items-center justify-between px-6 py-5 border-b border-[#F1F5F9]">
              <h2 className="text-lg font-bold text-[#0F172A]">Add New User</h2>
              <button
                onClick={() => setAddUserModalOpen(false)}
                className="p-1 text-[#94A3B8] hover:text-[#475569] rounded-lg transition-colors"
              >
                <X size={20} />
              </button>
            </div>

            <form onSubmit={handleAddUserSubmit} className="p-6 space-y-4">
              <div className="grid grid-cols-2 gap-4">
                {/* NAME */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Full Name *</label>
                  <input
                    type="text"
                    required
                    placeholder="John Doe"
                    value={newUser.name}
                    onChange={(e) => setNewUser({ ...newUser, name: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* EMAIL */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Email Address *</label>
                  <input
                    type="email"
                    required
                    placeholder="john.doe@email.com"
                    value={newUser.email}
                    onChange={(e) => setNewUser({ ...newUser, email: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* PHONE */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Phone Number</label>
                  <input
                    type="text"
                    placeholder="+1 234 567 8900"
                    value={newUser.phone}
                    onChange={(e) => setNewUser({ ...newUser, phone: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* ROLE */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Role</label>
                  <div className="relative">
                    <select
                      value={newUser.role}
                      onChange={(e) => setNewUser({ ...newUser, role: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Tenant">Tenant</option>
                      <option value="Landlord">Landlord</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* SUBSCRIPTION */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Subscription Plan</label>
                  <div className="relative">
                    <select
                      value={newUser.subscription}
                      onChange={(e) => setNewUser({ ...newUser, subscription: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Basic">Basic Plan</option>
                      <option value="Standard">Standard Plan</option>
                      <option value="Premium">Premium Plan</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* VERIFICATION */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Verification</label>
                  <div className="relative">
                    <select
                      value={newUser.verification}
                      onChange={(e) => setNewUser({ ...newUser, verification: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Verified">Verified</option>
                      <option value="Pending">Pending</option>
                      <option value="Unverified">Unverified</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* ACCOUNT STATUS */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Account Status</label>
                  <div className="relative">
                    <select
                      value={newUser.status}
                      onChange={(e) => setNewUser({ ...newUser, status: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Active">Active</option>
                      <option value="Suspended">Suspended</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>
              </div>

              {/* ACTION BUTTONS */}
              <div className="flex items-center justify-end gap-3 pt-4 border-t border-[#F1F5F9] mt-6">
                <button
                  type="button"
                  onClick={() => setAddUserModalOpen(false)}
                  className="px-5 py-2.5 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-5 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-md text-sm font-semibold transition-all shadow-sm cursor-pointer"
                >
                  Save Account
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ============================================================== */}
      {/* ✏️ EDIT EXISTING USER MODAL DIALOG */}
      {/* ============================================================== */}
      {editUserModalOpen && userToEdit && (
        <div className="fixed inset-0 bg-[#0F172A]/40 backdrop-blur-xs flex items-center justify-center z-50 p-4 font-sans">
          <div className="bg-white rounded-md shadow-xl w-full max-w-lg border border-[#E2E8F0] overflow-hidden animate-slideIn">
            <div className="flex items-center justify-between px-6 py-5 border-b border-[#F1F5F9]">
              <h2 className="text-lg font-bold text-[#0F172A]">Edit User Details</h2>
              <button
                onClick={() => setEditUserModalOpen(false)}
                className="p-1 text-[#94A3B8] hover:text-[#475569] rounded-lg transition-colors"
              >
                <X size={20} />
              </button>
            </div>

            <form onSubmit={handleEditUserSubmit} className="p-6 space-y-4">
              <div className="grid grid-cols-2 gap-4">
                {/* NAME */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Full Name *</label>
                  <input
                    type="text"
                    required
                    value={userToEdit.name}
                    onChange={(e) => setUserToEdit({ ...userToEdit, name: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* EMAIL */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Email Address *</label>
                  <input
                    type="email"
                    required
                    value={userToEdit.email}
                    onChange={(e) => setUserToEdit({ ...userToEdit, email: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* PHONE */}
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Phone Number</label>
                  <input
                    type="text"
                    value={userToEdit.phone}
                    onChange={(e) => setUserToEdit({ ...userToEdit, phone: e.target.value })}
                    className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm outline-none focus:border-[#2563EB] focus:bg-white text-[#1E293B] transition-all"
                  />
                </div>

                {/* ROLE */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Role</label>
                  <div className="relative">
                    <select
                      value={userToEdit.role}
                      onChange={(e) => setUserToEdit({ ...userToEdit, role: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Tenant">Tenant</option>
                      <option value="Landlord">Landlord</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* SUBSCRIPTION */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Subscription Plan</label>
                  <div className="relative">
                    <select
                      value={userToEdit.subscription}
                      onChange={(e) => setUserToEdit({ ...userToEdit, subscription: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Basic">Basic Plan</option>
                      <option value="Standard">Standard Plan</option>
                      <option value="Premium">Premium Plan</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* VERIFICATION STATUS */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Verification</label>
                  <div className="relative">
                    <select
                      value={userToEdit.verification}
                      onChange={(e) => setUserToEdit({ ...userToEdit, verification: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Verified">Verified</option>
                      <option value="Pending">Pending</option>
                      <option value="Unverified">Unverified</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>

                {/* ACCOUNT STATUS */}
                <div>
                  <label className="block text-xs font-bold text-[#64748B] mb-1.5 uppercase">Account Status</label>
                  <div className="relative">
                    <select
                      value={userToEdit.status}
                      onChange={(e) => setUserToEdit({ ...userToEdit, status: e.target.value })}
                      className="w-full bg-[#F8FAFC] border border-[#E2E8F0] rounded-md px-4 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B]"
                    >
                      <option value="Active">Active</option>
                      <option value="Suspended">Suspended</option>
                    </select>
                    <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                  </div>
                </div>
              </div>

              {/* ACTION BUTTONS */}
              <div className="flex items-center justify-end gap-3 pt-4 border-t border-[#F1F5F9] mt-6">
                <button
                  type="button"
                  onClick={() => setEditUserModalOpen(false)}
                  className="px-5 py-2.5 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-5 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-md text-sm font-semibold transition-all shadow-sm cursor-pointer"
                >
                  Update Details
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* 🚀 ACTION DROPDOWN PORTAL */}
      {dropdownConfig.user && createPortal(
        <>
          <div
            className="fixed inset-0 z-40"
            onClick={() => setDropdownConfig({ user: null, top: 0, left: 0 })}
          />
          <div
            className="admin-portal absolute bg-white border border-slate-200 rounded-md shadow-lg py-1.5 z-[100] text-left animate-slideIn"
            style={{ top: dropdownConfig.top, left: dropdownConfig.left, width: '12rem' }}
          >
            <button
              onClick={() => {
                const user = dropdownConfig.user;
                setDropdownConfig({ user: null, top: 0, left: 0 });
                navigate(`/admin/users/edit/${encodeURIComponent(user.rawId)}`);
              }}
              className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2.5 transition-colors cursor-pointer"
            >
              <Edit2 size={13} className="text-slate-400" />
              <span>Edit User</span>
            </button>

            <button
              onClick={() => {
                const user = dropdownConfig.user;
                setDropdownConfig({ user: null, top: 0, left: 0 });
                handleToggleSuspend(user);
              }}
              className={`w-full px-3.5 py-2 text-xs font-semibold flex items-center gap-2.5 transition-colors cursor-pointer ${dropdownConfig.user.status === "Inactive"
                  ? "text-[#10B981] hover:bg-emerald-50"
                  : "text-[#EF4444] hover:bg-red-50"
                }`}
            >
              {dropdownConfig.user.status === "Inactive" ? (
                <CheckCircle size={13} className="text-[#10B981]" />
              ) : (
                <Ban size={13} className="text-[#EF4444]" />
              )}
              <span>{dropdownConfig.user.status === "Inactive" ? "Activate User" : "Deactivate User"}</span>
            </button>

            <button
              onClick={() => {
                const user = dropdownConfig.user;
                setDropdownConfig({ user: null, top: 0, left: 0 });
                handleResetPassword(user);
              }}
              className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2.5 transition-colors cursor-pointer"
            >
              <Lock size={13} className="text-slate-400" />
              <span>Reset Password</span>
            </button>

            {dropdownConfig.user.role?.toLowerCase() !== 'landlord' && <button
              onClick={() => {
                const user = dropdownConfig.user;
                setDropdownConfig({ user: null, top: 0, left: 0 });
                handleVerifyUser(user);
              }}
              className="w-full px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 flex items-center gap-2.5 transition-colors cursor-pointer"
            >
              <CheckCircle size={13} className="text-slate-400" />
              <span>Verify Account</span>
            </button>}


            {/* Delete option hidden temporarily as requested
            <div className="border-t border-slate-100 my-1"></div>
            
            <button
              onClick={() => {
                const user = dropdownConfig.user;
                setDropdownConfig({ user: null, top: 0, left: 0 });
                handleDeleteUser(user);
              }}
              className="w-full px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 flex items-center gap-2.5 transition-colors cursor-pointer"
            >
              <Trash2 size={13} className="text-red-500" />
              <span>Delete User</span>
            </button> 
            */}
          </div>
        </>,
        document.body
      )}
    </div>
  );
};

export default UserManagement;
