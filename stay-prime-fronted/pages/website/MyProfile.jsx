import React, { useState, useEffect } from 'react';
import { useDispatch } from 'react-redux';
import toast from 'react-hot-toast';
import { User, Phone, MapPin, Home, Globe, Camera, Trash2, Save, Mail, Award, Lock, RefreshCw, X } from 'lucide-react';
import useAuth from '../../hooks/useAuth';
import config from '../../config/env';
import authService from '../../api/services/authService';
import { loadUser } from '../../store/auth/authThunk';

const getProfilePicUrl = (url) => {
  if (!url) return null;
  if (url.startsWith('http')) return url;
  if (url.startsWith('/uploads')) {
    return `${config.uploadsUrl}${url.replace('/uploads', '')}`;
  }
  return `${config.uploadsUrl}/${url}`;
};

const MyProfile = () => {
    const { user, updateProfile } = useAuth();
    const dispatch = useDispatch();
    const [loading, setLoading] = useState(false);
    const [selectedFile, setSelectedFile] = useState(null);
    const [previewUrl, setPreviewUrl] = useState(null);

    // Tab & Email change states
    const [activeTab, setActiveTab] = useState('details'); // 'details' or 'email'
    const [newEmail, setNewEmail] = useState('');
    const [otp, setOtp] = useState('');
    const [emailStep, setEmailStep] = useState(1); // 1 = Request, 2 = Verify
    const [emailLoading, setEmailLoading] = useState(false);
    const [resendTimer, setResendTimer] = useState(0);

    // Resend OTP Countdown Effect
    useEffect(() => {
        let interval = null;
        if (resendTimer > 0) {
            interval = setInterval(() => {
                setResendTimer((prev) => prev - 1);
            }, 1000);
        } else {
            clearInterval(interval);
        }
        return () => clearInterval(interval);
    }, [resendTimer]);

    const [formData, setFormData] = useState({
        name: '',
        mobile: '',
        address: '',
        city: '',
        postcode: '',
        country: '',
    });

    const [errors, setErrors] = useState({});

    // Populate data on mount/user change
    useEffect(() => {
        if (user) {
            setFormData({
                name: user.name || '',
                mobile: user.mobile || '',
                address: user.address || '',
                city: user.city || '',
                postcode: user.postcode || '',
                country: user.country || '',
            });
            if (user.profilePicUrl) {
                setPreviewUrl(getProfilePicUrl(user.profilePicUrl));
            } else {
                setPreviewUrl(null);
            }
        }
    }, [user]);

    const handleChange = (e) => {
        const { name, value } = e.target;
        setFormData((prev) => ({ ...prev, [name]: value }));
        if (errors[name]) {
            setErrors((prev) => ({ ...prev, [name]: '' }));
        }
    };

    const handleFileChange = (e) => {
        const file = e.target.files[0];
        if (file) {
            if (file.size > 2 * 1024 * 1024) {
                toast.error("Profile picture must be under 2MB");
                return;
            }
            setSelectedFile(file);
            setPreviewUrl(URL.createObjectURL(file));
        }
    };

    const handleRemovePic = () => {
        setSelectedFile(null);
        setPreviewUrl(null);
    };

    const validate = () => {
        const newErrors = {};
        if (!formData.name.trim()) newErrors.name = 'Full name is required';
        if (formData.name.trim().length < 2) newErrors.name = 'Name must be at least 2 characters';
        
        if (formData.mobile && !/^\d+$/.test(formData.mobile)) {
            newErrors.mobile = 'Mobile number must contain only digits';
        }
        if (formData.mobile && (formData.mobile.length < 10 || formData.mobile.length > 15)) {
            newErrors.mobile = 'Mobile number must be between 10 and 15 digits';
        }
        
        setErrors(newErrors);
        return Object.keys(newErrors).length === 0;
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        if (!validate()) return;

        setLoading(true);
        try {
            const submitData = new FormData();
            submitData.append('name', formData.name);
            if (formData.mobile) submitData.append('mobile', formData.mobile);
            if (formData.address) submitData.append('address', formData.address);
            if (formData.city) submitData.append('city', formData.city);
            if (formData.postcode) submitData.append('postcode', formData.postcode);
            if (formData.country) submitData.append('country', formData.country);
            
            if (selectedFile) {
                submitData.append('profile_pic', selectedFile);
            }

            await updateProfile(submitData);
            setSelectedFile(null);
        } catch (err) {
            console.error("Profile update failed:", err);
            toast.error(err?.response?.data?.message || "Failed to update profile details");
        } finally {
            setLoading(false);
        }
    };

    const handleRequestEmailChange = async (e) => {
        e.preventDefault();
        if (!newEmail || !/\S+@\S+\.\S+/.test(newEmail)) {
            toast.error("Please enter a valid email address");
            return;
        }

        setEmailLoading(true);
        try {
            await authService.requestEmailChange(newEmail);
            toast.success("Verification OTP sent to your new email address");
            setEmailStep(2);
            setResendTimer(30);
        } catch (err) {
            console.error("Email change request failed:", err);
            toast.error(err?.response?.data?.message || "Failed to send email verification OTP");
        } finally {
            setEmailLoading(false);
        }
    };

    const handleResendEmailOtp = async () => {
        setEmailLoading(true);
        try {
            await authService.resendEmailChangeOtp();
            toast.success("Verification OTP resent to your new email address");
            setResendTimer(30);
        } catch (err) {
            console.error("OTP resend failed:", err);
            toast.error(err?.response?.data?.message || "Failed to resend OTP");
        } finally {
            setEmailLoading(false);
        }
    };

    const handleVerifyEmailChange = async (e) => {
        e.preventDefault();
        if (!otp || otp.length !== 6 || !/^\d+$/.test(otp)) {
            toast.error("Please enter a valid 6-digit OTP");
            return;
        }

        setEmailLoading(true);
        try {
            await authService.verifyEmailChange(otp);
            toast.success("Email address updated successfully!");
            
            // Reload user profile
            await dispatch(loadUser());
            
            // Reset state
            setNewEmail('');
            setOtp('');
            setEmailStep(1);
            setActiveTab('details');
        } catch (err) {
            console.error("Email verification failed:", err);
            toast.error(err?.response?.data?.message || "Invalid OTP or verification failed");
        } finally {
            setEmailLoading(false);
        }
    };

    return (
        <div className="w-full min-h-screen bg-slate-50 py-8 sm:py-12 px-4 sm:px-6 lg:px-8 font-['Inter',sans-serif] [&_label.uppercase]:normal-case [&_label.uppercase]:tracking-normal [&_label.uppercase]:text-sm [&_label.uppercase]:font-medium">
            <div className="max-w-5xl mx-auto">
                
                {/* Header Section */}
                <div className="mb-8">
                    <h1 className="text-3xl font-semibold text-slate-900 mb-2 tracking-tight">My Profile</h1>
                    <p className="text-sm text-slate-600 leading-relaxed">
                        View and update your personal profile details
                    </p>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-3 gap-6 lg:gap-8 items-start">
                    
                    {/* Left Column: Avatar & Overview */}
                    <div className="md:col-span-1 bg-white rounded-3xl p-6 border border-slate-200 shadow-sm flex flex-col items-center text-center h-fit">
                        <div className="relative group mb-4">
                            <div className="w-32 h-32 rounded-full overflow-hidden bg-slate-100 border-4 border-slate-200 flex items-center justify-center shadow-inner relative">
                                {previewUrl ? (
                                    <img src={previewUrl} alt="Avatar Preview" className="w-full h-full object-cover animate-in fade-in" />
                                ) : (
                                    <User size={50} className="text-slate-400" />
                                )}
                            </div>
                            <label htmlFor="avatar-upload" className="absolute bottom-1 right-1 bg-blue-600 hover:bg-blue-700 text-white p-2.5 rounded-full cursor-pointer shadow-md transition-all">
                                <Camera size={16} />
                                <input type="file" id="avatar-upload" accept="image/*" onChange={handleFileChange} className="hidden" />
                            </label>
                        </div>
                        
                        {previewUrl && (
                            <button
                                type="button"
                                onClick={handleRemovePic}
                                className="text-xs font-bold text-red-600 hover:text-red-700 bg-red-50 hover:bg-red-100 px-3 py-1.5 rounded-lg border border-red-200/50 flex items-center gap-1 transition-all mb-4"
                            >
                                <Trash2 size={12} /> Remove Photo
                            </button>
                        )}

                        <div className="w-full border-t border-slate-100 pt-4 mt-2">
                            <h2 className="text-lg font-semibold text-slate-900 truncate">{user?.name}</h2>
                            <p className="text-xs text-slate-500 font-medium truncate mb-2">{user?.email}</p>
                            <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full text-xs font-bold uppercase bg-blue-50 text-blue-600 border border-blue-100">
                                <Award size={12} /> {user?.role}
                            </span>
                        </div>
                    </div>

                    {/* Right Column: Edit Profile Form */}
                    <div className="min-w-0 md:col-span-2 bg-white rounded-3xl p-5 sm:p-8 border border-slate-200 shadow-sm">
                        
                        {/* Tab Switcher */}
                        <div className="flex flex-wrap border-b border-slate-200 mb-6 gap-x-6">
                            <button
                                type="button"
                                onClick={() => setActiveTab('details')}
                                className={`pb-3 text-sm font-bold transition-all border-b-2 ${activeTab === 'details' ? 'border-blue-600 text-blue-600' : 'border-transparent text-slate-500 hover:text-slate-700'}`}
                            >
                                Profile Details
                            </button>
                            <button
                                type="button"
                                onClick={() => setActiveTab('email')}
                                className={`pb-3 text-sm font-bold transition-all border-b-2 ${activeTab === 'email' ? 'border-blue-600 text-blue-600' : 'border-transparent text-slate-500 hover:text-slate-700'}`}
                            >
                                Change Email
                            </button>
                        </div>

                        {activeTab === 'details' ? (
                            <form onSubmit={handleSubmit} className="space-y-6">
                                
                                {/* Email Display (Read-Only) */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-500 uppercase tracking-wider mb-2">
                                        Email Address
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="email"
                                            value={user?.email || ''}
                                            disabled
                                            className="w-full pl-11 pr-4 py-3 bg-slate-100 border border-slate-200 rounded-xl text-sm font-medium text-slate-500 cursor-not-allowed focus:outline-none"
                                        />
                                        <Mail className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                </div>

                                {/* Full Name */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Full Name *
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="text"
                                            name="name"
                                            value={formData.name}
                                            onChange={handleChange}
                                            placeholder="Enter your full name"
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.name ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <User className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.name && <p className="text-xs text-red-500 mt-1">{errors.name}</p>}
                                </div>

                                {/* Mobile Number */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Mobile Number
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="tel"
                                            name="mobile"
                                            value={formData.mobile}
                                            onChange={handleChange}
                                            placeholder="e.g. 9876543210"
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.mobile ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <Phone className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.mobile && <p className="text-xs text-red-500 mt-1">{errors.mobile}</p>}
                                </div>

                                {/* Address */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Street Address
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="text"
                                            name="address"
                                            value={formData.address}
                                            onChange={handleChange}
                                            placeholder="123 Main St, Apartment 4B"
                                            className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                        />
                                        <Home className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                </div>

                                {/* Grid for City & Postcode */}
                                <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                                    {/* City */}
                                    <div>
                                        <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                            City
                                        </label>
                                        <div className="relative">
                                            <input
                                                type="text"
                                                name="city"
                                                value={formData.city}
                                                onChange={handleChange}
                                                placeholder="e.g. London"
                                                className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                            />
                                            <MapPin className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                        </div>
                                    </div>

                                    {/* Postcode */}
                                    <div>
                                        <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                            Postcode / ZIP
                                        </label>
                                        <div className="relative">
                                            <input
                                                type="text"
                                                name="postcode"
                                                value={formData.postcode}
                                                onChange={handleChange}
                                                placeholder="e.g. SW1A 1AA"
                                                className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                            />
                                            <MapPin className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                        </div>
                                    </div>
                                </div>

                                {/* Country */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Country
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="text"
                                            name="country"
                                            value={formData.country}
                                            onChange={handleChange}
                                            placeholder="e.g. United Kingdom"
                                            className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                        />
                                        <Globe className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                </div>

                                {/* Save Button */}
                                <div className="pt-4 border-t border-slate-100 flex justify-end">
                                    <button
                                        type="submit"
                                        disabled={loading}
                                        className="inline-flex items-center gap-2 px-8 py-3 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all disabled:opacity-50"
                                    >
                                        <Save size={18} /> {loading ? "Saving Changes..." : "Save Changes"}
                                    </button>
                                </div>
                            </form>
                        ) : (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <div className="p-4 bg-blue-50/50 rounded-2xl border border-blue-100 text-sm text-blue-700 font-semibold flex gap-2">
                                    <Lock className="text-blue-500 shrink-0" size={18} />
                                    <span>Changing your email requires verifying the new email address with a 6-digit OTP code.</span>
                                </div>

                                {emailStep === 1 ? (
                                    <form onSubmit={handleRequestEmailChange} className="space-y-4">
                                        <div>
                                            <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                                New Email Address
                                            </label>
                                            <div className="relative">
                                                <input
                                                    type="email"
                                                    value={newEmail}
                                                    onChange={(e) => setNewEmail(e.target.value)}
                                                    placeholder="Enter your new email address"
                                                    required
                                                    className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                                />
                                                <Mail className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                            </div>
                                        </div>

                                        <div className="pt-4 flex justify-end">
                                            <button
                                                type="submit"
                                                disabled={emailLoading}
                                                className="inline-flex items-center gap-2 px-8 py-3 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all disabled:opacity-50"
                                            >
                                                Send Verification OTP
                                            </button>
                                        </div>
                                    </form>
                                ) : (
                                    <form onSubmit={handleVerifyEmailChange} className="space-y-4">
                                        <div className="p-4 bg-slate-50 rounded-2xl border border-slate-200 text-slate-700 font-medium">
                                            We sent a verification code to <span className="font-bold text-slate-900">{newEmail}</span>. Please enter it below.
                                        </div>

                                        <div>
                                            <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                                Verification OTP
                                            </label>
                                            <div className="relative">
                                                <input
                                                    type="text"
                                                    value={otp}
                                                    onChange={(e) => setOtp(e.target.value)}
                                                    placeholder="Enter 6-digit code"
                                                    maxLength={6}
                                                    required
                                                    className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 tracking-[0.2em] font-mono focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                                />
                                                <Lock className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                            </div>
                                        </div>

                                        <div className="pt-4 border-t border-slate-100 flex items-center justify-between">
                                            <button
                                                type="button"
                                                onClick={handleResendEmailOtp}
                                                disabled={emailLoading || resendTimer > 0}
                                                className={`text-xs font-bold flex items-center gap-1 px-3 py-1.5 rounded-lg border transition-all ${
                                                    resendTimer > 0
                                                        ? 'bg-slate-100 text-slate-400 border-slate-200 cursor-not-allowed'
                                                        : 'bg-blue-50 text-blue-600 border-blue-200 hover:bg-blue-100 hover:text-blue-700'
                                                }`}
                                            >
                                                <RefreshCw size={12} className={resendTimer > 0 ? '' : 'animate-spin'} />
                                                {resendTimer > 0 ? `Resend in ${resendTimer}s` : 'Resend OTP'}
                                            </button>
                                            
                                            <div className="flex gap-3">
                                                <button
                                                    type="button"
                                                    onClick={() => { setEmailStep(1); setOtp(''); }}
                                                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl border border-slate-200 hover:bg-slate-50 text-slate-700 text-sm font-bold transition-all"
                                                >
                                                    <X size={16} /> Cancel
                                                </button>
                                                <button
                                                    type="submit"
                                                    disabled={emailLoading}
                                                    className="inline-flex items-center gap-1.5 px-6 py-2 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all disabled:opacity-50"
                                                >
                                                    Verify & Update
                                                </button>
                                            </div>
                                        </div>
                                    </form>
                                )}
                            </div>
                        )}
                    </div>

                </div>

            </div>
        </div>
    );
};

export default MyProfile;
