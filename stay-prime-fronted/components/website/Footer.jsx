import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { ArrowUp } from 'lucide-react';
import iconDark from '../../assets/icons/icon-dark.png';
import { useGetPublicSupportContact } from '../../hooks/useSupportContact';
import { useGetPublicSocialLinks } from '../../hooks/useSocialLinks';

const Footer = () => {
    const [isVisible, setIsVisible] = useState(false);

    // Fetch support contacts and social links using TanStack Query hooks
    const { data: supportData, isLoading: isSupportLoading } = useGetPublicSupportContact();
    const { data: socialLinks, isLoading: isSocialLoading } = useGetPublicSocialLinks();

    const isLoading = isSupportLoading || isSocialLoading;

    // Show button when page is scrolled down
    useEffect(() => {
        const toggleVisibility = () => {
            if (window.pageYOffset > 300) {
                setIsVisible(true);
            } else {
                setIsVisible(false);
            }
        };
        window.addEventListener("scroll", toggleVisibility);
        return () => window.removeEventListener("scroll", toggleVisibility);
    }, []);

    // Smooth scroll to top
    const scrollToTop = () => {
        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    };

    // Instant scroll to top for navigation links
    const handleLinkClick = () => {
        window.scrollTo(0, 0);
    };

    let phonesArray = [];
    if (supportData?.phones) {
        if (Array.isArray(supportData.phones)) {
            phonesArray = supportData.phones;
        } else if (typeof supportData.phones === 'string') {
            try {
                phonesArray = JSON.parse(supportData.phones);
            } catch (e) {
                console.error("Failed to parse phones string in footer:", e);
            }
        }
    }

    return (
        <footer className="bg-dark text-light pt-16 pb-8 px-6 lg:px-16 font-['Inter',sans-serif] relative">
            
            {/* Floating Scroll to Top Button */}
            {isVisible && (
                <button 
                    onClick={scrollToTop} 
                    className="fixed bottom-8 right-8 bg-[#2563EB] text-white p-3 rounded-full shadow-lg z-50 hover:bg-blue-700 hover:-translate-y-1 transition-all duration-300"
                    aria-label="Scroll to top"
                >
                    <ArrowUp size={24} strokeWidth={2.5} />
                </button>
            )}

            <div className="w-full">
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-6 gap-8 mb-12">
                    {/* Column 1: Logo & Info */}
                    <div className="lg:col-span-2">
                        <div className="flex items-center gap-2 mb-4">
                            <Link to="/" onClick={handleLinkClick}>
                                <img src={iconDark} alt="StayPrime" className="h-14 object-contain" />
                            </Link>
                        </div>
                        <p className="text-gray-300 text-sm leading-7 mb-6 pe-4">
                            Discover and book premium long-stay apartments and short-stay luxury rentals with StayPrime. Your trusted platform for seamless, secure property reservations.
                        </p>
                        <div className="flex gap-4">
                            {(!socialLinks || (!socialLinks.facebookUrl && !socialLinks.twitterUrl && !socialLinks.instagramUrl && !socialLinks.linkedinUrl)) ? (
                                <>
                                    <a href="#" className="text-light hover:text-primary transition-colors">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"></path></svg>
                                    </a>
                                    <a href="#" className="text-light hover:text-primary transition-colors">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M22 4s-.7 2.1-2 3.4c1.6 10-9.4 17.3-18 11.6 2.2.1 4.4-.6 6-2C3 15.5.5 9.6 3 5c2.2 2.6 5.6 4.1 9 4-.9-4.2 4-6.6 7-3.8 1.1 0 3-1.2 3-1.2z"></path></svg>
                                    </a>
                                    <a href="#" className="text-light hover:text-primary transition-colors">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                                    </a>
                                    <a href="#" className="text-light hover:text-primary transition-colors">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                                    </a>
                                </>
                            ) : (
                                <>
                                    {socialLinks.facebookUrl && (
                                        <a href={socialLinks.facebookUrl} target="_blank" rel="noopener noreferrer" className="text-light hover:text-primary transition-colors">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"></path></svg>
                                        </a>
                                    )}
                                    {socialLinks.twitterUrl && (
                                        <a href={socialLinks.twitterUrl} target="_blank" rel="noopener noreferrer" className="text-light hover:text-primary transition-colors">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M22 4s-.7 2.1-2 3.4c1.6 10-9.4 17.3-18 11.6 2.2.1 4.4-.6 6-2C3 15.5.5 9.6 3 5c2.2 2.6 5.6 4.1 9 4-.9-4.2 4-6.6 7-3.8 1.1 0 3-1.2 3-1.2z"></path></svg>
                                        </a>
                                    )}
                                    {socialLinks.instagramUrl && (
                                        <a href={socialLinks.instagramUrl} target="_blank" rel="noopener noreferrer" className="text-light hover:text-primary transition-colors">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                                        </a>
                                    )}
                                    {socialLinks.linkedinUrl && (
                                        <a href={socialLinks.linkedinUrl} target="_blank" rel="noopener noreferrer" className="text-light hover:text-primary transition-colors">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                                        </a>
                                    )}
                                </>
                            )}
                        </div>
                    </div>

                    {/* Column 2: EXPLORE */}
                    <div>
                        <h4 className="font-semibold mb-6 tracking-wide text-sm">Explore</h4>
                        <ul className="space-y-4 text-sm text-gray-300">
                            <li><Link to="/how-it-works" onClick={handleLinkClick} className="hover:text-light transition-colors">How It Works</Link></li>
                            <li><Link to="/privacy-policy" onClick={handleLinkClick} className="hover:text-light transition-colors">Privacy Policy</Link></li>
                            <li><Link to="/terms-conditions" onClick={handleLinkClick} className="hover:text-light transition-colors">Terms & Conditions</Link></li>
                            <li><Link to="/testimonials" onClick={handleLinkClick} className="hover:text-light transition-colors">Testimonials</Link></li>
                            <li><Link to="/faq" onClick={handleLinkClick} className="hover:text-light transition-colors">FAQ's</Link></li>
                            <li><Link to="/contact" onClick={handleLinkClick} className="hover:text-light transition-colors">Contact Us</Link></li>
                        </ul>
                    </div>

                    {/* Column 3: FOR TENANTS */}
                    <div>
                        <h4 className="font-semibold mb-6 tracking-wide text-sm">For Tenants</h4>
                        <ul className="space-y-4 text-sm text-gray-300">
                            <li><Link to="/how-it-works" onClick={handleLinkClick} className="hover:text-light transition-colors">How it Works</Link></li>
                            <li><Link to="/faq?tab=renters" onClick={handleLinkClick} className="hover:text-light transition-colors">FAQ's</Link></li>
                            <li><Link to="/pricing?tab=renters" onClick={handleLinkClick} className="hover:text-light transition-colors">Pricing</Link></li>
                        </ul>
                    </div>

                    {/* Column 4: FOR LANDLORDS */}
                    <div>
                        <h4 className="font-semibold mb-6 tracking-wide text-sm">For Landlords</h4>
                        <ul className="space-y-4 text-sm text-gray-300">
                            <li><Link to="/how-it-works" onClick={handleLinkClick} className="hover:text-light transition-colors">How it Works</Link></li>
                            <li><Link to="/faq?tab=landlords" onClick={handleLinkClick} className="hover:text-light transition-colors">FAQ's</Link></li>
                            <li><Link to="/pricing?tab=landlords" onClick={handleLinkClick} className="hover:text-light transition-colors">Pricing</Link></li>
                        </ul>
                    </div>

                    {/* Column 5: GET IN TOUCH */}
                    <div>
                        <h4 className="font-semibold mb-6 tracking-wide text-sm">Get In Touch</h4>
                        <div className="space-y-4 text-sm leading-6 text-gray-300">
                            <div>
                                <p className="font-semibold text-light mb-1">Locations</p>
                                <a href="https://maps.google.com/?q=245+Market+Street,+San+Francisco,+CA+94105" target="_blank" rel="noopener noreferrer" className="hover:text-primary transition-colors block">
                                    <p>245 Market Street,</p>
                                    <p>San Francisco, CA 94105</p>
                                </a>
                            </div>
                            {isLoading || !supportData ? (
                                <div className="space-y-4 py-2">
                                    <style>{`
                                        @keyframes shimmer {
                                            0% { background-position: -200% 0; }
                                            100% { background-position: 200% 0; }
                                        }
                                        .animate-shimmer-dark {
                                            background: linear-gradient(90deg, #1f2937 25%, #374151 50%, #1f2937 75%);
                                            background-size: 200% 100%;
                                            animation: shimmer 1.5s infinite linear;
                                        }
                                    `}</style>
                                    <div className="space-y-2">
                                        <div className="w-24 h-4 rounded animate-shimmer-dark"></div>
                                        <div className="w-32 h-3 rounded animate-shimmer-dark"></div>
                                    </div>
                                    <div className="space-y-2">
                                        <div className="w-24 h-4 rounded animate-shimmer-dark"></div>
                                        <div className="w-40 h-3 rounded animate-shimmer-dark"></div>
                                    </div>
                                </div>
                            ) : (
                                <>
                                    <div>
                                        <p className="font-semibold text-light mb-2">WhatsApp Call</p>
                                        <div className="space-y-3">
                                            {phonesArray.length > 0 ? (
                                                phonesArray.map((phone, idx) => (
                                                    <a key={idx} href={`https://wa.me/${phone.number.replace(/[^0-9]/g, '')}`} target="_blank" rel="noopener noreferrer" className="hover:text-primary transition-colors block group">
                                                        <p className="font-medium text-gray-300 group-hover:text-primary transition-colors">{phone.number}</p>
                                                        {phone.label && <span className="text-[11px] text-gray-400 block mt-0.5 leading-none">{phone.label}</span>}
                                                    </a>
                                                ))
                                            ) : (
                                                <a href="https://wa.me/441234567890" target="_blank" rel="noopener noreferrer" className="hover:text-primary transition-colors block">
                                                    <p className="text-gray-300 hover:text-primary">+44 123-456-7890</p>
                                                </a>
                                            )}
                                        </div>
                                    </div>
                                    <div>
                                        <p className="font-semibold text-light mb-1">Email Address</p>
                                        <a href={`mailto:${supportData?.emailAddress || 'Contact@stayprime.net'}`} className="hover:text-primary transition-colors block">
                                            <p>{supportData?.emailAddress || 'Contact@stayprime.net'}</p>
                                        </a>
                                    </div>
                                </>
                            )}
                        </div>
                    </div>
                </div>

                {/* Divider & Copyright */}
                <div className="border-t border-gray-800/50 py-4 text-center text-sm text-gray-400">
                    <p>Copyright {new Date().getFullYear()}@stayprime.net</p>
                </div>
            </div>
        </footer>
    );
};

export default Footer;
