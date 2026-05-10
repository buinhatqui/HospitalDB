import { useState } from 'react';
import { patientApi } from '../api/patientApi';

export default function WorkingDaysPage() {
  const [staffId, setStaffId] = useState('');
  const [totalWorkingDays, setTotalWorkingDays] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function handleCount(event) {
    event.preventDefault();

    if (!staffId.trim()) {
      setError('Mã nhân viên không được để trống');
      setTotalWorkingDays(null);
      return;
    }

    setLoading(true);
    setError('');
    setTotalWorkingDays(null);

    try {
      const result = await patientApi.countWorkingDays(staffId.trim());
      setTotalWorkingDays(result);
    } catch (err) {
      setError(err.message || 'Không thể đếm số ngày làm việc');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="p-6 h-[calc(100vh-2rem)] flex flex-col gap-6 animate-fade-in-up">
      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-8 max-w-2xl mx-auto w-full mt-10">
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-blue-100 text-blue-600 mb-4">
            <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3M5 11h14M7 21h10a2 2 0 002-2V7H5v12a2 2 0 002 2z"></path></svg>
          </div>
          <h1 className="text-3xl font-bold text-slate-800">Thống kê Ngày làm việc</h1>
          <p className="text-slate-500 mt-2">Đếm số ngày làm việc của nhân viên</p>
        </div>

        <form onSubmit={handleCount} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Mã nhân viên (Staff ID)</label>
            <input
              type="text"
              placeholder="Ví dụ: ST01"
              value={staffId}
              onChange={(event) => setStaffId(event.target.value)}
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-slate-500 uppercase"
            />
          </div>

          <button type="submit" disabled={loading} className="w-full bg-slate-800 hover:bg-slate-900 text-white font-bold py-4 rounded-xl transition-all shadow-md disabled:bg-slate-400">
            {loading ? 'Đang thống kê...' : 'Đếm ngày làm việc'}
          </button>
        </form>

        {error && <div className="mt-6 p-4 bg-red-50 text-red-700 border border-red-200 rounded-xl text-center font-medium">{error}</div>}

        {totalWorkingDays !== null && !error && (
          <div className="mt-8 p-6 bg-slate-50 border border-slate-200 rounded-xl text-center animate-fade-in-up">
            <p className="text-slate-700 font-medium mb-1">
              Nhân viên <span className="text-slate-900 font-bold">{staffId.trim()}</span> đã làm việc
            </p>
            <div className="text-5xl font-black text-blue-600 mt-2">
              {totalWorkingDays} <span className="text-2xl text-slate-500 font-bold">ngày</span>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
