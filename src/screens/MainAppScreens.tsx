import React, { useMemo, useRef, useState } from 'react';
import { BottomNav } from '../components/BottomNav';
import { useApp } from '../context/AppContext';
import type { JobRecord, NotificationRecord, Profile } from '../types/app';

function professionIcon(profession: string): string {
  const lower = profession.toLowerCase();
  if (lower.includes('farm') || lower.includes('field')) return 'fa-seedling';
  if (lower.includes('plumber')) return 'fa-faucet-drip';
  if (lower.includes('carpenter')) return 'fa-hammer';
  if (lower.includes('painter')) return 'fa-paint-roller';
  if (lower.includes('electrician')) return 'fa-bolt';
  if (lower.includes('helper')) return 'fa-people-carry-box';
  return 'fa-helmet-safety';
}

function getJobContactPhone(job: JobRecord | null | undefined): string {
  if (!job) return '';
  if (job.contact_phone && job.contact_phone.trim()) return job.contact_phone.trim();
  if (job.household?.phone && job.household.phone.trim()) return job.household.phone.trim();
  const match = job.description.match(/Contact Phone:\s*([+\d][\d\s-]{6,20})/i);
  return match?.[1]?.trim() || '';
}

function getJobSpaceCategory(job: JobRecord | null | undefined): string {
  if (!job) return 'Home Work';
  if (job.work_category && job.work_category.trim()) return job.work_category.trim();
  const match = job.description.match(/Space Type:\s*([^\n]+)/i);
  return match?.[1]?.trim() || 'Home Work';
}

function formatWorkDateTime(dateStr: string, timeStr: string): string {
  const today = new Date().toISOString().slice(0, 10);
  const dateLabel = !dateStr || dateStr === today ? 'Today' : dateStr;
  if (!timeStr) return dateLabel;
  const [hStr, mStr] = timeStr.split(':');
  const h = Number(hStr);
  if (!Number.isFinite(h)) return `${dateLabel}, ${timeStr}`;
  const suffix = h >= 12 ? 'PM' : 'AM';
  const hour12 = h % 12 === 0 ? 12 : h % 12;
  return `${dateLabel}, ${hour12}:${mStr || '00'} ${suffix}`;
}

const NotificationSheet: React.FC<{
  notifications: NotificationRecord[];
  onClose: () => void;
  onMarkAllRead: () => void;
}> = ({ notifications, onClose, onMarkAllRead }) => (
  <div className="absolute inset-0 z-40 bg-slate-900/50 backdrop-blur-[1px] flex items-end sm:items-center justify-center p-3">
    <div className="bg-white w-full rounded-2xl border border-slate-200 shadow-2xl p-4 max-h-[75%] flex flex-col">
      <div className="flex items-center justify-between pb-3 border-b border-slate-100 mb-3">
        <h3 className="text-sm font-bold text-primaryText">Notifications</h3>
        <div className="flex items-center gap-3">
          {notifications.some((n) => !n.is_read) && (
            <button
              type="button"
              onClick={onMarkAllRead}
              className="text-[11px] font-bold text-emerald-700 hover:underline"
            >
              Mark all read
            </button>
          )}
          <button
            type="button"
            onClick={onClose}
            className="w-7 h-7 rounded-lg bg-slate-100 text-secondaryText flex items-center justify-center"
          >
            <i className="fa-solid fa-xmark text-xs"></i>
          </button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto app-scrollbar space-y-2">
        {notifications.length === 0 ? (
          <p className="text-xs text-secondaryText text-center py-8">No notifications yet.</p>
        ) : (
          notifications.map((n) => (
            <div
              key={n.id}
              className={`p-3 rounded-xl border text-left ${
                n.is_read ? 'bg-slate-50 border-slate-100' : 'bg-softMint border-emerald-200'
              }`}
            >
              <div className="flex items-center justify-between mb-0.5">
                <span className="text-xs font-bold text-primaryText">{n.title}</span>
                <span className="text-[9px] text-secondaryText">
                  {new Date(n.created_at).toLocaleTimeString([], {
                    hour: '2-digit',
                    minute: '2-digit',
                  })}
                </span>
              </div>
              <p className="text-[11px] text-secondaryText">{n.body}</p>
            </div>
          ))
        )}
      </div>
    </div>
  </div>
);

