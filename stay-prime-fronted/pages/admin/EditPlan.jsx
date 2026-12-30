import React, { useState, useEffect } from "react";
import { useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, Loader2, Trash2 } from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import Select from "react-select";
import { 
    useGetAdminSubscriptionPlans, 
    useUpdateAdminSubscriptionPlan
} from "../../hooks/queries/useAdminSubscriptions";

// Custom styles for react-select to match premium theme
const selectStyles = {
    control: (baseStyles, state) => ({
        ...baseStyles,
        borderColor: state.isFocused ? "#2563EB" : "#E2E8F0",
        boxShadow: state.isFocused ? "0 0 0 1px #2563EB" : "none",
        borderRadius: "0.5rem",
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

const userTypeOptions = [
    { value: "tenant", label: "Tenant Only" },
    { value: "landlord", label: "Landlord Only" }
];

const EditPlan = () => {
    const navigate = useNavigate();
    const { id } = useParams();

    const { data: response, isLoading: isLoadingPlans } = useGetAdminSubscriptionPlans({});
    const updatePlanMutation = useUpdateAdminSubscriptionPlan();

    // Form States
    const [name, setName] = useState("");
    const [description, setDescription] = useState("");
    const [price, setPrice] = useState("0.00");
    const [durationDays, setDurationDays] = useState("30");
    const [userType, setUserType] = useState(userTypeOptions[0]);
    const [isActive, setIsActive] = useState(true);

    useEffect(() => {
        const items = response?.items || response?.rows || (Array.isArray(response) ? response : []);
        if (items && items.length > 0) {
            const plan = items.find(p => p.id.toString() === id);
            if (plan) {
                setName(plan.name || "");
                setDescription(plan.description || "");
                setPrice(plan.price ? plan.price.toString() : "0.00");
                setDurationDays(plan.durationDays ? plan.durationDays.toString() : "30");
                setIsActive(plan.isActive !== false);
                
                const typeOption = userTypeOptions.find(opt => opt.value === plan.userType);
                if (typeOption) setUserType(typeOption);
            } else {
                toast.error("Plan not found!");
                navigate("/admin/payments");
            }
        }
    }, [response, id, navigate]);

    const handleSavePlan = (e) => {
        e.preventDefault();

        if (!name.trim()) {
            toast.error("Plan Name is required!");
            return;
        }

        const numericPrice = parseFloat(price);
        if (isNaN(numericPrice) || numericPrice < 0) {
            toast.error("Valid price is required!");
            return;
        }

        const numericDuration = parseInt(durationDays, 10);
        if (isNaN(numericDuration) || numericDuration <= 0) {
            toast.error("Valid duration in days is required!");
            return;
        }

        const data = {
            name: name.trim(),
            description: description.trim(),
            price: numericPrice,
            durationDays: numericDuration,
            userType: userType.value,
            isActive
        };

        updatePlanMutation.mutate({ id, data }, {
            onSuccess: () => {
                toast.success(`Plan updated successfully!`, {
                    icon: "✅",
                    style: {
                        borderRadius: "10px",
                        background: "#1E293B",
                        color: "#fff"
                    }
                });
                setTimeout(() => {
                    navigate("/admin/payments");
                }, 1000);
            },
            onError: (error) => {
                toast.error(error.response?.data?.message || "Failed to update plan");
            }
        });
    };

    if (isLoadingPlans) {
        return (
            <div className="flex items-center justify-center min-h-[calc(100vh-4rem)]">
                <Loader2 size={32} className="animate-spin text-[#2563EB]" />
            </div>
        );
    }

    return (
        <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
            <Toaster position="top-right" />

            {/* HEADER ACTIONS ROW */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
                <div className="flex items-center gap-3">
                    <button
                        onClick={() => navigate("/admin/payments")}
                        className="p-2 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-slate-700 hover:text-slate-900 rounded-xl transition-all shadow-xs cursor-pointer"
                        title="Go Back"
                    >
                        <ArrowLeft size={18} />
                    </button>
                    <div>
                        <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight">
                            Edit Subscription Plan
                        </h1>
                        <p className="text-sm text-[#64748B] mt-0.5">
                            Update the plan details and pricing.
                        </p>
                    </div>
                </div>

                <div className="flex items-center gap-3 shrink-0 self-end sm:self-auto">
                    <button
                        type="button"
                        onClick={() => navigate("/admin/payments")}
                        className="px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] rounded-xl text-sm font-semibold transition-all duration-200 shadow-xs cursor-pointer"
                        disabled={updatePlanMutation.isPending}
                    >
                        Cancel
                    </button>
                    <button
                        onClick={handleSavePlan}
                        disabled={updatePlanMutation.isPending}
                        className="flex items-center gap-2 px-5 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-xl text-sm font-semibold transition-all duration-200 shadow-sm cursor-pointer disabled:opacity-70"
                    >
                        {updatePlanMutation.isPending ? <Loader2 size={16} className="animate-spin" /> : null}
                        Save Changes
                    </button>
                </div>
            </div>

            {/* FORM CONTAINER */}
            <div className=" mx-auto w-full">
                <div className="bg-white rounded-2xl border border-[#E2E8F0] p-8 shadow-[0_4px_24px_rgba(0,0,0,0.02)]">
                    <h2 className="text-base font-bold text-[#0F172A] tracking-wide uppercase border-l-4 border-[#2563EB] pl-3 mb-6">
                        Plan Details & Configuration
                    </h2>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-x-8 gap-y-6">
                        {/* Plan Name */}
                        <div className="flex flex-col gap-1.5">
                            <label className="text-xs font-bold text-[#475569]">
                                Plan Name <span className="text-red-500">*</span>
                            </label>
                            <input
                                type="text"
                                value={name}
                                onChange={(e) => setName(e.target.value)}
                                placeholder="e.g. Premium Plan"
                                className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm"
                                required
                            />
                        </div>

                        {/* Target User */}
                        <div className="flex flex-col gap-1.5">
                            <label className="text-xs font-bold text-[#475569]">
                                Target User Type <span className="text-red-500">*</span>
                            </label>
                            <Select
                                options={userTypeOptions}
                                value={userType}
                                onChange={setUserType}
                                styles={selectStyles}
                                className="w-full shadow-sm"
                                isSearchable={false}
                            />
                        </div>

                        {/* Price */}
                        <div className="flex flex-col gap-1.5">
                            <label className="text-xs font-bold text-[#475569]">
                                Price (XAF) <span className="text-red-500">*</span>
                            </label>
                            <input
                                type="number"
                                step="0.01"
                                min="0"
                                value={price}
                                onChange={(e) => setPrice(e.target.value)}
                                placeholder="0.00"
                                className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm"
                                required
                            />
                        </div>

                        {/* Duration (Days) */}
                        <div className="flex flex-col gap-1.5">
                            <label className="text-xs font-bold text-[#475569]">
                                Duration (Days) <span className="text-red-500">*</span>
                            </label>
                            <input
                                type="number"
                                min="1"
                                value={durationDays}
                                onChange={(e) => setDurationDays(e.target.value)}
                                placeholder="30"
                                className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm"
                                required
                            />
                        </div>

                        {/* Plan Status */}
                        <div className="flex flex-col gap-1.5 md:col-span-2">
                            <label className="text-xs font-bold text-[#475569]">Plan Status</label>
                            <div className="flex items-center gap-3 py-1">
                                <label className="relative inline-flex items-center cursor-pointer">
                                    <input
                                        type="checkbox"
                                        checked={isActive}
                                        onChange={() => setIsActive(!isActive)}
                                        className="sr-only peer"
                                    />
                                    <div className="w-11 h-6 bg-slate-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-slate-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-[#2563EB]"></div>
                                </label>
                                <span className="text-xs font-bold text-slate-700">{isActive ? "Active (Visible to users)" : "Inactive (Hidden)"}</span>
                            </div>
                        </div>

                        {/* Plan Description */}
                        <div className="flex flex-col gap-1.5 md:col-span-2">
                            <label className="text-xs font-bold text-[#475569]">Plan Description</label>
                            <textarea
                                value={description}
                                onChange={(e) => setDescription(e.target.value)}
                                placeholder="Describe this plan and its benefits..."
                                rows={3}
                                className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm resize-none"
                            />
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default EditPlan;
