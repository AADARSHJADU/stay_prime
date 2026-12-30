import React from 'react';
import { useNavigate } from 'react-router-dom';
import { CheckCircle2 } from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';

const OnboardingSuccess = () => {
    const navigate = useNavigate();

    return (
        <div className="w-full min-h-[80vh] bg-slate-50 py-12 px-4 sm:px-6 lg:px-8 font-sans flex items-center justify-center">
            <div className="max-w-md w-full bg-white rounded-3xl p-8 sm:p-10 shadow-[0_8px_30px_rgb(0,0,0,0.04)] border border-slate-200 text-center animate-in zoom-in duration-200">
                <div className="w-20 h-20 bg-green-50 rounded-full flex items-center justify-center mx-auto mb-6 border border-green-100">
                    <CheckCircle2 className="text-green-600 w-10 h-10 animate-bounce" />
                </div>
                <h1 className="text-2xl font-extrabold text-slate-900 mb-3 tracking-tight">
                    Thank You!
                </h1>
                <p className="text-sm text-slate-600 font-semibold leading-relaxed mb-8">
                    Your landlord onboarding profile has been submitted successfully. The administrator will review your documents and details. Once approved, you will receive a notification and full access to list your properties on StayPrime.
                </p>
                <button
                    type="button"
                    onClick={() => navigate(ROUTES.Entry)}
                    className="w-full py-3.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all flex items-center justify-center gap-2"
                >
                    Go to Homepage
                </button>
            </div>
        </div>
    );
};

export default OnboardingSuccess;
