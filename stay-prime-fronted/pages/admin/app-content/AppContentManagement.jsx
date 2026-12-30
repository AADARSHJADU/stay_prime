import React, { useState } from "react";
import PrivacyPolicyTab from "./components/PrivacyPolicyTab";
import TermsTab from "./components/TermsTab";
import SupportContactTab from "./components/SupportContactTab";
import FaqsTab from "./components/FaqsTab";
import { FileText, Shield, HelpCircle, PhoneCall } from "lucide-react";

const AppContentManagement = () => {
  const [activeTab, setActiveTab] = useState("privacy");

  const tabs = [
    { id: "privacy", label: "Privacy Policy", icon: Shield },
    { id: "terms", label: "Terms & Conditions", icon: FileText },
    { id: "support", label: "Support Contact", icon: PhoneCall },
    { id: "faqs", label: "FAQs", icon: HelpCircle },
  ];

  const renderContent = () => {
    switch (activeTab) {
      case "privacy":
        return <PrivacyPolicyTab />;
      case "terms":
        return <TermsTab />;
      case "support":
        return <SupportContactTab />;
      case "faqs":
        return <FaqsTab />;
      default:
        return <PrivacyPolicyTab />;
    }
  };

  return (
    <div className="admin-content-section -m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] bg-gray-50 font-['Inter',sans-serif] [&_input]:font-normal [&_textarea]:font-normal [&_select]:font-normal">
      <div className="mb-6 md:mb-8">
        <h1 className="text-xl md:text-2xl font-semibold text-slate-900 tracking-tight">App Content Management</h1>
        <p className="text-sm md:text-base text-slate-500 mt-1">Manage static pages, legal documents, FAQs, and support details for your platform.</p>
      </div>

      {/* Tabs Header */}
      <div className="flex space-x-1 border-b border-slate-200 mb-6 overflow-x-auto no-scrollbar">
        {tabs.map((tab) => {
          const Icon = tab.icon;
          const isActive = activeTab === tab.id;
          return (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              className={`flex items-center gap-2 px-4 py-2.5 md:px-5 md:py-3 text-sm font-medium transition-all border-b-2 whitespace-nowrap ${
                isActive
                  ? "border-blue-600 text-blue-600"
                  : "border-transparent text-slate-500 hover:text-slate-700 hover:border-slate-300"
              }`}
            >
              <Icon size={16} />
              {tab.label}
            </button>
          );
        })}
      </div>

      {/* Tab Content */}
      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-4 md:p-6">
        {renderContent()}
      </div>
    </div>
  );
};

export default AppContentManagement;
