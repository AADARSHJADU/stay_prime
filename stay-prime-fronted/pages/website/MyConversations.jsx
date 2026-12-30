import React, { useState, useEffect, useRef, useCallback } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import {
  Search, Send, Paperclip, X, ArrowLeft,
  CheckCheck, Check, Loader2, RefreshCw,
  AlertCircle, MessageSquare, FileText, Image as ImageIcon,
  ChevronDown, Building2,
  Home, Lock, ChevronRight,
} from 'lucide-react';
import enquiryService from '../../api/services/enquiryService';
import subscriptionService from '../../api/services/subscriptionService';
import useAuth from '../../hooks/useAuth';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';
import { getSocket } from '../../api/services/socket';
import { ROUTES } from '../../routes/routeConstants';

/* ───── constants ───── */
const CONV_LIMIT = 20;
const MSG_LIMIT = 30;

const SecureAttachment = ({ message, enquiryId, isMine }) => {
  const [url, setUrl] = useState(null);
  useEffect(() => {
    let active = true;
    let objectUrl;
    enquiryService.getAttachment(enquiryId, message.id).then((blob) => {
      if (!active) return;
      objectUrl = URL.createObjectURL(blob);
      setUrl(objectUrl);
    }).catch(() => {});
    return () => { active = false; if (objectUrl) URL.revokeObjectURL(objectUrl); };
  }, [enquiryId, message.id]);
  if (!url) return <span className="text-xs text-gray-500 p-2">Loading attachment...</span>;
  if (message.attachmentType === 'image') {
    return <a href={url} target="_blank" rel="noreferrer"><img src={url} alt="Message attachment" className="max-w-[240px] max-h-56 object-cover rounded-xl" /></a>;
  }
  return <a href={url} download className={`flex items-center gap-3 px-4 py-3 rounded-xl ${isMine ? 'bg-primary text-white' : 'bg-white text-gray-700'}`}><FileText size={18} /><span>Download document</span></a>;
};

const STATUS_CFG = {
  open: { label: 'Active', dot: 'bg-emerald-400', badge: 'bg-emerald-100 text-emerald-700 border-emerald-200' },
  resolved: { label: 'Resolved', dot: 'bg-blue-400', badge: 'bg-blue-100 text-blue-700 border-blue-200' },
  closed: { label: 'Closed', dot: 'bg-gray-300', badge: 'bg-gray-100 text-gray-500 border-gray-200' },
};

/* ───── helpers ───── */
const resolveImg = (url) => {
  if (!url) return dummyPic;
  if (url.startsWith('http')) return url;
  // Backend stores paths like /uploads/chat_attachments/file.jpg
  // config.uploadsUrl already ends with /uploads — strip the prefix to avoid doubling
  if (url.startsWith('/uploads')) {
    return `${config.uploadsUrl}${url.replace('/uploads', '')}`;
  }
  return `${config.uploadsUrl}/${url}`;
};

const formatListTime = (date) => {
  if (!date) return '';
  const d = new Date(date);
  const now = new Date();
  const diff = now - d;
  if (diff < 60000) return 'now';
  if (diff < 3600000) return `${Math.floor(diff / 60000)}m`;
  if (diff < 86400000) return d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  if (diff < 604800000) return d.toLocaleDateString([], { weekday: 'short' });
  return d.toLocaleDateString([], { day: '2-digit', month: 'short' });
};

const formatMsgTime = (date) =>
  date ? new Date(date).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '';

