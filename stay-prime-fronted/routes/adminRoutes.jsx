import React, { lazy, Suspense } from "react";
import { Navigate } from "react-router-dom";
import { ROUTES } from "./routeConstants";
import ProtectedRoute from "./ProtectedRoute.jsx";
import images from "../constants/images";

// Lazy loading admin layout and components
const AdminLayout = lazy(() => import("../pages/admin/adminlayout/AdminLayout.jsx"));
const Dashboard = lazy(() => import("../pages/admin/Dashboard.jsx"));
const UserManagement = lazy(() => import("../pages/admin/UserManagement.jsx"));
const AddUser = lazy(() => import("../pages/admin/AddUser.jsx"));
const EditUser = lazy(() => import("../pages/admin/EditUser.jsx"));
const LandlordVerification = lazy(() => import("../pages/admin/LandlordVerification.jsx"));
const PropertyListing = lazy(() => import("../pages/admin/PropertyListing.jsx"));
const BookingsManagement = lazy(() => import("../pages/admin/BookingsManagement.jsx"));
const AddProperty = lazy(() => import("../pages/admin/AddProperty.jsx"));
const ReportsAndFlags = lazy(() => import("../pages/admin/ReportsAndFlags.jsx"));
const SaleReports = lazy(() => import("../pages/admin/SaleReports.jsx"));
const SubscriptionAndPayment = lazy(() => import("../pages/admin/SubscriptionAndPayment.jsx"));
const TransactionDetail = lazy(() => import("../pages/admin/TransactionDetail.jsx"));
const AddPlan = lazy(() => import("../pages/admin/AddPlan.jsx"));
const EditPlan = lazy(() => import("../pages/admin/EditPlan.jsx"));
const AddFeautre = lazy(() => import("../pages/admin/AddFeautre.jsx"));
const Settings = lazy(() => import("../pages/admin/Settings.jsx"));
const ActivityLogs = lazy(() => import("../pages/admin/ActivityLogs.jsx"));
const Notifications = lazy(() => import("../pages/admin/Notifications.jsx"));
const AppContentManagement = lazy(() => import("../pages/admin/app-content/AppContentManagement.jsx"));
const PropertyAttributes = lazy(() => import("../pages/admin/PropertyAttributes.jsx"));
const ContactMessages = lazy(() => import("../pages/admin/ContactMessages.jsx"));

// Full page loader when the entire Admin Layout is loading (StayPrime Theme)
const FullPageAdminLoader = () => (
  <div className="flex h-screen w-screen flex-col items-center justify-center bg-gray-900 text-white relative overflow-hidden">
    <div className="absolute inset-0 bg-gradient-to-tr from-blue-950/40 via-gray-900 to-slate-900"></div>
    <div className="relative z-10 flex flex-col items-center gap-4">
      <div className="relative flex items-center justify-center">
        <div className="h-16 w-16 rounded-full border-4 border-blue-600/20 border-t-blue-600 animate-spin"></div>
        <div className="absolute inset-0 flex items-center justify-center">
          <img src={images.logo} alt="StayPrime Logo" className="h-8 w-8 object-contain animate-pulse" />
        </div>
      </div>
      <div className="flex flex-col items-center gap-1">
        <span className="text-base font-bold tracking-wide text-white">StayPrime</span>
        <span className="text-[11px] text-blue-400 uppercase tracking-widest font-semibold">Admin Panel</span>
      </div>
    </div>
  </div>
);

