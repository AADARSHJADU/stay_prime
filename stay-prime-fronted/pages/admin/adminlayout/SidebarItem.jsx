import React from "react";
import { NavLink } from "react-router-dom";
import { ChevronRight } from "lucide-react";

const SidebarItem = ({ label, icon, isOpen, to, badge, hasChevron, onClick }) => {
  return (
    <NavLink
      to={to}
      onClick={onClick}
      className={({ isActive }) => `
        flex items-center gap-3 px-4 py-3 mx-3 my-1 rounded-xl cursor-pointer transition-all duration-200 group select-none
        ${isActive 
          ? "bg-[#2563EB] text-white shadow-lg shadow-blue-500/10" 
          : "text-slate-300 hover:text-white hover:bg-slate-800/40"
        }
        ${!isOpen ? "justify-center mx-2 px-0" : ""}
      `}
    >
      <div className="shrink-0 transition-colors">
        {icon}
      </div>
      
      {isOpen && (
        <>
          <span className="text-[13px] font-medium leading-5 flex-1 whitespace-nowrap">{label}</span>
          {badge && (
            <span className="bg-[#EF4444] text-white text-[10px] font-extrabold px-2 py-0.5 rounded-md min-w-[20px] text-center">
              {badge}
            </span>
          )}
          {hasChevron && !badge && (
            <ChevronRight 
              size={13} 
              className="text-slate-300 group-hover:text-slate-100 transition-colors ml-auto shrink-0" 
            />
          )}
        </>
      )}
    </NavLink>
  );
};

export default SidebarItem;