export const WorkerHomeScreen: React.FC = () => {
  const {
    profile,
    jobs,
    notifications,
    unreadMessagesCount,
    unreadNotificationsCount,
    dataLoading,
    setSelectedJobId,
    goToScreen,
    markNotificationsRead,
    handleToggleAvailability,
  } = useApp();

  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('All Jobs');
  const [notifOpen, setNotifOpen] = useState(false);

  const categories = ['All Jobs', 'Home Work', 'Farm Work', 'Mason', 'Plumber', 'Electrician', 'Painter'];

  const openJobs = useMemo(() => {
    return jobs.filter((job) => {
      if (job.status !== 'open') return false;
      const cat = getJobSpaceCategory(job).toLowerCase();
      const matchesCat =
        selectedCategory === 'All Jobs' ||
        job.profession.toLowerCase().includes(selectedCategory.toLowerCase()) ||
        cat.includes(selectedCategory.toLowerCase());
      const q = searchQuery.trim().toLowerCase();
      const matchesSearch =
        !q ||
        job.title.toLowerCase().includes(q) ||
        job.area.toLowerCase().includes(q) ||
        job.profession.toLowerCase().includes(q) ||
        cat.includes(q);
      return matchesCat && matchesSearch;
    });
  }, [jobs, searchQuery, selectedCategory]);

  const displayName = profile?.full_name || 'Worker';
  const displayInitials = profile?.initials || 'W';
  const isAvailable = profile ? profile.is_available : true;

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar relative">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <div
            onClick={() => goToScreen(15)}
            className="flex items-center gap-3 cursor-pointer"
            title="Open Worker Profile"
          >
            <div className="w-11 h-11 rounded-full bg-emerald-600 text-white font-bold flex items-center justify-center border-2 border-emerald-200 shadow-sm">
              {displayInitials}
            </div>
            <div>
              <p className="text-[10px] text-secondaryText font-medium">Assalam-o-Alaikum</p>
              <h3 className="font-bold text-sm text-primaryText">{displayName}</h3>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => void handleToggleAvailability()}
              className={`px-2.5 py-1 rounded-lg text-[10px] font-bold transition ${
                isAvailable ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-200 text-slate-600'
              }`}
            >
              <i
                className={`fa-solid fa-circle text-[8px] mr-1 ${
                  isAvailable ? 'text-emerald-600' : 'text-slate-400'
                }`}
              ></i>
              {isAvailable ? 'Available' : 'Busy'}
            </button>
            <button
              type="button"
              onClick={() => setNotifOpen(true)}
              className="w-9 h-9 rounded-xl bg-white border border-slate-200 flex items-center justify-center text-primaryText shadow-sm relative"
            >
              <i className="fa-solid fa-bell text-sm"></i>
              {unreadNotificationsCount > 0 && (
                <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-amber-500 rounded-full"></span>
              )}
            </button>
          </div>
        </div>

        <div className="relative mb-4">
          <i className="fa-solid fa-magnifying-glass absolute left-3.5 top-3.5 text-slate-400 text-sm"></i>
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search daily-wage jobs in Peshawar..."
            className="w-full bg-white border border-slate-200 rounded-xl pl-10 pr-4 py-3 text-xs text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600 shadow-sm"
          />
        </div>

        <div className="flex items-center gap-2 overflow-x-auto no-scrollbar mb-4 pb-1">
          {categories.map((cat) => {
            const active = selectedCategory === cat;
            return (
              <button
                key={cat}
                type="button"
                onClick={() => setSelectedCategory(cat)}
                className={`px-3 py-1.5 text-xs rounded-xl whitespace-nowrap shadow-sm transition ${
                  active
                    ? 'bg-emerald-700 text-white font-semibold'
                    : 'bg-white border border-slate-200 text-secondaryText font-medium'
                }`}
              >
                {cat}
              </button>
            );
          })}
        </div>

        <div className="flex items-center justify-between mb-3">
          <h4 className="font-bold text-xs text-primaryText uppercase tracking-wider">
            Open Jobs Nearby
          </h4>
          <span
            onClick={() => setSelectedCategory('All Jobs')}
            className="text-[10px] text-emerald-700 font-bold cursor-pointer hover:underline"
          >
            View All ({openJobs.length})
          </span>
        </div>

        <div className="space-y-3">
          {dataLoading && openJobs.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center text-xs text-secondaryText">
              <i className="fa-solid fa-spinner fa-spin mr-2 text-emerald-600"></i>
              Loading live jobs...
            </div>
          ) : openJobs.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center space-y-2">
              <div className="w-10 h-10 rounded-xl bg-softMint text-emerald-700 flex items-center justify-center mx-auto">
                <i className="fa-solid fa-briefcase"></i>
              </div>
              <p className="text-xs font-bold text-primaryText">No open jobs matching filter</p>
              <p className="text-[11px] text-secondaryText">
                New jobs posted by households appear here instantly in real time.
              </p>
            </div>
          ) : (
            openJobs.map((job) => {
              const spaceType = getJobSpaceCategory(job);
              return (
                <div
                  key={job.id}
                  onClick={() => {
                    setSelectedJobId(job.id);
                    goToScreen(9);
                  }}
                  className="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm hover:border-emerald-500 transition cursor-pointer"
                >
                  <div className="flex items-start justify-between mb-2 gap-2">
                    <div className="flex items-center gap-3 min-w-0">
                      {job.space_photo_url ? (
                        <img
                          src={job.space_photo_url}
                          alt={job.title}
                          className="w-11 h-11 rounded-xl object-cover border border-slate-200 shrink-0"
                        />
                      ) : (
                        <div className="w-10 h-10 rounded-xl bg-softMint text-emerald-700 flex items-center justify-center font-bold shrink-0">
                          <i className={`fa-solid ${professionIcon(job.profession)}`}></i>
                        </div>
                      )}
                      <div className="min-w-0">
                        <div className="flex items-center gap-1.5 mb-0.5">
                          <span className="px-1.5 py-0.5 bg-emerald-50 text-emerald-800 rounded text-[9px] font-bold">
                            {spaceType}
                          </span>
                          {job.space_photo_url && (
                            <span className="text-[9px] text-secondaryText">
                              <i className="fa-solid fa-camera mr-0.5 text-emerald-600"></i> Photo
                            </span>
                          )}
                        </div>
                        <h5 className="font-bold text-xs text-primaryText truncate">{job.title}</h5>
                        <p className="text-[10px] text-secondaryText truncate">{job.area}</p>
                      </div>
                    </div>
                    <span className="px-2.5 py-1 bg-amber-50 text-amber-700 border border-amber-200 rounded-lg text-xs font-bold font-mono shrink-0">
                      PKR {job.daily_wage_pkr.toLocaleString()}/day
                    </span>
                  </div>
                  <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-[10px] text-secondaryText">
                    <span className="flex items-center gap-1">
                      <i className="fa-solid fa-location-dot text-emerald-600"></i> {job.distance_km} km
                      away
                    </span>
                    <span className="flex items-center gap-1">
                      <i className="fa-solid fa-clock text-emerald-600"></i> {job.work_date}
                    </span>
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>

      {notifOpen && (
        <NotificationSheet
          notifications={notifications}
          onClose={() => setNotifOpen(false)}
          onMarkAllRead={() => void markNotificationsRead()}
        />
      )}

      <BottomNav
        role="worker"
        activeIdx={0}
        unreadMessages={unreadMessagesCount}
        onNavigate={goToScreen}
      />
    </div>
  );
};

export const JobDetailsScreen: React.FC = () => {
  const {
    selectedJob,
    profile,
    authBusy,
    prevScreen,
    goToScreen,
    showToast,
    openChatWith,
    handleAcceptJob,
  } = useApp();

  const [photoZoomed, setPhotoZoomed] = useState(false);

  if (!selectedJob) {
    return (
      <div className="flex-1 bg-lightBg flex flex-col items-center justify-center p-6 text-center space-y-3">
        <p className="text-sm font-bold text-primaryText">No job selected</p>
        <button
          type="button"
          onClick={prevScreen}
          className="px-4 py-2 bg-emeraldPrimary text-white rounded-xl text-xs font-bold"
        >
          Go Back
        </button>
      </div>
    );
  }

  const playAudioDescription = () => {
    showToast('Playing voice note...');
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utter = new SpeechSynthesisUtterance(
        `${selectedJob.title}. Daily wage ${selectedJob.daily_wage_pkr} rupees. ${selectedJob.description}`,
      );
      utter.rate = 0.95;
      window.speechSynthesis.speak(utter);
    }
  };

  const employerName = selectedJob.household?.full_name || 'Household Employer';
  const employerInitials = selectedJob.household?.initials || 'HE';
  const employerRating = selectedJob.household?.rating ?? 5.0;
  const employerPhone = getJobContactPhone(selectedJob);
  const cleanDialPhone = employerPhone.replace(/[^\d+]/g, '');
  const spaceCategory = getJobSpaceCategory(selectedJob);
  const canAccept = profile?.role === 'worker' && selectedJob.status === 'open';
  const isAcceptedByMe =
    profile?.role === 'worker' &&
    selectedJob.status === 'in_progress' &&
    selectedJob.worker_id === profile.id;

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar relative">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Job Details
          </span>
          <div className="w-9 h-9"></div>
        </div>

        <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm mb-4">
          <div className="flex items-center justify-between mb-3 gap-2">
            <div className="flex items-center gap-1.5 flex-wrap">
              <span className="px-2.5 py-1 bg-softMint text-emerald-800 rounded-lg text-[11px] font-semibold">
                {selectedJob.household?.is_verified ? 'Verified User' : 'User Offer'}
              </span>
              <span className="px-2.5 py-1 bg-emerald-50 text-emerald-700 border border-emerald-200 rounded-lg text-[11px] font-semibold">
                {spaceCategory}
              </span>
            </div>
            <span className="font-bold text-amber-600 font-mono text-sm bg-amber-50 px-2.5 py-1 rounded-lg shrink-0">
              PKR {selectedJob.daily_wage_pkr.toLocaleString()} / day
            </span>
          </div>

          <h2 className="text-lg font-bold text-primaryText mb-1">{selectedJob.title}</h2>
          <p className="text-xs text-secondaryText flex items-center gap-1 mb-4">
            <i className="fa-solid fa-location-dot text-emerald-600"></i>{' '}
            {selectedJob.location_address}
          </p>

          {selectedJob.space_photo_url && (
            <div className="mb-4">
              <span className="text-[10px] font-bold text-secondaryText uppercase block mb-1.5">
                Work Space Picture ({spaceCategory})
              </span>
              <div
                onClick={() => setPhotoZoomed(true)}
                className="relative rounded-2xl overflow-hidden border border-slate-200 cursor-pointer group"
              >
                <img
                  src={selectedJob.space_photo_url}
                  alt={selectedJob.title}
                  className="w-full h-44 object-cover group-hover:scale-[1.02] transition"
                />
                <span className="absolute bottom-2 right-2 px-2.5 py-1 bg-slate-900/75 text-white rounded-lg text-[10px] font-semibold">
                  <i className="fa-solid fa-expand mr-1"></i> Tap to view
                </span>
              </div>
            </div>
          )}

          <div className="grid grid-cols-2 gap-3 mb-4">
            <div className="p-3 bg-slate-50 rounded-xl border border-slate-100">
              <span className="text-[10px] text-secondaryText block">Date &amp; Time</span>
              <span className="text-xs font-bold text-primaryText">{selectedJob.work_date}</span>
            </div>
            <div className="p-3 bg-slate-50 rounded-xl border border-slate-100">
              <span className="text-[10px] text-secondaryText block">Duration</span>
              <span className="text-xs font-bold text-primaryText">
                {selectedJob.duration_label}
              </span>
            </div>
          </div>

          <h4 className="font-bold text-xs text-primaryText uppercase mb-1">
            Employer / User Contact
          </h4>
          <div className="p-3 bg-slate-50 rounded-xl border border-slate-100 mb-4 space-y-2.5">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-emerald-600 text-white flex items-center justify-center font-bold text-sm">
                  {employerInitials}
                </div>
                <div>
                  <h5 className="font-bold text-xs text-primaryText">{employerName}</h5>
                  <p className="text-[10px] text-secondaryText">
                    <i className="fa-solid fa-star text-amber-500"></i> {employerRating} •{' '}
                    {selectedJob.status.replace('_', ' ')}
                    {employerPhone ? ` • ${employerPhone}` : ''}
                  </p>
                </div>
              </div>
            </div>

            {profile?.id !== selectedJob.household_id && (
              <div className="grid grid-cols-2 gap-2 pt-1">
                {cleanDialPhone ? (
                  <a
                    href={`tel:${cleanDialPhone}`}
                    className="py-2 bg-emerald-600 hover:bg-emerald-500 text-white rounded-xl text-[11px] font-bold flex items-center justify-center gap-1.5 shadow-sm"
                  >
                    <i className="fa-solid fa-phone"></i> Call User
                  </a>
                ) : (
                  <button
                    type="button"
                    onClick={() => {
                      showToast('Phone not shared — opening chat with user.');
                      void openChatWith({
                        id: selectedJob.household_id,
                        name: employerName,
                        initials: employerInitials,
                        jobId: selectedJob.id,
                      });
                    }}
                    className="py-2 bg-slate-200 text-primaryText rounded-xl text-[11px] font-bold flex items-center justify-center gap-1.5"
                  >
                    <i className="fa-solid fa-phone-slash"></i> Call via Chat
                  </button>
                )}
                <button
                  type="button"
                  onClick={() =>
                    void openChatWith({
                      id: selectedJob.household_id,
                      name: employerName,
                      initials: employerInitials,
                      jobId: selectedJob.id,
                    })
                  }
                  className="py-2 bg-softMint text-emerald-800 border border-emerald-200 rounded-xl text-[11px] font-bold flex items-center justify-center gap-1.5"
                >
                  <i className="fa-solid fa-comment"></i> Message User
                </button>
              </div>
            )}
          </div>

          <h4 className="font-bold text-xs text-primaryText uppercase mb-1">Job Description</h4>
          <p className="text-xs text-secondaryText leading-relaxed mb-4 whitespace-pre-line">
            {selectedJob.description}
          </p>

          <div className="p-3 bg-emerald-50 rounded-xl border border-emerald-200 flex items-center justify-between">
            <div className="flex items-center gap-2">
              <i className="fa-solid fa-volume-high text-emerald-700"></i>
              <span className="text-xs font-semibold text-emerald-900">
                Listen Audio Description
              </span>
            </div>
            <button
              type="button"
              onClick={playAudioDescription}
              className="w-8 h-8 rounded-full bg-emerald-600 text-white flex items-center justify-center shadow"
            >
              <i className="fa-solid fa-play text-xs"></i>
            </button>
          </div>
        </div>
      </div>

      {canAccept && (
        <div className="p-4 bg-white border-t border-slate-200 sticky bottom-0 space-y-2">
          <button
            type="button"
            disabled={authBusy}
            onClick={() => void handleAcceptJob(selectedJob.id)}
            className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition text-sm flex items-center justify-center gap-2 disabled:opacity-60"
          >
            <span>
              {authBusy
                ? 'Accepting...'
                : `Accept Job Offer (PKR ${selectedJob.daily_wage_pkr.toLocaleString()})`}
            </span>{' '}
            <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-check'}`}></i>
          </button>
        </div>
      )}

      {isAcceptedByMe && (
        <div className="p-4 bg-white border-t border-slate-200 sticky bottom-0 grid grid-cols-2 gap-2">
          {cleanDialPhone ? (
            <a
              href={`tel:${cleanDialPhone}`}
              className="bg-emeraldPrimary text-white font-semibold py-3.5 rounded-2xl text-xs flex items-center justify-center gap-1.5 shadow"
            >
              <i className="fa-solid fa-phone"></i> Call User
            </a>
          ) : (
            <button
              type="button"
              onClick={() =>
                void openChatWith({
                  id: selectedJob.household_id,
                  name: employerName,
                  initials: employerInitials,
                  jobId: selectedJob.id,
                })
              }
              className="bg-emeraldPrimary text-white font-semibold py-3.5 rounded-2xl text-xs flex items-center justify-center gap-1.5 shadow"
            >
              <i className="fa-solid fa-comment"></i> Message User
            </button>
          )}
          <button
            type="button"
            onClick={() => goToScreen(10)}
            className="bg-slate-900 text-white font-semibold py-3.5 rounded-2xl text-xs flex items-center justify-center gap-1.5 shadow"
          >
            <i className="fa-solid fa-location-crosshairs"></i> Live Map
          </button>
        </div>
      )}

      {photoZoomed && selectedJob.space_photo_url && (
        <div
          onClick={() => setPhotoZoomed(false)}
          className="absolute inset-0 z-50 bg-slate-950/90 flex flex-col items-center justify-center p-4"
        >
          <button
            type="button"
            onClick={() => setPhotoZoomed(false)}
            className="self-end mb-2 w-9 h-9 rounded-full bg-white/15 text-white flex items-center justify-center"
          >
            <i className="fa-solid fa-xmark"></i>
          </button>
          <img
            src={selectedJob.space_photo_url}
            alt={selectedJob.title}
            className="max-w-full max-h-[80%] rounded-2xl object-contain shadow-2xl"
          />
        </div>
      )}
    </div>
  );
};