// High quality Skeleton loader for individual Admin pages (Inside layout)
const AdminLoader = () => (
  <div className="w-full min-h-[calc(100vh-5rem)] p-4 sm:p-6 space-y-6 animate-pulse bg-gray-50/50">
    {/* Top Header Skeleton */}
    <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 bg-white p-5 rounded-xl border border-gray-100 shadow-sm">
      <div className="space-y-2">
        <div className="h-6 w-48 bg-slate-200 rounded-md"></div>
        <div className="h-3.5 w-72 bg-slate-100 rounded-md"></div>
      </div>
      <div className="flex gap-2">
        <div className="h-9 w-24 bg-slate-200 rounded-lg"></div>
        <div className="h-9 w-28 bg-blue-100/80 rounded-lg"></div>
      </div>
    </div>

    {/* Stat Cards Skeleton Grid */}
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
      {[1, 2, 3, 4].map((i) => (
        <div key={i} className="bg-white p-5 rounded-xl border border-gray-100 shadow-sm space-y-3">
          <div className="flex items-center justify-between">
            <div className="h-3.5 w-20 bg-slate-100 rounded"></div>
            <div className="h-8 w-8 bg-blue-50 rounded-lg"></div>
          </div>
          <div className="h-7 w-28 bg-slate-200 rounded-md"></div>
          <div className="h-3 w-36 bg-slate-100 rounded"></div>
        </div>
      ))}
    </div>

    {/* Table / Content Skeleton */}
    <div className="bg-white p-6 rounded-xl border border-gray-100 shadow-sm space-y-4">
      <div className="flex justify-between items-center pb-4 border-b border-gray-100">
        <div className="h-5 w-40 bg-slate-200 rounded-md"></div>
        <div className="h-8 w-32 bg-slate-100 rounded-lg"></div>
      </div>
      <div className="space-y-3">
        {[1, 2, 3, 4, 5].map((i) => (
          <div key={i} className="flex items-center justify-between py-2.5 border-b border-gray-50 last:border-0">
            <div className="flex items-center gap-3">
              <div className="h-9 w-9 bg-slate-200 rounded-full"></div>
              <div className="space-y-1.5">
                <div className="h-3.5 w-36 bg-slate-200 rounded"></div>
                <div className="h-2.5 w-24 bg-slate-100 rounded"></div>
              </div>
            </div>
            <div className="h-4 w-20 bg-slate-100 rounded hidden sm:block"></div>
            <div className="h-6 w-20 bg-blue-100/60 rounded-full"></div>
          </div>
        ))}
      </div>
    </div>
  </div>
);

// Helper function to wrap lazy components with Suspense
const renderLazy = (Component) => (
  <Suspense fallback={<AdminLoader />}>
    <Component />
  </Suspense>
);

export const adminRoutes = {
  path: ROUTES.Admin,

  element: (
    <ProtectedRoute allowedRoles={["admin"]}>
      <Suspense fallback={<FullPageAdminLoader />}>
        <AdminLayout />
      </Suspense>
    </ProtectedRoute>
  ),
  children: [
    {
      path: ROUTES.AdminDashboard,
      element: renderLazy(Dashboard),
    },

    {
      path: ROUTES.AdminUsers,
      element: renderLazy(UserManagement),
    },

    {
      path: ROUTES.AddUser,
      element: renderLazy(AddUser),
    },

    {
      path: ROUTES.EditUser,
      element: renderLazy(EditUser),
    },

    {
      path: ROUTES.AdminVerification,
      element: renderLazy(LandlordVerification),
    },

    {
      path: ROUTES.AdminProperties,
      element: renderLazy(PropertyListing),
    },

    {
      path: ROUTES.AdminBookings,
      element: renderLazy(BookingsManagement),
    },

    {
      path: ROUTES.AddProperty,
      element: renderLazy(AddProperty),
    },

    {
      path: ROUTES.AdminReports,
      element: renderLazy(ReportsAndFlags),
    },
    { path: ROUTES.AdminSaleReports, element: renderLazy(SaleReports) },

    {
      path: ROUTES.AdminPayments,
      element: renderLazy(SubscriptionAndPayment),
    },
    {
      path: ROUTES.AdminAddPlan,
      element: renderLazy(AddPlan),
    },
    {
      path: ROUTES.AdminEditPlan,
      element: renderLazy(EditPlan),
    },
    {
      path: ROUTES.AdminTransactionDetail,
      element: renderLazy(TransactionDetail),
    },

    {
      path: ROUTES.AdminAddFeatured,
      element: renderLazy(AddFeautre),
    },

    {
      path: ROUTES.AdminSettings,
      element: renderLazy(Settings),
    },

    {
      path: ROUTES.AdminActivity,
      element: renderLazy(ActivityLogs),
    },

    {
      path: ROUTES.AdminNotifications,
      element: renderLazy(Notifications),
    },

    {
      path: ROUTES.AdminAppContent,
      element: renderLazy(AppContentManagement),
    },
    {
      path: ROUTES.AdminPropertyAttributes,
      element: renderLazy(PropertyAttributes),
    },
    {
      path: ROUTES.AdminContactMessages,
      element: renderLazy(ContactMessages),
    },
    {
      index: true,
      element: <Navigate to={ROUTES.AdminDashboard} />,
    },
  ],
};

