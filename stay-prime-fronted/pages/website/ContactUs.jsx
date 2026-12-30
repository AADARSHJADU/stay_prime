import React, { useState, useEffect } from 'react';
import { ChevronRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import toast from 'react-hot-toast';
import mapContactUs from '../../assets/images/map-contactus.png';
import emailIcon from '../../assets/icons/email.png';
import locationIcon from '../../assets/icons/property-location.png';
import mobileChatIcon from '../../assets/icons/mobile-chat.png';
import supportContactService from '../../api/services/supportContactService';
import contactMessageService from '../../api/services/contactMessageService';
import TableSkeleton from '../../components/common/TableSkeleton';
import Select from 'react-select';
import countryCodes from '../../utils/countryCodes';

const DEFAULT_COUNTRY_ISO = 'CM';
const countryOptions = countryCodes.map((country) => ({ value: country.iso, label: `${country.name} (${country.dialCode})`, dialCode: country.dialCode }));
const defaultCountry = countryOptions.find((option) => option.value === DEFAULT_COUNTRY_ISO);

const countrySelectStyles = (hasError) => ({
  control: (base, state) => ({
    ...base,
    minHeight: 50, // matches the py-3.5 text inputs on this form
    borderRadius: '0.5rem',
    borderColor: hasError ? '#ef4444' : state.isFocused ? '#2563eb' : '#eeeeee', // same as the site's input border
    boxShadow: state.isFocused ? `0 0 0 1px ${hasError ? '#ef4444' : '#2563eb'}` : 'none',
    '&:hover': { borderColor: hasError ? '#ef4444' : '#2563eb' },
    fontSize: '0.875rem',
    cursor: 'pointer',
  }),
  valueContainer: (base) => ({ ...base, padding: '0 0 0 0.75rem' }),
  singleValue: (base) => ({ ...base, color: '#0f172a', fontWeight: 500 }),
  indicatorSeparator: () => ({ display: 'none' }),
  dropdownIndicator: (base) => ({ ...base, padding: '0 0.5rem 0 0.25rem' }),
  menu: (base) => ({ ...base, width: 280, zIndex: 30 }),
  option: (base, state) => ({ ...base, fontSize: '0.875rem', backgroundColor: state.isSelected ? '#2563eb' : state.isFocused ? '#eff6ff' : '#fff', color: state.isSelected ? '#fff' : '#0f172a' }),
});

const ContactUs = () => {
  const [supportData, setSupportData] = useState(null);
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    message: ''
  });
  const [country, setCountry] = useState(defaultCountry);
  const [errors, setErrors] = useState({});
  const [isSubmitting, setIsSubmitting] = useState(false);

  useEffect(() => {
    window.scrollTo(0, 0);
    const fetchSupportData = async () => {
      try {
        const res = await supportContactService.getPublic();
        if (res?.success && res.data) {
          setSupportData(res.data);
        }
      } catch (err) {
        console.error("Failed to load support contacts:", err);
      }
    };
    fetchSupportData();
  }, []);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
    if (errors[name]) {
      setErrors({ ...errors, [name]: null });
    }
  };

  const validateForm = () => {
    const newErrors = {};

    // Name Validation
    if (!formData.name.trim()) {
      newErrors.name = "Name is required";
    } else if (formData.name.trim().length < 2) {
      newErrors.name = "Name must be at least 2 characters";
    } else if (!/^[a-zA-Z\s'-]+$/.test(formData.name.trim())) {
      newErrors.name = "Name can only contain letters, spaces, hyphens, and apostrophes";
    }

    // Email Validation
    if (!formData.email.trim()) {
      newErrors.email = "Email is required";
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email.trim())) {
      newErrors.email = "Please enter a valid email address";
    }

    // Phone Validation
    const phoneDigits = formData.phone.replace(/\D/g, '');
    const codeDigits = country?.dialCode.replace(/\D/g, '') || '';
    if (!country) {
      newErrors.phone = "Please select a country code";
    } else if (!formData.phone.trim()) {
      newErrors.phone = "Phone number is required";
    } else if (!/^[0-9\s\-()]+$/.test(formData.phone.trim())) {
      newErrors.phone = "Phone number can only contain digits, spaces, hyphens and brackets";
    } else if (phoneDigits.length < 6 || codeDigits.length + phoneDigits.length > 15) {
      newErrors.phone = "Please enter a valid phone number";
    }

    // Message Validation
    if (!formData.message.trim()) {
      newErrors.message = "Message is required";
    } else if (formData.message.trim().length < 10) {
      newErrors.message = "Message must be at least 10 characters";
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!validateForm()) {
      toast.error("Please correct the errors in the form.");
      return;
    }

    try {
      setIsSubmitting(true);
      // Store the number with its country code, e.g. "+237 6 71 23 45 67".
      const phone = `${country.dialCode} ${formData.phone.trim().replace(/^0+/, '')}`;
      const res = await contactMessageService.submit({ ...formData, phone });
      if (res?.success) {
        toast.success(res.message || "Message submitted successfully!");
        setFormData({ name: '', email: '', phone: '', message: '' });
        setCountry(defaultCountry);
        setErrors({});
      } else {
        toast.error(res?.message || "Failed to submit message");
      }
    } catch (err) {
      console.error("Contact form submission error:", err);
      toast.error(err?.response?.data?.message || "Something went wrong. Please try again.");
    } finally {
      setIsSubmitting(false);
    }
  };

  const emailVal = supportData?.emailAddress || "contact@stayprime.net";

  let phonesArray = [];
  if (supportData?.phones) {
    if (Array.isArray(supportData.phones)) {
      phonesArray = supportData.phones;
    } else if (typeof supportData.phones === 'string') {
      try {
        phonesArray = JSON.parse(supportData.phones);
      } catch (e) {
        console.error("Failed to parse phones string:", e);
      }
    }
  }

  return (
    <div className="w-full px-6 lg:px-16 py-12 font-sans">
      {/* Breadcrumbs */}
      <div className="flex items-center text-sm mb-12 text-gray-600 font-semibold">
        <Link to="/" className="hover:text-primary transition-colors">Home</Link>
        <ChevronRight size={16} className="mx-1" />
        <span className="text-gray-800">Contact Us</span>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-10 lg:gap-24">
        {/* Left Side: Info & Map */}
        <div className="font-['Inter',sans-serif]">
          <h1 className="max-w-xl text-3xl md:text-4xl lg:text-[42px] font-semibold tracking-tight text-slate-900 mb-4 leading-[1.15]">
            Ready to Find Your Next Home?
          </h1>
          <p className="text-base sm:text-lg text-slate-600 mb-8 leading-relaxed">
            We're Here to Help
          </p>

          <div className="space-y-5 mb-8">
            {!supportData ? (
              <div className="w-full max-w-sm py-2">
                <table className="w-full">
                  <tbody>
                    <TableSkeleton columns={2} rows={3} />
                  </tbody>
                </table>
              </div>
            ) : (
              <>
                <a href={`mailto:${emailVal}`} className="flex items-start gap-4 text-slate-800 font-medium text-base leading-6 hover:text-primary transition-colors">
                  <img src={emailIcon} alt="Email" className="h-6 w-6 object-contain flex-shrink-0 mt-1 sm:mt-0" />
                  <span className="break-words">{emailVal}</span>
                </a>
                <a href="https://maps.google.com/?q=245+Market+Street,+San+Francisco,+CA+94105" target="_blank" rel="noopener noreferrer" className="flex items-start gap-4 text-slate-800 font-medium text-base leading-6 hover:text-primary transition-colors">
                  <img src={locationIcon} alt="Location" className="h-6 w-6 object-contain flex-shrink-0 mt-1 sm:mt-0" />
                  <span className="break-words">245 Market Street, San Francisco, CA 94105</span>
                </a>
                {phonesArray.length > 0 ? (
                  phonesArray.map((phone, idx) => (
                    <a key={idx} href={`https://wa.me/${phone.number.replace(/[^0-9]/g, '')}`} target="_blank" rel="noopener noreferrer" className="flex items-start gap-4 text-slate-800 font-medium text-base leading-6 hover:text-primary transition-colors">
                      <img src={mobileChatIcon} alt="Phone" className="h-6 w-6 object-contain flex-shrink-0 mt-1 sm:mt-0" />
                      <span className="break-words">{phone.number} {phone.label && <span className="font-normal text-slate-500">({phone.label})</span>}</span>
                    </a>
                  ))
                ) : (
                  <a href="https://wa.me/441234567890" target="_blank" rel="noopener noreferrer" className="flex items-start gap-4 text-slate-800 font-medium text-base leading-6 hover:text-primary transition-colors">
                    <img src={mobileChatIcon} alt="Phone" className="h-6 w-6 object-contain flex-shrink-0 mt-1 sm:mt-0" />
                    <span className="break-words">+44 123-456-7890</span>
                  </a>
                )}
              </>
            )}
          </div>

          <div className="w-full">
            <img src={mapContactUs} alt="World Map Locations" className="w-full object-contain" />
          </div>
        </div>

        {/* Right Side: Form */}
        <div className="lg:pt-4 font-['Inter',sans-serif]">
          <form className="space-y-5" onSubmit={handleSubmit}>
            <div>
              <label htmlFor="contact-name" className="block mb-2 text-sm font-medium text-slate-700">Name</label>
              <input 
                id="contact-name"
                type="text" 
                name="name"
                placeholder="Your name" 
                value={formData.name}
                onChange={handleChange}
                className={`w-full border ${errors.name ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-primary focus:ring-primary'} rounded-lg px-4 py-3.5 outline-none focus:ring-1 transition-colors placeholder:text-slate-400 text-slate-900 text-sm`}
                disabled={isSubmitting}
              />
              {errors.name && <p className="text-xs text-red-500 mt-1">{errors.name}</p>}
            </div>
            
            <div>
              <label htmlFor="contact-email" className="block mb-2 text-sm font-medium text-slate-700">Email</label>
              <input 
                id="contact-email"
                type="email" 
                name="email"
                placeholder="you@example.com" 
                value={formData.email}
                onChange={handleChange}
                className={`w-full border ${errors.email ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-primary focus:ring-primary'} rounded-lg px-4 py-3.5 outline-none focus:ring-1 transition-colors placeholder:text-slate-400 text-slate-900 text-sm`}
                disabled={isSubmitting}
              />
              {errors.email && <p className="text-xs text-red-500 mt-1">{errors.email}</p>}
            </div>
            
            <div>
              <label htmlFor="contact-phone" className="block mb-2 text-sm font-medium text-slate-700">Phone number</label>
              <div className="flex gap-2">
                <div className="w-[110px] shrink-0">
                  <Select
                    inputId="contact-country-code"
                    aria-label="Country code"
                    options={countryOptions}
                    value={country}
                    onChange={(option) => { setCountry(option); if (errors.phone) setErrors({ ...errors, phone: null }); }}
                    formatOptionLabel={(option, { context }) => (context === 'value' ? option.dialCode : option.label)}
                    filterOption={(option, input) => { const q = input.toLowerCase().trim(); return option.label.toLowerCase().includes(q) || option.value.toLowerCase() === q; }}
                    styles={countrySelectStyles(Boolean(errors.phone))}
                    isDisabled={isSubmitting}
                    menuPlacement="auto"
                  />
                </div>
                <input 
                  id="contact-phone"
                  type="tel" 
                  name="phone"
                  inputMode="tel"
                  autoComplete="tel-national"
                  placeholder="Your phone number" 
                  value={formData.phone}
                  onChange={handleChange}
                  className={`min-w-0 flex-1 border ${errors.phone ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-primary focus:ring-primary'} rounded-lg px-4 py-3.5 outline-none focus:ring-1 transition-colors placeholder:text-slate-400 text-slate-900 text-sm`}
                  disabled={isSubmitting}
                />
              </div>
              {errors.phone && <p className="text-xs text-red-500 mt-1">{errors.phone}</p>}
            </div>

            <div>
              <label htmlFor="contact-message" className="block mb-2 text-sm font-medium text-slate-700">Message</label>
              <textarea 
                id="contact-message"
                name="message"
                placeholder="How can we help?" 
                rows="6"
                value={formData.message}
                onChange={handleChange}
                className={`w-full border ${errors.message ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-slate-300 focus:border-primary focus:ring-primary'} rounded-lg px-4 py-3.5 outline-none focus:ring-1 transition-colors resize-y placeholder:text-slate-400 text-slate-900 text-sm`}
                disabled={isSubmitting}
              ></textarea>
              {errors.message && <p className="text-xs text-red-500 mt-1">{errors.message}</p>}
            </div>

            <div className="flex">
              <button 
                type="submit" 
                disabled={isSubmitting}
                className="bg-[#2563EB] hover:bg-blue-700 text-white text-sm font-semibold py-3.5 px-8 rounded-lg transition-colors shadow-sm w-full sm:w-auto disabled:opacity-60 disabled:cursor-not-allowed disabled:pointer-events-none flex items-center justify-center gap-2"
              >
                {isSubmitting ? (
                  <>
                    <span className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                    <span>Sending...</span>
                  </>
                ) : (
                  "Send Message"
                )}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
};

export default ContactUs;