export const LiveMapScreen: React.FC = () => {
  const {
    trackedWorker,
    trackedWorkerLocation,
    selectedJob,
    profile,
    isSharingLocation,
    prevScreen,
    openChatWith,
    showToast,
    toggleLiveLocationSharing,
  } = useApp();

  const workerInfo = trackedWorker || selectedJob?.worker || (profile?.role === 'worker' ? profile : null);
  const workerName = workerInfo?.full_name || 'Assigned Worker';
  const workerInitials = workerInfo?.initials || 'W';
  const workerProf = (workerInfo?.profession || 'Skilled Worker').split('(')[0].trim();
  const etaMins = trackedWorkerLocation?.eta_minutes ?? 8;
  const distKm = trackedWorkerLocation?.distance_km ?? 1.4;
  const coordsLabel = trackedWorkerLocation
    ? `${trackedWorkerLocation.latitude.toFixed(4)}, ${trackedWorkerLocation.longitude.toFixed(4)}`
    : 'Awaiting live GPS ping';

  const chatPartnerId =
    profile?.role === 'worker' ? selectedJob?.household_id : workerInfo?.id;
  const chatPartnerName =
    profile?.role === 'worker'
      ? selectedJob?.household?.full_name || 'Household Employer'
      : workerName;
  const chatPartnerInitials =
    profile?.role === 'worker'
      ? selectedJob?.household?.initials || 'HE'
      : workerInitials;

  const employerDial = getJobContactPhone(selectedJob).replace(/[^\d+]/g, '');
  const workerDial = (workerInfo?.phone || '').replace(/[^\d+]/g, '');
  const targetDial = profile?.role === 'worker' ? employerDial : workerDial;

  return (
    <div className="flex-1 bg-slate-900 flex flex-col justify-between relative overflow-hidden">
      <div className="absolute inset-0 opacity-40 bg-[radial-gradient(#1e293b_1px,transparent_1px)] [background-size:16px_16px]"></div>

      <div className="p-4 pt-6 z-10 flex items-center justify-between bg-slate-900/80 backdrop-blur border-b border-slate-800">
        <button
          type="button"
          onClick={prevScreen}
          className="w-9 h-9 rounded-xl bg-slate-800 text-white border border-slate-700 flex items-center justify-center"
        >
          <i className="fa-solid fa-arrow-left text-xs"></i>
        </button>
        <div className="text-center">
          <h3 className="text-xs font-bold text-white">
            {isSharingLocation ? 'Sharing Live Location' : 'Worker On The Way'}
          </h3>
          <p className="text-[10px] text-emerald-400">
            {trackedWorkerLocation
              ? `${workerName} • ETA ${etaMins} mins`
              : `${workerName} • ${coordsLabel}`}
          </p>
        </div>
        <span className="px-2 py-1 bg-emerald-900/60 text-emerald-300 rounded-lg text-[10px] font-mono border border-emerald-700/50">
          LIVE
        </span>
      </div>

      <div className="flex-1 flex flex-col items-center justify-center relative">
        <div className="absolute w-48 h-48 rounded-full border border-emerald-500/30 animate-radar"></div>
        <div
          className="absolute w-28 h-28 rounded-full border border-emerald-500/50 animate-radar"
          style={{ animationDelay: '0.8s' }}
        ></div>

        <div className="absolute top-12 bg-white px-3 py-1.5 rounded-xl shadow-xl border border-slate-200 flex items-center gap-2">
          <div className="w-3 h-3 rounded-full bg-red-500"></div>
          <span className="text-xs font-bold text-primaryText">
            {selectedJob?.area || 'Peshawar Job Site'}
          </span>
        </div>

        <div className="relative z-20 flex flex-col items-center animate-bounce">
          <div className="w-12 h-12 rounded-2xl bg-emerald-600 text-white flex items-center justify-center shadow-2xl border-2 border-white">
            <i className="fa-solid fa-person-digging text-lg"></i>
          </div>
          <span className="mt-1 px-2.5 py-0.5 bg-slate-900 text-white rounded-md text-[10px] font-semibold border border-slate-700 shadow">
            {workerName} ({workerProf})
          </span>
        </div>

        <div className="absolute bottom-4 px-3 py-1 bg-slate-950/80 border border-slate-800 rounded-full text-[10px] font-mono text-slate-300">
          GPS: {coordsLabel}
        </div>
      </div>

      <div className="bg-slate-900/95 backdrop-blur p-5 border-t border-slate-800 rounded-t-3xl z-20 text-white">
        <div className="flex items-center justify-between mb-3">
          <div className="flex items-center gap-3">
            <div className="w-12 h-12 rounded-2xl bg-emerald-800 border border-emerald-600 flex items-center justify-center font-bold text-sm">
              {workerInitials}
            </div>
            <div>
              <h4 className="font-bold text-sm">{workerName}</h4>
              <p className="text-[10px] text-slate-400">
                {workerProf} • {workerInfo?.rating ?? 5.0} Rating ({workerInfo?.jobs_completed ?? 0}{' '}
                Jobs)
              </p>
            </div>
          </div>
          <div className="text-right">
            <span className="text-xs font-mono font-bold text-emerald-400">{distKm} km</span>
            <p className="text-[10px] text-slate-400">Distance</p>
          </div>
        </div>

        <div className="grid grid-cols-3 gap-2">
          {profile?.role === 'worker' ? (
            <button
              type="button"
              onClick={toggleLiveLocationSharing}
              className={`py-3 rounded-xl text-[11px] font-semibold flex items-center justify-center gap-1.5 shadow ${
                isSharingLocation
                  ? 'bg-amber-500 hover:bg-amber-400 text-slate-950'
                  : 'bg-emerald-600 hover:bg-emerald-500 text-white'
              }`}
            >
              <i className="fa-solid fa-location-crosshairs"></i>
              <span>{isSharingLocation ? 'Pause GPS' : 'Live GPS'}</span>
            </button>
          ) : (
            <div className="py-3 bg-slate-800 text-emerald-300 rounded-xl text-[11px] font-semibold flex items-center justify-center gap-1.5 border border-slate-700">
              <i className="fa-solid fa-clock"></i>
              <span>ETA {etaMins}m</span>
            </div>
          )}

          {targetDial ? (
            <a
              href={`tel:${targetDial}`}
              className="py-3 bg-emerald-600 hover:bg-emerald-500 text-white rounded-xl text-[11px] font-semibold flex items-center justify-center gap-1.5 shadow"
            >
              <i className="fa-solid fa-phone"></i>
              <span>{profile?.role === 'worker' ? 'Call User' : 'Call'}</span>
            </a>
          ) : (
            <button
              type="button"
              onClick={() => showToast('Phone number not added yet — use Chat.')}
              className="py-3 bg-slate-800 hover:bg-slate-700 text-slate-200 rounded-xl text-[11px] font-semibold flex items-center justify-center gap-1.5 border border-slate-700"
            >
              <i className="fa-solid fa-phone"></i>
              <span>{profile?.role === 'worker' ? 'Call User' : 'Call'}</span>
            </button>
          )}

          <button
            type="button"
            onClick={() => {
              if (chatPartnerId) {
                void openChatWith({
                  id: chatPartnerId,
                  name: chatPartnerName,
                  initials: chatPartnerInitials,
                  jobId: selectedJob?.id || null,
                });
              } else {
                showToast('Select an active job to start chat.');
              }
            }}
            className="py-3 bg-slate-800 hover:bg-slate-700 text-slate-200 rounded-xl text-[11px] font-semibold flex items-center justify-center gap-1.5 border border-slate-700"
          >
            <i className="fa-solid fa-comment"></i> <span>Chat</span>
          </button>
        </div>
      </div>
    </div>
  );
};

