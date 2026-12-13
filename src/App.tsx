import React from 'react';
import { AppProvider, useApp } from './context/AppContext';
import {
  CnicVerificationScreen,
  EmailAuthScreen,
  ForgotPasswordScreen,
  GetStartedScreen,
  LanguageSelectionScreen,
  SelectProfessionScreen,
  SplashScreen,
  VoiceRegistrationScreen,
} from './screens/OnboardingAuthScreens';
import {
  ChatScreen,
  HouseholdHomeScreen,
  JobDetailsScreen,
  LiveMapScreen,
  MessagesScreen,
  MyJobsScreen,
  PostJobScreen,
  ProfileScreen,
  WorkerHomeScreen,
} from './screens/MainAppScreens';

function ActiveScreenViewport() {
  const { currentScreenIndex } = useApp();

  switch (currentScreenIndex) {
    case 0:
      return <SplashScreen />;
    case 1:
      return <GetStartedScreen />;
    case 2:
      return <EmailAuthScreen />;
    case 3:
      return <ForgotPasswordScreen />;
    case 4:
      return <LanguageSelectionScreen />;
    case 5:
      return <VoiceRegistrationScreen />;
    case 6:
      return <CnicVerificationScreen />;
    case 7:
      return <SelectProfessionScreen />;
    case 8:
      return <WorkerHomeScreen />;
    case 9:
      return <JobDetailsScreen />;
    case 10:
      return <LiveMapScreen />;
    case 11:
      return <PostJobScreen />;
    case 12:
      return <MyJobsScreen />;
    case 13:
      return <MessagesScreen />;
    case 14:
      return <ChatScreen />;
    case 15:
      return <ProfileScreen />;
    case 16:
      return <HouseholdHomeScreen />;
    default:
      return <SplashScreen />;
  }
}

function RozgarAppShell() {
  const { toastMessage } = useApp();

  return (
    <div className="min-h-screen w-full bg-slate-100 sm:bg-gradient-to-br sm:from-slate-100 sm:via-emerald-50/40 sm:to-slate-200 flex items-center justify-center sm:p-4 selection:bg-emerald-100 selection:text-emerald-900">
      <div className="w-full max-w-[430px] min-h-screen sm:min-h-[760px] sm:h-[820px] sm:max-h-[92vh] bg-lightBg sm:rounded-[32px] sm:shadow-2xl sm:border sm:border-slate-200/90 overflow-hidden flex flex-col relative font-sans">
        <ActiveScreenViewport />

        {toastMessage && (
          <div className="absolute bottom-20 left-1/2 transform -translate-x-1/2 bg-slate-900 text-white text-xs px-4 py-2.5 rounded-xl shadow-2xl z-50 transition-all duration-300 font-medium border border-slate-700 flex items-center gap-2 whitespace-nowrap max-w-[360px] truncate">
            <i className="fa-solid fa-circle-info text-emerald-400 shrink-0"></i>
            <span className="truncate">{toastMessage}</span>
          </div>
        )}
      </div>
    </div>
  );
}

export default function App() {
  return (
    <AppProvider>
      <RozgarAppShell />
    </AppProvider>
  );
}
