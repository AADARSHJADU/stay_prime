import React from "react";
import {
  LayoutDashboard,
  Users,
  UserCheck,
  Home,
  Flag,
  CreditCard,
  Star,
  Activity,
  BarChart2,
  Settings,
  FileText,
  List,
  Calendar,
  Mail
} from "lucide-react";
import SidebarItem from "./SidebarItem";

const AdminSidebarContent = ({ isOpen, onClickItem }) => {
  const handleClick = () => {
    if (onClickItem) {
      onClickItem();
    }
  };

  return (
    <div className="mt-4 space-y-1">
      <SidebarItem
        label="Dashboard"
        icon={<LayoutDashboard size={18} />}
        isOpen={isOpen}
        to="/admin/dashboard"
        onClick={handleClick}
      />

      <SidebarItem
        label="User Management"
        icon={<Users size={18} />}
        isOpen={isOpen}
        to="/admin/users"
        onClick={handleClick}
      />

      <SidebarItem
        label="Landlord Verification"
        icon={<UserCheck size={18} />}
        isOpen={isOpen}
        to="/admin/verification"
          onClick={handleClick}
      />
      <SidebarItem
        label="Property Attributes"
        icon={<List size={18} />}
        isOpen={isOpen}
        to="/admin/property-attributes"
        onClick={handleClick}
      />
      <SidebarItem
        label="Property Listings"
        icon={<Home size={18} />}
        isOpen={isOpen}
        to="/admin/properties"
        onClick={handleClick}
      />

      <SidebarItem
        label="Bookings"
        icon={<Calendar size={18} />}
        isOpen={isOpen}
        to="/admin/bookings"
        onClick={handleClick}
      />

      {/* HIDDEN FOR NOW
      <SidebarItem
        label="Reports & Flags"
        icon={<Flag size={18} />}
        isOpen={isOpen}
        to="/admin/reports"
        badge="12"
        onClick={handleClick}
      />
      */}

      <SidebarItem label="Sale Reports" icon={<Flag size={18} />} isOpen={isOpen} to="/admin/sale-reports" onClick={handleClick} />

      <SidebarItem
        label="Subscriptions & Payments"
        icon={<CreditCard size={18} />}
        isOpen={isOpen}
        to="/admin/payments"
        onClick={handleClick}
      />





      <SidebarItem
        label="Activity Logs"
        icon={<Activity size={18} />}
        isOpen={isOpen}
        to="/admin/activity"
        onClick={handleClick}
      />

      <SidebarItem
        label="App Content"
        icon={<FileText size={18} />}
        isOpen={isOpen}
        to="/admin/app-content"
        onClick={handleClick}
      />

      <SidebarItem
        label="Contact Messages"
        icon={<Mail size={18} />}
        isOpen={isOpen}
        to="/admin/contact-messages"
        onClick={handleClick}
      />

      <SidebarItem
        label="Settings"
        icon={<Settings size={18} />}
        isOpen={isOpen}
        to="/admin/settings"
        onClick={handleClick}
      />
    </div>
  );
};

export default AdminSidebarContent;