export const PostJobScreen: React.FC = () => {
  const { profile, authBusy, prevScreen, showToast, handlePostJob } = useApp();

  const todayIso = new Date().toISOString().slice(0, 10);
  const [workCategory, setWorkCategory] = useState('Home Work');
  const [title, setTitle] = useState('');
  const [profession, setProfession] = useState('Mason (راج مستری)');
  const [dailyWage, setDailyWage] = useState('2500');
  const [locationAddress, setLocationAddress] = useState(
    profile?.area ? `${profile.area}, ${profile.city || 'Peshawar'}` : 'Hayatabad Phase 3, Peshawar',
  );
  const [dateInput, setDateInput] = useState(todayIso);
  const [timeInput, setTimeInput] = useState('08:00');
  const [durationLabel, setDurationLabel] = useState('Full Day (8 Hours)');
  const [contactPhone, setContactPhone] = useState(profile?.phone || '');
  const [description, setDescription] = useState('');
  const [spacePhotoFile, setSpacePhotoFile] = useState<File | null>(null);
  const [spacePreviewUrl, setSpacePreviewUrl] = useState<string | null>(null);
  const photoInputRef = useRef<HTMLInputElement>(null);

  const spaceCategories = [
    { label: 'Home Work', icon: 'fa-house' },
    { label: 'Farm Work', icon: 'fa-seedling' },
    { label: 'Construction', icon: 'fa-trowel-bricks' },
    { label: 'Garden / Yard', icon: 'fa-tree' },
  ];

  const handlePhotoSelect = (file: File | null) => {
    setSpacePhotoFile(file);
    if (!file) {
      setSpacePreviewUrl(null);
      return;
    }
    const reader = new FileReader();
    reader.onload = () => {
      setSpacePreviewUrl(String(reader.result || ''));
    };
    reader.readAsDataURL(file);
    showToast(`Space picture selected: ${file.name}`);
  };

  const handleVoiceJobInput = () => {
    const win = window as unknown as {
      SpeechRecognition?: new () => {
        lang: string;
        onresult: ((ev: { results: { [i: number]: { [j: number]: { transcript: string } } } }) => void) | null;
        onerror: (() => void) | null;
        start: () => void;
      };
      webkitSpeechRecognition?: new () => {
        lang: string;
        onresult: ((ev: { results: { [i: number]: { [j: number]: { transcript: string } } } }) => void) | null;
        onerror: (() => void) | null;
        start: () => void;
      };
    };
    const Rec = win.SpeechRecognition || win.webkitSpeechRecognition;
    if (!Rec) {
      showToast('Please enter job details below.');
      return;
    }
    try {
      const rec = new Rec();
      rec.lang = 'ur-PK';
      showToast('Listening for job description...');
      rec.onresult = (ev) => {
        const transcript = ev.results?.[0]?.[0]?.transcript;
        if (transcript) {
          setDescription(transcript);
          showToast('Voice description added!');
        }
      };
      rec.onerror = () => showToast('Microphone unavailable — type description below.');
      rec.start();
    } catch {
      showToast('Type job description below.');
    }
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Post New Job
          </span>
          <div className="w-9 h-9"></div>
        </div>

        {profile?.role === 'worker' && (
          <div className="mb-3 p-3 rounded-xl bg-amber-50 border border-amber-200 text-[11px] text-amber-900">
            <i className="fa-solid fa-circle-info mr-1.5 text-amber-600"></i>
            You are signed in as a <strong>Worker</strong>. Only <strong>Household / User</strong> accounts can publish jobs.
          </div>
        )}

        <div className="space-y-3.5">
          <div>
            <label className="block text-xs font-bold text-primaryText mb-1.5">
              Work / Space Type (Home Work, Farm Work, etc.)
            </label>
            <div className="grid grid-cols-2 gap-2">
              {spaceCategories.map((cat) => {
                const active = workCategory === cat.label;
                return (
                  <button
                    key={cat.label}
                    type="button"
                    onClick={() => {
                      setWorkCategory(cat.label);
                      if (cat.label === 'Farm Work') {
                        setProfession('Farm / Field Worker');
                      }
                    }}
                    className={`p-2.5 rounded-xl border text-xs font-bold flex items-center gap-2 transition ${
                      active
                        ? 'bg-softMint border-emerald-600 text-emerald-900 shadow-sm'
                        : 'bg-white border-slate-200 text-secondaryText'
                    }`}
                  >
                    <i
                      className={`fa-solid ${cat.icon} ${
                        active ? 'text-emerald-600' : 'text-slate-400'
                      }`}
                    ></i>
                    <span>{cat.label}</span>
                  </button>
                );
              })}
            </div>
          </div>

          <div>
            <label className="block text-xs font-bold text-primaryText mb-1">Job Title</label>
            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder={
                workCategory === 'Farm Work'
                  ? 'e.g. Wheat Harvesting / Field Clearing'
                  : 'e.g. Room Wall Plaster & Painting'
              }
              className="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
            />
          </div>

          <div className="grid grid-cols-2 gap-2.5">
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">
                Worker Needed
              </label>
              <select
                value={profession}
                onChange={(e) => setProfession(e.target.value)}
                className="w-full px-3 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              >
                <option>Mason (راج مستری)</option>
                <option>Farm / Field Worker</option>
                <option>Plumber</option>
                <option>Carpenter</option>
                <option>Electrician</option>
                <option>Painter</option>
                <option>General Helper</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">
                Daily Wage (PKR)
              </label>
              <input
                type="number"
                min={500}
                max={50000}
                value={dailyWage}
                onChange={(e) => setDailyWage(e.target.value)}
                className="w-full px-3 py-3 bg-white border border-slate-200 rounded-xl text-xs font-bold text-primaryText font-mono focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2.5">
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">Work Date</label>
              <input
                type="date"
                value={dateInput}
                onChange={(e) => setDateInput(e.target.value)}
                className="w-full px-3 py-2.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">Start Time</label>
              <input
                type="time"
                value={timeInput}
                onChange={(e) => setTimeInput(e.target.value)}
                className="w-full px-3 py-2.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2.5">
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">Duration</label>
              <select
                value={durationLabel}
                onChange={(e) => setDurationLabel(e.target.value)}
                className="w-full px-3 py-2.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              >
                <option>Half Day (4 Hours)</option>
                <option>Full Day (8 Hours)</option>
                <option>2-3 Days Project</option>
                <option>1 Week Contract</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">
                Contact Phone (for Call)
              </label>
              <input
                type="tel"
                value={contactPhone}
                onChange={(e) => setContactPhone(e.target.value)}
                placeholder="0300-1234567"
                className="w-full px-3 py-2.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-bold text-primaryText mb-1">
              Location / Address
            </label>
            <input
              type="text"
              value={locationAddress}
              onChange={(e) => setLocationAddress(e.target.value)}
              className="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none"
            />
          </div>

          <input
            ref={photoInputRef}
            type="file"
            accept="image/*"
            className="hidden"
            onChange={(e) => handlePhotoSelect(e.target.files?.[0] || null)}
          />
          <div>
            <label className="block text-xs font-bold text-primaryText mb-1">
              Upload Picture of the Space ({workCategory})
            </label>
            {spacePreviewUrl ? (
              <div className="relative rounded-2xl overflow-hidden border border-emerald-300 bg-white shadow-sm">
                <img
                  src={spacePreviewUrl}
                  alt="Work space preview"
                  className="w-full h-36 object-cover"
                />
                <div className="p-2 flex items-center justify-between bg-white border-t border-slate-100">
                  <span className="text-[10px] font-semibold text-emerald-700 truncate max-w-[180px]">
                    <i className="fa-solid fa-check-circle mr-1"></i>
                    {spacePhotoFile?.name || 'Space photo attached'}
                  </span>
                  <button
                    type="button"
                    onClick={() => handlePhotoSelect(null)}
                    className="text-[10px] font-bold text-red-600 hover:underline"
                  >
                    Remove
                  </button>
                </div>
              </div>
            ) : (
              <div
                onClick={() => photoInputRef.current?.click()}
                className="border-2 border-dashed border-slate-300 hover:border-emerald-600 bg-white p-4 rounded-2xl text-center cursor-pointer transition shadow-sm"
              >
                <div className="w-10 h-10 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center mx-auto mb-1.5">
                  <i className="fa-solid fa-camera text-base"></i>
                </div>
                <h4 className="font-bold text-xs text-primaryText">
                  Upload Photo of Home / Farm Space
                </h4>
                <p className="text-[10px] text-secondaryText">
                  Helps workers inspect the work area before accepting
                </p>
              </div>
            )}
          </div>

          <div
            onClick={handleVoiceJobInput}
            className="border-2 border-dashed border-slate-300 hover:border-emerald-600 bg-white p-3 rounded-2xl text-center cursor-pointer transition shadow-sm flex items-center justify-center gap-3"
          >
            <div className="w-8 h-8 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center">
              <i className="fa-solid fa-microphone text-xs"></i>
            </div>
            <div className="text-left">
              <h4 className="font-bold text-xs text-primaryText">Record Voice Description</h4>
              <p className="text-[10px] text-secondaryText">Speak job details in Urdu or Pashto</p>
            </div>
          </div>

          <div>
            <label className="block text-xs font-bold text-primaryText mb-1">
              Job Details &amp; Instructions
            </label>
            <textarea
              rows={2}
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              placeholder="Describe the home/farm work details, tools, or materials provided..."
              className="w-full px-3 py-2.5 bg-white border border-slate-200 rounded-xl text-xs text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none resize-none"
            />
          </div>
        </div>
      </div>

      <div className="p-4 bg-white border-t border-slate-200 sticky bottom-0">
        <button
          type="button"
          disabled={authBusy}
          onClick={() =>
            void handlePostJob({
              title,
              profession,
              workCategory,
              dailyWagePkr: Number(dailyWage),
              locationAddress,
              description,
              workDate: formatWorkDateTime(dateInput, timeInput),
              durationLabel,
              contactPhone,
              spacePhotoFile,
            })
          }
          className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition text-sm flex items-center justify-center gap-2 disabled:opacity-60"
        >
          <span>{authBusy ? 'Publishing...' : 'Publish Job Now'}</span>{' '}
          <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-circle-check'}`}></i>
        </button>
      </div>
    </div>
  );
};

