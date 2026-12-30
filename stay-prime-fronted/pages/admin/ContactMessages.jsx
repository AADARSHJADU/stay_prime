import React, { useState, useEffect, useCallback } from "react";
import Select from "react-select";
import {
  Mail,
  User,
  Phone,
  Calendar,
  CheckCircle,
  X,
  FileText,
  Clock,
  RefreshCw,
  Search,
  Filter,
  Trash2,
  Trash,
  Eye,
  AlertTriangle
} from "lucide-react";
import toast, { Toaster } from "react-hot-toast";
import contactMessageService from "../../api/services/contactMessageService";
import { getSocket } from "../../api/services/socket";
import Pagination from "../../components/common/Pagination";
import TableSkeleton from "../../components/common/TableSkeleton";
import Modal from "../../components/common/Modal";

const statusOptions = [
  { value: "All", label: "All Status" },
  { value: "unread", label: "Unread" },
  { value: "read", label: "Read" }
];

const customSelectStyles = {
  control: (base, state) => ({
    ...base,
    backgroundColor: "#F8FAFC",
    borderColor: state.isFocused ? "#3B82F6" : "#E2E8F0",
    borderRadius: "0.5rem",
    minHeight: "36px",
    height: "36px",
    fontFamily: "Inter, sans-serif",
    fontSize: "0.875rem",
    fontWeight: "400",
    color: "#334155",
    boxShadow: state.isFocused ? "0 0 0 2px rgba(59, 130, 246, 0.15)" : "none",
    "&:hover": {
      borderColor: "#CBD5E1"
    },
    cursor: "pointer"
  }),
  option: (base, state) => ({
    ...base,
    fontFamily: "Inter, sans-serif",
    fontSize: "0.875rem",
    fontWeight: "400",
    color: state.isSelected ? "#FFFFFF" : "#334155",
    backgroundColor: state.isSelected ? "#2563EB" : state.isFocused ? "#EFF6FF" : "#FFFFFF",
    cursor: "pointer",
    "&:active": {
      backgroundColor: "#2563EB"
    }
  }),
  singleValue: (base) => ({
    ...base,
    color: "#334155"
  }),
  menu: (base) => ({
    ...base,
    borderRadius: "0.5rem",
    boxShadow: "0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05)",
    overflow: "hidden",
    zIndex: 50
  }),
  valueContainer: (base) => ({
    ...base,
    padding: "0 8px",
    height: "36px"
  }),
  indicatorsContainer: (base) => ({
    ...base,
    height: "36px"
  }),
  indicatorSeparator: () => ({
    display: "none"
  })
};

