import React, { useState } from "react";
import { Plus, History, Eye, CheckCircle2, Loader2 } from "lucide-react";
import ReactQuill from "react-quill";
import "react-quill/dist/quill.snow.css";
import { useGetPrivacyPolicyHistory, useCreatePrivacyPolicy } from "../../../../hooks/usePrivacyPolicy";
import TableSkeleton from "../../../../components/common/TableSkeleton";
import Modal from "../../../../components/common/Modal";
import Pagination from "../../../../components/common/Pagination";

const PrivacyPolicyTab = () => {
  const [targetAudience, setTargetAudience] = useState("TENANT");
  const [currentPage, setCurrentPage] = useState(1);
  const [isEditing, setIsEditing] = useState(false);
  const [policyContent, setPolicyContent] = useState("");
  const [selectedPolicy, setSelectedPolicy] = useState(null);

  const { data: responseData, isLoading, isFetching } = useGetPrivacyPolicyHistory(targetAudience, currentPage);
  const privacyPolicies = responseData?.items || [];
  const paginationInfo = responseData?.pagination || {};
  
  const createPolicyMutation = useCreatePrivacyPolicy();

  const handlePublish = async () => {
    if (!policyContent.trim()) return;
    
    createPolicyMutation.mutate(
      { type: targetAudience, content: policyContent },
      {
        onSuccess: () => {
          setIsEditing(false);
          setPolicyContent("");
        },
      }
    );
  };

  const isPublishing = createPolicyMutation.isPending;
  const isTableLoading = isLoading || isFetching;

  const modules = {
    toolbar: [
      [{ 'header': [1, 2, 3, false] }],
      ['bold', 'italic', 'underline', 'strike'],
      [{'list': 'ordered'}, {'list': 'bullet'}],
      ['link'],
      ['clean']
    ],
  };

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header Actions */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
        <div className="flex w-full sm:w-auto bg-slate-100 p-1 rounded-lg border border-slate-200">
          <button
            onClick={() => {
              setTargetAudience("TENANT");
              setCurrentPage(1);
            }}
            className={`flex-1 sm:flex-none px-4 py-2 text-sm font-medium rounded-md transition-all ${
              targetAudience === "TENANT" ? "bg-white shadow-sm text-blue-600" : "text-slate-500 hover:text-slate-700"
            }`}
          >
            For Tenants
          </button>
          <button
            onClick={() => {
              setTargetAudience("LANDLORD");
              setCurrentPage(1);
            }}
            className={`flex-1 sm:flex-none px-4 py-2 text-sm font-medium rounded-md transition-all ${
              targetAudience === "LANDLORD" ? "bg-white shadow-sm text-blue-600" : "text-slate-500 hover:text-slate-700"
            }`}
          >
            For Landlords
          </button>
        </div>

        {!isEditing && (
          <button
            onClick={() => {
              setIsEditing(true);
              setPolicyContent("");
            }}
            className="flex w-full sm:w-auto items-center justify-center gap-2 bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors"
          >
            <Plus size={16} />
            Create New Version
          </button>
        )}
      </div>

      {/* Editor Section */}
      {isEditing && (
        <div className="bg-slate-50 border border-blue-100 rounded-xl p-5 mb-8 animate-in slide-in-from-top-4 duration-300">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-lg font-bold text-slate-800">Draft New Privacy Policy ({targetAudience})</h3>
            <span className="text-xs font-semibold bg-blue-100 text-blue-700 px-2 py-1 rounded-full">Draft Mode</span>
          </div>
          
          <div className="bg-white">
            <ReactQuill 
              theme="snow" 
              value={policyContent} 
              onChange={setPolicyContent} 
              modules={modules}
              className="h-64 mb-12"
            />
          </div>
          
          <div className="flex justify-end gap-3 mt-4">
            <button
              onClick={() => setIsEditing(false)}
              disabled={isPublishing}
              className="px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-200 bg-slate-100 rounded-lg transition-colors disabled:opacity-50"
            >
              Cancel
            </button>
            <button
              onClick={handlePublish}
              disabled={isPublishing || !policyContent.trim()}
              className="flex items-center gap-2 px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg transition-colors shadow-sm disabled:opacity-50"
            >
              {isPublishing ? <Loader2 size={16} className="animate-spin" /> : <CheckCircle2 size={16} />}
              Publish Version
            </button>
          </div>
        </div>
      )}

      {/* History Table */}
      <div>
        <div className="flex items-center justify-between gap-2 mb-4 text-slate-800">
          <div className="flex items-center gap-2">
            <History size={18} className="text-blue-500" />
            <h3 className="text-lg font-semibold">Version History</h3>
          </div>
          {isTableLoading && !isEditing && <Loader2 size={16} className="animate-spin text-blue-500" />}
        </div>
        
        <div className="overflow-x-auto rounded-xl border border-slate-200">
          <table className="w-full text-left text-sm text-slate-600">
            <thead className="bg-slate-50 text-slate-700 font-semibold border-b border-slate-200">
              <tr>
                <th className="px-6 py-4">Version</th>
                <th className="px-6 py-4">Published Date</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200">
              {isTableLoading ? (
                <TableSkeleton columns={4} rows={3} />
              ) : privacyPolicies && privacyPolicies.length > 0 ? (
                privacyPolicies.map((item) => (
                  <tr key={item.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-6 py-4 font-medium text-slate-900">v{item.version}</td>
                    <td className="px-6 py-4">{new Date(item.createdAt).toLocaleDateString("en-US", { year: 'numeric', month: 'short', day: 'numeric' })}</td>
                    <td className="px-6 py-4">
                      <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${
                        item.isActive ? 'bg-green-100 text-green-800' : 'bg-slate-100 text-slate-800'
                      }`}>
                        {item.isActive ? "Active" : "Archived"}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-right">
                      <button 
                        onClick={() => setSelectedPolicy(item)}
                        className="text-blue-600 hover:text-blue-800 font-medium inline-flex items-center gap-1 transition-colors"
                      >
                        <Eye size={16} />
                        View
                      </button>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="4" className="px-6 py-8 text-center text-slate-500">
                    No version history found.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
        
        <Pagination 
          currentPage={currentPage} 
          totalPages={paginationInfo.totalPages || 1} 
          onPageChange={setCurrentPage} 
          disabled={isTableLoading} 
        />
      </div>

      {/* View Policy Modal */}
      <Modal
        isOpen={!!selectedPolicy}
        onClose={() => setSelectedPolicy(null)}
        title={`Privacy Policy (v${selectedPolicy?.version})`}
        subtitle={selectedPolicy ? `Published on ${new Date(selectedPolicy.createdAt).toLocaleDateString("en-US", { year: 'numeric', month: 'long', day: 'numeric' })}` : ''}
      >
        {selectedPolicy && (
          <div 
            className="prose prose-slate max-w-none"
            dangerouslySetInnerHTML={{ __html: selectedPolicy.content }}
          />
        )}
      </Modal>
    </div>
  );
};

export default PrivacyPolicyTab;