export const MyJobsScreen: React.FC = () => {
  const {
    jobs,
    profile,
    user,
    unreadMessagesCount,
    setSelectedJobId,
    goToScreen,
    openChatWith,
    openLiveTrackingForWorker,
    handleCompleteJob,
  } = useApp();
  const [tab, setTab] = useState<'active' | 'pending' | 'completed'>('active');
  const [ratingTargetId, setRatingTargetId] = useState<string | null>(null);
  const [ratingValue, setRatingValue] = useState(5);

  const myJobs = useMemo(() => {
    if (!user) return [];
    if (profile?.role === 'household') {
      return jobs.filter((j) => j.household_id === user.id);
    }
    return jobs.filter((j) => j.worker_id === user.id || j.status === 'open');
  }, [jobs, profile?.role, user]);

  const activeJobs = useMemo(() => myJobs.filter((j) => j.status === 'in_progress'), [myJobs]);
  const pendingJobs = useMemo(() => myJobs.filter((j) => j.status === 'open'), [myJobs]);
  const completedJobs = useMemo(() => myJobs.filter((j) => j.status === 'completed'), [myJobs]);

  const filtered = tab === 'active' ? activeJobs : tab === 'pending' ? pendingJobs : completedJobs;
  const role = profile?.role || 'worker';

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar relative">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <h2 className="text-xl font-bold text-primaryText">My Jobs</h2>
          <div className="flex items-center gap-2">
            {role === 'household' && (
              <button
                type="button"
                onClick={() => goToScreen(11)}
                className="px-3 py-1 bg-emerald-600 text-white rounded-full text-xs font-bold shadow-sm flex items-center gap-1"
              >
                <i className="fa-solid fa-plus text-[10px]"></i> Post Job
              </button>
            )}
            <span className="text-xs bg-emerald-100 text-emerald-800 px-2.5 py-1 rounded-full font-semibold">
              {activeJobs.length} Active
            </span>
          </div>
        </div>

        <div className="bg-white p-1 rounded-xl border border-slate-200 flex items-center mb-4 shadow-sm">
          <button
            type="button"
            onClick={() => setTab('active')}
            className={`flex-1 py-2 rounded-lg text-xs transition ${
              tab === 'active'
                ? 'bg-emerald-600 text-white font-bold shadow'
                : 'text-secondaryText font-medium'
            }`}
          >
            Active ({activeJobs.length})
          </button>
          <button
            type="button"
            onClick={() => setTab('pending')}
            className={`flex-1 py-2 rounded-lg text-xs transition ${
              tab === 'pending'
                ? 'bg-emerald-600 text-white font-bold shadow'
                : 'text-secondaryText font-medium'
            }`}
          >
            Pending ({pendingJobs.length})
          </button>
          <button
            type="button"
            onClick={() => setTab('completed')}
            className={`flex-1 py-2 rounded-lg text-xs transition ${
              tab === 'completed'
                ? 'bg-emerald-600 text-white font-bold shadow'
                : 'text-secondaryText font-medium'
            }`}
          >
            Completed ({completedJobs.length})
          </button>
        </div>

        <div className="space-y-3">
          {filtered.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center space-y-2">
              <p className="text-xs font-bold text-primaryText">No {tab} jobs yet</p>
              <p className="text-[11px] text-secondaryText">
                {role === 'household'
                  ? 'Post a job to connect with verified workers nearby.'
                  : 'Browse open jobs on Home and accept an offer to begin.'}
              </p>
            </div>
          ) : (
            filtered.map((job) => {
              const partner =
                role === 'household'
                  ? job.worker
                    ? { id: job.worker.id, name: job.worker.full_name, initials: job.worker.initials }
                    : null
                  : job.household
                    ? {
                        id: job.household.id,
                        name: job.household.full_name,
                        initials: job.household.initials,
                      }
                    : null;

              const cleanDial =
                role === 'worker'
                  ? getJobContactPhone(job).replace(/[^\d+]/g, '')
                  : (job.worker?.phone || '').replace(/[^\d+]/g, '');
              const spaceType = getJobSpaceCategory(job);

              return (
                <div
                  key={job.id}
                  className="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm"
                >
                  <div className="flex items-center justify-between mb-2 gap-2">
                    <div className="flex items-center gap-1.5 flex-wrap">
                      <span className="px-2 py-0.5 bg-emerald-100 text-emerald-800 rounded text-[10px] font-bold">
                        {job.status === 'completed'
                          ? 'Completed'
                          : job.status === 'open'
                            ? 'Open'
                            : 'In Progress'}
                      </span>
                      <span className="px-2 py-0.5 bg-slate-100 text-slate-700 rounded text-[10px] font-semibold">
                        {spaceType}
                      </span>
                    </div>
                    <span className="text-xs font-bold text-amber-600 font-mono">
                      PKR {job.daily_wage_pkr.toLocaleString()}
                    </span>
                  </div>
                  <div className="flex items-start gap-2.5 mb-2">
                    {job.space_photo_url && (
                      <img
                        src={job.space_photo_url}
                        alt={job.title}
                        className="w-11 h-11 rounded-xl object-cover border border-slate-200 shrink-0"
                      />
                    )}
                    <div className="min-w-0">
                      <h4 className="font-bold text-xs text-primaryText mb-0.5 truncate">
                        {job.title}
                      </h4>
                      <p className="text-[10px] text-secondaryText truncate">
                        {job.area} • {job.work_date}
                      </p>
                    </div>
                  </div>

                  <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-[10px] gap-2">
                    <span className="text-secondaryText truncate">
                      <i className="fa-solid fa-user text-emerald-600 mr-1"></i>
                      {partner?.name || 'Waiting for worker'}
                    </span>

                    <div className="flex items-center gap-2.5 shrink-0">
                      {cleanDial && (
                        <a
                          href={`tel:${cleanDial}`}
                          className="text-emerald-700 font-bold hover:underline flex items-center gap-1"
                        >
                          <i className="fa-solid fa-phone text-[9px]"></i> Call
                        </a>
                      )}
                      {job.status === 'in_progress' && (
                        <button
                          type="button"
                          onClick={() => {
                            setSelectedJobId(job.id);
                            void openLiveTrackingForWorker(null, job.id);
                          }}
                          className="text-emerald-700 font-bold hover:underline"
                        >
                          Track
                        </button>
                      )}
                      {partner && (
                        <button
                          type="button"
                          onClick={() =>
                            void openChatWith({ ...partner, jobId: job.id })
                          }
                          className="text-emerald-700 font-bold hover:underline"
                        >
                          Chat
                        </button>
                      )}
                      {role === 'household' && job.status === 'in_progress' && (
                        <button
                          type="button"
                          onClick={() => {
                            setRatingValue(5);
                            setRatingTargetId(job.id);
                          }}
                          className="text-amber-600 font-bold hover:underline"
                        >
                          Complete
                        </button>
                      )}
                      <button
                        type="button"
                        onClick={() => {
                          setSelectedJobId(job.id);
                          goToScreen(9);
                        }}
                        className="text-primaryText font-bold hover:underline"
                      >
                        Details
                      </button>
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>

      {ratingTargetId && (
        <div className="absolute inset-0 z-40 bg-slate-900/50 backdrop-blur-[1px] flex items-center justify-center p-4">
          <div className="bg-white w-full rounded-2xl p-5 border border-slate-200 shadow-2xl text-center space-y-4">
            <h3 className="text-sm font-bold text-primaryText">Complete &amp; Rate Worker</h3>
            <p className="text-xs text-secondaryText">
              Confirm work is finished and rate the worker&apos;s performance.
            </p>
            <div className="flex items-center justify-center gap-2">
              {[1, 2, 3, 4, 5].map((star) => (
                <button
                  key={star}
                  type="button"
                  onClick={() => setRatingValue(star)}
                  className={`text-xl ${star <= ratingValue ? 'text-amber-500' : 'text-slate-300'}`}
                >
                  <i className="fa-solid fa-star"></i>
                </button>
              ))}
            </div>
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setRatingTargetId(null)}
                className="flex-1 py-2.5 bg-slate-100 text-secondaryText rounded-xl text-xs font-bold"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={async () => {
                  const id = ratingTargetId;
                  setRatingTargetId(null);
                  await handleCompleteJob(id, ratingValue);
                }}
                className="flex-1 py-2.5 bg-emerald-600 text-white rounded-xl text-xs font-bold"
              >
                Confirm ({ratingValue}★)
              </button>
            </div>
          </div>
        </div>
      )}

      <BottomNav
        role={role}
        activeIdx={role === 'household' ? 2 : 1}
        unreadMessages={unreadMessagesCount}
        onNavigate={goToScreen}
      />
    </div>
  );
};

export const MessagesScreen: React.FC = () => {
  const {
    messages,
    jobs,
    profile,
    user,
    onlineUserIds,
    unreadMessagesCount,
    openChatWith,
    goToScreen,
  } = useApp();

  const role = profile?.role || 'worker';

  const conversations = useMemo(() => {
    if (!user) return [];
    const map = new Map<
      string,
      {
        id: string;
        name: string;
        initials: string;
        jobId?: string | null;
        lastText: string;
        lastTime: string;
        unread: number;
      }
    >();

    for (const msg of messages) {
      const partnerId = msg.sender_id === user.id ? msg.receiver_id : msg.sender_id;
      const relatedJob = jobs.find(
        (j) =>
          (j.household_id === partnerId || j.worker_id === partnerId) &&
          (j.id === msg.job_id || true),
      );
      const partnerProfile =
        relatedJob?.household_id === partnerId
          ? relatedJob.household
          : relatedJob?.worker_id === partnerId
            ? relatedJob.worker
            : null;

      const existing = map.get(partnerId);
      const unreadInc = msg.receiver_id === user.id && !msg.is_read ? 1 : 0;
      map.set(partnerId, {
        id: partnerId,
        name: existing?.name || partnerProfile?.full_name || 'Rozgar User',
        initials: existing?.initials || partnerProfile?.initials || 'RU',
        jobId: msg.job_id || existing?.jobId || null,
        lastText: msg.original_text,
        lastTime: new Date(msg.created_at).toLocaleTimeString([], {
          hour: '2-digit',
          minute: '2-digit',
        }),
        unread: (existing?.unread || 0) + unreadInc,
      });
    }

    // Also include active job partners even before first message
    for (const job of jobs) {
      if (job.status !== 'in_progress') continue;
      if (job.household_id === user.id && job.worker_id && job.worker && !map.has(job.worker_id)) {
        map.set(job.worker_id, {
          id: job.worker_id,
          name: job.worker.full_name,
          initials: job.worker.initials,
          jobId: job.id,
          lastText: `Active job: ${job.title}`,
          lastTime: 'Now',
          unread: 0,
        });
      } else if (job.worker_id === user.id && job.household && !map.has(job.household_id)) {
        map.set(job.household_id, {
          id: job.household_id,
          name: job.household.full_name,
          initials: job.household.initials,
          jobId: job.id,
          lastText: `Active job: ${job.title}`,
          lastTime: 'Now',
          unread: 0,
        });
      }
    }

    return Array.from(map.values());
  }, [jobs, messages, user]);

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <h2 className="text-xl font-bold text-primaryText">Messages</h2>
          <span className="text-xs bg-softMint text-emerald-800 px-2.5 py-1 rounded-full font-semibold">
            Auto-Translate
          </span>
        </div>

        <div className="space-y-2">
          {conversations.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center space-y-2">
              <div className="w-10 h-10 rounded-xl bg-softMint text-emerald-700 flex items-center justify-center mx-auto">
                <i className="fa-solid fa-comments"></i>
              </div>
              <p className="text-xs font-bold text-primaryText">No conversations yet</p>
              <p className="text-[11px] text-secondaryText">
                Accept or post a job to start real-time translated messaging.
              </p>
            </div>
          ) : (
            conversations.map((conv) => {
              const isOnline = onlineUserIds.includes(conv.id);
              return (
                <div
                  key={conv.id}
                  onClick={() =>
                    void openChatWith({
                      id: conv.id,
                      name: conv.name,
                      initials: conv.initials,
                      jobId: conv.jobId,
                    })
                  }
                  className="bg-white p-3.5 rounded-2xl border border-slate-200 shadow-sm flex items-center justify-between cursor-pointer hover:border-emerald-500 transition"
                >
                  <div className="flex items-center gap-3">
                    <div className="relative">
                      <div className="w-11 h-11 rounded-full font-bold flex items-center justify-center text-emerald-800 bg-emerald-50">
                        {conv.initials}
                      </div>
                      <div
                        className={`absolute bottom-0 right-0 w-3 h-3 rounded-full border-2 border-white ${
                          isOnline ? 'bg-emerald-500' : 'bg-slate-300'
                        }`}
                      ></div>
                    </div>
                    <div>
                      <h4 className="font-bold text-xs text-primaryText">{conv.name}</h4>
                      <p className="text-[10px] text-secondaryText truncate max-w-[180px]">
                        {conv.lastText}
                      </p>
                    </div>
                  </div>
                  <div className="text-right">
                    <span className="text-[9px] text-secondaryText">{conv.lastTime}</span>
                    {conv.unread > 0 && (
                      <span className="w-4 h-4 bg-emerald-600 text-white rounded-full text-[9px] font-bold ml-auto mt-1 flex items-center justify-center">
                        {conv.unread}
                      </span>
                    )}
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>

      <BottomNav
        role={role}
        activeIdx={role === 'household' ? 3 : 2}
        unreadMessages={unreadMessagesCount}
        onNavigate={goToScreen}
      />
    </div>
  );
};

export const ChatScreen: React.FC = () => {
  const {
    messages,
    user,
    currentLang,
    activeChatPartner,
    onlineUserIds,
    prevScreen,
    showToast,
    handleSendMessage,
  } = useApp();
  const [draft, setDraft] = useState('');

  const threadMessages = useMemo(() => {
    if (!user || !activeChatPartner) return [];
    return messages.filter(
      (m) =>
        (m.sender_id === user.id && m.receiver_id === activeChatPartner.id) ||
        (m.sender_id === activeChatPartner.id && m.receiver_id === user.id),
    );
  }, [activeChatPartner, messages, user]);

  const isPartnerOnline = activeChatPartner
    ? onlineUserIds.includes(activeChatPartner.id)
    : false;

  const speakText = (text: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utter = new SpeechSynthesisUtterance(text);
      utter.rate = 0.95;
      window.speechSynthesis.speak(utter);
    }
  };

  const handleVoiceOrSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!draft.trim()) {
      const win = window as unknown as {
        SpeechRecognition?: new () => {
          lang: string;
          onresult: ((ev: { results: { [i: number]: { [j: number]: { transcript: string } } } }) => void) | null;
          onerror: (() => void) | null;
          start: () => void;
        };
        webkitSpeechRecognition?: new () => {
          lang: string;
          onresult: ((ev: { results: { [i: number]: { [j: number]: { transcript: string } } } }) => void) | null;
          onerror: (() => void) | null;
          start: () => void;
        };
      };
      const Rec = win.SpeechRecognition || win.webkitSpeechRecognition;
      if (!Rec) {
        showToast('Type your message below.');
        return;
      }
      try {
        const rec = new Rec();
        rec.lang = currentLang === 'ur' ? 'ur-PK' : currentLang === 'ps' ? 'ps-AF' : 'en-US';
        showToast('Listening...');
        rec.onresult = (ev) => {
          const t = ev.results?.[0]?.[0]?.transcript;
          if (t) setDraft(t);
        };
        rec.onerror = () => showToast('Microphone unavailable — type message.');
        rec.start();
      } catch {
        showToast('Type your message below.');
      }
      return;
    }

    const text = draft;
    setDraft('');
    await handleSendMessage(text);
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between">
      <div className="p-4 pt-6 bg-white border-b border-slate-200 flex items-center justify-between shadow-sm">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={prevScreen}
            className="w-8 h-8 rounded-lg bg-slate-100 text-primaryText flex items-center justify-center"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <div className="w-9 h-9 rounded-full bg-emerald-50 text-emerald-800 font-bold flex items-center justify-center text-xs">
            {activeChatPartner?.initials || 'RC'}
          </div>
          <div>
            <h4 className="font-bold text-xs text-primaryText">
              {activeChatPartner?.name || 'Conversation'}
            </h4>
            <span className="text-[9px] text-emerald-600 font-semibold">
              <i
                className={`fa-solid fa-circle text-[6px] mr-1 ${
                  isPartnerOnline ? 'text-emerald-500' : 'text-slate-400'
                }`}
              ></i>
              {isPartnerOnline ? 'Online' : 'Offline'} • Pashto ⇄ Urdu
            </span>
          </div>
        </div>
        <button
          type="button"
          onClick={() => showToast('Real-time voice messaging active')}
          className="w-9 h-9 rounded-xl bg-softMint text-emerald-700 flex items-center justify-center"
        >
          <i className="fa-solid fa-volume-high text-xs"></i>
        </button>
      </div>

      <div className="flex-1 p-4 overflow-y-auto app-scrollbar space-y-3">
        {threadMessages.length === 0 ? (
          <div className="text-center py-10 text-xs text-secondaryText">
            Send a message or tap the microphone to start talking in Urdu, Pashto, or English.
          </div>
        ) : (
          threadMessages.map((msg) => {
            const isMine = user?.id === msg.sender_id;
            const timeLabel = new Date(msg.created_at).toLocaleTimeString([], {
              hour: '2-digit',
              minute: '2-digit',
            });

            if (!isMine) {
              return (
                <div key={msg.id} className="flex justify-start">
                  <div className="bg-white border border-slate-200 p-3 rounded-2xl rounded-tl-sm max-w-[82%] shadow-sm">
                    <div className="flex items-start justify-between gap-2 mb-1">
                      <p className="text-xs text-primaryText font-medium">{msg.original_text}</p>
                      <button
                        type="button"
                        onClick={() => speakText(msg.original_text)}
                        className="text-emerald-600 text-[10px] shrink-0"
                      >
                        <i className="fa-solid fa-volume-high"></i>
                      </button>
                    </div>
                    {msg.translated_text && (
                      <p className="text-[10px] text-emerald-700 bg-emerald-50 px-2 py-1 rounded font-medium">
                        {msg.translated_text}
                      </p>
                    )}
                    <span className="text-[9px] text-secondaryText mt-1 block text-right">
                      {timeLabel}
                    </span>
                  </div>
                </div>
              );
            }

            return (
              <div key={msg.id} className="flex justify-end">
                <div className="bg-emerald-700 text-white p-3 rounded-2xl rounded-tr-sm max-w-[82%] shadow-sm">
                  <p className="text-xs font-medium mb-1">{msg.original_text}</p>
                  {msg.translated_text && (
                    <p className="text-[10px] text-emerald-200 bg-emerald-900/60 px-2 py-1 rounded font-medium">
                      {msg.translated_text}
                    </p>
                  )}
                  <span className="text-[9px] text-emerald-200 mt-1 block text-right">
                    {timeLabel}
                  </span>
                </div>
              </div>
            );
          })
        )}
      </div>

      <form
        onSubmit={handleVoiceOrSend}
        className="p-3 bg-white border-t border-slate-200 flex items-center gap-2"
      >
        <input
          type="text"
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
          placeholder="Type or tap mic to speak..."
          className="flex-1 bg-lightBg border border-slate-200 rounded-xl px-4 py-2.5 text-xs text-primaryText focus:outline-none"
        />
        <button
          type="submit"
          className="w-11 h-11 rounded-xl bg-emerald-600 text-white flex items-center justify-center shadow-lg hover:bg-emerald-500 transition"
        >
          <i className={`fa-solid ${draft.trim() ? 'fa-paper-plane' : 'fa-microphone'} text-sm`}></i>
        </button>
      </form>
    </div>
  );
};

export const ProfileScreen: React.FC = () => {
  const {
    profile,
    privateDetails,
    jobs,
    user,
    authBusy,
    unreadMessagesCount,
    goToScreen,
    showToast,
    handleToggleAvailability,
    handleUpdateProfileInfo,
    handleChangePassword,
    handleSignOut,
  } = useApp();

  const [editing, setEditing] = useState(false);
  const [editName, setEditName] = useState(profile?.full_name || '');
  const [editProfession, setEditProfession] = useState(
    profile?.profession || 'Mason (راج مستری)',
  );
  const [editBio, setEditBio] = useState(profile?.voice_bio || '');
  const [editExp, setEditExp] = useState(String(profile?.experience_years ?? 0));
  const [editCity, setEditCity] = useState(profile?.city || 'Peshawar');
  const [editArea, setEditArea] = useState(profile?.area || 'Hayatabad');
  const [editPhone, setEditPhone] = useState(profile?.phone || '');

  const [changingPass, setChangingPass] = useState(false);
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmNewPassword, setConfirmNewPassword] = useState('');

  const role = profile?.role || 'worker';
  const initials = profile?.initials || 'RC';
  const fullName = profile?.full_name || (user?.email ? user.email.split('@')[0] : 'User');
  const email = privateDetails?.email || user?.email || '';
  const profession =
    profile?.profession || (role === 'household' ? 'Household Employer' : 'Skilled Worker');
  const city = profile?.city || 'Peshawar';
  const area = profile?.area || 'Hayatabad';
  const rating = profile?.rating ?? 5.0;
  const jobsDone = profile?.jobs_completed ?? 0;
  const verified = profile?.is_verified ?? false;
  const expYears = profile?.experience_years ?? 0;
  const isAvailable = profile?.is_available ?? true;

  const householdStats = useMemo(() => {
    if (!user) return { posted: 0, active: 0, completed: 0 };
    const own = jobs.filter((j) => j.household_id === user.id);
    return {
      posted: own.length,
      active: own.filter((j) => j.status === 'in_progress').length,
      completed: own.filter((j) => j.status === 'completed').length,
    };
  }, [jobs, user]);

  const speakBio = (text: string) => {
    if (!text.trim()) return;
    showToast('Playing introduction...');
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utter = new SpeechSynthesisUtterance(text);
      utter.rate = 0.95;
      window.speechSynthesis.speak(utter);
    }
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <div>
            <h2 className="text-xl font-bold text-primaryText">
              {role === 'household' ? 'User Profile' : 'Worker Profile'}
            </h2>
            <p className="text-[10px] text-secondaryText">
              {role === 'household' ? 'Household Employer Account' : 'Verified Skilled Worker Account'}
            </p>
          </div>
          <span
            className={`text-xs px-2.5 py-1 rounded-full font-semibold ${
              verified ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800'
            }`}
          >
            {verified ? 'CNIC Verified' : 'Unverified'}
          </span>
        </div>

        <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm text-center mb-4">
          <div className="w-20 h-20 rounded-full bg-emerald-600 text-white font-bold text-xl flex items-center justify-center mx-auto mb-3 border-4 border-emerald-100 shadow">
            {initials}
          </div>
          <h3 className="font-bold text-base text-primaryText">{fullName}</h3>
          {email && <p className="text-[11px] text-secondaryText mb-0.5">{email}</p>}
          {profile?.phone && (
            <p className="text-[11px] text-emerald-700 font-semibold mb-1">
              <i className="fa-solid fa-phone mr-1 text-[10px]"></i>
              {profile.phone}
            </p>
          )}
          <p className="text-xs text-emerald-700 font-semibold mb-1.5">
            {role === 'household' ? 'Household Employer' : profession} • {area}, {city}
          </p>

          <div className="flex items-center justify-center gap-2 text-xs font-bold mb-3">
            <span className="text-amber-500 flex items-center gap-1">
              <i className="fa-solid fa-star"></i> {rating}
            </span>
            <span className="text-slate-300">•</span>
            <span className="text-secondaryText font-medium">
              {role === 'household'
                ? `${householdStats.posted} Jobs Posted`
                : `${jobsDone} Jobs Completed`}
            </span>
          </div>

          {role === 'worker' && (
            <div className="mb-3 flex justify-center">
              <button
                type="button"
                onClick={() => void handleToggleAvailability()}
                className={`px-3 py-1.5 rounded-xl text-[11px] font-bold transition ${
                  isAvailable
                    ? 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                    : 'bg-slate-100 text-slate-600 border border-slate-200'
                }`}
              >
                <i
                  className={`fa-solid fa-circle text-[8px] mr-1.5 ${
                    isAvailable ? 'text-emerald-600' : 'text-slate-400'
                  }`}
                ></i>
                {isAvailable ? 'Available for Work' : 'Currently Busy'}
              </button>
            </div>
          )}

          <div className="grid grid-cols-2 gap-2 text-left pt-3 border-t border-slate-100">
            <div>
              <span className="text-[10px] text-secondaryText block">CNIC Status</span>
              <span
                className={`text-xs font-bold ${
                  verified ? 'text-emerald-700' : 'text-amber-600'
                }`}
              >
                <i className="fa-solid fa-shield-halved mr-1"></i>
                {verified
                  ? `Verified (${privateDetails?.cnic_masked || 'Protected'})`
                  : 'Not Verified'}
              </span>
            </div>
            <div>
              {role === 'household' ? (
                <>
                  <span className="text-[10px] text-secondaryText block">Active / Completed</span>
                  <span className="text-xs font-bold text-primaryText">
                    {householdStats.active} Active • {householdStats.completed} Done
                  </span>
                </>
              ) : (
                <>
                  <span className="text-[10px] text-secondaryText block">Experience</span>
                  <span className="text-xs font-bold text-primaryText">{expYears} Years</span>
                </>
              )}
            </div>
          </div>

          {profile?.voice_bio && (
            <div className="mt-3 pt-3 border-t border-slate-100 text-left flex items-start justify-between gap-2">
              <div>
                <span className="text-[10px] text-secondaryText font-bold uppercase block">
                  {role === 'household' ? 'Household Note' : 'Worker Bio'}
                </span>
                <p className="text-xs text-primaryText mt-0.5 leading-relaxed">
                  {profile.voice_bio}
                </p>
              </div>
              {role === 'worker' && (
                <button
                  type="button"
                  onClick={() => speakBio(profile.voice_bio)}
                  className="w-8 h-8 rounded-full bg-softMint text-emerald-700 flex items-center justify-center shrink-0"
                  title="Listen"
                >
                  <i className="fa-solid fa-volume-high text-xs"></i>
                </button>
              )}
            </div>
          )}
        </div>

        {editing && (
          <div className="bg-white p-4 rounded-2xl border border-emerald-200 shadow-sm mb-3 space-y-2.5 animate-fade-in-up">
            <h4 className="text-xs font-bold text-primaryText">
              Edit {role === 'household' ? 'User' : 'Worker'} Profile
            </h4>
            <div>
              <label className="block text-[10px] font-bold text-secondaryText mb-1">
                Full Name
              </label>
              <input
                type="text"
                value={editName}
                onChange={(e) => setEditName(e.target.value)}
                placeholder="Full Name"
                className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
              />
            </div>

            {role === 'worker' && (
              <div>
                <label className="block text-[10px] font-bold text-secondaryText mb-1">
                  Profession / Skill
                </label>
                <select
                  value={editProfession}
                  onChange={(e) => setEditProfession(e.target.value)}
                  className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
                >
                  <option>Mason (راج مستری)</option>
                  <option>Farm / Field Worker</option>
                  <option>Plumber</option>
                  <option>Carpenter</option>
                  <option>Painter</option>
                  <option>Electrician</option>
                  <option>General Helper</option>
                </select>
              </div>
            )}

            <div className="grid grid-cols-2 gap-2">
              <div>
                <label className="block text-[10px] font-bold text-secondaryText mb-1">City</label>
                <input
                  type="text"
                  value={editCity}
                  onChange={(e) => setEditCity(e.target.value)}
                  placeholder="Peshawar"
                  className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
                />
              </div>
              <div>
                <label className="block text-[10px] font-bold text-secondaryText mb-1">Area</label>
                <input
                  type="text"
                  value={editArea}
                  onChange={(e) => setEditArea(e.target.value)}
                  placeholder="Hayatabad"
                  className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
                />
              </div>
            </div>

            <div>
              <label className="block text-[10px] font-bold text-secondaryText mb-1">
                Phone Number (for Direct Call)
              </label>
              <input
                type="tel"
                value={editPhone}
                onChange={(e) => setEditPhone(e.target.value)}
                placeholder="0300-1234567"
                className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
              />
            </div>

            {role === 'worker' && (
              <div>
                <label className="block text-[10px] font-bold text-secondaryText mb-1">
                  Experience (Years)
                </label>
                <input
                  type="number"
                  min={0}
                  max={60}
                  value={editExp}
                  onChange={(e) => setEditExp(e.target.value)}
                  placeholder="Experience (Years)"
                  className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:outline-none focus:ring-2 focus:ring-emerald-600"
                />
              </div>
            )}

            <div>
              <label className="block text-[10px] font-bold text-secondaryText mb-1">
                {role === 'household' ? 'Household Note / Hiring Preferences' : 'Voice Bio / Introduction'}
              </label>
              <textarea
                rows={2}
                value={editBio}
                onChange={(e) => setEditBio(e.target.value)}
                placeholder={
                  role === 'household'
                    ? 'e.g. Home near Phase 3, usually need plumbing and masonry work...'
                    : 'Describe your work experience and skills...'
                }
                className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs text-primaryText resize-none focus:outline-none focus:ring-2 focus:ring-emerald-600"
              />
            </div>

            <div className="flex gap-2 pt-1">
              <button
                type="button"
                disabled={authBusy}
                onClick={async () => {
                  const ok = await handleUpdateProfileInfo({
                    fullName: editName,
                    bio: editBio,
                    expYears: role === 'worker' ? Number(editExp) || 0 : undefined,
                    area: editArea,
                    city: editCity,
                    phone: editPhone,
                    profession: role === 'worker' ? editProfession : undefined,
                  });
                  if (ok) setEditing(false);
                }}
                className="flex-1 py-2.5 bg-emerald-600 text-white rounded-xl text-xs font-bold disabled:opacity-60"
              >
                {authBusy ? 'Saving...' : 'Save Changes'}
              </button>
              <button
                type="button"
                onClick={() => setEditing(false)}
                className="px-3 py-2.5 bg-slate-100 text-secondaryText rounded-xl text-xs font-bold"
              >
                Cancel
              </button>
            </div>
          </div>
        )}

        {changingPass && (
          <div className="bg-white p-4 rounded-2xl border border-emerald-200 shadow-sm mb-3 space-y-2.5 animate-fade-in-up">
            <h4 className="text-xs font-bold text-primaryText">
              Change Password (15-Attempt Protected)
            </h4>
            <input
              type="password"
              value={currentPassword}
              onChange={(e) => setCurrentPassword(e.target.value)}
              placeholder="Current Password"
              className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText"
            />
            <input
              type="password"
              minLength={8}
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              placeholder="New Password (min 8 chars)"
              className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText"
            />
            <input
              type="password"
              minLength={8}
              value={confirmNewPassword}
              onChange={(e) => setConfirmNewPassword(e.target.value)}
              placeholder="Confirm New Password"
              className="w-full px-3 py-2 bg-lightBg border border-slate-200 rounded-xl text-xs font-semibold text-primaryText"
            />
            <div className="flex gap-2">
              <button
                type="button"
                disabled={authBusy}
                onClick={async () => {
                  const ok = await handleChangePassword({
                    currentPassword,
                    newPassword,
                    confirmPassword: confirmNewPassword,
                  });
                  if (ok) {
                    setCurrentPassword('');
                    setNewPassword('');
                    setConfirmNewPassword('');
                    setChangingPass(false);
                  }
                }}
                className="flex-1 py-2 bg-emerald-600 text-white rounded-xl text-xs font-bold disabled:opacity-60"
              >
                {authBusy ? 'Updating...' : 'Update Password'}
              </button>
              <button
                type="button"
                onClick={() => setChangingPass(false)}
                className="px-3 py-2 bg-slate-100 text-secondaryText rounded-xl text-xs font-bold"
              >
                Cancel
              </button>
            </div>
          </div>
        )}

        <div className="space-y-2">
          {!verified && (
            <div
              onClick={() => goToScreen(6)}
              className="bg-amber-50 p-3.5 rounded-xl border border-amber-200 flex items-center justify-between cursor-pointer shadow-sm"
            >
              <span className="text-xs font-bold text-amber-800">
                Upload CNIC / Verify Identity (Optional)
              </span>
              <i className="fa-solid fa-chevron-right text-xs text-amber-700"></i>
            </div>
          )}
          <div
            onClick={() => {
              setEditName(fullName);
              setEditProfession(profile?.profession || 'Mason (راج مستری)');
              setEditBio(profile?.voice_bio || '');
              setEditExp(String(profile?.experience_years ?? 0));
              setEditCity(profile?.city || 'Peshawar');
              setEditArea(profile?.area || 'Hayatabad');
              setEditPhone(profile?.phone || '');
              setChangingPass(false);
              setEditing(true);
            }}
            className="bg-white p-3.5 rounded-xl border border-slate-200 flex items-center justify-between cursor-pointer shadow-sm"
          >
            <span className="text-xs font-bold text-primaryText">
              Edit {role === 'household' ? 'User Profile & Address' : 'Worker Profile & Voice Bio'}
            </span>
            <i className="fa-solid fa-chevron-right text-xs text-secondaryText"></i>
          </div>
          <div
            onClick={() => {
              setEditing(false);
              setChangingPass((prev) => !prev);
            }}
            className="bg-white p-3.5 rounded-xl border border-slate-200 flex items-center justify-between cursor-pointer shadow-sm"
          >
            <span className="text-xs font-bold text-primaryText">Change Account Password</span>
            <i className="fa-solid fa-chevron-right text-xs text-secondaryText"></i>
          </div>
          <div
            onClick={() => goToScreen(4)}
            className="bg-white p-3.5 rounded-xl border border-slate-200 flex items-center justify-between cursor-pointer shadow-sm"
          >
            <span className="text-xs font-bold text-primaryText">
              Change App Language (اردو / پښتو)
            </span>
            <i className="fa-solid fa-chevron-right text-xs text-secondaryText"></i>
          </div>
          <div
            onClick={() => void handleSignOut()}
            className="bg-red-50 p-3.5 rounded-xl border border-red-200 flex items-center justify-between cursor-pointer shadow-sm"
          >
            <span className="text-xs font-bold text-red-700">Sign Out</span>
            <i className="fa-solid fa-right-from-bracket text-xs text-red-600"></i>
          </div>
        </div>
      </div>

      <BottomNav
        role={role}
        activeIdx={role === 'household' ? 4 : 3}
        unreadMessages={unreadMessagesCount}
        onNavigate={goToScreen}
      />
    </div>
  );
};

