import React from "react";

const Badge = ({
  type = "status", // "status", "severity"
  value = "",
  className = ""
}) => {
  const normValue = value.toLowerCase().trim();

  if (type === "severity") {
    let classes = "bg-slate-100 text-slate-700";
    if (normValue === "high") {
      classes = "bg-[#FEE2E2] text-[#DC2626]";
    } else if (normValue === "medium") {
      classes = "bg-[#FEF3C7] text-[#D97706]";
    } else if (normValue === "low") {
      classes = "bg-[#EFF6FF] text-[#2563EB]";
    }

    return (
      <span className={`px-2.5 py-1 rounded-md text-xs font-bold uppercase tracking-wider inline-block text-center ${classes} ${className}`}>
        {value}
      </span>
    );
  }

  // Otherwise, render status badge
  let classes = "bg-slate-100 text-slate-700";
  let dotColor = "bg-slate-500";

  if (normValue === "open") {
    classes = "bg-[#FEF3C7] text-[#D97706]";
    dotColor = "bg-[#D97706]";
  } else if (normValue === "under review" || normValue === "under_review") {
    classes = "bg-[#F3E8FF] text-[#7C3AED]";
    dotColor = "bg-[#7C3AED]";
  } else if (normValue === "resolved") {
    classes = "bg-[#DCFCE7] text-[#16A34A]";
    dotColor = "bg-[#16A34A]";
  } else if (normValue === "rejected" || normValue === "dismissed") {
    classes = "bg-slate-100 text-slate-600";
    dotColor = "bg-slate-500";
  }

  return (
    <span className={`px-2.5 py-1.5 rounded-md text-[11px] font-bold inline-flex items-center gap-1.5 ${classes} ${className}`}>
      <span className={`w-1.5 h-1.5 rounded-full ${dotColor}`} />
      <span className="capitalize">{value}</span>
    </span>
  );
};

export default Badge;
