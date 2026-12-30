import React, { useState, useRef } from "react";
import { useNavigate } from "react-router-dom";
import {
  Plus,
  X,
  Eye,
  EyeOff,
  CheckCircle,
  UploadCloud,
  Loader2,
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import Select from "react-select";
import { useCreateUser, useSubscriptionPlans } from "../../hooks/queries/useUsers";

// Custom styles for react-select to match premium theme
const selectStyles = {
  control: (baseStyles, state) => ({
    ...baseStyles,
    borderColor: state.isFocused ? "#2563EB" : "#E2E8F0",
    boxShadow: state.isFocused ? "0 0 0 1px #2563EB" : "none",
    borderRadius: "0.375rem",
    paddingTop: "2px",
    paddingBottom: "2px",
    fontSize: "0.875rem",
    fontFamily: "Inter, sans-serif",
    color: "#0F172A",
    backgroundColor: "white",
    minHeight: "42px",
    "&:hover": {
      borderColor: state.isFocused ? "#2563EB" : "#CBD5E1"
    }
  }),
  option: (baseStyles, state) => ({
    ...baseStyles,
    backgroundColor: state.isSelected
      ? "#2563EB"
      : state.isFocused
      ? "#F1F5F9"
      : "white",
    color: state.isSelected ? "white" : "#0F172A",
    fontSize: "0.875rem",
    fontFamily: "Inter, sans-serif",
    cursor: "pointer",
    "&:active": {
      backgroundColor: state.isSelected ? "#2563EB" : "#E2E8F0"
    }
  }),
  singleValue: (baseStyles) => ({
    ...baseStyles,
    color: "#0F172A"
  }),
  placeholder: (baseStyles) => ({
    ...baseStyles,
    color: "#94A3B8"
  })
};

const roleOptions = [
  { value: "Tenant", label: "Tenant" },
  { value: "Landlord", label: "Landlord" }
];
const verificationOptions = [
  { value: "pending", label: "Pending" },
  { value: "approved", label: "Approved" },
  { value: "rejected", label: "Rejected" }
];

const countryOptions = [
  { value: "United States", label: "United States" },
  { value: "Canada", label: "Canada" },
  { value: "India", label: "India" },
  { value: "United Kingdom", label: "United Kingdom" }
];

const phoneCodeOptions = [
  { value: "+1", label: "🇺🇸 +1" },
  { value: "+91", label: "🇮🇳 +91" },
  { value: "+44", label: "🇬🇧 +44" }
];

const phoneCodeSelectStyles = {
  control: (baseStyles, state) => ({
    ...baseStyles,
    borderColor: state.isFocused ? "#2563EB" : "#E2E8F0",
    boxShadow: state.isFocused ? "0 0 0 1px #2563EB" : "none",
    borderRadius: "0.375rem",
    paddingTop: "2px",
    paddingBottom: "2px",
    fontSize: "0.875rem",
    fontFamily: "Inter, sans-serif",
    color: "#0F172A",
    backgroundColor: "#F8FAFC",
    minHeight: "42px",
    width: "110px",
    "&:hover": {
      borderColor: state.isFocused ? "#2563EB" : "#CBD5E1"
    }
  }),
  option: (baseStyles, state) => ({
    ...baseStyles,
    backgroundColor: state.isSelected
      ? "#2563EB"
      : state.isFocused
      ? "#F1F5F9"
      : "white",
    color: state.isSelected ? "white" : "#0F172A",
    fontSize: "0.875rem",
    fontFamily: "Inter, sans-serif",
    cursor: "pointer",
    "&:active": {
      backgroundColor: state.isSelected ? "#2563EB" : "#E2E8F0"
    }
  }),
  singleValue: (baseStyles) => ({
    ...baseStyles,
    color: "#0F172A",
    fontWeight: "600"
  }),
  placeholder: (baseStyles) => ({
    ...baseStyles,
    color: "#94A3B8"
  })
};

const AddUser = () => {
  const navigate = useNavigate();
  const createUserMutation = useCreateUser();
  const { data: plansResponse, isLoading: loadingPlans } = useSubscriptionPlans();

  const isSubmitting = createUserMutation.isPending || createUserMutation.isLoading;

  // State Hooks for password fields eye toggle
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [phoneCode, setPhoneCode] = useState("+1");

  const fileInputRef = useRef(null);
  const [previewUrl, setPreviewUrl] = useState(null);

  // Form State matching backend user.model.js
  const [formData, setFormData] = useState({
    name: "",
    email: "",
    mobile: "",
    password: "",
    confirmPassword: "",
    role: "Tenant",
    isActive: true,
    isVerified: "pending",
    subscription: "",
    profilePic: null,
    address: "",
    city: "",
    postcode: "",
    country: "United States"
  });

  const [errors, setErrors] = useState({});

  const plansList = plansResponse?.data?.items || plansResponse?.items || plansResponse?.data || [];
  
  // Filter plans based on selected role
  const filteredPlans = plansList.filter(plan => {
    if (!plan.userType) return true; 
    const planType = String(plan.userType).toLowerCase();
    const currentRole = formData.role.toLowerCase();
    return planType === currentRole || planType === 'both';
  });

  const dynamicSubscriptionOptions = [
    { value: "", label: "No Plan" },
    ...filteredPlans.map(plan => ({
      value: String(plan.id),
      label: `${plan.name}${plan.price ? ` ($${plan.price})` : ''}`
    }))
  ];

  // Handle inputs
  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: type === "checkbox" ? checked : value
    }));
    
    // Clear error for this field when user starts typing
    if (errors[name]) {
      setErrors((prev) => ({
        ...prev,
        [name]: ""
      }));
    }
  };

  const handleStatusChange = (isActive) => {
    setFormData((prev) => ({ ...prev, isActive }));
  };

  const handleFileChange = (e) => {
    const file = e.target.files[0];
    if (file) {
      if (file.size > 2 * 1024 * 1024) {
        toast.error("File size must be less than 2MB");
        return;
      }
      if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type)) {
        toast.error("Invalid file format. Only JPG, PNG and WEBP are allowed.");
        return;
      }
      setFormData(prev => ({ ...prev, profilePic: file }));
      setPreviewUrl(URL.createObjectURL(file));
      if (errors.profilePic) setErrors(prev => ({ ...prev, profilePic: "" }));
    }
  };

  const handleRemoveImage = (e) => {
    e.stopPropagation();
    setPreviewUrl(null);
    setFormData(prev => ({ ...prev, profilePic: null }));
    if (fileInputRef.current) {
      fileInputRef.current.value = "";
    }
  };

  // Submit and save to backend
  const handleSave = async (e) => {
    e.preventDefault();

    // Expert Validations
    const newErrors = {};

    if (!formData.name.trim() || formData.name.trim().length < 2) {
      newErrors.name = "Please enter a valid Full Name (min. 2 characters).";
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!formData.email.trim() || !emailRegex.test(formData.email.trim())) {
      newErrors.email = "Please enter a valid Email Address.";
    }

    if (!formData.mobile || !formData.mobile.trim()) {
      newErrors.mobile = "Mobile Number is required.";
    } else {
      const mobileRegex = /^\d{7,15}$/;
      if (!mobileRegex.test(formData.mobile.trim())) {
        newErrors.mobile = "Please enter a valid Mobile Number (7-15 digits only).";
      }
    }

    if (!formData.role) {
      newErrors.role = "Please select a User Role.";
    }

    if (!formData.password) {
      newErrors.password = "Password is required.";
    } else {
      const passwordRegex = /^(?=.*[a-zA-Z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&#]{8,}$/;
      if (!passwordRegex.test(formData.password)) {
        newErrors.password = "Must be at least 8 chars with letters, numbers, and symbols.";
      }
    }

    if (formData.password !== formData.confirmPassword) {
      newErrors.confirmPassword = "Passwords do not match.";
    }

    setErrors(newErrors);

    if (Object.keys(newErrors).length > 0) {
      toast.error("Please fix the errors in the form before submitting.");
      return;
    }

    try {
      const payload = new FormData();
      payload.append('name', formData.name.trim());
      payload.append('email', formData.email.trim());
      if (formData.mobile) payload.append('mobile', `${phoneCode}${formData.mobile.trim()}`);
      payload.append('password', formData.password);
      payload.append('role', formData.role.toUpperCase()); // Enum: TENANT, LANDLORD
      payload.append('isActive', formData.isActive);
      payload.append('isVerified', formData.isVerified);
      payload.append('address', formData.address.trim());
      payload.append('city', formData.city.trim());
      payload.append('postcode', formData.postcode.trim());
      payload.append('country', formData.country);
      if (formData.subscription) payload.append('subscriptionPlanId', formData.subscription);
      if (formData.profilePic) payload.append('profile_pic', formData.profilePic);

      await createUserMutation.mutateAsync(payload);

      toast.success(`User ${formData.name} created successfully!`);

      // Redirect to main User Management
      setTimeout(() => {
        navigate("/admin/users");
      }, 1000);

    } catch (err) {
      let errorMsg = "Failed to create user";
      if (typeof err === 'string') {
        errorMsg = err;
      } else if (err?.response?.data) {
        const data = err.response.data;
        // Check if there are specific nested validation errors from Sequelize or express-validator
        if (data.errors && Array.isArray(data.errors)) {
          // Direct errors array at the root of data
          errorMsg = data.errors.map(e => e.message || e.msg).join(" | ");
        } else if (data.error?.errors && Array.isArray(data.error.errors)) {
          // Errors array nested inside data.error
          errorMsg = data.error.errors.map(e => e.message || e.msg).join(" | ");
        } else if (data.message && data.message !== "Validation error") {
          errorMsg = data.message;
        } else if (data.error && typeof data.error === 'string') {
          errorMsg = data.error;
        } else if (data.message === "Validation error") {
          errorMsg = "A validation error occurred. Please check your inputs.";
        }
      } else if (err.message) {
        errorMsg = err.message;
      }
      toast.error(errorMsg);
    }
  };

  return (
    <div className=" -m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
      <Toaster position="top-right" />

      {/* HEADER SECTION */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <div>
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Add User</h1>
          <div className="flex items-center gap-2 mt-1 text-sm text-[#64748B]">
            <span className="hover:text-[#2563EB] cursor-pointer" onClick={() => navigate("/admin/dashboard")}>Dashboard</span>
            <span>&gt;</span>
            <span className="hover:text-[#2563EB] cursor-pointer" onClick={() => navigate("/admin/users")}>User Management</span>
            <span>&gt;</span>
            <span className="text-[#0F172A] font-medium">Add User</span>
          </div>
        </div>
      </div>

      {/* MAIN ADD USER LAYOUT CARD */}
      <div className="bg-white rounded-2xl border border-[#E2E8F0] shadow-[0_4px_24px_rgba(0,0,0,0.02)] p-6 relative overflow-hidden flex flex-col flex-1">
        
        {/* Card Header */}
        <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-5 mb-6">
          <div>
            <h2 className="text-xl font-bold text-[#0F172A]">Create New User</h2>
            <p className="text-sm text-[#64748B] mt-1">Configure user details, role and access permissions.</p>
          </div>
          <button
            onClick={() => navigate("/admin/users")}
            className="p-1.5 text-slate-400 hover:text-slate-600 rounded-lg hover:bg-slate-50 transition-colors cursor-pointer"
            title="Cancel and Go Back"
          >
            <X size={20} />
          </button>
        </div>

        {/* Form Body Split Layout */}
        <form onSubmit={handleSave} className="grid grid-cols-1 lg:grid-cols-3 gap-6 flex-1 items-start">
          
          {/* LEFT 2 COLUMNS: PERSONAL & SECURITY INFORMATION */}
          <div className="lg:col-span-2 space-y-6">
            
            {/* PERSONAL INFORMATION CARD */}
            <div className="border border-[#F1F5F9] rounded-xl p-5 space-y-5 bg-[#FAFBFD]/30">
              <h3 className="text-sm font-bold text-[#0F172A] tracking-wide uppercase border-l-3 border-[#2563EB] pl-2.5">
                Personal Information
              </h3>
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                {/* Full Name */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Full Name <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="text"
                    name="name"
                    value={formData.name}
                    onChange={handleChange}
                    placeholder="Enter full name"
                    className={`w-full px-3.5 py-2.5 bg-white border ${errors.name ? 'border-red-500 focus:ring-red-500' : 'border-[#E2E8F0] focus:ring-[#2563EB]'} rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-transparent focus:ring-1 outline-hidden transition-all shadow-xs`}
                  
                  />
                  {errors.name && <span className="text-red-500 text-[11px] font-medium">{errors.name}</span>}
                </div>

                {/* Email Address */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Email Address <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    placeholder="Enter email address"
                    className={`w-full px-3.5 py-2.5 bg-white border ${errors.email ? 'border-red-500 focus:ring-red-500' : 'border-[#E2E8F0] focus:ring-[#2563EB]'} rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-transparent focus:ring-1 outline-hidden transition-all shadow-xs`}
                   
                  />
                  {errors.email && <span className="text-red-500 text-[11px] font-medium">{errors.email}</span>}
                </div>

                {/* Phone Number */}
                <div className="flex flex-col gap-1.5 md:col-span-2 lg:col-span-1">
                  <label className="text-xs font-bold text-[#475569]">
                    Mobile Number <span className="text-red-500">*</span>
                  </label>
                  <div className="flex items-center gap-2">
                    {/* Country Code Select Dropdown */}
                    <Select
                      options={phoneCodeOptions}
                      value={phoneCodeOptions.find(opt => opt.value === phoneCode)}
                      onChange={(selected) => setPhoneCode(selected ? selected.value : "+1")}
                      styles={phoneCodeSelectStyles}
                      isSearchable={false}
                      className="shrink-0"
                    />
                    <input
                      type="tel"
                      name="mobile"
                      value={formData.mobile}
                      onChange={handleChange}
                      placeholder="Enter mobile number"
                      className={`w-full px-3.5 py-2.5 bg-white border ${errors.mobile ? 'border-red-500 focus:ring-red-500' : 'border-[#E2E8F0] focus:ring-[#2563EB]'} rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-transparent focus:ring-1 outline-hidden transition-all shadow-xs`}
                    />
                  </div>
                  {errors.mobile && <span className="text-red-500 text-[11px] font-medium">{errors.mobile}</span>}
                </div>
              </div>
            </div>

            {/* SECURITY INFORMATION CARD */}
            <div className="border border-[#F1F5F9] rounded-xl p-5 space-y-5 bg-[#FAFBFD]/30">
              <h3 className="text-sm font-bold text-[#0F172A] tracking-wide uppercase border-l-3 border-[#2563EB] pl-2.5">
                Security
              </h3>
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                {/* Set Password */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Set Password <span className="text-red-500">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <input
                      type={showPassword ? "text" : "password"}
                      name="password"
                      value={formData.password}
                      onChange={handleChange}
                      placeholder="Enter password"
                      className={`w-full pl-3.5 pr-10 py-2.5 bg-white border ${errors.password ? 'border-red-500 focus:ring-red-500' : 'border-[#E2E8F0] focus:ring-[#2563EB]'} rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-transparent focus:ring-1 outline-hidden transition-all shadow-xs`}
                     
                    />
                    <button
                      type="button"
                      onClick={() => setShowPassword(!showPassword)}
                      className="absolute right-3.5 text-slate-400 hover:text-slate-600 transition-colors"
                    >
                      {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                    </button>
                  </div>
                  {errors.password && <span className="text-red-500 text-[11px] font-medium">{errors.password}</span>}
                </div>

                {/* Confirm Password */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Confirm Password <span className="text-red-500">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <input
                      type={showConfirmPassword ? "text" : "password"}
                      name="confirmPassword"
                      value={formData.confirmPassword}
                      onChange={handleChange}
                      placeholder="Confirm password"
                      className={`w-full pl-3.5 pr-10 py-2.5 bg-white border ${errors.confirmPassword ? 'border-red-500 focus:ring-red-500' : 'border-[#E2E8F0] focus:ring-[#2563EB]'} rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-transparent focus:ring-1 outline-hidden transition-all shadow-xs`}
                    />
                    <button
                      type="button"
                      onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                      className="absolute right-3.5 text-slate-400 hover:text-slate-600 transition-colors"
                    >
                      {showConfirmPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                    </button>
                  </div>
                  {errors.confirmPassword && <span className="text-red-500 text-[11px] font-medium">{errors.confirmPassword}</span>}
                </div>
              </div>

              {/* Password Hint */}
              <div className="flex items-start gap-2 text-[11px] text-[#059669] font-medium mt-3 bg-[#ECFDF5] border border-[#A7F3D0] rounded-lg p-2.5">
                <CheckCircle size={14} className="shrink-0 mt-0.5" />
                <span>Password must be at least 8 characters with a mix of letters, numbers & symbols.</span>
              </div>
            </div>

            {/* PROFILE PICTURE CARD */}
            <div className="border border-[#F1F5F9] rounded-xl p-5 space-y-4 bg-[#FAFBFD]/30 flex flex-col items-center">
              <h3 className="w-full text-xs font-bold text-[#0F172A] tracking-wide uppercase border-l-3 border-[#2563EB] pl-2.5 self-start">
                Profile Picture
              </h3>
              
              {/* Hidden File Input */}
              <input
                type="file"
                ref={fileInputRef}
                onChange={handleFileChange}
                accept="image/jpeg, image/png, image/webp"
                className="hidden"
              />
              
              {/* Dashed Dropzone */}
              <div 
                onClick={() => fileInputRef.current.click()}
                className="w-full border-2 border-dashed border-[#CBD5E1] rounded-md py-8 px-4 flex flex-col items-center justify-center gap-3 bg-white hover:border-[#2563EB] transition-colors cursor-pointer select-none"
              >
                {previewUrl ? (
                  <div className="flex flex-col items-center gap-3">
                    <img src={previewUrl} alt="Preview" className="w-16 h-16 rounded-full object-cover border-2 border-[#2563EB] shadow-sm" />
                    <div className="flex gap-4 items-center mt-1">
                      <span className="text-xs font-semibold text-[#2563EB] hover:underline">Change Image</span>
                      <span 
                        onClick={handleRemoveImage}
                        className="text-xs font-semibold text-red-500 hover:underline z-10"
                      >
                        Remove Image
                      </span>
                    </div>
                  </div>
                ) : (
                  <>
                    <div className="w-12 h-12 rounded-full bg-[#EFF6FF] flex items-center justify-center text-[#2563EB]">
                      <UploadCloud size={24} />
                    </div>
                    <div className="text-center">
                      <p className="text-sm font-bold text-slate-700">Upload Profile Picture</p>
                      <p className="text-[11px] text-slate-400 font-semibold mt-1">JPG, PNG or WEBP. Max size 2MB.</p>
                    </div>
                    <button
                      type="button"
                      className="px-4 py-2 bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold rounded-md transition-colors cursor-pointer pointer-events-none"
                    >
                      Choose File
                    </button>
                  </>
                )}
              </div>
            </div>
          </div>

          {/* RIGHT 1 COLUMN: ACCOUNT & ADDITIONAL INFORMATION */}
          <div className="space-y-6">
            
            {/* ACCOUNT STATUS & VERIFICATION */}
            <div className="border border-[#F1F5F9] rounded-xl p-5 space-y-5 bg-[#FAFBFD]/30">
              <h3 className="text-xs font-bold text-[#0F172A] tracking-wide uppercase border-l-3 border-[#2563EB] pl-2.5">
                Account Details
              </h3>
              
              <div className="space-y-4">
                {/* Role */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    User Role <span className="text-red-500">*</span>
                  </label>
                  <Select
                    options={roleOptions}
                    value={roleOptions.find(opt => opt.value === formData.role) || null}
                    onChange={(selected) => {
                      setFormData(prev => ({ 
                        ...prev, 
                        role: selected ? selected.value : "Tenant",
                        subscription: "" // reset plan on role change
                      }));
                      if (errors.role) {
                        setErrors(prev => ({ ...prev, role: "" }));
                      }
                    }}
                    styles={selectStyles}
                    className="w-full"
                    isSearchable={false}
                  />
                  {errors.role && <span className="text-red-500 text-[11px] font-medium">{errors.role}</span>}
                </div>

                {/* Subscription Plan */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Subscription Plan</label>
                  <Select
                    options={dynamicSubscriptionOptions}
                    value={dynamicSubscriptionOptions.find(opt => opt.value === formData.subscription) || null}
                    onChange={(selected) => setFormData(prev => ({ ...prev, subscription: selected ? selected.value : "" }))}
                    styles={selectStyles}
                    className="w-full"
                    isSearchable={true}
                    isLoading={loadingPlans}
                    placeholder={loadingPlans ? "Loading plans..." : dynamicSubscriptionOptions.length === 0 ? "No plans found" : "Select plan"}
                  />
                </div>

                {/* Verification Status */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Verification Status</label>
                  <Select
                    options={verificationOptions}
                    value={verificationOptions.find(opt => opt.value === formData.isVerified) || null}
                    onChange={(selected) => setFormData(prev => ({ ...prev, isVerified: selected ? selected.value : "pending" }))}
                    styles={selectStyles}
                    className="w-full"
                    isSearchable={false}
                  />
                </div>

                {/* Account Status Toggle */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Account Status</label>
                  <div className="flex items-center gap-5 py-2">
                    <label className="flex items-center gap-2 text-sm text-[#334155] cursor-pointer font-medium select-none">
                      <input
                        type="radio"
                        name="isActive"
                        checked={formData.isActive === true}
                        onChange={() => handleStatusChange(true)}
                        className="w-4.5 h-4.5 text-[#2563EB] border-[#CBD5E1] focus:ring-[#2563EB]"
                      />
                      <span>Active</span>
                    </label>
                    <label className="flex items-center gap-2 text-sm text-[#334155] cursor-pointer font-medium select-none">
                      <input
                        type="radio"
                        name="isActive"
                        checked={formData.isActive === false}
                        onChange={() => handleStatusChange(false)}
                        className="w-4.5 h-4.5 text-[#2563EB] border-[#CBD5E1] focus:ring-[#2563EB]"
                      />
                      <span>Inactive</span>
                    </label>
                  </div>
                </div>
              </div>
            </div>

            {/* ADDITIONAL INFORMATION */}
            <div className="border border-[#F1F5F9] rounded-xl p-5 space-y-4 bg-[#FAFBFD]/30">
              <h3 className="text-xs font-bold text-[#0F172A] tracking-wide uppercase border-l-3 border-[#2563EB] pl-2.5">
                Address (Optional)
              </h3>
              
              <div className="space-y-4">
                {/* Address */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Address</label>
                  <input
                    type="text"
                    name="address"
                    value={formData.address}
                    onChange={handleChange}
                    placeholder="Enter full address"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs"
                  />
                </div>

                <div className="grid grid-cols-2 gap-4">
                  {/* City */}
                  <div className="flex flex-col gap-1.5">
                    <label className="text-xs font-bold text-[#475569]">City</label>
                    <input
                      type="text"
                      name="city"
                      value={formData.city}
                      onChange={handleChange}
                      placeholder="Enter city"
                      className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs"
                    />
                  </div>
                  {/* Zip Code */}
                  <div className="flex flex-col gap-1.5">
                    <label className="text-xs font-bold text-[#475569]">Postcode</label>
                    <input
                      type="text"
                      name="postcode"
                      value={formData.postcode}
                      onChange={handleChange}
                      placeholder="Enter postcode"
                      className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-md text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs"
                    />
                  </div>
                </div>

                {/* Country */}
                <div className="flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Country</label>
                  <Select
                    options={countryOptions}
                    value={countryOptions.find(opt => opt.value === formData.country) || null}
                    onChange={(selected) => setFormData(prev => ({ ...prev, country: selected ? selected.value : "" }))}
                    styles={selectStyles}
                    className="w-full"
                    isSearchable={true}
                  />
                </div>
              </div>
            </div>
          </div>

          {/* FOOTER ACTIONS ROW */}
          <div className="lg:col-span-3 flex items-center justify-end gap-3 border-t border-[#F1F5F9] pt-5 mt-6">
            <button
              type="button"
              disabled={isSubmitting}
              onClick={() => navigate("/admin/users")}
              className={`px-5 py-2.5 bg-white border border-[#E2E8F0] text-[#334155] rounded-md text-sm font-semibold transition-all duration-200 shadow-xs select-none ${
                isSubmitting ? "opacity-50 cursor-not-allowed" : "hover:bg-[#F8FAFC] cursor-pointer"
              }`}
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={isSubmitting}
              className={`flex items-center gap-2 px-5 py-2.5 bg-[#2563EB] text-white rounded-md text-sm font-semibold transition-all duration-200 shadow-sm select-none ${
                isSubmitting ? 'opacity-70 cursor-not-allowed' : 'hover:bg-[#1D4ED8] hover:shadow-blue-100 cursor-pointer'
              }`}
            >
              {isSubmitting ? <Loader2 size={16} className="animate-spin" /> : <Plus size={16} />}
              <span>{isSubmitting ? "Creating User..." : "Create User"}</span>
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default AddUser;
