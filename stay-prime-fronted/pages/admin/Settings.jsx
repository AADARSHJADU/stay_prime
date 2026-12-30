import React, { useState, useEffect } from "react";
import { User, Mail, Lock, Phone, Save, CreditCard, ShieldCheck, Settings as SettingsIcon, Globe, Share2 } from "lucide-react";
import toast from "react-hot-toast";
import api from "../../api/services/api";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { useDispatch } from "react-redux";
import { loadUser } from "../../store/auth/authThunk";
import { useGetSocialLinks, useUpdateSocialLinks } from "../../hooks/useSocialLinks";

const InputField = ({ label, value, onChange, placeholder, type = "text", icon: Icon, disabled = false }) => (
  <div className="flex flex-col">
    <label className="text-sm font-medium text-slate-800 block mb-2">{label}</label>
    <div className="relative">
      {Icon && (
        <div className="absolute left-3 top-2.5 text-slate-400">
          <Icon size={16} />
        </div>
      )}
      <input
        type={type}
        value={value || ""}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        disabled={disabled}
        className={`w-full bg-white border border-[#E2E8F0] hover:border-slate-350 rounded-md py-2 pr-3.5 ${
          Icon ? "pl-10" : "px-3.5"
        } text-sm font-normal text-slate-700 shadow-xs focus:outline-none focus:ring-1 focus:ring-blue-500 focus:border-blue-500 h-10 transition-all disabled:opacity-60 disabled:cursor-not-allowed disabled:bg-slate-50`}
      />
    </div>
  </div>
);

