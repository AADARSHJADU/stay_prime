import React, { useState } from "react";
import { Link } from "react-router-dom";
import {
  Search,
  Eye,
  Calendar,
  CreditCard,
  MapPin,
  User,
  Clock,
  CheckCircle,
  X,
  Send,
  Loader2
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import api from "../../api/services/api";

import { useGetShortStayBookings, useGetLongStayBookings } from "../../hooks/queries/useAdminBookings";
import { useDebounce } from "../../hooks/useDebounce";
import Pagination from "../../components/common/Pagination";
import TableSkeleton from "../../components/common/TableSkeleton";

const BookingsManagement = () => {
  const [activeTab, setActiveTab] = useState("short_stay");
  const [searchQuery, setSearchQuery] = useState("");
  const debouncedSearchQuery = useDebounce(searchQuery, 500);
  const [selectedBooking, setSelectedBooking] = useState(null);
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);

  const [shortStayPage, setShortStayPage] = useState(1);
  const [longStayPage, setLongStayPage] = useState(1);
  const limit = 10;

  // React Query Hooks
  const { data: shortStayData, isLoading: isLoadingShort } = useGetShortStayBookings({
    search: debouncedSearchQuery || undefined,
    page: shortStayPage,
    limit,
  });

  const { data: longStayData, isLoading: isLoadingLong } = useGetLongStayBookings({
    search: debouncedSearchQuery || undefined,
    page: longStayPage,
    limit,
  });

  const bookings = activeTab === "short_stay"
    ? (shortStayData?.items || [])
    : (longStayData?.items || []);

  const pagination = activeTab === "short_stay"
    ? (shortStayData?.pagination || { totalItems: 0, totalPages: 0, currentPage: 1 })
    : (longStayData?.pagination || { totalItems: 0, totalPages: 0, currentPage: 1 });

  const isLoading = activeTab === "short_stay" ? isLoadingShort : isLoadingLong;

  const handleRowClick = (booking) => {
    setSelectedBooking(booking);
    setIsSidebarOpen(true);
  };

  const [isDisbursing, setIsDisbursing] = useState(false);

  const handleDisburseLandlord = async (paymentId) => {
    if (!paymentId) return;
    setIsDisbursing(true);
    try {
      await api.post(`/admin/bookings/payments/${paymentId}/disburse`);
      toast.success('Payout transferred to Landlord successfully!');
      if (selectedBooking && selectedBooking.payment) {
        setSelectedBooking({
          ...selectedBooking,
          payment: {
            ...selectedBooking.payment,
            disbursementStatus: 'successful'
          }
        });
      }
    } catch (err) {
      console.error('Disbursement error:', err);
      toast.error(err?.response?.data?.message || 'Payout transfer failed. Please check Campay balance or landlord number.');
    } finally {
      setIsDisbursing(false);
    }
  };

  const closeSidebar = () => {
    setIsSidebarOpen(false);
    setSelectedBooking(null);
  };

  const getStatusBadge = (status) => {
    if (!status) return null;
    switch (status.toLowerCase()) {
      case "confirmed":
      case "completed":
      case "successful":
        return <span className="px-2.5 py-1 bg-green-100 text-green-700 rounded-md text-xs font-medium capitalize">{status.toLowerCase()}</span>;
      case "pending":
        return <span className="px-2.5 py-1 bg-amber-100 text-amber-700 rounded-md text-xs font-medium capitalize">{status.toLowerCase()}</span>;
      case "cancelled":
      case "failed":
        return <span className="px-2.5 py-1 bg-red-100 text-red-700 rounded-md text-xs font-medium capitalize">{status.toLowerCase()}</span>;
      default:
        return <span className="px-2.5 py-1 bg-slate-100 text-slate-700 rounded-md text-xs font-medium capitalize">{status.toLowerCase()}</span>;
    }
  };

  return (
    <div className="admin-content-section -m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-gray-50">
      <Toaster position="top-right" />

      {/* HEADER */}
      <div className="mb-6 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Bookings Management</h1>
          <p className="text-sm text-slate-500 mt-1 font-medium">View and manage rental reservations and payments.</p>
        </div>
      </div>

      <div className="mb-6 flex flex-col gap-2 rounded-lg border border-blue-100 bg-blue-50 px-4 py-3 text-sm text-blue-800 sm:flex-row sm:items-center sm:justify-between"><span><strong>Sale enquiries</strong> are handled through messages and do not create rental bookings or payments.</span><Link to="/admin/properties?purpose=sale" className="shrink-0 font-semibold text-blue-700 hover:underline">View sale listings →</Link></div>

      <div className="flex flex-col lg:flex-row gap-6">
        {/* MAIN LIST AREA */}
        <div className={`flex-1 ${isSidebarOpen ? "hidden" : "w-full"}`}>
          <div className="bg-white border border-slate-200 rounded-xl shadow-sm overflow-hidden flex flex-col">

            {/* TABS */}
            <div className="flex border-b border-slate-200 bg-slate-50/50">
              <button
                onClick={() => { setActiveTab("short_stay"); closeSidebar(); }}
                className={`flex-1 py-4 text-sm font-semibold border-b-2 transition-colors ${activeTab === "short_stay" ? "border-blue-600 text-blue-700 bg-blue-50/50" : "border-transparent text-slate-600 hover:text-slate-900 hover:bg-slate-50"
                  }`}
              >
                Short Stay (Online Payments)
              </button>
              <button
                onClick={() => { setActiveTab("long_stay"); closeSidebar(); }}
                className={`flex-1 py-4 text-sm font-semibold border-b-2 transition-colors ${activeTab === "long_stay" ? "border-blue-600 text-blue-700 bg-blue-50/50" : "border-transparent text-slate-600 hover:text-slate-900 hover:bg-slate-50"
                  }`}
              >
                Long Stay (Pay at Property)
              </button>
            </div>

            {/* TOOLBAR */}
            <div className="p-4 border-b border-slate-200 flex flex-col sm:flex-row justify-between gap-4 bg-white">
              <div className="relative w-full sm:max-w-xs">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
                <input
                  type="text"
                  placeholder="Search bookings..."
                  className="w-full pl-10 pr-4 py-2 border border-slate-200 rounded-lg text-sm focus:outline-none focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                />
              </div>
            </div>

            {/* TABLE */}
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm leading-5 whitespace-nowrap font-['Inter',sans-serif]">
                <thead className="bg-slate-50 border-b border-slate-200 text-slate-600 [&_th]:font-semibold">
                  <tr>
                    <th className="px-6 py-4">Booking ID</th>
                    <th className="px-6 py-4">Listing / Location</th>
                    <th className="px-6 py-4">Tenant</th>
                    <th className="px-6 py-4">Status</th>
                    {activeTab === "short_stay" && <th className="px-6 py-4">Payment</th>}
                    {activeTab === "long_stay" && <th className="px-6 py-4">Payment Type</th>}
                    <th className="px-6 py-4">Date</th>
                    <th className="px-6 py-4 text-right">Action</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 bg-white">
                  {isLoading ? (
                    <TableSkeleton columns={7} rows={10} />
                  ) : bookings.length === 0 ? (
                    <tr>
                      <td colSpan="7" className="px-6 py-12 text-center text-slate-500">
                        No bookings found.
                      </td>
                    </tr>
                  ) : bookings.map((booking) => (
                    <tr
                      key={booking.id}
                      onClick={() => handleRowClick(booking)}
                      className="hover:bg-slate-50 cursor-pointer transition-colors group"
                    >
                      <td className="px-6 py-4">
                        <span className="font-medium text-slate-900">{booking.bookingId}</span>
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex flex-col">
                          <span className="font-medium text-slate-800">{booking.listing?.title || "Unknown"}</span>
                          <span className="text-xs text-slate-500 flex items-center gap-1 mt-0.5">
                            <MapPin size={12} /> {booking.listing?.city || "Unknown Location"} {booking.listing?.country ? `, ${booking.listing.country}` : ""}
                          </span>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex flex-col">
                          <span className="font-medium text-slate-700">{booking.tenant?.name || "Unknown"}</span>
                          <span className="text-xs text-slate-500">{booking.tenant?.email}</span>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        {getStatusBadge(booking.status)}
                      </td>
                      {activeTab === "short_stay" && (
                        <td className="px-6 py-4">
                          {booking.payment ? (
                            <div className="flex flex-col">
                              <span className="font-semibold text-emerald-600">{Number(booking.payment.amount).toLocaleString()} {booking.payment.currency}</span>
                              <span className="text-xs text-slate-500 font-normal">{booking.payment.paymentGateway}</span>
                            </div>
                          ) : (
                            <span className="text-xs text-slate-400">No Payment Data</span>
                          )}
                        </td>
                      )}
                      {activeTab === "long_stay" && (
                        <td className="px-6 py-4">
                          <span className="inline-flex items-center gap-1.5 px-2.5 py-1 bg-blue-50 text-blue-700 rounded-md text-xs font-bold border border-blue-100">
                            <CreditCard size={14} />
                            Pay at Property
                          </span>
                        </td>
                      )}
                      <td className="px-6 py-4 text-slate-500">
                        {new Date(booking.createdAt).toLocaleDateString()}
                      </td>
                      <td className="px-6 py-4 text-right">
                        <button type="button" onClick={(event) => { event.stopPropagation(); handleRowClick(booking); }} className="inline-flex items-center gap-1.5 px-3 py-2 text-sm font-medium text-primary hover:bg-blue-50 rounded-lg transition-colors">
                          <Eye size={16} /> View
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* PAGINATION REAL */}
            <div className="p-4 border-t border-slate-200 bg-white">
              <div className="flex flex-col items-center justify-between sm:flex-row">
                <span className="text-sm text-slate-600 mb-4 sm:mb-0">
                  Showing {bookings.length} entries of {pagination.totalItems || 0}
                </span>
                <div className="w-full sm:w-auto -mt-4">
                  <Pagination
                    currentPage={activeTab === "short_stay" ? shortStayPage : longStayPage}
                    totalPages={pagination.totalPages || 1}
                    onPageChange={(page) => activeTab === "short_stay" ? setShortStayPage(page) : setLongStayPage(page)}
                    disabled={isLoading}
                  />
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* BOOKING DETAILS */}
        {isSidebarOpen && selectedBooking && (
          <div className="w-full bg-white border border-slate-200 rounded-xl shadow-sm overflow-hidden h-fit">
            <div className="sticky top-0 bg-white border-b border-slate-100 px-6 py-4 flex items-center justify-between z-10">
              <h2 className="text-lg font-bold text-slate-900">Booking Details</h2>
              <button type="button" onClick={closeSidebar} className="inline-flex items-center gap-2 px-3 py-2 text-sm font-medium text-primary hover:bg-blue-50 rounded-lg transition-colors">
                <X size={16} /> Back to bookings
              </button>
            </div>

            <div className="p-6 space-y-8">

              {/* Header Info */}
              <div>
                <div className="flex items-center justify-between mb-2">
                  <span className="text-sm font-bold text-slate-500 uppercase tracking-wider">Booking ID</span>
                  {getStatusBadge(selectedBooking.status)}
                </div>
                <div className="text-2xl font-black text-slate-900">{selectedBooking.bookingId}</div>
                <div className="text-sm text-slate-500 mt-1 flex items-center gap-1.5">
                  <Calendar size={14} /> Created on {new Date(selectedBooking.createdAt).toLocaleString()}
                </div>
              </div>

              <hr className="border-slate-100" />

              {/* Listing Info */}
              <div>
                <h3 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Property Details</h3>
                <div className="bg-slate-50 rounded-lg p-4 border border-slate-100">
                  <div className="font-bold text-slate-800">{selectedBooking.listing?.title || "Unknown Property"}</div>
                  <div className="text-sm text-slate-600 flex items-center gap-1 mt-1">
                    <MapPin size={14} className="text-slate-400" /> {selectedBooking.listing?.city || "Unknown Location"} {selectedBooking.listing?.country ? `, ${selectedBooking.listing.country}` : ""}
                  </div>
                  <div className="text-xs text-slate-500 mt-2 font-mono">Listing ID: {selectedBooking.listing?.listingId || selectedBooking.listing?.id || "N/A"}</div>
                </div>
              </div>

              {/* People Info */}
              <div>
                <h3 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Parties Involved</h3>
                <div className="space-y-4">
                  <div className="flex items-start gap-3">
                    <div className="w-10 h-10 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center shrink-0 overflow-hidden">
                      {selectedBooking.tenant?.profilePicUrl ? <img src={selectedBooking.tenant.profilePicUrl.startsWith('http') ? selectedBooking.tenant.profilePicUrl : `${import.meta.env.VITE_UPLOADS_URL ? import.meta.env.VITE_UPLOADS_URL.replace(/\/uploads\/?$/, '') : 'http://localhost:7000'}${selectedBooking.tenant.profilePicUrl}`} className="w-full h-full object-cover" /> : <User size={20} />}
                    </div>
                    <div>
                      <div className="text-xs font-bold text-blue-600 uppercase mb-0.5">Tenant</div>
                      <div className="font-bold text-slate-800">{selectedBooking.tenant?.name || "Unknown"}</div>
                      <div className="text-sm text-slate-500">{selectedBooking.tenant?.email}</div>
                      {selectedBooking.tenant?.mobile && <div className="text-sm text-slate-500">{selectedBooking.tenant.mobile}</div>}
                    </div>
                  </div>

                  <div className="flex items-start gap-3">
                    <div className="w-10 h-10 rounded-full bg-purple-100 text-purple-600 flex items-center justify-center shrink-0 overflow-hidden">
                      {selectedBooking.landlord?.profilePicUrl ? <img src={selectedBooking.landlord.profilePicUrl.startsWith('http') ? selectedBooking.landlord.profilePicUrl : `${import.meta.env.VITE_UPLOADS_URL ? import.meta.env.VITE_UPLOADS_URL.replace(/\/uploads\/?$/, '') : 'http://localhost:7000'}${selectedBooking.landlord.profilePicUrl}`} className="w-full h-full object-cover" /> : <User size={20} />}
                    </div>
                    <div>
                      <div className="text-xs font-bold text-purple-600 uppercase mb-0.5">Landlord</div>
                      <div className="font-bold text-slate-800">{selectedBooking.landlord?.name || "Unknown"}</div>
                      <div className="text-sm text-slate-500">{selectedBooking.landlord?.email}</div>
                      {selectedBooking.landlord?.mobile && <div className="text-sm text-slate-500">{selectedBooking.landlord.mobile}</div>}
                    </div>
                  </div>
                </div>
              </div>

              <hr className="border-slate-100" />

              {/* Payment Info */}
              <div>
                <h3 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Payment Information</h3>

                {activeTab === "short_stay" && selectedBooking.payment ? (
                  <div className="bg-emerald-50 rounded-lg p-5 border border-emerald-100 space-y-4">
                    <div className="flex justify-between items-end">
                      <div>
                        <div className="text-xs font-bold text-emerald-600 uppercase mb-1">Total Paid</div>
                        <div className="text-3xl font-black text-emerald-700">{Number(selectedBooking.payment.amount).toLocaleString()} <span className="text-lg">{selectedBooking.payment.currency}</span></div>
                      </div>
                      {getStatusBadge(selectedBooking.payment.status)}
                    </div>

                    <div className="grid grid-cols-2 gap-4 text-sm pt-4 border-t border-emerald-200/50">
                      <div>
                        <div className="text-emerald-600/70 text-xs font-semibold uppercase mb-1">Gateway</div>
                        <div className="font-bold text-emerald-900 uppercase">{selectedBooking.payment.paymentGateway || 'Unknown'}</div>
                      </div>
                      <div>
                        <div className="text-emerald-600/70 text-xs font-semibold uppercase mb-1">Payer Mobile</div>
                        <div className="font-bold text-emerald-900">{selectedBooking.payment.payerMobileNumber || 'N/A'}</div>
                      </div>
                      <div className="col-span-2">
                        <div className="text-emerald-600/70 text-xs font-semibold uppercase mb-1">Gateway TXN ID</div>
                        <div className="font-mono text-emerald-900">{selectedBooking.payment.gatewayTransactionId || 'N/A'}</div>
                      </div>
                      <div className="col-span-2">
                        <div className="text-emerald-600/70 text-xs font-semibold uppercase mb-1">Payout to Landlord</div>
                        <div className="mt-1.5 flex items-center justify-between gap-2 flex-wrap">
                          {selectedBooking.payment.disbursementStatus === "successful" ? (
                            <span className="flex items-center gap-1.5 text-emerald-700 font-bold bg-emerald-100 px-2.5 py-1 rounded text-xs">
                              <CheckCircle size={14} /> Successful
                            </span>
                          ) : (
                            <div className="flex items-center gap-3 w-full justify-between">
                              <span className="flex items-center gap-1.5 text-amber-700 font-bold bg-amber-100 px-2.5 py-1 rounded text-xs capitalize">
                                <Clock size={14} /> {selectedBooking.payment.disbursementStatus || 'Pending'}
                              </span>
                              <button
                                onClick={(e) => {
                                  e.stopPropagation();
                                  handleDisburseLandlord(selectedBooking.payment.id);
                                }}
                                disabled={isDisbursing}
                                className="flex items-center gap-1.5 px-3 py-1.5 bg-blue-600 hover:bg-blue-700 text-white rounded-lg text-xs font-bold shadow-xs cursor-pointer disabled:opacity-50 transition-all"
                                title="Transfer Payout to Landlord Mobile Money Account"
                              >
                                {isDisbursing ? (
                                  <>
                                    <Loader2 size={13} className="animate-spin" /> Processing...
                                  </>
                                ) : (
                                  <>
                                    <Send size={13} /> Pay Landlord Now
                                  </>
                                )}
                              </button>
                            </div>
                          )}
                        </div>
                      </div>
                    </div>
                  </div>
                ) : activeTab === "short_stay" ? (
                  <div className="bg-slate-50 border border-slate-200 border-dashed rounded-lg p-6 text-center text-slate-500">
                    No payment data found for this booking.
                  </div>
                ) : (
                  <div className="bg-slate-50 border border-slate-200 border-dashed rounded-lg p-6 text-center">
                    <div className="w-12 h-12 bg-blue-100 text-blue-600 rounded-full flex items-center justify-center mx-auto mb-3">
                      <CreditCard size={24} />
                    </div>
                    <h4 className="font-bold text-slate-800">Pay at Property</h4>
                    <p className="text-sm text-slate-500 mt-1">This is a long stay booking. Payment is handled directly between the tenant and landlord at the property.</p>
                  </div>
                )}
              </div>

            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default BookingsManagement;
