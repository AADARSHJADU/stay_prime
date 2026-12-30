import React, { useState, useEffect } from "react";
import { Save, Mail, Phone, Plus, Trash2, Loader2, Info } from "lucide-react";
import { useGetSupportContact, useUpdateSupportContact } from "../../../../hooks/useSupportContact";
import toast from "react-hot-toast";
import TableSkeleton from "../../../../components/common/TableSkeleton";

const SupportContactTab = () => {
  const { data: supportData, isLoading } = useGetSupportContact();
  const updateMutation = useUpdateSupportContact();

  const [formData, setFormData] = useState({
    phoneHeaderTitle: "",
    phoneHeaderSubtitle: "",
    emailTitle: "",
    emailSubtitle: "",
    emailAddress: "",
    phones: [],
  });
  
  const [initialData, setInitialData] = useState(null);
  const [errors, setErrors] = useState({});

  useEffect(() => {
    if (supportData) {
      let parsedPhones = [];
      try {
        if (typeof supportData.phones === "string") {
          parsedPhones = JSON.parse(supportData.phones);
        } else if (Array.isArray(supportData.phones)) {
          parsedPhones = supportData.phones;
        }
      } catch (e) {
        console.error("Error parsing phones array", e);
      }

      const initialFormState = {
        phoneHeaderTitle: supportData.phoneHeaderTitle || "",
        phoneHeaderSubtitle: supportData.phoneHeaderSubtitle || "",
        emailTitle: supportData.emailTitle || "",
        emailSubtitle: supportData.emailSubtitle || "",
        emailAddress: supportData.emailAddress || "",
        phones: parsedPhones,
      };

      setFormData(initialFormState);
      setInitialData(initialFormState);
    }
  }, [supportData]);

  const handleChange = (e) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
    // Clear error for this field
    if (errors[e.target.name]) {
      setErrors({ ...errors, [e.target.name]: null });
    }
  };

  const handlePhoneChange = (index, field, value) => {
    let finalValue = value;
    
    // Restrict input to only valid phone characters: numbers, +, -, (, ), and spaces
    if (field === "number") {
      finalValue = value.replace(/[^0-9+\-() ]/g, "");
    }

    const updatedPhones = [...formData.phones];
    updatedPhones[index] = { ...updatedPhones[index], [field]: finalValue };
    setFormData({ ...formData, phones: updatedPhones });
    
    // Clear array-specific error if present
    if (errors.phones) {
      setErrors({ ...errors, phones: null });
    }
  };

  const addPhone = () => {
    setFormData({
      ...formData,
      phones: [...formData.phones, { number: "", label: "" }],
    });
  };

  const removePhone = (index) => {
    const updatedPhones = formData.phones.filter((_, i) => i !== index);
    setFormData({ ...formData, phones: updatedPhones });
    
    // Clear array-specific error if present, as the invalid entry might have been removed
    if (errors.phones) {
      setErrors({ ...errors, phones: null });
    }
  };

  const handleSave = () => {
    const newErrors = {};

    // Basic validation for main fields
    if (!formData.emailTitle.trim()) newErrors.emailTitle = "Email title is required.";
    if (!formData.emailSubtitle.trim()) newErrors.emailSubtitle = "Email subtitle is required.";
    if (!formData.phoneHeaderTitle.trim()) newErrors.phoneHeaderTitle = "Phone title is required.";
    if (!formData.phoneHeaderSubtitle.trim()) newErrors.phoneHeaderSubtitle = "Phone subtitle is required.";
    
    // Email validation
    if (!formData.emailAddress.trim()) {
      newErrors.emailAddress = "Email address is required.";
    } else {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(formData.emailAddress)) {
        newErrors.emailAddress = "Please enter a valid email address.";
      }
    }

    // Clean up phones and validate them
    const cleanedPhones = formData.phones.filter(p => p.number.trim() !== "" || p.label.trim() !== "");
    
    // Check if any phone is partially filled
    const hasInvalidPhone = cleanedPhones.some(p => p.number.trim() === "" || p.label.trim() === "");
    if (hasInvalidPhone) {
      newErrors.phones = "Please complete both label and number for all added phones.";
    }

    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors);
      toast.error("Please fix the errors in the form before saving.");
      return;
    }

    setErrors({});
    
    const payload = {
      ...formData,
      phones: cleanedPhones
    };

    // Check if there are actual changes before calling API
    if (initialData && JSON.stringify(payload) === JSON.stringify(initialData)) {
      toast("No changes detected to save.");
      return;
    }
    
    updateMutation.mutate(payload);
  };

  const isSaving = updateMutation.isPending;

  if (isLoading) {
    return (
      <div className="max-w-3xl animate-in fade-in duration-300">
        <div className="mb-6 flex justify-between items-end">
          <div>
            <h3 className="text-lg font-bold text-slate-800">Support Contact Details</h3>
            <p className="text-sm text-slate-500">Update the contact information displayed to users in the app.</p>
          </div>
        </div>
        <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <tbody>
              <TableSkeleton columns={2} rows={5} />
            </tbody>
          </table>
        </div>
      </div>
    );
  }

  return (
    <div className="max-w-3xl animate-in fade-in duration-300">
      <div className="mb-6 flex justify-between items-end">
        <div>
          <h3 className="text-lg font-bold text-slate-800">Support Contact Details</h3>
          <p className="text-sm text-slate-500">Update the contact information displayed to users in the app.</p>
        </div>
      </div>

      <div className="space-y-8 bg-white p-6 rounded-xl border border-slate-200 shadow-sm">
        
        {/* Email Section */}
        <div>
          <h4 className="flex items-center gap-2 text-base font-bold text-slate-800 mb-4 pb-2 border-b border-slate-100">
            <Mail className="text-blue-500" size={18} />
            Email Support Configuration
          </h4>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide">Section Title</label>
              <input
                type="text"
                name="emailTitle"
                value={formData.emailTitle}
                onChange={handleChange}
                className={`w-full px-4 py-2.5 rounded-lg border ${errors.emailTitle ? 'border-red-300 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-blue-500 focus:ring-blue-500'} focus:ring-1 outline-none text-sm transition-all bg-slate-50 focus:bg-white`}
                placeholder="e.g. Send us an Email"
              />
              {errors.emailTitle && <p className="text-xs text-red-500 mt-1">{errors.emailTitle}</p>}
            </div>
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide">Section Subtitle</label>
              <input
                type="text"
                name="emailSubtitle"
                value={formData.emailSubtitle}
                onChange={handleChange}
                className={`w-full px-4 py-2.5 rounded-lg border ${errors.emailSubtitle ? 'border-red-300 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-blue-500 focus:ring-blue-500'} focus:ring-1 outline-none text-sm transition-all bg-slate-50 focus:bg-white`}
                placeholder="e.g. We usually reply within a few hours"
              />
              {errors.emailSubtitle && <p className="text-xs text-red-500 mt-1">{errors.emailSubtitle}</p>}
            </div>
            <div className="space-y-1.5 sm:col-span-2 mt-2">
              <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide">Primary Email Address</label>
              <input
                type="email"
                name="emailAddress"
                value={formData.emailAddress}
                onChange={handleChange}
                className={`w-full px-4 py-2.5 rounded-lg border ${errors.emailAddress ? 'border-red-300 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-blue-500 focus:ring-blue-500'} focus:ring-1 outline-none text-sm transition-all bg-slate-50 focus:bg-white`}
                placeholder="e.g. contact@stayprime.net"
              />
              {errors.emailAddress && <p className="text-xs text-red-500 mt-1">{errors.emailAddress}</p>}
            </div>
          </div>
        </div>

        {/* Phone Section */}
        <div>
          <h4 className="flex items-center gap-2 text-base font-bold text-slate-800 mb-4 pb-2 border-b border-slate-100">
            <Phone className="text-blue-500" size={18} />
            Phone Support Configuration
          </h4>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-6">
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide">Section Title</label>
              <input
                type="text"
                name="phoneHeaderTitle"
                value={formData.phoneHeaderTitle}
                onChange={handleChange}
                className={`w-full px-4 py-2.5 rounded-lg border ${errors.phoneHeaderTitle ? 'border-red-300 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-blue-500 focus:ring-blue-500'} focus:ring-1 outline-none text-sm transition-all bg-slate-50 focus:bg-white`}
                placeholder="e.g. Call Support"
              />
              {errors.phoneHeaderTitle && <p className="text-xs text-red-500 mt-1">{errors.phoneHeaderTitle}</p>}
            </div>
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide">Section Subtitle</label>
              <input
                type="text"
                name="phoneHeaderSubtitle"
                value={formData.phoneHeaderSubtitle}
                onChange={handleChange}
                className={`w-full px-4 py-2.5 rounded-lg border ${errors.phoneHeaderSubtitle ? 'border-red-300 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-blue-500 focus:ring-blue-500'} focus:ring-1 outline-none text-sm transition-all bg-slate-50 focus:bg-white`}
                placeholder="e.g. Talk to our support team"
              />
              {errors.phoneHeaderSubtitle && <p className="text-xs text-red-500 mt-1">{errors.phoneHeaderSubtitle}</p>}
            </div>
          </div>

          <div className="space-y-3">
            <label className="text-xs font-semibold text-slate-600 uppercase tracking-wide flex justify-between items-center">
              Phone Numbers List
              <span className="text-xs text-slate-400 font-normal normal-case flex items-center gap-1">
                <Info size={14} /> Add multiple departments if needed
              </span>
            </label>
            
            {formData.phones.length === 0 && (
              <div className="text-center p-6 border-2 border-dashed border-slate-200 rounded-lg text-slate-500 text-sm">
                No phone numbers added yet.
              </div>
            )}

            {formData.phones.map((phone, index) => (
              <div key={index} className={`flex flex-col sm:flex-row items-start sm:items-center gap-3 p-3 bg-slate-50 border ${errors.phones && (phone.label.trim() === '' || phone.number.trim() === '') ? 'border-red-300' : 'border-slate-200'} rounded-lg group animate-in slide-in-from-top-2`}>
                <div className="flex-1 w-full space-y-1">
                  <input
                    type="text"
                    value={phone.label}
                    onChange={(e) => handlePhoneChange(index, "label", e.target.value)}
                    className="w-full px-3 py-1.5 rounded-md border border-slate-300 focus:border-blue-500 outline-none text-sm transition-all bg-white font-medium text-slate-800 placeholder:font-normal"
                    placeholder="Label (e.g. General Support)"
                  />
                </div>
                <div className="flex-1 w-full space-y-1">
                  <input
                    type="text"
                    value={phone.number}
                    onChange={(e) => handlePhoneChange(index, "number", e.target.value)}
                    className="w-full px-3 py-1.5 rounded-md border border-slate-300 focus:border-blue-500 outline-none text-sm transition-all bg-white text-slate-600"
                    placeholder="Number (e.g. +1 415 987 6543)"
                  />
                </div>
                <button
                  onClick={() => removePhone(index)}
                  className="p-2 text-slate-400 hover:text-red-500 hover:bg-red-50 rounded-md transition-colors sm:self-auto self-end"
                  title="Remove number"
                >
                  <Trash2 size={18} />
                </button>
              </div>
            ))}
            
            {errors.phones && <p className="text-xs text-red-500 mt-1">{errors.phones}</p>}
            
            <button
              onClick={addPhone}
              className="mt-2 text-sm font-medium text-blue-600 hover:text-blue-800 flex items-center gap-1 py-2 px-3 rounded-md hover:bg-blue-50 transition-colors"
            >
              <Plus size={16} /> Add Another Phone Number
            </button>
          </div>
        </div>

        {/* Action Button */}
        <div className="pt-6 border-t border-slate-200 flex flex-col sm:flex-row justify-end">
          <button 
            onClick={handleSave}
            disabled={isSaving}
            className="flex items-center justify-center gap-2 w-full sm:w-auto bg-blue-600 hover:bg-blue-700 text-white px-8 py-2.5 rounded-lg text-sm font-medium transition-colors shadow-sm disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {isSaving ? <Loader2 size={16} className="animate-spin" /> : <Save size={16} />}
            Save Changes
          </button>
        </div>
      </div>
    </div>
  );
};

export default SupportContactTab;
