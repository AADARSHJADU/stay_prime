
import React, { useState, useEffect, Suspense } from "react";
import { Outlet } from "react-router-dom";
import AdminSidebar from "./AdminSidebar";
import AdminHeader from "./AdminHeader";
import "./adminTypography.css";

// Page Skeleton Fallback when lazy route component is downloading (StayPrime Theme)
const AdminPageSkeleton = () => (
  <div className="w-full min-h-[calc(100vh-5rem)] p-2 sm:p-4 space-y-6 animate-pulse">
    {/* Header Banner Skeleton */}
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

    {/* Stat Cards Skeleton */}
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

    {/* Content / Table Skeleton */}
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

const AdminLayout = () => {
  const [isSidebarOpen, setIsSidebarOpen] = useState(true);
  const [isMobile, setIsMobile] = useState(false);

  // Handle responsive sidebar
  useEffect(() => {
    const handleResize = () => {
      setIsMobile(window.innerWidth < 1024);
      if (window.innerWidth < 1024) {
        setIsSidebarOpen(false);
      } else {
        setIsSidebarOpen(true);
      }
    };

    handleResize();
    window.addEventListener("resize", handleResize);

    return () => {
      window.removeEventListener("resize", handleResize);
    };
  }, []);

  const toggleSidebar = () => {
    setIsSidebarOpen(!isSidebarOpen);
  };

  const closeSidebar = () => {
    setIsSidebarOpen(false);
  };

  return (
    <div className="admin-panel flex h-screen bg-gray-50">
      {/* SIDEBAR */}
      <AdminSidebar
        isOpen={isSidebarOpen}
        isMobile={isMobile}
        onClose={closeSidebar}
      />

      {/* RIGHT */}
      <div className="flex-1 flex flex-col overflow-hidden">
        {/* HEADER */}
        <AdminHeader
          onMenuClick={toggleSidebar}
          isSidebarOpen={isSidebarOpen}
        />

        {/* CONTENT */}
        <main className="flex-1 p-4 bg-gray-100 overflow-auto">
          <Suspense fallback={<AdminPageSkeleton />}>
            <Outlet />
          </Suspense>
        </main>
      </div>
    </div>
  );
};

export default AdminLayout;

