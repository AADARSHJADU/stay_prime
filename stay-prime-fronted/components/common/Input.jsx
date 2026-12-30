import React from "react";

const Input = ({
  label,
  id,
  name,
  type = "text",
  value,
  onChange,
  onBlur,
  placeholder,
  error,
  touched,
  children,
  className = "",
}) => {
  return (
    <div className="space-y-1 w-full">
      {label && (
        <label htmlFor={id} className="text-xs font-semibold text-slate-600 uppercase tracking-wider ml-1">
          {label}
        </label>
      )}

      <div className="relative group w-full">
        <input
          id={id}
          name={name}
          type={type}
          className={`w-full ${children ? "pl-11 pr-12" : "px-4"} py-3.5 bg-slate-50 border ${
            error
              ? "border-red-400 focus:border-red-500 focus:ring-red-500/30"
              : "border-slate-200 focus:border-blue-500 focus:ring-blue-500/30"
          } rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 transition-all text-sm shadow-sm ${className}`}
          value={value}
          onChange={onChange}
          onBlur={onBlur}
          placeholder={placeholder}
        />

        {children}
      </div>

      {error && <div className="text-xs text-red-500 font-medium ml-1 mt-1">{error}</div>}
    </div>
  );
};

export default Input;