import React, { useState } from "react";
import { Plus, Edit2, Trash2, Search, ChevronDown, ChevronUp, Loader2, Filter } from "lucide-react";
import { useGetFaqs, useCreateFaq, useUpdateFaq, useDeleteFaq } from "../../../../hooks/useFaq";
import useDebounce from "../../../../hooks/useDebounce";
import Modal from "../../../../components/common/Modal";
import Pagination from "../../../../components/common/Pagination";
import TableSkeleton from "../../../../components/common/TableSkeleton";
import DeleteConfirmModal from "../../../../components/common/DeleteConfirmModal";
import Select from "react-select";
import toast from "react-hot-toast";

const FaqsTab = () => {
  const [targetAudience, setTargetAudience] = useState("TENANT");
  const [expandedId, setExpandedId] = useState(null);
  const [searchTerm, setSearchTerm] = useState("");
  const debouncedSearchTerm = useDebounce(searchTerm, 500);
  
  const [selectedCategory, setSelectedCategory] = useState("All");
  const [currentPage, setCurrentPage] = useState(1);
  const itemsPerPage = 10;
  
  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingFaq, setEditingFaq] = useState(null);
  
  // Delete Modal State
  const [deleteModalOpen, setDeleteModalOpen] = useState(false);
  const [faqToDelete, setFaqToDelete] = useState(null);

  const [formData, setFormData] = useState({
    category: "Account",
    question: "",
    answer: "",
    isActive: true,
  });

  const categories = ["Account", "Payment", "Service", "Booking"];

  // API Hooks
  const { data: faqsData = { items: [], totalPages: 1 }, isLoading } = useGetFaqs({
    type: targetAudience,
    page: currentPage,
    limit: itemsPerPage,
    category: selectedCategory,
    search: debouncedSearchTerm
  });
  
  const currentFaqs = faqsData.items || [];
  const totalPages = faqsData.totalPages || 1;

  const createMutation = useCreateFaq();
  const updateMutation = useUpdateFaq();
  const deleteMutation = useDeleteFaq();

  const toggleExpand = (id) => {
    setExpandedId(expandedId === id ? null : id);
  };

  const openAddModal = () => {
    setEditingFaq(null);
    setFormData({
      category: selectedCategory !== "All" ? selectedCategory : "Account",
      question: "",
      answer: "",
      isActive: true,
    });
    setIsModalOpen(true);
  };

  const openEditModal = (faq) => {
    setEditingFaq(faq);
    setFormData({
      category: faq.category || "Account",
      question: faq.question || "",
      answer: faq.answer || "",
      isActive: faq.isActive !== undefined ? faq.isActive : true,
    });
    setIsModalOpen(true);
  };

  const triggerDelete = (faq) => {
    setFaqToDelete(faq);
    setDeleteModalOpen(true);
  };

  const confirmDelete = () => {
    if (faqToDelete) {
      deleteMutation.mutate(faqToDelete.id, {
        onSuccess: () => {
          setDeleteModalOpen(false);
          setFaqToDelete(null);
        }
      });
    }
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!formData.question.trim() || !formData.answer.trim()) {
      toast.error("Question and answer are required.");
      return;
    }

    const payload = {
      ...formData,
      type: targetAudience,
    };

    if (editingFaq) {
      updateMutation.mutate(
        { id: editingFaq.id, data: payload },
        {
          onSuccess: () => setIsModalOpen(false),
        }
      );
    } else {
      createMutation.mutate(payload, {
        onSuccess: () => setIsModalOpen(false),
      });
    }
  };

  const isSaving = createMutation.isPending || updateMutation.isPending;

  // Reset to page 1 when filters change
  React.useEffect(() => {
    setCurrentPage(1);
  }, [selectedCategory, debouncedSearchTerm, targetAudience]);

  const getCategoryColor = (category) => {
    switch(category) {
      case "Account": return "bg-blue-100 text-blue-700 border-blue-200";
      case "Payment": return "bg-indigo-100 text-indigo-700 border-indigo-200";
      case "Service": return "bg-purple-100 text-purple-700 border-purple-200";
      case "Booking": return "bg-amber-100 text-amber-700 border-amber-200";
      default: return "bg-slate-100 text-slate-700 border-slate-200";
    }
  };

  return (
    <div className="animate-in fade-in duration-300">
      {/* Header Actions */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-6">
        <div className="flex w-full sm:w-auto bg-slate-100 p-1 rounded-lg border border-slate-200">
          <button
            onClick={() => setTargetAudience("TENANT")}
            className={`flex-1 sm:flex-none px-4 py-2 text-sm font-medium rounded-md transition-all ${
              targetAudience === "TENANT" ? "bg-white shadow-sm text-blue-600" : "text-slate-500 hover:text-slate-700"
            }`}
          >
            For Tenants
          </button>
          <button
            onClick={() => setTargetAudience("LANDLORD")}
            className={`flex-1 sm:flex-none px-4 py-2 text-sm font-medium rounded-md transition-all ${
              targetAudience === "LANDLORD" ? "bg-white shadow-sm text-blue-600" : "text-slate-500 hover:text-slate-700"
            }`}
          >
            For Landlords
          </button>
        </div>
        
        <button 
          onClick={openAddModal}
          className="flex items-center justify-center gap-2 w-full sm:w-auto bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors"
        >
          <Plus size={16} />
          Add New FAQ
        </button>
      </div>

      {/* Filters Area */}
      <div className="flex flex-col md:flex-row gap-4 mb-6">
        <div className="flex-1 flex items-center bg-slate-50 border border-slate-200 rounded-lg px-3 py-2">
          <Search size={18} className="text-slate-400" />
          <input
            type="text"
            placeholder="Search FAQs..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full bg-transparent border-none focus:ring-0 text-sm ml-2 outline-none"
          />
        </div>
        <div className="flex items-center gap-2 overflow-x-auto no-scrollbar pb-1 md:pb-0">
          <Filter size={16} className="text-slate-400 mr-1 shrink-0" />
          {["All", ...categories].map(cat => (
            <button
              key={cat}
              onClick={() => setSelectedCategory(cat)}
              className={`px-3 py-1.5 rounded-full text-sm font-semibold whitespace-nowrap transition-colors border ${
                selectedCategory === cat
                  ? "bg-blue-600 text-white border-blue-600 shadow-sm"
                  : "bg-white text-slate-600 border-slate-200 hover:bg-slate-50"
              }`}
            >
              {cat}
            </button>
          ))}
        </div>
      </div>

      {isLoading ? (
        <div className="w-full bg-white rounded-xl border border-slate-200 overflow-hidden shadow-sm">
          <table className="w-full text-left border-collapse">
            <tbody>
              <TableSkeleton rows={5} columns={2} />
            </tbody>
          </table>
        </div>
      ) : currentFaqs.length > 0 ? (
        <div className="space-y-4">
          <div className="space-y-3">
            {currentFaqs.map((faq) => {
              const isExpanded = expandedId === faq.id;
              return (
                <div key={faq.id} className={`border rounded-xl overflow-hidden transition-all duration-200 ${!faq.isActive ? 'border-dashed border-slate-300 opacity-75' : 'border-slate-200 hover:border-blue-200 shadow-sm'}`}>
                  <div 
                    className={`flex flex-col sm:flex-row sm:items-center justify-between gap-3 p-4 cursor-pointer select-none ${isExpanded ? 'bg-blue-50/30' : 'bg-white'}`}
                    onClick={() => toggleExpand(faq.id)}
                  >
                    <div className="flex items-start sm:items-center gap-3 pr-4 flex-1">
                      <span className={`text-xs font-semibold px-2.5 py-1 rounded-full whitespace-nowrap mt-0.5 sm:mt-0 border ${getCategoryColor(faq.category)}`}>
                        {faq.category}
                      </span>
                      {!faq.isActive && (
                        <span className="text-xs font-medium px-2 py-0.5 rounded-full bg-rose-100 text-rose-700 whitespace-nowrap mt-0.5 sm:mt-0">
                          Inactive
                        </span>
                      )}
                      <h4 className="font-medium text-slate-800 leading-snug">{faq.question}</h4>
                    </div>
                    <div className="flex items-center justify-between sm:justify-end gap-4 shrink-0 w-full sm:w-auto border-t sm:border-t-0 pt-3 sm:pt-0 border-slate-100 mt-1 sm:mt-0">
                      <div className="flex items-center gap-2" onClick={(e) => e.stopPropagation()}>
                        <button 
                          onClick={() => openEditModal(faq)}
                          className="p-1.5 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors"
                        >
                          <Edit2 size={16} />
                        </button>
                        <button 
                          onClick={() => triggerDelete(faq)}
                          className="p-1.5 text-slate-400 hover:text-rose-600 hover:bg-rose-50 rounded-lg transition-colors"
                        >
                          <Trash2 size={16} />
                        </button>
                      </div>
                      <div className="w-px h-6 bg-slate-200 hidden sm:block"></div>
                      <button className={`text-slate-400 transition-transform duration-200 ${isExpanded ? 'rotate-180 text-blue-500' : ''}`}>
                        <ChevronDown size={20} />
                      </button>
                    </div>
                  </div>
                  
                  {isExpanded && (
                    <div className="p-4 pt-0 bg-blue-50/30 border-t border-slate-100 text-sm text-slate-600 leading-relaxed animate-in slide-in-from-top-2 duration-200">
                      <div className="mt-4 whitespace-pre-line">{faq.answer}</div>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
          
          {totalPages > 1 && (
            <div className="mt-6">
              <Pagination 
                currentPage={currentPage}
                totalPages={totalPages}
                onPageChange={setCurrentPage}
              />
            </div>
          )}
        </div>
      ) : (
        <div className="text-center py-12 bg-slate-50 border border-slate-200 border-dashed rounded-xl">
          <p className="text-slate-500 font-medium">No FAQs found matching your criteria.</p>
          <button onClick={() => { setSearchTerm(""); setSelectedCategory("All"); }} className="mt-3 text-blue-600 font-medium hover:underline text-sm">
            Clear Filters
          </button>
        </div>
      )}

      {/* Create/Edit Modal */}
      <Modal
        isOpen={isModalOpen}
        onClose={() => !isSaving && setIsModalOpen(false)}
        title={editingFaq ? "Edit FAQ" : "Add New FAQ"}
        subtitle={`For ${targetAudience === "TENANT" ? "Tenants" : "Landlords"}`}
      >
        <form onSubmit={handleSubmit} className="space-y-5 px-1 pb-1">
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div className="sm:col-span-1">
              <label className="block text-sm font-semibold text-slate-700 mb-1.5">Category</label>
              <Select
                value={{ label: formData.category, value: formData.category }}
                onChange={(selected) => setFormData({ ...formData, category: selected.value })}
                options={categories.map(cat => ({ label: cat, value: cat }))}
                styles={{
                  control: (base, state) => ({
                    ...base,
                    borderColor: state.isFocused ? '#3b82f6' : '#cbd5e1',
                    boxShadow: state.isFocused ? '0 0 0 2px rgba(59, 130, 246, 0.2)' : 'none',
                    '&:hover': {
                      borderColor: state.isFocused ? '#3b82f6' : '#cbd5e1'
                    },
                    borderRadius: '0.5rem',
                    padding: '2px',
                    fontSize: '0.875rem'
                  }),
                  option: (base, state) => ({
                    ...base,
                    backgroundColor: state.isSelected ? '#3b82f6' : state.isFocused ? '#eff6ff' : 'white',
                    color: state.isSelected ? 'white' : '#334155',
                    fontSize: '0.875rem',
                    cursor: 'pointer'
                  }),
                  menuList: (base) => ({
                    ...base,
                    '::-webkit-scrollbar': {
                      display: 'none'
                    },
                    msOverflowStyle: 'none',
                    scrollbarWidth: 'none'
                  })
                }}
              />
            </div>
            
            <div className="sm:col-span-2">
              <label className="block text-sm font-semibold text-slate-700 mb-1.5">Question</label>
              <input
                type="text"
                required
                value={formData.question}
                onChange={(e) => setFormData({ ...formData, question: e.target.value })}
                className="w-full px-3.5 py-2.5 border border-slate-300 rounded-lg focus:ring-4 focus:ring-blue-500/20 focus:border-blue-500 outline-none text-sm bg-white transition-all shadow-sm h-[42px]"
                placeholder="e.g. How do I verify my account?"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-semibold text-slate-700 mb-1.5">Answer</label>
            <textarea
              required
              rows={4}
              value={formData.answer}
              onChange={(e) => setFormData({ ...formData, answer: e.target.value })}
              className="w-full px-3.5 py-2.5 border border-slate-300 rounded-lg focus:ring-4 focus:ring-blue-500/20 focus:border-blue-500 outline-none text-sm bg-white resize-none transition-all shadow-sm no-scrollbar"
              placeholder="Provide a clear, helpful answer..."
            />
          </div>
          
          <div className="flex items-center justify-between pt-2 bg-slate-50 p-3.5 rounded-lg border border-slate-100">
            <div>
              <h4 className="text-sm font-semibold text-slate-700">Active Status</h4>
              <p className="text-xs text-slate-500 mt-0.5">Determines if this FAQ is visible to users</p>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={formData.isActive}
              onClick={() => setFormData({ ...formData, isActive: !formData.isActive })}
              className={`${
                formData.isActive ? 'bg-blue-600' : 'bg-slate-300'
              } relative inline-flex h-6 w-11 flex-shrink-0 cursor-pointer rounded-full border-2 border-transparent transition-colors duration-200 ease-in-out focus:outline-none focus:ring-2 focus:ring-blue-600 focus:ring-offset-2`}
            >
              <span
                aria-hidden="true"
                className={`${
                  formData.isActive ? 'translate-x-5' : 'translate-x-0'
                } pointer-events-none inline-block h-5 w-5 transform rounded-full bg-white shadow ring-0 transition duration-200 ease-in-out`}
              />
            </button>
          </div>

          <div className="flex justify-end gap-3 pt-5 border-t border-slate-100 mt-6">
            <button
              type="submit"
              disabled={isSaving}
              className="flex items-center gap-2 px-6 py-2 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-lg transition-colors disabled:opacity-50 shadow-sm"
            >
              {isSaving && <Loader2 size={16} className="animate-spin" />}
              {editingFaq ? "Save Changes" : "Create FAQ"}
            </button>
          </div>
        </form>
      </Modal>

      {/* Delete Confirmation Modal */}
      <DeleteConfirmModal 
        isOpen={deleteModalOpen}
        onClose={() => !deleteMutation.isPending && setDeleteModalOpen(false)}
        onConfirm={confirmDelete}
        title="Delete FAQ"
        message="Are you sure you want to delete this FAQ? It will be permanently removed from the system."
        isLoading={deleteMutation.isPending}
      />
    </div>
  );
};

export default FaqsTab;
