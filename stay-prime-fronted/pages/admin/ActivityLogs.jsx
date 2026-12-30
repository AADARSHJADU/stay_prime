import React, { useState, useMemo } from "react";
import {
  Search,
  Download,
  Calendar,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Eye,
  X,
  Shield,
  Clock,
  AlertCircle,
  RefreshCw,
  User,
  CheckCircle,
  Lock,
  Laptop,
  MapPin,
  Trash2
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import { useActivityLogs } from "../../hooks/queries/useActivityLogs";
import activityLogService from "../../api/services/activityLogService";
import Pagination from "../../components/common/Pagination";
import TableSkeleton from "../../components/common/TableSkeleton";
import DeleteConfirmModal from "../../components/common/DeleteConfirmModal";
import useDebounce from "../../hooks/useDebounce";
import config from "../../config/env";

const ActivityLogs = () => {
  // Filter & Layout States (Matching UserManagement structure)
  const [selectedTab, setSelectedTab] = useState("All"); // "All", "Success", "Failed"
  const [searchQuery, setSearchQuery] = useState("");
  const [roleFilter, setRoleFilter] = useState("All Roles");
  const [locationFilter, setLocationFilter] = useState("All Locations");
  const [sortBy, setSortBy] = useState("Newest First");
  const [dateFilter, setDateFilter] = useState("All Time");
  const [startDate, setStartDate] = useState("");
  const [endDate, setEndDate] = useState("");

  // Modal Dialog States
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [selectedLog, setSelectedLog] = useState(null);
  const [sidebarTab, setSidebarTab] = useState("Overview"); // For modal sidebar tab

  const [deleteModalOpen, setDeleteModalOpen] = useState(false);
  const [logToDelete, setLogToDelete] = useState(null);

  // Pagination
  const [currentPage, setCurrentPage] = useState(1);
  const [rowsPerPage, setRowsPerPage] = useState(10);

  const debouncedSearch = useDebounce(searchQuery, 500);

  // Fetch real data
  const { data, isLoading, isFetching, refetch } = useActivityLogs(
    currentPage,
    rowsPerPage,
    debouncedSearch,
    selectedTab,
    roleFilter,
    locationFilter,
    sortBy,
    dateFilter,
    startDate,
    endDate
  );

  const filteredLogs = data?.items || [];
  const pagination = data?.pagination || { totalItems: 0, totalPages: 1, currentPage: 1, itemsPerPage: 10 };
  
  const stats = data?.stats || { total: 0, success: 0, failed: 0, uniqueIPs: 0 };
  
  const queryClient = useQueryClient();

  const deleteMutation = useMutation({
    mutationFn: (id) => activityLogService.deleteLog(id),
    onSuccess: () => {
      queryClient.invalidateQueries(["activityLogs"]);
      toast.success("Log deleted successfully.");
      setIsModalOpen(false);
      setDeleteModalOpen(false);
      setLogToDelete(null);
    },
    onError: () => toast.error("Failed to delete log.")
  });

  const clearAllMutation = useMutation({
    mutationFn: () => activityLogService.clearAllLogs(),
    onSuccess: () => {
      queryClient.invalidateQueries(["activityLogs"]);
      toast.success("All logs cleared successfully.");
      setDeleteModalOpen(false);
      setLogToDelete(null);
    },
    onError: () => toast.error("Failed to clear logs.")
  });

  const handleDelete = (id) => {
    setLogToDelete(id);
    setDeleteModalOpen(true);
  };

  const handleClearAll = () => {
    setLogToDelete('ALL');
    setDeleteModalOpen(true);
  };

  const confirmDelete = () => {
    if (logToDelete === 'ALL') {
      clearAllMutation.mutate();
    } else if (logToDelete) {
      deleteMutation.mutate(logToDelete);
    }
  };
  
  const getAvatarUrl = (avatar, name) => {
    if (!avatar) return `https://ui-avatars.com/api/?name=${encodeURIComponent(name || 'User')}&background=F1F5F9&color=475569`;
    if (avatar.startsWith("http")) return avatar;
    if (avatar.startsWith("/uploads")) return `${config.apiUrl.replace('/api/v1', '')}${avatar}`;
    return avatar;
  };

  // Reset Filters Handler
  const handleResetFilters = () => {
    setSearchQuery("");
    setRoleFilter("All Roles");
    setLocationFilter("All Locations");
    setSelectedTab("All");
    setSortBy("Newest First");
    setDateFilter("All Time");
    setStartDate("");
    setEndDate("");
    toast.success("Filters reset successfully!");
  };

  // Actions Export Handler
  const handleExport = (type) => {
    toast.loading(`Compiling login history audit logs to ${type}...`);
    setTimeout(() => {
      toast.dismiss();
      toast.success(`Login Activity Logs exported as ${type} successfully!`);
    }, 1000);
  };

  return (
    <div className="admin-content-section -m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] flex flex-col font-['Inter',sans-serif] bg-gray-50">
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
          transform-origin: top center !important;
        }
      `}</style>
      <Toaster position="top-right" />

      {/* HEADER SECTION */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <div>
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Login Activity Logs</h1>
          <p className="text-sm text-[#64748B] ">
            Track, monitor, and audit system login attempts and user sessions.
          </p>
        </div>

        {/* ACTION BUTTONS */}
        <div className="flex items-center gap-3 shrink-0 w-full sm:w-auto">
          <button
            onClick={() => refetch()}
            disabled={isFetching}
            className={`flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-md text-sm font-semibold transition-all duration-200 shadow-sm cursor-pointer ${isFetching ? 'opacity-70 cursor-not-allowed' : ''}`}
          >
            <RefreshCw size={16} className={`text-[#64748B] ${isFetching ? 'animate-spin' : ''}`} />
            <span>Refresh Logs</span>
          </button>
          
          <button
            onClick={handleClearAll}
            disabled={clearAllMutation.isPending || stats.total === 0}
            className={`flex-1 sm:flex-initial flex items-center justify-center gap-2 px-4 py-2.5 bg-red-50 border border-red-200 text-red-600 rounded-md text-sm font-semibold transition-all duration-200 shadow-sm ${(clearAllMutation.isPending || stats.total === 0) ? 'opacity-50 cursor-not-allowed' : 'hover:bg-red-100 cursor-pointer'}`}
          >
            <Trash2 size={16} className={`${clearAllMutation.isPending ? 'animate-pulse' : ''}`} />
            <span>Delete All Logs</span>
          </button>
        </div>
      </div>

      {/* STATUS TABS VIEW */}
      <div className="flex border-b border-[#E2E8F0] mb-4">
        <button
          onClick={() => { setSelectedTab("All"); setCurrentPage(1); }}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${
            selectedTab === "All"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
          }`}
        >
          All Attempts <span className="text-[12px] ml-1 font-medium">({stats.total})</span>
        </button>

        <button
          onClick={() => { setSelectedTab("Success"); setCurrentPage(1); }}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${
            selectedTab === "Success"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
          }`}
        >
          Successful <span className="text-[12px] ml-1 font-medium">({stats.success})</span>
        </button>

        <button
          onClick={() => { setSelectedTab("Failed"); setCurrentPage(1); }}
          className={`px-4 py-3.5 text-sm font-semibold border-b-4 transition-all duration-200 relative ${
            selectedTab === "Failed"
              ? "border-[#2563EB] text-[#2563EB]"
              : "border-transparent text-[#64748B] hover:text-[#334155]"
          }`}
        >
          Failed <span className="text-[12px] ml-1 font-medium">({stats.failed})</span>
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 items-start flex-1">
        
        {/* LEFT COLUMN: FILTERS + TABLE CARD (Takes all 4 columns for full-width layout) */}
        <div className="lg:col-span-4 w-full min-w-0 space-y-6">
          
          {/* FILTERS CONTAINER CARD */}
          <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs space-y-4 [&_select]:font-['Inter',sans-serif] [&_select]:font-normal [&_input]:font-['Inter',sans-serif] [&_input]:font-normal">
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-5">
              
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
                    <option value="Landlord">Landlord</option>
                    <option value="Tenant">Tenant</option>
                    <option value="Unknown">Unknown</option>
                  </select>
                  <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* STATUS FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Status Filter</span>
                <div className="relative">
                  <select
                    value={selectedTab}
                    onChange={(e) => setSelectedTab(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="All">All Statuses</option>
                    <option value="Success">Success</option>
                    <option value="Failed">Failed</option>
                  </select>
                  <ChevronDown size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>

              {/* DATE FILTER */}
              <div className="flex flex-col gap-1.5">
                <span className="text-xs font-semibold text-[#64748B]">Date Range</span>
                <div className="relative">
                  <select
                    value={dateFilter}
                    onChange={(e) => {
                      setDateFilter(e.target.value);
                      if (e.target.value !== 'Custom') {
                        setStartDate("");
                        setEndDate("");
                      }
                    }}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2.5 text-sm appearance-none outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold cursor-pointer"
                  >
                    <option value="All Time">All Time</option>
                    <option value="Today">Today</option>
                    <option value="Yesterday">Yesterday</option>
                    <option value="This Month">This Month</option>
                    <option value="Custom">Custom Dates</option>
                  </select>
                  <Calendar size={16} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-[#94A3B8] pointer-events-none" />
                </div>
              </div>
            </div>

            {/* CUSTOM DATES */}
            {dateFilter === "Custom" && (
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-5 pt-2 border-t border-slate-100 mt-2">
                <div className="flex flex-col gap-1.5">
                  <span className="text-xs font-semibold text-[#64748B]">Start Date</span>
                  <input
                    type="date"
                    value={startDate}
                    max={endDate || new Date().toISOString().split('T')[0]}
                    onChange={(e) => setStartDate(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2 text-sm outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold"
                  />
                </div>
                <div className="flex flex-col gap-1.5">
                  <span className="text-xs font-semibold text-[#64748B]">End Date</span>
                  <input
                    type="date"
                    value={endDate}
                    min={startDate}
                    max={new Date().toISOString().split('T')[0]}
                    onChange={(e) => setEndDate(e.target.value)}
                    className="w-full bg-white border border-[#E2E8F0] rounded-md px-3.5 py-2 text-sm outline-none focus:border-[#2563EB] text-[#1E293B] font-semibold"
                  />
                </div>
              </div>
            )}
          </div>

          {/* TABLE CONTROLS (Total on left, Sort & Search on right) */}
          <div className="flex items-center justify-between px-1">
            <div className="flex items-center gap-3">
              <span className="text-[15px] font-bold text-[#1E293B]">
                Total Attempts: {filteredLogs.length}
              </span>
              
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
              
              {/* Reset filter if filters are active */}
              {(searchQuery || roleFilter !== "All Roles" || locationFilter !== "All Locations" || selectedTab !== "All" || dateFilter !== "All Time") && (
                <button
                  onClick={handleResetFilters}
                  className="text-xs font-bold text-blue-600 hover:text-blue-700 flex items-center gap-1 cursor-pointer transition-colors"
                >
                  <RefreshCw size={11} className="animate-spin-slow" />
                  <span>Reset Filters</span>
                </button>
              )}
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
                </select>
                <ChevronDown size={14} className="absolute right-0 top-1/2 -translate-y-1/2 text-[#0F172A] pointer-events-none" />
              </div>
            </div>
          </div>

          {/* TABLE DATA CARD */}
          <div className="bg-white rounded-md border border-[#E2E8F0] shadow-xs overflow-hidden flex flex-col w-full min-w-0">
            <div className="overflow-x-auto scrollbar-none w-full min-w-0">
              <table className="w-full min-w-[950px] border-collapse whitespace-nowrap text-left font-['Inter',sans-serif] text-sm text-[#475569]">
                <thead>
                  <tr className="bg-white border-b border-[#F1F5F9]">
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">User</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Role</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">IP Address</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Device / Browser</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Status</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider">Time</th>
                    <th className="py-4 px-4 text-[11px] font-bold text-[#64748B] uppercase tracking-wider text-center">Actions</th>
                  </tr>
                </thead>
                
                <tbody className="divide-y divide-[#F1F5F9]">
                  {isLoading ? (
                <TableSkeleton columns={7} />
              ) : filteredLogs.length === 0 ? (
                    <tr>
                      <td colSpan="7" className="py-12 text-center text-[#64748B] text-sm">
                        <div className="flex flex-col items-center justify-center gap-2">
                          <AlertCircle size={36} className="text-[#94A3B8]" />
                          <span>No Activity Found</span>
                        </div>
                      </td>
                    </tr>
                  ) : (
                    filteredLogs.map((log) => {
                      const isSelected = selectedLog && selectedLog.id === log.id;

                      return (
                        <tr
                          key={log.id}
                          onClick={() => {
                            setSelectedLog(log);
                            setIsModalOpen(true);
                          }}
                          className={`group hover:bg-[#F8FAFC]/80 transition-colors duration-150 cursor-pointer ${
                            isSelected ? "bg-[#F1F5F9]/60 font-medium" : ""
                          }`}
                        >
                          
                          <td className="py-4 px-4">
                            <div className="flex items-center gap-3">
                              <img
                                src={getAvatarUrl(log.user.avatar, log.user.name)}
                                alt={log.user.name}
                                className="w-9 h-9 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
                              />
                              <div className="flex flex-col">
                                <span className="line-clamp-1 text-sm font-semibold leading-5 text-[#1E293B]">{log.user.name}</span>
                                <span className="mt-0.5 line-clamp-1 text-xs font-normal leading-5 text-[#64748B]">{log.user.email}</span>
                              </div>
                            </div>
                          </td>

                          <td className="py-4 px-4">
                            <span
                              className={`px-2.5 py-0.5 rounded text-[11px] font-bold inline-block transition-transform duration-100 ${
                                log.user.role === "Super Admin" ? "bg-[#FAF5FF] text-[#A855F7]" :
                                log.user.role === "Landlord" ? "bg-[#EFF6FF] text-[#3B82F6]" :
                                "bg-[#F1F5F9] text-[#475569]"
                              }`}
                            >
                              {log.user.role}
                            </span>
                          </td>

                          <td className="py-4 px-4 align-middle">
                            <div className="flex flex-col gap-1">
                              <span className="w-fit rounded-sm bg-[#F1F5F9] px-2 py-0.5 text-sm font-medium leading-5 text-[#334155]">
                                {log.ip}
                              </span>
                              <span className="mt-0.5 flex items-center gap-1 text-xs font-normal leading-5 text-[#64748B]">
                                <MapPin size={11} className="text-slate-400" />
                                {log.location || 'Unknown'}
                              </span>
                            </div>
                          </td>

                          <td className="py-4 px-4 align-middle min-w-[200px] max-w-xs whitespace-normal">
                            <div className="flex items-start gap-2">
                              <Laptop size={14} className="text-slate-400 shrink-0 mt-0.5" />
                              <span className="break-words text-[13px] font-normal leading-5 text-[#475569]" title={log.device}>{log.device || 'Unknown'}</span>
                            </div>
                          </td>

                          <td className="py-4 px-4">
                            <span
                              className={`px-2.5 py-0.5 rounded text-[11px] font-bold inline-flex items-center gap-1 ${
                                log.status === "Success"
                                  ? "bg-[#ECFDF5] text-[#10B981]"
                                  : "bg-[#FEF2F2] text-[#EF4444]"
                              }`}
                            >
                              {log.status === "Success" ? "Successful" : "Failed"}
                            </span>
                          </td>

                          <td className="py-4 px-4 text-[#475569] text-[13px] align-middle whitespace-nowrap">
                            {new Date(log.time).toLocaleString('en-US', { month: 'short', day: 'numeric', year: 'numeric', hour: 'numeric', minute: '2-digit' })}
                          </td>

                          <td className="py-4 px-4 text-center relative overflow-visible" onClick={(e) => e.stopPropagation()}>
                            <div className="flex items-center justify-center gap-3">
                              <button
                                onClick={() => {
                                  setSelectedLog(log);
                                  setIsModalOpen(true);
                                  setSidebarTab("Overview");
                                }}
                                title="Quick Overview"
                                className="p-1.5 text-slate-400 hover:text-[#2563EB] rounded hover:bg-slate-100 transition-all duration-150 cursor-pointer"
                              >
                                <Eye size={15} />
                              </button>
                              <button
                                onClick={() => handleDelete(log.id)}
                                disabled={deleteMutation.isPending}
                                title="Delete Log"
                                className={`p-1.5 text-slate-400 hover:text-red-500 rounded hover:bg-red-50 transition-all duration-150 cursor-pointer ${deleteMutation.isPending ? 'opacity-50 cursor-not-allowed' : ''}`}
                              >
                                <Trash2 size={15} />
                              </button>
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
      </div>

      {/* ============================================================== */}
      {/* 🔍 PREMIUM CENTERED DETAILS MODAL DIALOG */}
      {/* ============================================================== */}
      {isModalOpen && selectedLog && (
        <div className="fixed inset-0 bg-[#0F172A]/40 backdrop-blur-xs flex items-center justify-center z-50 p-4 font-['Inter',sans-serif]">
          <div className="bg-white rounded-md shadow-xl w-full max-w-lg border border-[#E2E8F0] overflow-hidden animate-slideIn">
            
            {/* Header */}
            <div className="flex items-center justify-between px-6 py-5 border-b border-[#F1F5F9] bg-[#FAFBFD]">
              <div className="flex items-center gap-2">
                <Shield size={18} className="text-[#2563EB]" />
                <h2 className="text-lg font-bold text-[#0F172A]">Login Attempt Details</h2>
              </div>
              <button
                onClick={() => setIsModalOpen(false)}
                className="p-1.5 text-[#94A3B8] hover:text-[#475569] hover:bg-[#F1F5F9] rounded-lg transition-all cursor-pointer"
              >
                <X size={20} />
              </button>
            </div>

            {/* Profile / Status Banner */}
            <div className="p-6 border-b border-[#F1F5F9] flex items-center gap-4">
              <img
                src={getAvatarUrl(selectedLog.user.avatar, selectedLog.user.name)}
                alt={selectedLog.user.name}
                className="w-16 h-16 rounded-full object-cover border border-[#E2E8F0] shadow-sm shrink-0"
              />
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2 flex-wrap">
                  <h3 className="text-base font-bold text-[#0F172A] truncate">
                    {selectedLog.user.name}
                  </h3>
                  <span
                    className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                      selectedLog.status === "Success"
                        ? "bg-[#ECFDF5] text-[#10B981] border border-emerald-100"
                        : "bg-[#FEF2F2] text-[#EF4444] border border-red-100"
                    }`}
                  >
                    {selectedLog.status === "Success" ? "Successful" : "Failed"}
                  </span>
                </div>
                <p className="text-xs text-[#64748B] font-semibold truncate mt-0.5">
                  {selectedLog.user.email}
                </p>
                <span
                  className={`mt-1.5 px-2 py-0.5 rounded text-[10px] font-bold inline-block ${
                    selectedLog.user.role === "Super Admin" ? "bg-[#FAF5FF] text-[#A855F7]" :
                    selectedLog.user.role === "Landlord" ? "bg-[#EFF6FF] text-[#3B82F6]" :
                    "bg-[#F1F5F9] text-[#475569]"
                  }`}
                >
                  {selectedLog.user.role}
                </span>
              </div>
            </div>

            {/* Tabs in Modal */}
            <div className="flex border-b border-[#F1F5F9] bg-[#FAFBFD] text-center">
              <button
                onClick={() => setSidebarTab("Overview")}
                className={`flex-1 py-3.5 text-xs font-bold border-b-2 transition-all cursor-pointer ${
                  sidebarTab === "Overview"
                    ? "border-[#2563EB] text-[#2563EB]"
                    : "border-transparent text-[#64748B] hover:text-[#334155]"
                }`}
              >
                Overview
              </button>
              
              <button
                onClick={() => setSidebarTab("Technical")}
                className={`flex-1 py-3.5 text-xs font-bold border-b-2 transition-all cursor-pointer ${
                  sidebarTab === "Technical"
                    ? "border-[#2563EB] text-[#2563EB]"
                    : "border-transparent text-[#64748B] hover:text-[#334155]"
                }`}
              >
                Technical / Device Info
              </button>
            </div>

            {/* Tab Contents */}
            <div className="p-6 space-y-4 max-h-[300px] overflow-y-auto scrollbar-none">
              {sidebarTab === "Overview" ? (
                <div className="space-y-4">
                  <div className="grid grid-cols-2 gap-4">
                    <div className="bg-slate-50 p-3 rounded-lg border border-slate-100">
                      <span className="block text-[10px] text-[#94A3B8] uppercase font-bold">IP Address</span>
                      <span className="text-xs font-semibold text-slate-800">{selectedLog.ip}</span>
                    </div>

                    <div className="bg-slate-50 p-3 rounded-lg border border-slate-100">
                      <span className="block text-[10px] text-[#94A3B8] uppercase font-bold">Login Timestamp</span>
                      <span className="text-xs font-bold text-slate-800">{new Date(selectedLog.time).toLocaleString('en-US', { month: 'short', day: 'numeric', year: 'numeric', hour: 'numeric', minute: '2-digit' })}</span>
                    </div>
                  </div>
                  
                  <div className="flex items-center justify-between py-2">
                    <span className="text-sm font-semibold text-slate-500 flex items-center gap-2"><MapPin size={14}/> Location</span>
                    <span className="text-sm font-medium text-slate-800">{selectedLog.location || 'Unknown'}</span>
                  </div>

                  {selectedLog.status === "Failed" && (
                    <div className="bg-[#FEF2F2] border border-[#FEE2E2] p-4 rounded-lg text-left mt-3 flex items-start gap-2.5">
                      <AlertCircle size={16} className="text-[#EF4444] shrink-0 mt-0.5" />
                      <div>
                        <div className="text-[11px] font-bold text-[#EF4444] uppercase tracking-wider">Failure Signature</div>
                        <div className="text-xs font-semibold text-[#B91C1C] mt-1">
                          {selectedLog.failureReason}
                        </div>
                      </div>
                    </div>
                  )}
                </div>
              ) : (
                <div className="space-y-4">
                  <div className="bg-[#F8FAFC] border border-[#E2E8F0] p-4 rounded-lg space-y-3.5">
                    <div>
                    </div>
                    <div>
                      <span className="block text-[10px] text-[#94A3B8] uppercase font-bold tracking-wider">Estimated IP Origin</span>
                      <span className="text-xs font-semibold text-[#334155]">{selectedLog.ip}</span>
                    </div>
                    <div>
                      <span className="block text-[10px] text-[#94A3B8] uppercase font-bold tracking-wider">User Agent Metadata</span>
                      <span className="text-xs font-bold text-[#334155] leading-normal block mt-1">{selectedLog.device}</span>
                    </div>
                  </div>
                </div>
              )}
            </div>

            {/* Actions Footer */}
            <div className="px-6 py-4 border-t border-[#F1F5F9] bg-[#FAFBFD] flex items-center justify-between gap-3">
              <div className="flex-1"></div>
              <button
                onClick={() => setIsModalOpen(false)}
                className="px-5 py-2 border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] bg-white rounded-md text-xs font-bold transition-all cursor-pointer"
              >
                Close Details
              </button>
            </div>

          </div>
        </div>
      )}

      <DeleteConfirmModal
        isOpen={deleteModalOpen}
        onClose={() => setDeleteModalOpen(false)}
        onConfirm={confirmDelete}
        title={logToDelete === 'ALL' ? "Clear All Logs" : "Delete Log"}
        message={logToDelete === 'ALL' ? "Are you sure you want to permanently delete ALL activity logs? This action cannot be undone." : "Are you sure you want to permanently delete this log? This action cannot be undone."}
        isLoading={deleteMutation.isPending || clearAllMutation.isPending}
      />
    </div>
  );
};

export default ActivityLogs;