export const HouseholdHomeScreen: React.FC = () => {
  const {
    profile,
    nearbyWorkers,
    notifications,
    unreadMessagesCount,
    unreadNotificationsCount,
    dataLoading,
    goToScreen,
    markNotificationsRead,
    openChatWith,
    openLiveTrackingForWorker,
    showToast,
  } = useApp();

  const [notifOpen, setNotifOpen] = useState(false);
  const [selectedWorker, setSelectedWorker] = useState<Profile | null>(null);
  const householdName = profile?.full_name || 'Household';

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-y-auto app-scrollbar relative">
      <div className="p-5">
        <div className="flex items-center justify-between mb-4 pt-2">
          <div
            onClick={() => goToScreen(15)}
            className="flex items-center gap-3 cursor-pointer"
            title="Open User Profile"
          >
            <div className="w-10 h-10 rounded-full bg-emerald-600 text-white font-bold flex items-center justify-center border-2 border-emerald-200 shadow-sm text-xs">
              {profile?.initials || 'HH'}
            </div>
            <div>
              <p className="text-[10px] text-secondaryText">Welcome back</p>
              <h3 className="font-bold text-sm text-primaryText">{householdName} (Household)</h3>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => goToScreen(11)}
              className="px-3 py-2 bg-emerald-600 hover:bg-emerald-500 text-white rounded-xl text-[11px] font-bold shadow-sm flex items-center gap-1"
            >
              <i className="fa-solid fa-plus text-[10px]"></i> Post Job
            </button>
            <button
              type="button"
              onClick={() => setNotifOpen(true)}
              className="w-9 h-9 rounded-xl bg-white border border-slate-200 flex items-center justify-center text-primaryText shadow-sm relative"
            >
              <i className="fa-solid fa-bell text-sm"></i>
              {unreadNotificationsCount > 0 && (
                <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-amber-500 rounded-full"></span>
              )}
            </button>
          </div>
        </div>

        <div
          onClick={() => goToScreen(11)}
          className="bg-gradient-to-r from-emerald-700 to-teal-600 text-white p-5 rounded-2xl shadow-lg mb-5 cursor-pointer hover:opacity-95 transition"
        >
          <div className="flex items-center justify-between">
            <div>
              <h4 className="font-bold text-sm mb-1">Need Daily-Wage Workers?</h4>
              <p className="text-[10px] text-emerald-100">
                Post a job in seconds with voice or text.
              </p>
            </div>
            <div className="w-10 h-10 rounded-xl bg-white/20 flex items-center justify-center text-white">
              <i className="fa-solid fa-plus text-base"></i>
            </div>
          </div>
        </div>

        <div className="flex items-center justify-between mb-3">
          <h4 className="font-bold text-xs text-primaryText uppercase tracking-wider">
            Available Workers Nearby
          </h4>
          <span
            onClick={() => void openLiveTrackingForWorker(nearbyWorkers[0] || null)}
            className="text-[10px] text-emerald-700 font-bold cursor-pointer hover:underline"
          >
            View Map
          </span>
        </div>

        <div className="space-y-3">
          {dataLoading && nearbyWorkers.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center text-xs text-secondaryText">
              <i className="fa-solid fa-spinner fa-spin mr-2 text-emerald-600"></i>
              Finding available workers...
            </div>
          ) : nearbyWorkers.length === 0 ? (
            <div className="bg-white p-6 rounded-2xl border border-slate-200 text-center space-y-2">
              <p className="text-xs font-bold text-primaryText">No workers online yet</p>
              <p className="text-[11px] text-secondaryText">
                Post a job now and available workers will be notified in real time.
              </p>
            </div>
          ) : (
            nearbyWorkers.map((w) => (
              <div
                key={w.id}
                onClick={() => setSelectedWorker(w)}
                className="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm flex items-center justify-between cursor-pointer hover:border-emerald-500 transition"
              >
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-emerald-50 text-emerald-700 font-bold flex items-center justify-center text-xs">
                    {w.initials}
                  </div>
                  <div>
                    <h5 className="font-bold text-xs text-primaryText flex items-center gap-1.5">
                      <span>
                        {w.full_name} ({(w.profession || 'Worker').split('(')[0].trim()})
                      </span>
                      {w.is_verified && (
                        <i
                          className="fa-solid fa-circle-check text-emerald-600 text-[10px]"
                          title="CNIC Verified"
                        ></i>
                      )}
                    </h5>
                    <p className="text-[10px] text-secondaryText">
                      <i className="fa-solid fa-star text-amber-500"></i> {w.rating} • {w.area} •{' '}
                      {w.experience_years}y exp
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-1.5" onClick={(e) => e.stopPropagation()}>
                  <button
                    type="button"
                    onClick={() =>
                      void openChatWith({ id: w.id, name: w.full_name, initials: w.initials })
                    }
                    className="w-8 h-8 rounded-xl bg-softMint text-emerald-700 flex items-center justify-center"
                    title="Message worker"
                  >
                    <i className="fa-solid fa-comment text-xs"></i>
                  </button>
                  <button
                    type="button"
                    onClick={() => goToScreen(11)}
                    className="px-3 py-1.5 bg-emerald-600 text-white text-xs font-semibold rounded-xl shadow"
                  >
                    Hire
                  </button>
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      {selectedWorker && (
        <div className="absolute inset-0 z-40 bg-slate-900/50 backdrop-blur-[1px] flex items-end sm:items-center justify-center p-3">
          <div className="bg-white w-full rounded-2xl border border-slate-200 shadow-2xl p-5 space-y-3">
            <div className="flex items-center justify-between pb-2 border-b border-slate-100">
              <span className="text-xs font-bold text-primaryText">Worker Profile</span>
              <button
                type="button"
                onClick={() => setSelectedWorker(null)}
                className="w-7 h-7 rounded-lg bg-slate-100 text-secondaryText flex items-center justify-center"
              >
                <i className="fa-solid fa-xmark text-xs"></i>
              </button>
            </div>

            <div className="flex items-center gap-3">
              <div className="w-14 h-14 rounded-full bg-emerald-600 text-white font-bold text-lg flex items-center justify-center">
                {selectedWorker.initials}
              </div>
              <div>
                <h4 className="font-bold text-sm text-primaryText flex items-center gap-1.5">
                  {selectedWorker.full_name}
                  {selectedWorker.is_verified && (
                    <i className="fa-solid fa-circle-check text-emerald-600 text-xs"></i>
                  )}
                </h4>
                <p className="text-xs text-emerald-700 font-semibold">
                  {selectedWorker.profession}
                </p>
                <p className="text-[11px] text-secondaryText">
                  {selectedWorker.area}, {selectedWorker.city} • {selectedWorker.experience_years}{' '}
                  Years Exp
                </p>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-2 text-center bg-slate-50 p-2.5 rounded-xl border border-slate-100">
              <div>
                <span className="text-[10px] text-secondaryText block">Rating</span>
                <span className="text-xs font-bold text-amber-600">
                  <i className="fa-solid fa-star mr-1"></i>
                  {selectedWorker.rating}
                </span>
              </div>
              <div>
                <span className="text-[10px] text-secondaryText block">Jobs Completed</span>
                <span className="text-xs font-bold text-primaryText">
                  {selectedWorker.jobs_completed}
                </span>
              </div>
            </div>

            {selectedWorker.voice_bio && (
              <div className="p-3 bg-softMint rounded-xl border border-emerald-200 flex items-start justify-between gap-2">
                <p className="text-xs text-primaryText">{selectedWorker.voice_bio}</p>
                <button
                  type="button"
                  onClick={() => {
                    showToast('Playing worker intro...');
                    if ('speechSynthesis' in window) {
                      window.speechSynthesis.cancel();
                      window.speechSynthesis.speak(
                        new SpeechSynthesisUtterance(selectedWorker.voice_bio),
                      );
                    }
                  }}
                  className="w-8 h-8 rounded-full bg-emerald-600 text-white flex items-center justify-center shrink-0"
                >
                  <i className="fa-solid fa-volume-high text-xs"></i>
                </button>
              </div>
            )}

            <div className="grid grid-cols-2 gap-2 pt-1">
              <button
                type="button"
                onClick={() => {
                  const target = selectedWorker;
                  setSelectedWorker(null);
                  void openChatWith({
                    id: target.id,
                    name: target.full_name,
                    initials: target.initials,
                  });
                }}
                className="py-2.5 bg-softMint text-emerald-800 rounded-xl text-xs font-bold"
              >
                <i className="fa-solid fa-comment mr-1"></i> Chat
              </button>
              <button
                type="button"
                onClick={() => {
                  setSelectedWorker(null);
                  goToScreen(11);
                }}
                className="py-2.5 bg-emerald-600 text-white rounded-xl text-xs font-bold"
              >
                Post Job to Hire
              </button>
            </div>
          </div>
        </div>
      )}

      {notifOpen && (
        <NotificationSheet
          notifications={notifications}
          onClose={() => setNotifOpen(false)}
          onMarkAllRead={() => void markNotificationsRead()}
        />
      )}

      <BottomNav
        role="household"
        activeIdx={0}
        unreadMessages={unreadMessagesCount}
        onNavigate={goToScreen}
      />
    </div>
  );
};