const formatDateSep = (date) => {
  const d = new Date(date);
  const now = new Date();
  const diff = now - d;
  if (diff < 86400000 && d.getDate() === now.getDate()) return 'Today';
  if (diff < 172800000) return 'Yesterday';
  return d.toLocaleDateString([], { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
};

/* ───── skeleton components ───── */
const ConvoSkeleton = () => (
  <div className="divide-y divide-gray-100/60">
    {[...Array(8)].map((_, i) => (
      <div key={i} className="flex items-center gap-3 px-4 py-3.5 animate-pulse">
        <div className="w-12 h-12 rounded-full bg-gray-200 shrink-0" />
        <div className="flex-1 space-y-2">
          <div className="flex justify-between">
            <div className="h-3.5 bg-gray-200 rounded w-32" />
            <div className="h-3 bg-gray-100 rounded w-10" />
          </div>
          <div className="h-3 bg-gray-100 rounded w-48" />
        </div>
      </div>
    ))}
  </div>
);

const MsgSkeleton = () => (
  <div className="flex flex-col gap-3 p-6">
    {[false, true, false, false, true].map((mine, i) => (
      <div key={i} className={`flex ${mine ? 'justify-end' : 'justify-start'} animate-pulse`}>
        <div className={`rounded-2xl h-9 ${mine ? 'bg-primary/20 w-44' : 'bg-white w-52 shadow-sm'}`} />
      </div>
    ))}
  </div>
);

/* ═══════════════════════════════════════════════════
   MAIN COMPONENT
═══════════════════════════════════════════════════ */
const MyConversations = () => {
  const [searchParams] = useSearchParams();
  const requestedEnquiryId = searchParams.get('enquiry');
  const { user } = useAuth();
  const myId = user?.id;
  const isLandlord = user?.role === 'landlord' || user?.role === 'LANDLORD';

  // Fetch User's Active Subscription Plan to unlock conversations
  const { data: activeSubRes, isLoading: subLoading } = useQuery({
    queryKey: ['myActiveSubscription', myId],
    queryFn: async () => {
      if (!myId) return null;
      try {
        const res = await subscriptionService.getMyActiveSubscription();
        return res?.data || null;
      } catch (e) {
        return null;
      }
    },
    enabled: !!myId && !isLandlord,
    staleTime: 5 * 60 * 1000,
  });

  const hasActivePlan = isLandlord || Boolean(
    activeSubRes && (activeSubRes.status === 'ACTIVE' || activeSubRes.status === 'active')
  );

  /* conversations */
  const [convs, setConvs] = useState([]);
  const [convPage, setConvPage] = useState(1);
  const [convHasMore, setConvHasMore] = useState(true);
  const [convLoading, setConvLoading] = useState(true);
  const [convMore, setConvMore] = useState(false);
  const [convError, setConvError] = useState(null);
  const [search, setSearch] = useState('');

  /* selected chat */
  const [sel, setSel] = useState(null);
  const [msgs, setMsgs] = useState([]);
  const [msgPage, setMsgPage] = useState(1);
  const [msgHasMore, setMsgHasMore] = useState(false);
  const [msgLoading, setMsgLoading] = useState(false);
  const [msgMore, setMsgMore] = useState(false);
  const [chatStatus, setChatStatus] = useState(null);

  /* compose */
  const [text, setText] = useState('');
  const [file, setFile] = useState(null);
  const [sending, setSending] = useState(false);

  /* status dropdown */
  const [statusMenu, setStatusMenu] = useState(false);
  const [statusBusy, setStatusBusy] = useState(false);

  /* mobile */
  const [showChat, setShowChat] = useState(false);

  /* refs */
  const bottomRef = useRef(null);
  const topSentRef = useRef(null);
  const convSentRef = useRef(null);
  const msgContRef = useRef(null);
  const fileRef = useRef(null);
  const textRef = useRef(null);
  const socketRef = useRef(null);
  const fetchingConvs = useRef(false);
  const fetchingMsgs = useRef(false);

  /* ── sort helper ── */
  const sortConvs = (arr) =>
    [...arr].sort((a, b) => {
      const tA = a.latestMessage ? +new Date(a.latestMessage.createdAt) : +new Date(a.updatedAt);
      const tB = b.latestMessage ? +new Date(b.latestMessage.createdAt) : +new Date(b.updatedAt);
      return tB - tA;
    });

  /* ══════ FETCH CONVERSATIONS ══════ */
  const fetchConvs = useCallback(async (page, replace = false) => {
    if (fetchingConvs.current) return;
    fetchingConvs.current = true;
    if (page === 1) { setConvLoading(true); setConvError(null); }
    else setConvMore(true);
    try {
      const res = await enquiryService.getConversations({ page, limit: CONV_LIMIT });
      const items = res.data?.items || [];
      const pag = res.data?.pagination || {};
      setConvs((p) => replace || page === 1 ? items : [...p, ...items]);
      setConvHasMore((pag.currentPage || page) < (pag.totalPages || 1));
      setConvPage(page);
    } catch { setConvError('Could not load conversations.'); }
    finally {
      setConvLoading(false);
      setConvMore(false);
      fetchingConvs.current = false;
    }
  }, []);

  useEffect(() => { fetchConvs(1, true); }, [fetchConvs]);

  useEffect(() => {
    if (!requestedEnquiryId) return;
    let active = true;
    enquiryService.getConversations({ enquiryId: requestedEnquiryId, limit: 1 }).then((res) => {
      const conversation = res.data?.items?.[0];
      if (!active || !conversation) return;
      setConvs((previous) => previous.some((item) => item.id === conversation.id) ? previous : [conversation, ...previous]);
      setSel(conversation);
      setShowChat(true);
    }).catch(() => {});
    return () => { active = false; };
  }, [requestedEnquiryId]);

  /* conv sentinel observer */
  useEffect(() => {
    const el = convSentRef.current;
    if (!el) return;
    const obs = new IntersectionObserver(([e]) => {
      if (e.isIntersecting && convHasMore && !convMore && !convLoading)
        fetchConvs(convPage + 1);
    }, { threshold: 0.1 });
    obs.observe(el);
    return () => obs.disconnect();
  }, [convHasMore, convMore, convLoading, convPage, fetchConvs]);

  /* ══════ FETCH MESSAGES ══════ */
  const fetchMsgs = useCallback(async (enquiryId, page = 1, prepend = false) => {
    if (fetchingMsgs.current) return;
    fetchingMsgs.current = true;
    if (page === 1) setMsgLoading(true);
    else setMsgMore(true);
    const prevH = msgContRef.current?.scrollHeight || 0;
    try {
      const res = await enquiryService.getMessages(enquiryId, { page, limit: MSG_LIMIT });
      const data = res.data;
      const incoming = (data?.items || []).reverse();
      const pag = data?.pagination || {};
      if (prepend) {
        setMsgs((p) => [...incoming, ...p]);
        requestAnimationFrame(() => {
          if (msgContRef.current)
            msgContRef.current.scrollTop = msgContRef.current.scrollHeight - prevH;
        });
      } else {
        setMsgs(incoming);
        setTimeout(() => { if (msgContRef.current) msgContRef.current.scrollTop = msgContRef.current.scrollHeight; }, 100);
      }
      setChatStatus(data?.status || null);
      setMsgHasMore((pag.currentPage || page) < (pag.totalPages || 1));
      setMsgPage(page);
    } catch { /* swallow */ }
    finally {
      setMsgLoading(false);
      setMsgMore(false);
      fetchingMsgs.current = false;
    }
  }, []);

  useEffect(() => {
    if (!sel) return;
    setMsgs([]); setMsgPage(1); setMsgHasMore(false);
    fetchingMsgs.current = false;
    fetchMsgs(sel.id, 1, false);
    setConvs((p) => p.map((c) => c.id === sel.id ? { ...c, unreadCount: 0 } : c));
  }, [sel, fetchMsgs]);

  /* msg top sentinel observer */
  useEffect(() => {
    const el = topSentRef.current;
    if (!el) return;
    const obs = new IntersectionObserver(([e]) => {
      if (e.isIntersecting && msgHasMore && !msgMore && !msgLoading && sel)
        fetchMsgs(sel.id, msgPage + 1, true);
    }, { threshold: 0.1, root: msgContRef.current });
    obs.observe(el);
    return () => obs.disconnect();
  }, [msgHasMore, msgMore, msgLoading, msgPage, sel, fetchMsgs]);

  /* ══════ SOCKET ══════ */
  useEffect(() => {
    socketRef.current = getSocket();
    const s = socketRef.current;

    const onNewMsg = (msg) => {
      if (!msg) return;
      const targetEnquiryId = String(msg.enquiryId);

      setSel((cur) => {
        if (cur && String(cur.id) === targetEnquiryId) {
          setMsgs((p) => {
            if (p.some((m) => String(m.id) === String(msg.id))) return p;
            return [...p, msg];
          });
          setTimeout(() => { if (msgContRef.current) msgContRef.current.scrollTop = msgContRef.current.scrollHeight; }, 80);
        }
        return cur;
      });

      setConvs((p) =>
        sortConvs(
          p.map((c) => {
            if (String(c.id) !== targetEnquiryId) return c;
            return {
              ...c,
              latestMessage: msg,
              unreadCount: String(msg.senderId) !== String(myId) ? (c.unreadCount || 0) + 1 : c.unreadCount,
            };
          })
        )
      );
    };

    const onNewEnquiry = () => fetchConvs(1, true);

    const onStatusUpdated = (updatedEnquiry) => {
      if (!updatedEnquiry) return;
      const targetEnquiryId = String(updatedEnquiry.id);

      setSel((cur) => {
        if (cur && String(cur.id) === targetEnquiryId) {
          setChatStatus(updatedEnquiry.status);
          return { ...cur, status: updatedEnquiry.status };
        }
        return cur;
      });

      setConvs((p) =>
        p.map((c) => (String(c.id) === targetEnquiryId ? { ...c, status: updatedEnquiry.status } : c))
      );
    };

    s.on('new_message', onNewMsg);
    s.on('new_enquiry', onNewEnquiry);
    s.on('enquiry_status_updated', onStatusUpdated);

    return () => {
      s.off('new_message', onNewMsg);
      s.off('new_enquiry', onNewEnquiry);
      s.off('enquiry_status_updated', onStatusUpdated);
    };
  }, [myId, fetchConvs]);

  // Auto-join socket rooms for all loaded conversations and re-join on reconnect
  useEffect(() => {
    const s = socketRef.current;
    if (!s) return;

    const joinAllRooms = () => {
      if (convs.length) {
        convs.forEach((c) => {
          if (c?.id) s.emit('join_enquiry', { enquiryId: c.id });
        });
      }
      if (sel?.id) {
        s.emit('join_enquiry', { enquiryId: sel.id });
      }
    };

    joinAllRooms();
    s.on('connect', joinAllRooms);

    const currentEnquiryId = sel?.id;
    return () => {
      s.off('connect', joinAllRooms);
      if (currentEnquiryId) {
        s.emit('leave_enquiry', { enquiryId: currentEnquiryId });
      }
    };
  }, [convs, sel?.id]);

  /* ══════ SEND ══════ */
  const handleSend = async () => {
    if ((!text.trim() && !file) || !sel) return;
    setSending(true);
    try {
      const fd = new FormData();
      if (text.trim()) fd.append('content', text.trim());
      if (file) fd.append('chat_attachment', file);
      const res = await enquiryService.sendMessage(sel.id, fd);
      const nm = res.data;
      setMsgs((p) => {
        if (p.some((m) => m.id === nm.id)) return p;
        return [...p, nm];
      });
      setConvs((p) => sortConvs(p.map((c) => c.id === sel.id ? { ...c, latestMessage: nm } : c)));
      setText(''); setFile(null);
      if (fileRef.current) fileRef.current.value = '';
      if (textRef.current) textRef.current.style.height = 'auto';
      setTimeout(() => { if (msgContRef.current) msgContRef.current.scrollTop = msgContRef.current.scrollHeight; }, 80);
    } catch { /* swallow */ } finally { setSending(false); }
  };

  const onKey = (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); handleSend(); } };

  /* ══════ STATUS ══════ */
  const changeStatus = async (newStatus) => {
    if (!sel) return;
    setStatusBusy(true); setStatusMenu(false);
    try {
      await enquiryService.changeStatus(sel.id, newStatus);
      setChatStatus(newStatus);
      setSel((s) => ({ ...s, status: newStatus }));
      setConvs((p) => p.map((c) => c.id === sel.id ? { ...c, status: newStatus } : c));
    } catch { /* swallow */ } finally { setStatusBusy(false); }
  };

  /* ── derived ── */
  const filtered = convs.filter((c) => {
    const q = search.toLowerCase();
    return (
      c.interlocutor?.name?.toLowerCase().includes(q) ||
      c.listing?.title?.toLowerCase().includes(q) ||
      c.latestMessage?.content?.toLowerCase().includes(q)
    );
  });

  const curStatus = chatStatus || sel?.status || 'open';
  const isClosed = curStatus === 'closed' || curStatus === 'resolved';
  const statusInfo = STATUS_CFG[curStatus] || STATUS_CFG.open;

  /* ══════════════════════════════════════
     RENDER
  ══════════════════════════════════════ */
  return (
    <>
      {/* Hide scrollbars globally for this page's scrollable areas */}
      <style>{`
      .hide-scrollbar::-webkit-scrollbar { display: none; }
    `}</style>
      {/* Full viewport below header. Header ~65px. Use dvh for mobile URL bar shrink */}
      <div
        className="relative mx-3 my-3 sm:mx-5 sm:my-5 lg:mx-auto lg:max-w-[1400px] bg-[#f0f2f5] h-[calc(100dvh-89px)] sm:h-[calc(100dvh-105px)] overflow-hidden rounded-xl border border-gray-200 shadow-sm font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-bold]:font-semibold"
      >
        <div className={`flex w-full h-full transition-all duration-300 ${!subLoading && !hasActivePlan && sel && sel.listing?.purpose !== 'sale' ? 'blur-md select-none pointer-events-none' : ''}`}>
        {/* ══════════ LEFT SIDEBAR ══════════ */}
        <div
          className={`
          flex flex-col bg-white border-r border-gray-200 shrink-0
          w-full md:w-[360px] lg:w-[400px]
          ${showChat ? 'hidden md:flex' : 'flex'}
        `}
        >
          {/* Sidebar header */}
          <div className="px-4 pt-4 pb-3 bg-white border-b border-gray-100">
            <div className="flex items-center justify-between mb-3">
              <h1 className="text-[17px] font-extrabold text-gray-900">Messages</h1>
              <button
                onClick={() => fetchConvs(1, true)}
                className="w-8 h-8 flex items-center justify-center rounded-full hover:bg-gray-100 text-gray-500 transition-colors"
                title="Refresh"
              >
                <RefreshCw size={15} className={convLoading ? 'animate-spin' : ''} />
              </button>
            </div>
            {/* Search bar */}
            <div className="relative">
              <Search size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" />
              <input
                type="text"
                placeholder="Search"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full bg-[#f0f2f5] rounded-full pl-10 pr-4 py-2 text-[13.5px] text-gray-800 placeholder-gray-400
                focus:outline-none focus:ring-2 focus:ring-primary/25 transition"
              />
            </div>
          </div>

          {/* Conversation list */}
          <div className="flex-1 overflow-y-auto hide-scrollbar">
            {convLoading ? (
              <ConvoSkeleton />
            ) : convError ? (
              <div className="flex flex-col items-center justify-center h-full p-8 text-center">
                <AlertCircle size={32} className="text-red-400 mb-3" />
                <p className="text-sm text-gray-500 mb-3">{convError}</p>
                <button onClick={() => fetchConvs(1, true)} className="px-4 py-1.5 bg-primary text-white text-sm font-semibold rounded-full">Retry</button>
              </div>
            ) : filtered.length === 0 ? (
              <div className="flex flex-col items-center justify-center h-full p-8 text-center">
                <div className="w-20 h-20 bg-gray-100 rounded-full flex items-center justify-center mb-4">
                  <MessageSquare size={32} className="text-gray-300" />
                </div>
                <p className="text-sm font-semibold text-gray-500">No conversations</p>
                <p className="text-xs text-gray-400 mt-1">Enquiries from tenants will show here</p>
              </div>
            ) : (
              <div>
                {filtered.map((conv) => {
                  const isActive = sel?.id === conv.id;
                  const hasUnread = conv.unreadCount > 0;
                  const preview = conv.latestMessage
                    ? (conv.latestMessage.senderId === myId ? '✓ ' : '') +
                    (conv.latestMessage.content || (conv.latestMessage.attachmentType === 'image' ? '📷 Photo' : '📎 Document'))
                    : 'No messages yet';

                  return (
                    <button
                      key={conv.id}
                      onClick={() => { setSel(conv); setShowChat(true); }}
                      className={`w-full text-left flex items-center gap-3 px-4 py-3.5 transition-colors
                      ${isActive ? 'bg-primary/8' : 'hover:bg-gray-50'}
                      border-b border-gray-100/70`}
                    >
                      {/* Avatar */}
                      <div className="relative shrink-0">
                        <img
                          src={resolveImg(conv.interlocutor?.profilePicUrl)}
                          alt={conv.interlocutor?.name}
                          onError={(e) => { e.target.src = dummyPic; }}
                          className="w-12 h-12 rounded-full object-cover"
                        />
                      </div>

                      {/* Content */}
                      <div className="flex-1 min-w-0">
                        <div className="flex items-baseline justify-between gap-2">
                          <span className={`text-[14px] truncate ${hasUnread ? 'font-extrabold text-gray-900' : 'font-semibold text-gray-800'}`}>
                            {conv.interlocutor?.name || 'Unknown'}
                          </span>
                          <span className={`text-[11px] shrink-0 ${hasUnread ? 'text-primary font-semibold' : 'text-gray-400'}`}>
                            {formatListTime(conv.latestMessage?.createdAt || conv.updatedAt)}
                          </span>
                        </div>
                        <div className="flex items-center justify-between gap-2 mt-0.5">
                          <p className={`text-[12.5px] truncate ${hasUnread ? 'text-gray-700' : 'text-gray-400'}`}>
                            {preview}
                          </p>
                          {hasUnread && (
                            <span className="bg-primary text-white text-[10px] font-extrabold min-w-[19px] h-[19px] rounded-full flex items-center justify-center px-1 shrink-0">
                              {conv.unreadCount > 99 ? '99+' : conv.unreadCount}
                            </span>
                          )}
                        </div>
                        {/* Property pill */}
                        <div className="flex items-center gap-1 mt-1">
                          <Home size={10} className="text-gray-300 shrink-0" />
                          <span className="text-[11px] text-gray-400 truncate">{conv.listing?.title || 'Property'}</span>
                        </div>
                      </div>
                    </button>
                  );
                })}

                {/* Infinite scroll sentinel */}
                <div ref={convSentRef} className="flex justify-center py-3">
                  {convMore && <Loader2 size={18} className="text-primary animate-spin" />}
                </div>
              </div>
            )}
          </div>
        </div>

        {/* ══════════ RIGHT: CHAT PANEL ══════════ */}
        <div className={`flex-1 flex flex-col min-w-0 ${!showChat ? 'hidden md:flex' : 'flex'}`}>
          {!sel ? (
            /* Empty state */
            <div className="flex-1 flex flex-col items-center justify-center bg-[#f0f2f5] gap-4">
              <div
                className="w-40 h-40 rounded-full bg-white shadow-sm flex items-center justify-center"
                style={{ border: '1px solid #e9edef' }}
              >
                <MessageSquare size={56} className="text-primary/30" strokeWidth={1.5} />
              </div>
              <div className="text-center">
                <h2 className="text-2xl font-bold text-gray-700">StayPrime Web</h2>
                <p className="text-sm text-gray-400 mt-1 max-w-xs">
                  Send and receive messages and enquiry chats with your tenants.
                </p>
              </div>
              <div className="flex items-center gap-2 text-xs text-gray-400 mt-2">
                <span className="w-1.5 h-1.5 bg-emerald-400 rounded-full animate-pulse" />
                End-to-end enquiry management
              </div>
            </div>
          ) : (
            <>
              {/* ── Chat header bar ── */}
              <div
                className="bg-[#f0f2f5] border-b border-gray-200 px-4 py-2.5 flex items-center gap-3 shrink-0"
                style={{ minHeight: '60px' }}
              >
                {/* Back (mobile) */}
                <button
                  onClick={() => setShowChat(false)}
                  className="md:hidden p-1.5 rounded-full hover:bg-gray-200 text-gray-600 transition-colors shrink-0"
                >
                  <ArrowLeft size={20} />
                </button>

                {/* Avatar */}
                <div className="relative shrink-0">
                  <img
                    src={resolveImg(sel.listing?.purpose === 'sale' ? sel.listing?.image : sel.interlocutor?.profilePicUrl)}
                    alt={sel.listing?.purpose === 'sale' ? sel.listing?.title : sel.interlocutor?.name}
                    onError={(e) => { e.target.src = dummyPic; }}
                    className="w-10 h-10 rounded-full object-cover"
                  />
                </div>

                {/* Name + property title */}
                <div className="flex-1 min-w-0">
                  <p className="text-[15px] font-extrabold text-gray-900 truncate leading-tight">
                    {sel.interlocutor?.name || 'Unknown'}
                  </p>
                  <div className="flex items-center gap-1.5 mt-0.5">
                    <Building2 size={11} className="text-gray-400 shrink-0" />
                    <span className="text-[11px] text-gray-600 truncate font-semibold">{sel.listing?.title || 'Property'}</span>
                    <span className="text-gray-300">·</span>
                    <span className="text-[10.5px] text-gray-400 shrink-0 font-medium">Enquiry #{sel.id}</span>
                  </div>
                  {sel.listing?.purpose === 'sale' && (
                    <p className="text-xs text-gray-600 truncate">{sel.listing.currency} {Number(sel.listing.salePrice).toLocaleString()} · {[sel.listing.city, sel.listing.state, sel.listing.country].filter(Boolean).join(', ')} · {sel.listing.listingId}</p>
                  )}
                </div>

                {/* Action buttons - Status change dropdown (Visible ONLY to Landlord) */}
                {isLandlord && (
                  <div className="flex items-center gap-1 shrink-0">
                    <div className="relative">
                      <button
                        onClick={() => curStatus !== 'closed' && setStatusMenu((p) => !p)}
                        disabled={statusBusy || curStatus === 'closed'}
                        title={curStatus === 'closed' ? 'Enquiry is closed and cannot be reopened' : 'Change status'}
                        className={`flex items-center gap-1.5 px-3 py-1.5 rounded-full text-[12px] font-bold border shadow-xs transition-colors
                          ${curStatus === 'closed'
                            ? 'bg-gray-100 border-gray-200 text-gray-400 cursor-not-allowed'
                            : 'bg-white border-gray-200 hover:bg-gray-50 text-gray-700'
                          }`}
                      >
                        {statusBusy
                          ? <RefreshCw size={11} className="animate-spin" />
                          : <span className={`w-1.5 h-1.5 rounded-full ${statusInfo.dot}`} />
                        }
                        {statusInfo.label}
                        {curStatus !== 'closed' && (
                          <ChevronDown size={11} className={statusMenu ? 'rotate-180 transition-transform' : 'transition-transform'} />
                        )}
                      </button>
                      {statusMenu && curStatus !== 'closed' && (
                        <div className="absolute right-0 top-full mt-1 bg-white border border-gray-200 rounded-2xl shadow-xl z-40 w-40 py-2 overflow-hidden">
                          {Object.entries(STATUS_CFG).map(([key, cfg]) => (
                            <button
                              key={key}
                              onClick={() => changeStatus(key)}
                              className={`w-full text-left px-4 py-2.5 text-[12.5px] font-semibold flex items-center gap-2.5 hover:bg-gray-50 transition-colors
                                ${curStatus === key ? 'text-primary' : 'text-gray-700'}`}
                            >
                              <span className={`w-2 h-2 rounded-full ${cfg.dot}`} />
                              {cfg.label}
                            </button>
                          ))}
                        </div>
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* ── Messages area ── */}
              <div
                ref={msgContRef}
                className="flex-1 overflow-y-auto px-4 py-3 hide-scrollbar"
                style={{
                  backgroundImage: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='300' height='300'%3E%3Cfilter id='noise'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.65' numOctaves='3' stitchTiles='stitch'/%3E%3CfeColorMatrix type='saturate' values='0'/%3E%3C/filter%3E%3Crect width='300' height='300' filter='url(%23noise)' opacity='0.03'/%3E%3C/svg%3E")`,
                  backgroundColor: '#efeae2',
                  scrollbarWidth: 'none',
                  msOverflowStyle: 'none',
                }}
              >
                {/* Top sentinel (load older messages) */}
                <div ref={topSentRef} className="flex justify-center mb-2 h-7">
                  {msgMore && <Loader2 size={16} className="text-gray-500 animate-spin" />}
                  {!msgMore && msgHasMore && (
                    <span className="text-[11px] bg-white/70 backdrop-blur px-3 py-1 rounded-full text-gray-500 shadow-xs">
                      Scroll up for older messages
                    </span>
                  )}
                </div>

                {/* Content */}
                {msgLoading && msgs.length === 0 ? (
                  <MsgSkeleton />
                ) : msgs.length === 0 ? (
                  <div className="flex flex-col items-center justify-center h-full gap-3 py-16">
                    <div className="bg-white/80 px-5 py-3 rounded-2xl shadow-xs text-center">
                      <p className="text-sm text-gray-500 font-medium">No messages yet</p>
                      <p className="text-xs text-gray-400 mt-0.5">Start the conversation below</p>
                    </div>
                  </div>
                ) : (
                  <div className="space-y-0.5">
                    {msgs.map((msg, idx) => {
                      const isMine = msg.senderId === myId;
                      const prev = msgs[idx - 1];
                      const next = msgs[idx + 1];
                      const showDate = !prev || new Date(msg.createdAt).toDateString() !== new Date(prev.createdAt).toDateString();
                      const isFirst = !prev || prev.senderId !== msg.senderId || showDate;
                      const isLast = !next || next.senderId !== msg.senderId ||
                        new Date(msg.createdAt).toDateString() !== new Date(next.createdAt).toDateString();

                      return (
                        <React.Fragment key={msg.id || idx}>
                          {/* Date separator */}
                          {showDate && (
                            <div className="flex items-center justify-center my-4">
                              <span className="bg-white/80 backdrop-blur text-gray-500 text-[11px] font-semibold px-3 py-1 rounded-full shadow-xs">
                                {formatDateSep(msg.createdAt)}
                              </span>
                            </div>
                          )}

                          {/* Message row */}
                          <div className={`flex items-end gap-1.5 ${isMine ? 'justify-end' : 'justify-start'} ${isFirst ? 'mt-3' : 'mt-0.5'}`}>
                            {/* Avatar for other person (only on last message in group) */}
                            {!isMine && (
                              <div className="w-7 shrink-0 self-end mb-1">
                                {isLast && (
                                  <img
                                    src={resolveImg(sel.interlocutor?.profilePicUrl)}
                                    alt=""
                                    onError={(e) => { e.target.src = dummyPic; }}
                                    className="w-7 h-7 rounded-full object-cover"
                                  />
                                )}
                              </div>
                            )}

                            {/* Bubble */}
                            <div className={`max-w-[82%] sm:max-w-[72%] md:max-w-[65%] flex flex-col ${isMine ? 'items-end' : 'items-start'}`}>
                              {msg.attachmentUrl && <SecureAttachment message={msg} enquiryId={sel.id} isMine={isMine} />}

                              {/* Text bubble */}
                              {msg.content && (
                                <div
                                  className={`
                                  relative px-3 py-2 shadow-sm
                                  ${isMine
                                      ? 'bg-primary text-white'
                                      : 'bg-white text-gray-800'
                                    }
                                  ${isMine
                                      ? isLast
                                        ? 'rounded-t-2xl rounded-bl-2xl rounded-br-sm'
                                        : 'rounded-2xl rounded-br-sm'
                                      : isLast
                                        ? 'rounded-t-2xl rounded-br-2xl rounded-bl-sm'
                                        : 'rounded-2xl rounded-bl-sm'
                                    }
                                `}
                                >
                                  {/* Tail (only on last message of group) */}
                                  {isLast && isMine && (
                                    <svg
                                      className="absolute -bottom-[1px] -right-[7px] text-primary"
                                      width="8" height="13" viewBox="0 0 8 13"
                                    >
                                      <path d="M5.188 1 0 12.5V1h5.188Z" fill="currentColor" />
                                    </svg>
                                  )}
                                  {isLast && !isMine && (
                                    <svg
                                      className="absolute -bottom-[1px] -left-[7px] text-white"
                                      width="8" height="13" viewBox="0 0 8 13"
                                    >
                                      <path d="M2.812 1 8 12.5V1H2.812Z" fill="currentColor" />
                                    </svg>
                                  )}

                                  <p className="text-[13.5px] leading-relaxed whitespace-pre-wrap break-words">{msg.content}</p>

                                  {/* Time + read receipt (inside bubble, right-aligned) */}
                                  <div className={`flex items-center gap-1 justify-end mt-0.5 -mb-0.5`}>
                                    <span className={`text-[10px] ${isMine ? 'text-white/70' : 'text-gray-400'}`}>
                                      {formatMsgTime(msg.createdAt)}
                                    </span>
                                    {isMine && (
                                      msg.isRead
                                        ? <CheckCheck size={13} className="text-white/90" />
                                        : <Check size={13} className="text-white/60" />
                                    )}
                                  </div>
                                </div>
                              )}

                              {/* Standalone time (for attachment-only messages) */}
                              {!msg.content && (msg.attachmentUrl) && (
                                <div className={`flex items-center gap-1 mt-0.5 ${isMine ? 'justify-end' : 'justify-start'}`}>
                                  <span className="text-[10px] text-gray-400">{formatMsgTime(msg.createdAt)}</span>
                                  {isMine && (
                                    msg.isRead
                                      ? <CheckCheck size={11} className="text-primary" />
                                      : <Check size={11} className="text-gray-400" />
                                  )}
                                </div>
                              )}
                            </div>

                            {/* Spacer for own (no avatar on right) */}
                            {isMine && <div className="w-2 shrink-0" />}
                          </div>
                        </React.Fragment>
                      );
                    })}
                    <div ref={bottomRef} className="h-1" />
                  </div>
                )}
              </div>

              {/* ── Compose bar ── */}
              {isClosed ? (
                <div className="bg-[#f0f2f5] border-t border-gray-200 px-3 sm:px-4 py-2.5 sm:py-3 text-center shrink-0">
                  <p className="text-[11.5px] sm:text-[12.5px] text-amber-700 bg-amber-50 border border-amber-200 rounded-full px-3.5 sm:px-4 py-1.5 sm:py-2 font-semibold inline-flex items-center gap-1.5 sm:gap-2 max-w-full truncate">
                    <AlertCircle size={13} className="shrink-0" />
                    <span>This enquiry is {curStatus}. Messaging is disabled.</span>
                  </p>
                </div>
              ) : (
                <div className="bg-[#f0f2f5] px-2 sm:px-3 py-2 sm:py-2.5 shrink-0 border-t border-gray-200">
                  {/* File preview */}
                  {file && (
                    <div className="flex items-center gap-2 mb-2 bg-white rounded-2xl px-3 py-2 shadow-xs border border-gray-100">
                      {file.type.startsWith('image/') ? (
                        <ImageIcon size={15} className="text-primary shrink-0" />
                      ) : (
                        <FileText size={15} className="text-blue-500 shrink-0" />
                      )}
                      <span className="text-[12px] sm:text-[12.5px] text-gray-700 font-medium truncate flex-1">{file.name}</span>
                      <button
                        onClick={() => { setFile(null); if (fileRef.current) fileRef.current.value = ''; }}
                        className="w-5 h-5 flex items-center justify-center rounded-full bg-gray-200 hover:bg-red-100 hover:text-red-500 transition-colors text-gray-500 shrink-0"
                      >
                        <X size={11} />
                      </button>
                    </div>
                  )}

                  <div className="flex items-end gap-1.5 sm:gap-2">
                    {/* Attach */}
                    <button
                      onClick={() => fileRef.current?.click()}
                      className="w-9 h-9 sm:w-10 sm:h-10 flex items-center justify-center rounded-full bg-white hover:bg-gray-100 text-gray-500 transition-colors shadow-xs shrink-0"
                      title="Attach file"
                    >
                      <Paperclip className="w-4 h-4 sm:w-[18px] sm:h-[18px]" />
                    </button>
                    <input
                      ref={fileRef}
                      type="file"
                      className="hidden"
                      accept="image/*,.pdf,.doc,.docx"
                      onChange={(e) => setFile(e.target.files[0] || null)}
                    />

                    {/* Textarea */}
                    <div className="flex-1 bg-white rounded-2xl shadow-xs border border-gray-100 px-3 sm:px-4 py-2 sm:py-2.5 flex items-end gap-2">
                      <textarea
                        ref={textRef}
                        value={text}
                        onChange={(e) => {
                          setText(e.target.value);
                          e.target.style.height = 'auto';
                          e.target.style.height = Math.min(e.target.scrollHeight, 120) + 'px';
                        }}
                        onKeyDown={onKey}
                        placeholder="Type a message"
                        rows={1}
                        className="flex-1 resize-none bg-transparent text-sm sm:text-[13.5px] text-gray-800 placeholder-gray-400
                        focus:outline-none overflow-y-auto leading-relaxed"
                        style={{ maxHeight: '120px' }}
                      />
                    </div>

                    {/* Send */}
                    <button
                      onClick={handleSend}
                      disabled={sending || (!text.trim() && !file)}
                      className="w-9 h-9 sm:w-10 sm:h-10 flex items-center justify-center rounded-full bg-primary hover:bg-primary/90
                      disabled:bg-gray-300 text-white transition-all shadow-sm shrink-0"
                    >
                      {sending
                        ? <Loader2 className="w-4 h-4 sm:w-4 sm:h-4 animate-spin" />
                        : <Send className="w-4 h-4 sm:w-[17px] sm:h-[17px] translate-x-0.5" />
                      }
                    </button>
                  </div>
                </div>
              )}
            </>
          )}
        </div>

        {/* Status menu overlay */}
        {statusMenu && (
          <div className="fixed inset-0 z-30" onClick={() => setStatusMenu(false)} />
        )}
        </div>

        {/* Lock Overlay when user has no active subscription plan */}
        {!subLoading && !hasActivePlan && sel && sel.listing?.purpose !== 'sale' && (
          <div className="absolute inset-0 bg-white/85 backdrop-blur-md flex flex-col items-center justify-center p-6 text-center z-50">
            <div className="w-16 h-16 bg-blue-50 text-primary rounded-full flex items-center justify-center mb-4 border border-blue-100 shadow-md">
              <Lock size={30} />
            </div>
            <h3 className="font-extrabold text-gray-900 text-xl sm:text-2xl mb-2 tracking-tight">
              Conversations Locked
            </h3>
            <p className="text-gray-600 text-sm font-semibold mb-6 leading-relaxed max-w-md">
              Messaging & conversations are only available with an active membership plan. Purchase or upgrade your plan to unlock direct messaging.
            </p>
            <button
              onClick={() => navigate(ROUTES.Pricing)}
              className="bg-primary text-white font-bold text-sm px-7 py-3.5 rounded-xl shadow-lg hover:bg-blue-700 active:scale-95 transition-all flex items-center gap-2 cursor-pointer"
            >
              Unlock Plan <ChevronRight size={18} />
            </button>
            <button onClick={() => { setSel(null); setShowChat(false); }} className="mt-3 text-sm text-blue-700 underline">Back to conversations</button>
          </div>
        )}
      </div>
    </>
  );
};

export default MyConversations;
