import React, { useState } from 'react';
import toast from 'react-hot-toast';
import mapContactUs from '../../assets/images/map-contactus.png';
import contactMessageService from '../../api/services/contactMessageService';

const ContactUsSection = () => {
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    message: ''
  });
  const [errors, setErrors] = useState({});
  const [isSubmitting, setIsSubmitting] = useState(false);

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
    if (!formData.phone.trim()) {
      newErrors.phone = "Phone number is required";
    } else if (!/^\+?[0-9\s\-()]{7,15}$/.test(formData.phone.trim())) {
      newErrors.phone = "Please enter a valid phone number (7-15 digits)";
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
      const res = await contactMessageService.submit(formData);
      if (res?.success) {
        toast.success(res.message || "Message submitted successfully!");
        setFormData({ name: '', email: '', phone: '', message: '' });
        setErrors({});
      } else {
        toast.error(res?.message || "Failed to submit message");
      }
    } catch (err) {
      console.error("Contact section submission error:", err);
      toast.error(err?.response?.data?.message || "Something went wrong. Please try again.");
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <section className="w-full bg-[#F4F7F9] py-16 px-6 lg:px-16 font-sans">
      <div className="max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-12 lg:gap-16 items-center">
        
        {/* Left Side: Form */}
        <div className="w-full max-w-md mx-auto lg:mx-0">
          <h2 className="text-3xl lg:text-4xl font-extrabold text-gray-900 mb-2">
            Contact Us
          </h2>
          <p className="text-gray-600 mb-8 font-medium">
            Connect with our team for expert guidance.
          </p>

          <form className="space-y-4" onSubmit={handleSubmit}>
            <div>
              <input 
                type="text" 
                name="name"
                placeholder="Name" 
                value={formData.name}
                onChange={handleChange}
                className={`w-full border ${errors.name ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-gray-400 focus:border-primary focus:ring-primary'} rounded-md px-4 py-3 outline-none focus:ring-1 transition-colors bg-transparent placeholder-gray-600 text-gray-900 text-sm font-medium`}
                disabled={isSubmitting}
              />
              {errors.name && <p className="text-xs text-red-500 mt-1">{errors.name}</p>}
            </div>

            <div>
              <input 
                type="email" 
                name="email"
                placeholder="Email" 
                value={formData.email}
                onChange={handleChange}
                className={`w-full border ${errors.email ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-gray-400 focus:border-primary focus:ring-primary'} rounded-md px-4 py-3 outline-none focus:ring-1 transition-colors bg-transparent placeholder-gray-600 text-gray-900 text-sm font-medium`}
                disabled={isSubmitting}
              />
              {errors.email && <p className="text-xs text-red-500 mt-1">{errors.email}</p>}
            </div>

            <div>
              <input 
                type="tel" 
                name="phone"
                placeholder="Phone Number" 
                value={formData.phone}
                onChange={handleChange}
                className={`w-full border ${errors.phone ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-gray-400 focus:border-primary focus:ring-primary'} rounded-md px-4 py-3 outline-none focus:ring-1 transition-colors bg-transparent placeholder-gray-600 text-gray-900 text-sm font-medium`}
                disabled={isSubmitting}
              />
              {errors.phone && <p className="text-xs text-red-500 mt-1">{errors.phone}</p>}
            </div>

            <div>
              <textarea 
                name="message"
                placeholder="Message" 
                rows="5"
                value={formData.message}
                onChange={handleChange}
                className={`w-full border ${errors.message ? 'border-red-500 focus:border-red-500 focus:ring-red-500' : 'border-gray-400 focus:border-primary focus:ring-primary'} rounded-md px-4 py-3 outline-none focus:ring-1 transition-colors bg-transparent resize-none placeholder-gray-600 text-gray-900 text-sm font-medium`}
                disabled={isSubmitting}
              ></textarea>
              {errors.message && <p className="text-xs text-red-500 mt-1">{errors.message}</p>}
            </div>

            <div className="flex justify-center">
              <button 
                type="submit" 
                disabled={isSubmitting}
                className="bg-[#2563EB] hover:bg-blue-700 text-white font-bold py-2.5 px-12 rounded-md transition-all shadow-sm disabled:opacity-60 disabled:cursor-not-allowed disabled:pointer-events-none flex items-center justify-center gap-2"
              >
                {isSubmitting ? (
                  <>
                    <span className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                    <span>Sending...</span>
                  </>
                ) : (
                  "Submit"
                )}
              </button>
            </div>
          </form>
        </div>

        {/* Right Side: Map Image */}
        <div className="w-full flex justify-center lg:justify-end overflow-visible">
          <img 
            src={mapContactUs} 
            alt="World Map" 
            className="w-full max-w-xl object-contain opacity-90 scale-110 origin-center"
          />
        </div>

      </div>
    </section>
  );
};

export default ContactUsSection;
