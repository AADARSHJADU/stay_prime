import React, { useState, useEffect, useRef } from "react";
import { X, ChevronDown, LogOut, User } from "../../../constants/icons";
import { useNavigate } from "react-router-dom";
import { useQueryClient } from "@tanstack/react-query";
import images from "../../../constants/images";
import AdminSidebarContent from "./AdminSidebarContent";
import useAuth from "../../../hooks/useAuth";
import { ROUTES } from "../../../routes/routeConstants";

const AdminSidebar = ({ isOpen, isMobile, onClose }) => {
  const [showProfileMenu, setShowProfileMenu] = useState(false);
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  
  const desktopMenuRef = useRef(null);
  const mobileMenuRef = useRef(null);

  // Close menus on clicking outside
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (desktopMenuRef.current && !desktopMenuRef.current.contains(event.target)) {
        setShowProfileMenu(false);
      }
      if (mobileMenuRef.current && !mobileMenuRef.current.contains(event.target)) {
        setShowProfileMenu(false);
      }
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  const handleLogout = async () => {
    await logout();
    queryClient.clear();
    navigate(ROUTES.AdminLogin);
  };

  if (isMobile) {
    if (!isOpen) return null;

    return (
      <>
        {/* OVERLAY */}
        <div
          className="fixed inset-0 bg-black/60 z-40 backdrop-blur-sm"
          onClick={onClose}
        />

        {/* DRAWER */}
        <div className="fixed top-0 left-0 w-64 h-full bg-gray-900 text-white z-50 border-r border-gray-800/40 shadow-[4px_0_24px_rgba(0,0,0,0.15)] flex flex-col">
          
          {/* HEADER */}
          <div className="h-16 flex items-center justify-between px-5 border-b border-gray-800/40 shrink-0">
            <div className="flex items-center gap-3 select-none">
              <img src={images.logo} className="h-9 w-9 object-contain" alt="Logo" />
              <div className="flex flex-col min-w-0">
                <span className="text-sm font-bold text-white tracking-wide truncate">
                  StayPrime
                </span>
                <span className="text-[10px] font-bold text-slate-500 uppercase tracking-wider mt-0.5">
                  Admin Panel
                </span>
              </div>
            </div>
            <X className="cursor-pointer text-slate-400 hover:text-white transition-colors" onClick={onClose} />
          </div>

          {/* MENU */}
          <div className="flex-1 overflow-y-auto no-scrollbar py-2">
            <AdminSidebarContent
              isOpen={true}
              onClickItem={onClose}
            />
          </div>

          {/* USER PROFILE SECTION AT BOTTOM */}
          <div ref={mobileMenuRef} className="border-t border-gray-800/40 p-4 shrink-0 bg-slate-950/20 relative z-30">
            {/* FLOATING PROFILES DROPDOWN MENU */}
            {showProfileMenu && (
              <div 
                className="absolute bottom-20 left-4 right-4 border rounded-2xl p-2.5 shadow-2xl z-50 animate-in fade-in slide-in-from-bottom-2 duration-150 text-xs font-bold text-slate-400"
                style={{ backgroundColor: '#212121', borderColor: '#334155' }}
              >
                <button
                  onClick={() => {
                    setShowProfileMenu(false);
                    onClose();
                    navigate(ROUTES.AdminSettings || "/admin/settings");
                  }}
                  className="w-full px-3 py-2 hover:bg-slate-800/60 text-slate-350 hover:text-white rounded-lg text-left cursor-pointer transition-all flex items-center gap-2"
                >
                  <User size={13} />
                  <span>Profile Setting</span>
                </button>
                <div className="border-t border-gray-800/40 my-1"></div>
                <button
                  onClick={() => {
                    onClose();
                    handleLogout();
                  }}
                  className="w-full px-3 py-2 hover:bg-rose-950/30 text-rose-455 hover:text-rose-455 rounded-lg text-left cursor-pointer transition-all flex items-center gap-2 font-black"
                >
                  <LogOut size={13} />
                  <span>Logout</span>
                </button>
              </div>
            )}
            
            <div 
              onClick={() => setShowProfileMenu(!showProfileMenu)}
              className="flex items-center gap-3 p-1 rounded-xl hover:bg-slate-800/30 transition-colors cursor-pointer select-none"
            >
              <div className="w-10 h-10 rounded-full bg-[#2563EB] flex items-center justify-center font-bold text-white shrink-0 shadow-md shadow-blue-500/10">
                {(user?.name || "Admin")[0].toUpperCase()}
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-xs font-bold text-white truncate">{user?.name || "Admin User"}</p>
                <p className="text-[10px] text-slate-400 font-semibold truncate mt-0.5">Platform Owner</p>
              </div>
              <ChevronDown size={14} className={`text-slate-400 shrink-0 transition-transform duration-200 ${showProfileMenu ? "rotate-180" : ""}`} />
            </div>
          </div>
        </div>
      </>
    );
  }

  return (
    <div
      className={`hidden lg:flex flex-col ${
        isOpen ? "w-64" : "w-20"
      }  bg-gray-900  text-white h-screen border-r  border-gray-800/40 shadow-[2px_0_8px_rgba(0,0,0,0.05)] transition-all duration-300 relative z-20`}
    >
      {/* LOGO */}
      <div className="h-16 flex items-center px-5 select-none shrink-0">
        {isOpen ? (
          <div className="flex items-center gap-3 w-full">
            <img
              src={images.logo}
              alt="Logo"
              className="h-9 w-9 object-contain rounded-xl shrink-0"
            />
            <div className="flex flex-col min-w-0">
              <span className="text-sm font-bold text-white tracking-wide truncate">
                StayPrime
              </span>
              <span className="text-[10px] font-bold text-slate-500 uppercase tracking-wider mt-0.5">
                Admin Panel
              </span>
            </div>
          </div>
        ) : (
          <div className="w-full flex justify-center">
            <img
              src={images.logo}
              alt="Logo"
              className="h-10 w-10 object-contain"
            />
          </div>
        )}
      </div>

      {/* MENU */}
      <div className="flex-1 overflow-y-auto no-scrollbar py-2">
        <AdminSidebarContent
          isOpen={isOpen}
        />
      </div>

      {/* USER PROFILE SECTION AT BOTTOM */}
      <div ref={desktopMenuRef} className="border-t border-gray-800/40 p-4 shrink-0 relative z-30">
        {/* FLOATING PROFILES DROPDOWN MENU */}
        {showProfileMenu && (
          <div 
            className="absolute bottom-20 left-4 right-4 border rounded-2xl p-2.5 shadow-2xl z-50 animate-in fade-in slide-in-from-bottom-2 duration-150 text-xs font-bold text-slate-400"
            style={{ backgroundColor: '#212121', borderColor: '#334155' }}
          >
            
            {isOpen && (
              <>
                <button
                  onClick={() => {
                    setShowProfileMenu(false);
                    navigate(ROUTES.AdminSettings || "/admin/settings");
                  }}
                  className="w-full px-3 py-2 hover:bg-slate-800/60 text-slate-350 hover:text-white rounded-lg text-left cursor-pointer transition-all flex items-center gap-2"
                >
                  <User size={13} />
                  <span>Setting</span>
                </button>
                <div className="border-t border-gray-800/40 my-1"></div>
              </>
            )}
            <button
              onClick={handleLogout}
              className="w-full px-3 py-2 hover:bg-rose-950/30 text-rose-455 hover:text-rose-455 rounded-lg text-left cursor-pointer transition-all flex items-center gap-2 font-black"
            >
              <LogOut size={13} />
              <span>Logout</span>
            </button>
          </div>
        )}
        
        <div 
          onClick={() => setShowProfileMenu(!showProfileMenu)}
          className="flex items-center gap-3 p-1 rounded-xl hover:bg-slate-800/30 transition-colors cursor-pointer select-none justify-center"
        >
          <div className="w-10 h-10 rounded-full bg-[#2563EB] flex items-center justify-center font-bold text-white shrink-0 shadow-md shadow-blue-500/10">
            {(user?.name || "Admin")[0].toUpperCase()}
          </div>
          {isOpen && (
            <>
              <div className="flex-1 min-w-0">
                <p className="text-xs font-bold text-white truncate">{user?.name || "Admin User"}</p>
                <p className="text-[10px] text-slate-400 font-semibold truncate mt-0.5">{user?.email || "Platform Owner"}</p>
              </div>
              <ChevronDown size={14} className={`text-slate-400 shrink-0 transition-transform duration-200 ${showProfileMenu ? "rotate-180" : ""}`} />
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default AdminSidebar;
