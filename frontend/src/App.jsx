import { useState } from 'react';
import PatientPage from './pages/PatientPage';
import BillStatisticsPage from './pages/BillStatisticsPage';
import ServiceStatisticsPage from './pages/ServiceStatisticsPage';
import AppointmentSearchPage from './pages/AppointmentSearchPage';
import CurrentInpatientsPage from './pages/CurrentInpatientsPage';
import WorkingDaysPage from './pages/WorkingDaysPage';

function App() {
  const [activeTab, setActiveTab] = useState('patients');

  const renderContent = () => {
    switch (activeTab) {
      case 'patients': return <PatientPage />;
      case 'appointments': return <AppointmentSearchPage />;
      case 'inpatients': return <CurrentInpatientsPage />;
      case 'bills': return <BillStatisticsPage />;
      case 'services': return <ServiceStatisticsPage />;
      case 'working-days': return <WorkingDaysPage />;
      default: return <PatientPage />;
    }
  };

  const NavButton = ({ id, icon, label }) => {
    const isActive = activeTab === id;
    return (
      <button 
        onClick={() => setActiveTab(id)}
        className={`w-full flex items-center gap-3 px-4 py-3.5 mb-2 rounded-xl font-semibold transition-all duration-300 group
          ${isActive 
            ? 'bg-blue-600 shadow-md shadow-blue-200 text-white' 
            : 'text-slate-500 hover:bg-slate-100 hover:text-slate-800'}`}
      >
        <span className={`${isActive ? 'text-white' : 'text-slate-400 group-hover:text-blue-500'} transition-colors`}>
          {icon}
        </span>
        {label}
      </button>
    );
  };

  return (
    <div className="flex h-screen bg-[#F4F7FE] font-sans">
      
      <div className="w-72 bg-white flex flex-col shadow-[10px_0_20px_rgba(0,0,0,0.02)] z-20">
        <div className="p-8 flex items-center gap-4">
          <img src="/logo.png" alt="Logo" className="h-10 w-auto" />
          
          <h1 className="text-2xl font-black tracking-tighter leading-none">
            <span className="bg-clip-text text-transparent bg-gradient-to-r from-[#034EA2] to-[#00A8E8]">
              BK hospital
            </span>
          </h1>
        </div>

        <nav className="flex-1 px-4 mt-2">
          <p className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3 mt-4 px-4">Quản lý Y tế</p>
          
          <NavButton id="patients" label="Hồ sơ Bệnh nhân" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path></svg>
          } />

          <NavButton id="appointments" label="Tra cứu Lịch khám" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3M5 11h14M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
          } />

          <NavButton id="inpatients" label="Bệnh nhân Nội trú" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M3 21h18M5 21V7a2 2 0 012-2h10a2 2 0 012 2v14M9 21v-6h6v6M9 10h.01M15 10h.01"></path></svg>
          } />
          
          <p className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3 mt-8 px-4">Báo cáo & Thống kê</p>

          <NavButton id="bills" label="Doanh thu Hóa đơn" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path></svg>
          } />
          
          <NavButton id="services" label="Lượt khám Dịch vụ" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M7 12l3-3 3 3 4-4M8 21l4-4 4 4M3 4h18M4 4h16v12a1 1 0 01-1 1H5a1 1 0 01-1-1V4z"></path></svg>
          } />

          <NavButton id="working-days" label="Ngày làm việc" icon={
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3M5 11h14M9 16l2 2 4-4M5 21h14a2 2 0 002-2V7H3v12a2 2 0 002 2z"></path></svg>
          } />
        </nav>
      </div>

      <div className="flex-1 flex flex-col overflow-hidden">
        
        <header className="h-20 bg-white/60 backdrop-blur-md border-b border-slate-200/60 flex items-center justify-between px-8 z-10 sticky top-0">
          <div>
            <h2 className="text-xl font-bold text-slate-800">
              {activeTab === 'patients' && 'Quản lý Bệnh nhân'}
              {activeTab === 'appointments' && 'Tra cứu Lịch khám'}
              {activeTab === 'inpatients' && 'Bệnh nhân Nội trú'}
              {activeTab === 'bills' && 'Thống kê Doanh thu'}
              {activeTab === 'services' && 'Tần suất Dịch vụ'}
              {activeTab === 'working-days' && 'Ngày làm việc'}
            </h2>
            <p className="text-sm text-slate-500 font-medium">Hệ thống Quản lý Bệnh viện Đa khoa</p>
          </div>

          <div className="flex items-center gap-6">
            <div className="flex items-center gap-3">
              <img src="https://ui-avatars.com/api/?name=Admin+BK&background=0D8ABC&color=fff&rounded=true" alt="Admin" className="w-10 h-10 rounded-full shadow-sm border-2 border-white" />
              <div className="hidden md:block text-left">
                <p className="text-sm font-bold text-slate-800 leading-tight">Admin</p>
                <p className="text-xs text-slate-500 font-medium">Quản trị viên</p>
              </div>
            </div>
          </div>
        </header>

        <main className="flex-1 overflow-auto p-4">
          {renderContent()}
        </main>
      </div>
    </div>
  );
}

export default App;
