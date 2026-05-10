export default function AppSidebar({ setPage }) {
  return (
    <div className="h-screen w-64 bg-white border-r border-gray-200 flex flex-col shadow-sm">
      

      <div className="flex items-center gap-3 px-6 h-20 border-b border-gray-100 cursor-pointer group">
        

        <img 
          src="/logo.png" 
          alt="BK Hospital Logo" 
          className="w-10 h-10 object-contain drop-shadow-lg group-hover:scale-110 group-hover:rotate-3 transition-all duration-300 ease-out"
        />
        

        <h1 className="text-2xl font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-blue-700 to-cyan-500 tracking-tight group-hover:to-blue-700 transition-all duration-500">
          BK Hospital
        </h1>
        
      </div>


      <nav className="flex-1 px-4 py-6 space-y-3">
        <button 
          onClick={() => setPage('dashboard')}
          className="w-full flex items-center gap-3 px-4 py-3 text-gray-700 bg-transparent rounded-xl hover:bg-blue-50 hover:text-blue-700 transition-all font-semibold"
        >
          <span className="text-xl">📊</span> Dashboard
        </button>

        <button 
          onClick={() => setPage('patients')}
          className="w-full flex items-center gap-3 px-4 py-3 text-gray-700 bg-transparent rounded-xl hover:bg-blue-50 hover:text-blue-700 transition-all font-semibold"
        >
          <span className="text-xl">👥</span> Quản lý Bệnh nhân
        </button>

        <button 
          onClick={() => setPage('billing')}
          className="w-full flex items-center gap-3 px-4 py-3 text-gray-700 bg-transparent rounded-xl hover:bg-blue-50 hover:text-blue-700 transition-all font-semibold"
        >
          <span className="text-xl">🧾</span> Thống kê Hóa đơn
        </button>
            <button 
          onClick={() => setPage('service')}
          className="w-full flex items-center gap-3 px-4 py-3 text-gray-700 bg-transparent rounded-xl hover:bg-blue-50 hover:text-blue-700 transition-all font-semibold"
        >
          <span className="text-xl">📈</span> Thống kê Dịch vụ
        </button>
      </nav>



    </div>
  );
}