const Settings = () => {
  const [activeTab, setActiveTab] = useState("profile");
  
  const [profile, setProfile] = useState({
    name: "",
    email: "",
    mobile: "",
    password: ""
  });

  const [paymentConfig, setPaymentConfig] = useState({
    stripePublicKey: "",
    stripeSecretKey: "",
    stripeWebhookSecret: "",
    campayAppUsername: "",
    campayAppPassword: "",
    campayEnvironment: "demo"
  });

  const [verifying, setVerifying] = useState(null);
  const [isStripeLocked, setIsStripeLocked] = useState(false);
  const [isCampayLocked, setIsCampayLocked] = useState(false);

  const [socialLinks, setSocialLinks] = useState({
    facebookUrl: "",
    instagramUrl: "",
    twitterUrl: "",
    linkedinUrl: "",
  });

  const queryClient = useQueryClient();
  const dispatch = useDispatch();

  // Queries
  const { data: profileData, isLoading: isProfileLoading } = useQuery({
    queryKey: ['adminProfile'],
    queryFn: async () => {
      const res = await api.get('/admin/profile/me');
      return res.data || {};
    }
  });

  const { data: configData, isLoading: isConfigLoading } = useQuery({
    queryKey: ['adminPaymentConfig'],
    queryFn: async () => {
      const res = await api.get('/admin/payment-config');
      return res.data || {};
    }
  });

  const { data: socialData, isLoading: isSocialLoading } = useGetSocialLinks();

  const isLoading = isProfileLoading || isConfigLoading || isSocialLoading;

  // Populate States when Data is Loaded
  useEffect(() => {
    if (profileData) {
      setProfile({
        name: profileData.name || "",
        email: profileData.email || "",
        mobile: profileData.mobile || "",
        password: ""
      });
    }
  }, [profileData]);

  useEffect(() => {
    if (configData) {
      setPaymentConfig({
        stripePublicKey: configData.stripePublicKey || "",
        stripeSecretKey: configData.stripeSecretKey || "",
        stripeWebhookSecret: configData.stripeWebhookSecret || "",
        campayAppUsername: configData.campayAppUsername || "",
        campayAppPassword: configData.campayAppPassword || "",
        campayEnvironment: configData.campayEnvironment || "demo"
      });
      if (configData.stripeSecretKey) setIsStripeLocked(true);
      if (configData.campayAppUsername) setIsCampayLocked(true);
    }
  }, [configData]);

  useEffect(() => {
    if (socialData) {
      setSocialLinks({
        facebookUrl: socialData.facebookUrl || "",
        instagramUrl: socialData.instagramUrl || "",
        twitterUrl: socialData.twitterUrl || "",
        linkedinUrl: socialData.linkedinUrl || "",
      });
    }
  }, [socialData]);

  // Mutations
  const profileMutation = useMutation({
    mutationFn: async (payload) => {
      return await api.put('/admin/profile/me', payload);
    },
    onSuccess: (res) => {
      if (res.success) {
        toast.success("Profile updated successfully!");
        setProfile(prev => ({ ...prev, password: "" }));
        queryClient.invalidateQueries({ queryKey: ['adminProfile'] });
        dispatch(loadUser());
      }
    },
    onError: (error) => {
      toast.error(error.response?.data?.message || "Failed to update profile");
    }
  });

  const paymentConfigMutation = useMutation({
    mutationFn: async (payload) => {
      return await api.put('/admin/payment-config', payload);
    },
    onSuccess: (res) => {
      if (res.success) {
        toast.success("Payment configuration saved successfully!");
        queryClient.invalidateQueries({ queryKey: ['adminPaymentConfig'] });
      }
    },
    onError: (error) => {
      toast.error(error.response?.data?.message || "Failed to save configuration");
    }
  });

  const socialLinksMutation = useUpdateSocialLinks();

  const saving = profileMutation.isPending || paymentConfigMutation.isPending || socialLinksMutation.isPending;

  const handleProfileSave = async () => {
    if (!profile.name.trim()) return toast.error("Full Name is required.");
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!profile.email.trim() || !emailRegex.test(profile.email)) return toast.error("Please enter a valid email.");
    if (!profile.mobile.trim() || profile.mobile.trim().length < 10) return toast.error("Please enter a valid mobile.");
    if (profile.password && profile.password.length < 6) return toast.error("Password must be at least 6 characters.");

    const payload = {
      name: profile.name.trim(),
      email: profile.email.trim(),
      mobile: profile.mobile.trim(),
    };
    if (profile.password) payload.password = profile.password;

    profileMutation.mutate(payload);
  };

  const handlePaymentConfigSave = async () => {
    paymentConfigMutation.mutate(paymentConfig);
  };

  const handleSocialLinksSave = async () => {
    socialLinksMutation.mutate(socialLinks);
  };

  const handleVerifyStripe = async () => {
    setVerifying("stripe");
    try {
      const res = await api.post('/admin/payment-config/verify/stripe', { 
        stripeSecretKey: paymentConfig.stripeSecretKey,
        stripePublicKey: paymentConfig.stripePublicKey
      });
      if (res.success) {
        toast.success("Stripe connection verified!");
        setIsStripeLocked(true);
        queryClient.invalidateQueries({ queryKey: ['adminPaymentConfig'] });
      }
    } catch (error) {
      toast.error(error.response?.data?.message || "Stripe verification failed");
    } finally {
      setVerifying(null);
    }
  };

  const handleVerifyCampay = async () => {
    setVerifying("campay");
    try {
      const res = await api.post('/admin/payment-config/verify/campay', { 
        username: paymentConfig.campayAppUsername, 
        password: paymentConfig.campayAppPassword,
        environment: paymentConfig.campayEnvironment
      });
      if (res.success) {
        toast.success("Campay API connection verified and saved!");
        setIsCampayLocked(true);
        queryClient.invalidateQueries({ queryKey: ['adminPaymentConfig'] });
      }
    } catch (error) {
      toast.error(error.response?.data?.message || "Campay verification failed");
    } finally {
      setVerifying(null);
    }
  };

  const shimmerStyle = `
    @keyframes shimmer {
      0% { background-position: -200% 0; }
      100% { background-position: 200% 0; }
    }
    .animate-shimmer {
      background: linear-gradient(90deg, #f1f5f9 25%, #e2e8f0 50%, #f1f5f9 75%);
      background-size: 200% 100%;
      animation: shimmer 1.5s infinite linear;
    }
  `;

  if (isLoading) {
    return (
      <div className="admin-content-section w-full space-y-6 -m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-['Inter',sans-serif] text-xs bg-gray-50 relative">
        <style>{shimmerStyle}</style>
        
        {/* Header Shimmer */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-2">
          <div className="space-y-2">
            <div className="w-48 h-8 rounded-md animate-shimmer"></div>
            <div className="w-96 h-4 rounded-md animate-shimmer"></div>
          </div>
          <div className="w-32 h-9 rounded-md animate-shimmer"></div>
        </div>

        {/* Tabs Shimmer */}
        <div className="flex items-center gap-4 border-b border-slate-200 pb-3">
          <div className="w-28 h-6 rounded animate-shimmer"></div>
          <div className="w-36 h-6 rounded animate-shimmer"></div>
          <div className="w-28 h-6 rounded animate-shimmer"></div>
        </div>

        {/* Content Shimmer Card */}
        <div className="bg-white border border-[#E2E8F0] rounded-md shadow-xs overflow-hidden">
          <div className="flex items-center gap-3 p-5 border-b border-[#F1F5F9]/60 bg-slate-50/40">
            <div className="w-6 h-6 rounded-full animate-shimmer"></div>
            <div className="w-32 h-5 rounded animate-shimmer"></div>
          </div>
          
          <div className="p-6 space-y-6">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="space-y-2">
                <div className="w-20 h-4 rounded animate-shimmer"></div>
                <div className="w-full h-9 rounded-md animate-shimmer"></div>
              </div>
              <div className="space-y-2">
                <div className="w-20 h-4 rounded animate-shimmer"></div>
                <div className="w-full h-9 rounded-md animate-shimmer"></div>
              </div>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="space-y-2">
                <div className="w-20 h-4 rounded animate-shimmer"></div>
                <div className="w-full h-9 rounded-md animate-shimmer"></div>
              </div>
              <div className="space-y-2">
                <div className="w-20 h-4 rounded animate-shimmer"></div>
                <div className="w-full h-9 rounded-md animate-shimmer"></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="admin-content-section w-full space-y-6 -m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-['Inter',sans-serif] text-sm font-normal text-slate-500 bg-gray-50 relative [&_select]:font-normal">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-2">
        <div>
          <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight leading-tight">Admin Settings</h1>
          <p className="text-sm text-[#64748B] font-normal mt-1 leading-normal">
            Manage your personal admin account and payment gateway configurations.
          </p>
        </div>
        <button
          onClick={activeTab === 'profile' ? handleProfileSave : activeTab === 'payment' ? handlePaymentConfigSave : handleSocialLinksSave}
          disabled={saving}
          className="px-5 py-2 bg-[#2563EB] hover:bg-[#1D4ED8] disabled:opacity-50 text-white text-xs font-bold rounded-md shadow-xs flex items-center gap-2 transition-all cursor-pointer"
        >
          <Save size={14} /> {saving ? "Saving..." : "Save Changes"}
        </button>
      </div>

      {/* Tabs */}
      <div className="flex items-center gap-4 border-b border-slate-200">
        <button
          onClick={() => setActiveTab('profile')}
          className={`pb-3 text-[14px] font-bold transition-all border-b-2 ${activeTab === 'profile' ? 'border-[#2563EB] text-[#2563EB]' : 'border-transparent text-slate-500 hover:text-slate-700'}`}
        >
          <div className="flex items-center gap-2"><User size={16} /> Profile Details</div>
        </button>
        <button
          onClick={() => setActiveTab('payment')}
          className={`pb-3 text-[14px] font-bold transition-all border-b-2 ${activeTab === 'payment' ? 'border-[#2563EB] text-[#2563EB]' : 'border-transparent text-slate-500 hover:text-slate-700'}`}
        >
          <div className="flex items-center gap-2"><SettingsIcon size={16} /> Payment Configuration</div>
        </button>
        <button
          onClick={() => setActiveTab('social')}
          className={`pb-3 text-[14px] font-bold transition-all border-b-2 ${activeTab === 'social' ? 'border-[#2563EB] text-[#2563EB]' : 'border-transparent text-slate-500 hover:text-slate-700'}`}
        >
          <div className="flex items-center gap-2"><Share2 size={16} /> Social Links</div>
        </button>
      </div>

      <div className="w-full">
        {activeTab === 'profile' && (
          <div className="bg-white border border-[#E2E8F0] rounded-md shadow-xs overflow-hidden mb-6">
            <div className="flex items-center gap-3 p-5 border-b border-[#F1F5F9]/60 bg-slate-50/40">
              <User size={18} className="text-[#2563EB]" strokeWidth={2.2} />
              <span className="font-bold text-slate-800 text-[15px]">Profile Details</span>
            </div>
            
            <div className="p-6 space-y-6">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <InputField
                  label="Full Name"
                  value={profile.name}
                  onChange={(v) => setProfile({ ...profile, name: v })}
                  placeholder="Enter your full name"
                  icon={User}
                />
                <InputField
                  label="Email Address"
                  type="email"
                  value={profile.email}
                  onChange={(v) => setProfile({ ...profile, email: v })}
                  placeholder="Enter your email"
                  icon={Mail}
                />
              </div>
              
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <InputField
                  label="Mobile Number"
                  type="tel"
                  value={profile.mobile}
                  onChange={(v) => setProfile({ ...profile, mobile: v })}
                  placeholder="Enter your mobile number"
                  icon={Phone}
                />
                <InputField
                  label="New Password"
                  type="password"
                  value={profile.password}
                  onChange={(v) => setProfile({ ...profile, password: v })}
                  placeholder="Leave blank to keep current"
                  icon={Lock}
                />
              </div>
            </div>
          </div>
        )}

        {activeTab === 'payment' && (
          <div className="space-y-6">
            {/* CAMPAY (MTN & ORANGE AGGREGATOR) */}
            <div className="bg-white border border-[#E2E8F0] rounded-md shadow-xs overflow-hidden">
              <div className="flex items-center justify-between p-5 border-b border-[#F1F5F9]/60 bg-slate-50/40">
                <div className="flex items-center gap-3">
                  <CreditCard size={18} className="text-[#2563EB]" strokeWidth={2.2} />
                  <div>
                    <span className="font-bold text-slate-800 text-[15px] block">Campay Gateway Configuration</span>
                    <span className="text-slate-400 text-[11px] font-normal">MTN Mobile Money & Orange Money Payment Aggregator</span>
                  </div>
                </div>
                {isCampayLocked ? (
                  <div className="flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() => setIsCampayLocked(false)}
                      className="px-2.5 py-1 text-[11px] font-bold text-blue-600 bg-blue-50 hover:bg-blue-100 rounded-md transition-all cursor-pointer"
                    >
                      Edit
                    </button>
                    <div className="px-3 py-1.5 text-xs font-bold rounded-md flex items-center gap-2 bg-green-100 text-green-700">
                      <ShieldCheck size={14} /> Verified & Connected
                    </div>
                  </div>
                ) : (
                  <button onClick={handleVerifyCampay} disabled={verifying === 'campay'} className="px-3.5 py-1.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold rounded-md flex items-center gap-2 transition-all cursor-pointer">
                    <ShieldCheck size={14} /> {verifying === 'campay' ? 'Verifying...' : 'Verify Campay API'}
                  </button>
                )}
              </div>

              <div className="p-6 space-y-5">
                <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
                  <InputField
                    label="Campay App Username"
                    type="text"
                    value={paymentConfig.campayAppUsername}
                    onChange={(v) => setPaymentConfig({ ...paymentConfig, campayAppUsername: v })}
                    placeholder="Enter Campay Username / Key"
                    icon={User}
                    disabled={isCampayLocked}
                  />
                  <InputField
                    label="Campay App Password"
                    type="password"
                    value={paymentConfig.campayAppPassword}
                    onChange={(v) => setPaymentConfig({ ...paymentConfig, campayAppPassword: v })}
                    placeholder="Enter Campay App Password"
                    icon={Lock}
                    disabled={isCampayLocked}
                  />
                  <div className="flex flex-col">
                    <label className="text-xs font-bold text-slate-800 block mb-2">Environment Mode</label>
                    <div className="relative">
                      <Globe size={16} className="absolute left-3 top-2.5 text-slate-400" />
                      <select
                        value={paymentConfig.campayEnvironment || "demo"}
                        onChange={(e) => setPaymentConfig({ ...paymentConfig, campayEnvironment: e.target.value })}
                        disabled={isCampayLocked}
                        className="w-full bg-white border border-[#E2E8F0] hover:border-slate-350 rounded-md py-2 pl-10 pr-3.5 text-xs font-semibold text-slate-700 shadow-xs focus:outline-none focus:ring-1 focus:ring-blue-500 focus:border-blue-500 h-9 transition-all disabled:opacity-60 disabled:cursor-not-allowed disabled:bg-slate-50 appearance-none"
                      >
                        <option value="demo">Demo / Sandbox Mode (https://demo.campay.net)</option>
                        <option value="production">Production Mode (https://campay.net)</option>
                      </select>
                    </div>
                  </div>
                </div>

                <div className="p-3.5 bg-blue-50/70 border border-blue-100 rounded-lg text-slate-600 text-xs leading-relaxed font-medium">
                  💡 <strong className="font-bold text-blue-900">Campay Integration Active:</strong> All tenant Mobile Money (MTN & Orange Money) rent payments and landlord payouts are processed automatically through this Campay account.
                </div>
              </div>
            </div>

            {/* STRIPE */}
            <div className="bg-white border border-[#E2E8F0] rounded-md shadow-xs overflow-hidden">
              <div className="flex items-center justify-between p-5 border-b border-[#F1F5F9]/60 bg-slate-50/40">
                <div className="flex items-center gap-3">
                  <CreditCard size={18} className="text-[#6366F1]" strokeWidth={2.2} />
                  <span className="font-bold text-slate-800 text-[15px]">Stripe Configuration</span>
                </div>
                {isStripeLocked ? (
                  <div className="flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() => setIsStripeLocked(false)}
                      className="px-2.5 py-1 text-[11px] font-bold text-indigo-600 bg-indigo-50 hover:bg-indigo-100 rounded-md transition-all cursor-pointer"
                    >
                      Edit
                    </button>
                    <div className="px-3 py-1.5 text-xs font-bold rounded-md flex items-center gap-2 bg-green-100 text-green-700">
                      <ShieldCheck size={14} /> Verified & Locked
                    </div>
                  </div>
                ) : (
                  <button onClick={handleVerifyStripe} disabled={verifying === 'stripe'} className="px-3.5 py-1.5 bg-[#EEF2FF] hover:bg-[#E0E7FF] text-[#4F46E5] text-xs font-bold rounded-md flex items-center gap-2 transition-all cursor-pointer">
                    <ShieldCheck size={14} /> {verifying === 'stripe' ? 'Verifying...' : 'Verify Stripe Keys'}
                  </button>
                )}
              </div>
              <div className="p-6 space-y-4">
                <InputField
                  label="Stripe Public Key"
                  type="text"
                  value={paymentConfig.stripePublicKey}
                  onChange={(v) => setPaymentConfig({ ...paymentConfig, stripePublicKey: v })}
                  placeholder="pk_test_..."
                  icon={Lock}
                  disabled={isStripeLocked}
                />
                <InputField
                  label="Stripe Secret Key"
                  type="password"
                  value={paymentConfig.stripeSecretKey}
                  onChange={(v) => setPaymentConfig({ ...paymentConfig, stripeSecretKey: v })}
                  placeholder="sk_test_..."
                  icon={Lock}
                  disabled={isStripeLocked}
                />
                <InputField
                  label="Stripe Webhook Secret (whsec_...)"
                  type="password"
                  value={paymentConfig.stripeWebhookSecret}
                  onChange={(v) => setPaymentConfig({ ...paymentConfig, stripeWebhookSecret: v })}
                  placeholder="whsec_... (for /api/v1/webhooks/stripe)"
                  icon={Lock}
                />
              </div>
            </div>

          </div>
        )}

        {activeTab === 'social' && (
          <div className="bg-white border border-[#E2E8F0] rounded-md shadow-xs overflow-hidden">
            <div className="flex items-center gap-3 p-5 border-b border-[#F1F5F9]/60 bg-slate-50/40">
              <Share2 size={18} className="text-[#2563EB]" strokeWidth={2.2} />
              <div>
                <span className="font-bold text-slate-800 text-[15px] block">Social Media Links</span>
                <span className="text-slate-400 text-[11px] font-normal">These links will be displayed in the website footer</span>
              </div>
            </div>
            <div className="p-6 space-y-5">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                <InputField
                  label="Facebook URL"
                  type="url"
                  value={socialLinks.facebookUrl}
                  onChange={(v) => setSocialLinks({ ...socialLinks, facebookUrl: v })}
                  placeholder="https://facebook.com/yourpage"
                  icon={Globe}
                />
                <InputField
                  label="Instagram URL"
                  type="url"
                  value={socialLinks.instagramUrl}
                  onChange={(v) => setSocialLinks({ ...socialLinks, instagramUrl: v })}
                  placeholder="https://instagram.com/yourhandle"
                  icon={Globe}
                />
                <InputField
                  label="Twitter / X URL"
                  type="url"
                  value={socialLinks.twitterUrl}
                  onChange={(v) => setSocialLinks({ ...socialLinks, twitterUrl: v })}
                  placeholder="https://twitter.com/yourhandle"
                  icon={Globe}
                />
                <InputField
                  label="LinkedIn URL"
                  type="url"
                  value={socialLinks.linkedinUrl}
                  onChange={(v) => setSocialLinks({ ...socialLinks, linkedinUrl: v })}
                  placeholder="https://linkedin.com/company/yourpage"
                  icon={Globe}
                />
              </div>
              <div className="p-3.5 bg-blue-50/70 border border-blue-100 rounded-lg text-slate-600 text-xs leading-relaxed font-medium">
                💡 <strong className="font-bold text-blue-900">Tip:</strong> Leave a field empty to hide that social icon from the website footer. Only filled links will be shown.
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default Settings;