const ContactMessages = () => {
  const [messages, setMessages] = useState([]);
  const [loading, setLoading] = useState(false);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalItems, setTotalItems] = useState(0);

  // Filters State
  const [searchQuery, setSearchQuery] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("All");

  // Selection & Modal States
  const [selectedIds, setSelectedIds] = useState([]);
  const [selectedMessage, setSelectedMessage] = useState(null);
  const [isDetailModalOpen, setIsDetailModalOpen] = useState(false);
  const [deleteConfirmModal, setDeleteConfirmModal] = useState({
    isOpen: false,
    type: null, // 'single', 'selected', 'all'
    id: null
  });
  const [isDeleting, setIsDeleting] = useState(false);

  const limit = 10;

  // Debounce search query input (Instant reset when cleared, 400ms delay when typing)
  useEffect(() => {
    if (!searchQuery.trim()) {
      setDebouncedSearch("");
      setCurrentPage(1);
      return;
    }

    const timer = setTimeout(() => {
      setDebouncedSearch(searchQuery.trim());
      setCurrentPage(1);
    }, 400);

    return () => clearTimeout(timer);
  }, [searchQuery]);

  const fetchMessages = useCallback(async () => {
    try {
      setLoading(true);
      const params = {
        page: currentPage,
        limit,
        status: statusFilter,
        search: debouncedSearch
      };
      const res = await contactMessageService.getAll(params);
      if (res?.success && res.data) {
        setMessages(res.data.items || []);
        if (res.data.pagination) {
          setTotalPages(res.data.pagination.totalPages || 1);
          setTotalItems(res.data.pagination.totalItems || 0);
        }
      }
    } catch (err) {
      console.error("Failed to load contact messages:", err);
      toast.error("Failed to fetch contact messages");
    } finally {
      setLoading(false);
    }
  }, [currentPage, statusFilter, debouncedSearch]);

  useEffect(() => {
    fetchMessages();
  }, [fetchMessages]);

  // Reset selection on page or filter change
  useEffect(() => {
    setSelectedIds([]);
  }, [currentPage, statusFilter, debouncedSearch]);

  // Real-time socket listener
  useEffect(() => {
    const socket = getSocket();

    const handleNewMessage = (notification) => {
      if (notification && (notification.title === 'New Contact Message' || notification.name)) {
        fetchMessages();
        const name = notification.name || "New";
        toast.success(`New Contact Inquiry Received from ${name}!`, { icon: '✉️' });
      }
    };

    socket.on('new_notification', handleNewMessage);
    socket.on('admin_notification_update', handleNewMessage);
    socket.on('new_contact_message', handleNewMessage);

    return () => {
      socket.off('new_notification', handleNewMessage);
      socket.off('admin_notification_update', handleNewMessage);
      socket.off('new_contact_message', handleNewMessage);
    };
  }, [fetchMessages]);

  // Checkbox Selection Handlers
  const handleSelectAll = (e) => {
    if (e.target.checked) {
      setSelectedIds(messages.map(m => m.id));
    } else {
      setSelectedIds([]);
    }
  };

  const handleSelectRow = (id, e) => {
    e.stopPropagation();
    setSelectedIds(prev =>
      prev.includes(id) ? prev.filter(item => item !== id) : [...prev, id]
    );
  };

  // Mark Read Handler
  const handleMarkAsRead = async (id, e) => {
    if (e) e.stopPropagation();
    try {
      const res = await contactMessageService.markAsRead(id);
      if (res?.success) {
        toast.success("Message marked as read");
        setMessages(prev => prev.map(msg => msg.id === id ? { ...msg, status: 'read' } : msg));
        if (selectedMessage && selectedMessage.id === id) {
          setSelectedMessage(prev => ({ ...prev, status: 'read' }));
        }
      }
    } catch (err) {
      console.error("Failed to mark message as read:", err);
      toast.error("Failed to update status");
    }
  };

  // Delete Action Confirmations
  const confirmDelete = (type, id = null, e = null) => {
    if (e) e.stopPropagation();
    setDeleteConfirmModal({
      isOpen: true,
      type,
      id
    });
  };

  // Execute Delete
  const executeDelete = async () => {
    try {
      setIsDeleting(true);
      const { type, id } = deleteConfirmModal;
      let res;

      if (type === 'single') {
        res = await contactMessageService.deleteSingle(id);
      } else if (type === 'selected') {
        res = await contactMessageService.deleteBulk({ ids: selectedIds });
      } else if (type === 'all') {
        res = await contactMessageService.deleteBulk({ deleteAll: true });
      }

      if (res?.success) {
        toast.success(res.message || "Message(s) deleted successfully");
        setDeleteConfirmModal({ isOpen: false, type: null, id: null });
        setSelectedIds([]);
        if (isDetailModalOpen && (type === 'single' || type === 'all' || (type === 'selected' && selectedIds.includes(selectedMessage?.id)))) {
          setIsDetailModalOpen(false);
          setSelectedMessage(null);
        }
        fetchMessages();
      } else {
        toast.error(res?.message || "Failed to delete message(s)");
      }
    } catch (err) {
      console.error("Delete error:", err);
      toast.error("An error occurred while deleting.");
    } finally {
      setIsDeleting(false);
    }
  };

  const handleRowClick = (msg) => {
    setSelectedMessage(msg);
    setIsDetailModalOpen(true);
  };

  const isAllOnPageSelected = messages.length > 0 && messages.every(m => selectedIds.includes(m.id));

  return (
    <div className="admin-content-section -m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] flex flex-col font-['Inter',sans-serif] bg-gray-50">
      <Toaster position="top-right" />

      {/* HEADER */}
      <div className="mb-6 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-900 tracking-tight">Contact Messages</h1>
          <p className="text-sm text-slate-500 mt-1 font-medium">Manage, filter, and respond to inquiries submitted through the website.</p>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          <button
            onClick={() => fetchMessages()}
            disabled={loading}
            className="flex items-center gap-2 px-3.5 py-2 text-xs font-semibold text-slate-700 bg-white hover:bg-slate-50 border border-slate-200 rounded-lg shadow-2xs transition-colors cursor-pointer disabled:opacity-50"
            title="Refresh Inquiries"
          >
            <RefreshCw size={14} className={loading ? "animate-spin text-blue-600" : ""} />
            Refresh
          </button>

          {/* Delete All Button */}
          {totalItems > 0 && (
            <button
              onClick={() => confirmDelete('all')}
              className="flex items-center gap-1.5 px-3 py-2 text-xs font-bold text-red-600 bg-red-50 hover:bg-red-100 border border-red-200 rounded-lg transition-colors cursor-pointer"
              title="Delete all messages"
            >
              <Trash2 size={14} />
              Delete All
            </button>
          )}

          <div className="bg-blue-50 text-blue-700 px-3.5 py-2 rounded-lg border border-blue-100 font-bold text-xs">
            {totalItems} Total Inquiries
          </div>
        </div>
      </div>

      {/* TOOLBAR: SEARCH & FILTERS & BULK ACTIONS */}
      <div className="bg-white p-4 rounded-xl border border-slate-200 shadow-2xs mb-4 flex flex-col md:flex-row items-center justify-between gap-4">
        {/* Left: Search input */}
        <div className="relative w-full md:w-80">
          <Search size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            placeholder="Search by name, email, phone..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-10 pr-9 py-2 bg-slate-50 border border-slate-200 rounded-lg text-xs font-medium text-slate-800 placeholder-slate-400 outline-none focus:bg-white focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition-all"
          />
          {searchQuery && (
            <button
              onClick={() => {
                setSearchQuery("");
                setDebouncedSearch("");
                setCurrentPage(1);
              }}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer p-0.5"
              title="Clear Search"
            >
              <X size={14} />
            </button>
          )}
        </div>

        {/* Right: Status Filter & Bulk Delete Action */}
        <div className="flex flex-wrap items-center gap-3 w-full md:w-auto justify-between md:justify-end">
          {/* Selected Action */}
          {selectedIds.length > 0 && (
            <button
              onClick={() => confirmDelete('selected')}
              className="flex items-center gap-1.5 px-3 py-2 text-xs font-bold text-white bg-red-600 hover:bg-red-700 rounded-lg transition-colors cursor-pointer shadow-2xs"
            >
              <Trash size={14} />
              Delete Selected ({selectedIds.length})
            </button>
          )}

          {/* Status Dropdown Filter */}
          <div className="flex items-center gap-2">
            <Filter size={14} className="text-slate-400 hidden sm:block" />
            <span className="text-xs font-bold text-slate-600 hidden sm:inline">Status:</span>
            <div className="w-36">
              <Select
                options={statusOptions}
                value={statusOptions.find((opt) => opt.value === statusFilter)}
                onChange={(selected) => {
                  setStatusFilter(selected ? selected.value : "All");
                  setCurrentPage(1);
                }}
                styles={customSelectStyles}
                isSearchable={false}
                placeholder="All Status"
              />
            </div>
          </div>
        </div>
      </div>

      {/* MAIN LIST TABLE AREA */}
      <div className="bg-white border border-slate-200 rounded-xl shadow-2xs overflow-hidden flex flex-col flex-1">
        {/* TABLE */}
        <div className="overflow-x-auto flex-1">
          <table className="w-full text-left text-sm whitespace-nowrap">
            <thead className="bg-slate-50 border-b border-slate-200 text-slate-600 text-sm [&_th]:font-semibold">
              <tr>
                <th className="py-3.5 px-4 text-center w-10">
                  <input
                    type="checkbox"
                    checked={isAllOnPageSelected}
                    onChange={handleSelectAll}
                    disabled={messages.length === 0}
                    className="w-4 h-4 text-blue-600 rounded border-slate-300 focus:ring-blue-500 cursor-pointer disabled:opacity-50"
                  />
                </th>
                <th className="px-4 py-3.5">Submitted By</th>
                <th className="px-4 py-3.5">Email</th>
                <th className="px-4 py-3.5">Phone</th>
                <th className="px-4 py-3.5">Submitted Date</th>
                <th className="px-4 py-3.5">Status</th>
                <th className="px-6 py-3.5 pr-8 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 bg-white">
              {loading ? (
                <TableSkeleton columns={7} rows={10} />
              ) : messages.length === 0 ? (
                <tr>
                  <td colSpan="7" className="px-6 py-16 text-center text-slate-500 font-medium">
                    <div className="flex flex-col items-center justify-center gap-2">
                      <Mail size={36} className="text-slate-300" />
                      <p className="text-sm font-bold text-slate-700 mt-1">No contact messages found</p>
                      <p className="text-xs text-slate-400">Try adjusting your search or filter parameters.</p>
                    </div>
                  </td>
                </tr>
              ) : (
                messages.map((msg) => {
                  const isSelected = selectedIds.includes(msg.id);
                  return (
                    <tr
                      key={msg.id}
                      onClick={() => handleRowClick(msg)}
                      className={`hover:bg-slate-50/80 cursor-pointer transition-colors group ${
                        isSelected ? "bg-blue-50/40" : ""
                      }`}
                    >
                      <td className="py-4 px-4 text-center" onClick={(e) => e.stopPropagation()}>
                        <input
                          type="checkbox"
                          checked={isSelected}
                          onChange={(e) => handleSelectRow(msg.id, e)}
                          className="w-4 h-4 text-blue-600 rounded border-slate-300 focus:ring-blue-500 cursor-pointer"
                        />
                      </td>
                      <td className="px-4 py-4 font-bold text-slate-900 group-hover:text-blue-600 transition-colors">
                        {msg.name}
                      </td>
                      <td className="px-4 py-4 text-slate-600 font-medium">{msg.email}</td>
                      <td className="px-4 py-4 text-slate-600">{msg.phone || 'N/A'}</td>
                      <td className="px-4 py-4 text-slate-500 font-medium">
                        {new Date(msg.createdAt).toLocaleDateString([], { dateStyle: 'medium' })}
                      </td>
                      <td className="px-4 py-4">
                        <span className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold uppercase tracking-wider ${
                          msg.status === 'unread'
                            ? 'bg-amber-100 text-amber-800 border border-amber-200'
                            : 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                        }`}>
                          {msg.status}
                        </span>
                      </td>
                      <td className="px-6 py-4 pr-8 text-right" onClick={(e) => e.stopPropagation()}>
                        <div className="flex items-center justify-end gap-3">
                          <button
                            onClick={() => handleRowClick(msg)}
                            className="text-blue-600 hover:text-blue-800 font-bold hover:underline bg-transparent border-none cursor-pointer text-xs"
                          >
                            View
                          </button>

                          <button
                            onClick={(e) => confirmDelete('single', msg.id, e)}
                            className="p-1 text-slate-400 hover:text-red-600 transition-colors cursor-pointer rounded hover:bg-red-50"
                            title="Delete Message"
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

        {/* PAGINATION */}
        {totalPages > 1 && (
          <div className="p-4 border-t border-slate-200 bg-slate-50/50">
            <Pagination
              currentPage={currentPage}
              totalPages={totalPages}
              onPageChange={setCurrentPage}
            />
          </div>
        )}
      </div>

      {/* DETAIL MODAL */}
      <Modal
        isOpen={isDetailModalOpen}
        onClose={() => {
          setIsDetailModalOpen(false);
          setSelectedMessage(null);
        }}
        title="Contact Inquiry Details"
        subtitle="Full submission details"
        maxWidthClass="max-w-xl"
      >
        {selectedMessage && (
          <div className="space-y-5 py-2 font-sans text-slate-700">
            <div className="grid grid-cols-2 gap-4 border-b border-slate-100 pb-4">
              <div className="flex items-start gap-2.5">
                <div className="p-2 bg-slate-100 rounded-lg text-slate-500 mt-0.5">
                  <User size={16} />
                </div>
                <div>
                  <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Submitted By</p>
                  <p className="text-sm font-bold text-slate-900 mt-0.5">{selectedMessage.name}</p>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <div className="p-2 bg-slate-100 rounded-lg text-slate-500 mt-0.5">
                  <Calendar size={16} />
                </div>
                <div>
                  <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Date & Time</p>
                  <p className="text-sm font-semibold text-slate-650 mt-0.5">
                    {new Date(selectedMessage.createdAt).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' })}
                  </p>
                </div>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4 border-b border-slate-100 pb-4">
              <div className="flex items-start gap-2.5">
                <div className="p-2 bg-slate-100 rounded-lg text-slate-500 mt-0.5">
                  <Mail size={16} />
                </div>
                <div className="min-w-0">
                  <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Email Address</p>
                  <a href={`mailto:${selectedMessage.email}`} className="text-sm font-bold text-blue-600 hover:underline block mt-0.5 break-all">
                    {selectedMessage.email}
                  </a>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <div className="p-2 bg-slate-100 rounded-lg text-slate-500 mt-0.5">
                  <Phone size={16} />
                </div>
                <div>
                  <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Phone Number</p>
                  <p className="text-sm font-semibold text-slate-650 mt-0.5">{selectedMessage.phone || 'N/A'}</p>
                </div>
              </div>
            </div>

            <div className="border-b border-slate-100 pb-4 min-w-0 max-w-full overflow-hidden">
              <div className="flex items-center gap-2.5 mb-2">
                <div className="p-1.5 bg-slate-100 rounded-md text-slate-500 shrink-0">
                  <FileText size={14} />
                </div>
                <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Message Content</span>
              </div>
              <div className="bg-slate-50 border border-slate-100 p-4 rounded-lg text-sm text-slate-700 leading-relaxed font-medium whitespace-pre-wrap break-words break-all max-w-full min-w-0 overflow-hidden">
                {selectedMessage.message}
              </div>
            </div>

            <div className="flex justify-between items-center pt-2">
              <div>
                <span className={`px-2.5 py-1 rounded-md text-xs font-bold uppercase tracking-wider ${
                  selectedMessage.status === 'unread'
                    ? 'bg-amber-100 text-amber-800 border border-amber-200'
                    : 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                }`}>
                  Status: {selectedMessage.status}
                </span>
              </div>
              <div className="flex gap-3">
                {selectedMessage.status === 'unread' && (
                  <button
                    onClick={() => handleMarkAsRead(selectedMessage.id)}
                    className="bg-[#10B981] hover:bg-emerald-600 text-white font-bold text-xs py-2 px-4 rounded-md transition-colors shadow-2xs cursor-pointer flex items-center gap-1.5"
                  >
                    <CheckCircle size={14} /> Mark as Read
                  </button>
                )}
                <button
                  onClick={() => confirmDelete('single', selectedMessage.id)}
                  className="bg-red-50 hover:bg-red-100 text-red-600 border border-red-200 font-bold text-xs py-2 px-4 rounded-md transition-colors cursor-pointer flex items-center gap-1.5"
                >
                  <Trash2 size={14} /> Delete
                </button>
                <button
                  onClick={() => {
                    setIsDetailModalOpen(false);
                    setSelectedMessage(null);
                  }}
                  className="bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold text-xs py-2 px-4 rounded-md transition-colors cursor-pointer"
                >
                  Close
                </button>
              </div>
            </div>
          </div>
        )}
      </Modal>

      {/* DELETE CONFIRMATION MODAL */}
      <Modal
        isOpen={deleteConfirmModal.isOpen}
        onClose={() => setDeleteConfirmModal({ isOpen: false, type: null, id: null })}
        title="Confirm Deletion"
        subtitle="This action cannot be undone"
        maxWidthClass="max-w-md"
      >
        <div className="space-y-4 py-2 font-sans">
          <div className="flex items-center gap-3 bg-red-50 border border-red-100 p-3.5 rounded-lg text-red-700">
            <AlertTriangle size={24} className="shrink-0 text-red-500" />
            <p className="text-xs font-semibold">
              {deleteConfirmModal.type === 'single' && "Are you sure you want to delete this contact message?"}
              {deleteConfirmModal.type === 'selected' && `Are you sure you want to delete ${selectedIds.length} selected message(s)?`}
              {deleteConfirmModal.type === 'all' && "Are you sure you want to delete ALL contact messages permanently?"}
            </p>
          </div>

          <div className="flex justify-end gap-3 pt-2">
            <button
              onClick={() => setDeleteConfirmModal({ isOpen: false, type: null, id: null })}
              disabled={isDeleting}
              className="px-4 py-2 text-xs font-bold text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-lg transition-colors cursor-pointer disabled:opacity-50"
            >
              Cancel
            </button>
            <button
              onClick={executeDelete}
              disabled={isDeleting}
              className="px-4 py-2 text-xs font-bold text-white bg-red-600 hover:bg-red-700 rounded-lg transition-colors shadow-2xs cursor-pointer flex items-center gap-2 disabled:opacity-50"
            >
              {isDeleting ? (
                <>
                  <span className="w-3.5 h-3.5 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                  Deleting...
                </>
              ) : (
                "Confirm Delete"
              )}
            </button>
          </div>
        </div>
      </Modal>
    </div>
  );
};

export default ContactMessages;

