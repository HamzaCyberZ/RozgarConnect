import React from 'react';

interface BottomNavProps {
  role: 'worker' | 'household';
  activeIdx: number;
  unreadMessages?: number;
  onNavigate: (screenIdx: number) => void;
}

export const BottomNav: React.FC<BottomNavProps> = ({
  role,
  activeIdx,
  unreadMessages = 0,
  onNavigate,
}) => {
  const items =
    role === 'worker'
      ? [
          { idx: 8, icon: 'fa-house', label: 'Home' },
          { idx: 12, icon: 'fa-briefcase', label: 'My Jobs' },
          { idx: 13, icon: 'fa-comments', label: 'Messages', badge: unreadMessages },
          { idx: 15, icon: 'fa-user', label: 'Profile' },
        ]
      : [
          { idx: 16, icon: 'fa-house', label: 'Home' },
          { idx: 11, icon: 'fa-circle-plus', label: 'Post Job' },
          { idx: 12, icon: 'fa-briefcase', label: 'My Jobs' },
          { idx: 13, icon: 'fa-comments', label: 'Messages', badge: unreadMessages },
          { idx: 15, icon: 'fa-user', label: 'Profile' },
        ];

  return (
    <nav className="bg-white border-t border-slate-200 px-3 py-2 flex items-center justify-around sticky bottom-0 z-20 shadow-lg">
      {items.map((item, i) => (
        <button
          key={item.label}
          type="button"
          onClick={() => onNavigate(item.idx)}
          className={`relative flex flex-col items-center py-1.5 px-2.5 rounded-xl transition ${
            activeIdx === i
              ? 'text-emerald-700 font-bold bg-softMint'
              : 'text-secondaryText hover:text-primaryText'
          }`}
        >
          <i className={`fa-solid ${item.icon} text-base mb-0.5`}></i>
          <span className="text-[10px]">{item.label}</span>
          {item.badge && item.badge > 0 ? (
            <span className="absolute top-0.5 right-1.5 min-w-[16px] h-4 px-1 bg-emerald-600 text-white rounded-full text-[9px] font-bold flex items-center justify-center">
              {item.badge > 9 ? '9+' : item.badge}
            </span>
          ) : null}
        </button>
      ))}
    </nav>
  );
};
