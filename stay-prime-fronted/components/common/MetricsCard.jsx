import React from "react";

const MetricsCard = ({
  icon: Icon,
  title,
  value,
  trendText,
  trendType = "neutral", // "up", "down", "neutral"
  colorTheme = "slate", // "red", "orange", "purple", "green", "slate"
  className = ""
}) => {
  const themeClasses = {
    red: {
      iconBg: "bg-[#FEE2E2] text-[#DC2626]",
      borderHover: "hover:border-[#FCA5A5]/40",
      trendColor: "text-[#DC2626]"
    },
    orange: {
      iconBg: "bg-[#FEF3C7] text-[#D97706]",
      borderHover: "hover:border-[#FCD34D]/40",
      trendColor: "text-[#D97706]"
    },
    purple: {
      iconBg: "bg-[#F3E8FF] text-[#7C3AED]",
      borderHover: "hover:border-[#C084FC]/40",
      trendColor: "text-[#7C3AED]"
    },
    green: {
      iconBg: "bg-[#DCFCE7] text-[#16A34A]",
      borderHover: "hover:border-[#86EFAC]/40",
      trendColor: "text-[#16A34A]"
    },
    slate: {
      iconBg: "bg-slate-100 text-slate-600",
      borderHover: "hover:border-slate-300",
      trendColor: "text-slate-500"
    }
  };

  const theme = themeClasses[colorTheme] || themeClasses.slate;

  return (
    <div className={`bg-white rounded-md border border-[#E2E8F0] p-5 shadow-xs transition-all duration-200 hover:shadow-sm ${theme.borderHover} ${className}`}>
      <div className="flex items-center gap-4">
        {Icon && (
          <div className={`p-3.5 rounded-full shrink-0 ${theme.iconBg}`}>
            <Icon size={22} className="stroke-[2.25]" />
          </div>
        )}
        <div className="flex-1 min-w-0">
          <p className="text-xs font-bold text-[#64748B] uppercase tracking-wider truncate">
            {title}
          </p>
          <h3 className="text-2xl font-extrabold text-[#0F172A] mt-1 tracking-tight">
            {value}
          </h3>
          {trendText && (
            <p className={`text-[11px] font-bold mt-1.5 flex items-center gap-1 ${theme.trendColor}`}>
              <span>{trendText}</span>
            </p>
          )}
        </div>
      </div>
    </div>
  );
};

export default MetricsCard;
