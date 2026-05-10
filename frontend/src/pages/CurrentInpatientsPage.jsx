import { useMemo, useState } from 'react';
import { patientApi } from '../api/patientApi';

function formatDateTime(value) {
  if (!value) return '-';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return String(value).replace('T', ' ');
  return date.toLocaleString('vi-VN', {
    hour: '2-digit',
    minute: '2-digit',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  });
}

export default function CurrentInpatientsPage() {
  const [departmentId, setDepartmentId] = useState('');
  const [keyword, setKeyword] = useState('');
  const [inpatients, setInpatients] = useState([]);
  const [loading, setLoading] = useState(false);
  const [hasSearched, setHasSearched] = useState(false);
  const [alert, setAlert] = useState({ show: false, message: '', type: '' });

  const filteredInpatients = useMemo(() => {
    const term = keyword.trim().toLowerCase();
    if (!term) return inpatients;

    return inpatients.filter((item) => {
      return [
        item.patientId,
        item.patientName,
        item.roomName,
        item.bedId,
        item.admissionTime,
      ].some((value) => String(value || '').toLowerCase().includes(term));
    });
  }, [inpatients, keyword]);

  async function handleSearch(event) {
    event.preventDefault();

    if (!departmentId.trim()) {
      setAlert({ show: true, message: 'Mã khoa không được để trống', type: 'error' });
      return;
    }

    setLoading(true);
    setHasSearched(true);
    setAlert({ show: false, message: '', type: '' });

    try {
      const data = await patientApi.getCurrentInpatients(departmentId.trim());
      setInpatients(data);
      if (data.length === 0) {
        setAlert({ show: true, message: 'Không có bệnh nhân nội trú hiện tại trong khoa này.', type: 'info' });
      }
    } catch (error) {
      setInpatients([]);
      setAlert({ show: true, message: error.message || 'Không thể lấy danh sách bệnh nhân nội trú', type: 'error' });
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="flex flex-col gap-6 h-full animate-fade-in-up">
      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6">
        <h1 className="text-2xl font-bold text-[#034EA2] mb-6">Bệnh nhân Nội trú Hiện tại</h1>

        <form onSubmit={handleSearch} className="grid grid-cols-1 md:grid-cols-[1fr_1fr_auto] items-end gap-4">
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Mã khoa (Department ID)</label>
            <input
              value={departmentId}
              onChange={(event) => setDepartmentId(event.target.value)}
              placeholder="Ví dụ: K01"
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Lọc trong kết quả</label>
            <input
              value={keyword}
              onChange={(event) => setKeyword(event.target.value)}
              placeholder="Mã BN, tên, phòng, giường"
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700"
            />
          </div>
          <button type="submit" disabled={loading} className="px-8 py-3 bg-[#034EA2] hover:bg-blue-800 text-white font-bold rounded-xl transition-all shadow-md shadow-blue-200 whitespace-nowrap disabled:bg-slate-400">
            {loading ? 'Đang tải...' : 'Tra cứu'}
          </button>
        </form>

        {alert.show && (
          <div className={`mt-6 p-4 rounded-xl font-medium flex items-center gap-3 ${alert.type === 'error' ? 'bg-red-50 text-red-700 border border-red-100' : 'bg-blue-50 text-blue-700 border border-blue-100'}`}>
            {alert.message}
          </div>
        )}
      </div>

      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 flex-1 flex flex-col overflow-hidden">
        <div className="overflow-auto flex-1">
          <table className="w-full text-left border-collapse min-w-[760px]">
            <thead className="text-xs font-bold text-slate-500 uppercase bg-white sticky top-0 z-20 shadow-sm">
              <tr>
                <th className="py-5 px-6 border-b border-slate-200">Mã bệnh nhân</th>
                <th className="py-5 px-6 border-b border-slate-200">Tên bệnh nhân</th>
                <th className="py-5 px-6 border-b border-slate-200">Phòng</th>
                <th className="py-5 px-6 border-b border-slate-200">Giường</th>
                <th className="py-5 px-6 border-b border-slate-200">Thời gian nhập viện</th>
              </tr>
            </thead>
            <tbody className="text-sm text-slate-700">
              {loading && (
                <tr>
                  <td colSpan="5" className="text-center py-12 text-slate-500 font-semibold">Đang tải danh sách bệnh nhân nội trú...</td>
                </tr>
              )}
              {!loading && !hasSearched && (
                <tr>
                  <td colSpan="5" className="text-center py-12 text-slate-400 italic">Nhập mã khoa để tra cứu bệnh nhân nội trú hiện tại.</td>
                </tr>
              )}
              {!loading && hasSearched && inpatients.length === 0 && (
                <tr>
                  <td colSpan="5" className="text-center py-12 text-slate-400 italic">Không có bệnh nhân nội trú hiện tại.</td>
                </tr>
              )}
              {!loading && hasSearched && inpatients.length > 0 && filteredInpatients.length === 0 && (
                <tr>
                  <td colSpan="5" className="text-center py-12 text-slate-400 italic">Không tìm thấy bệnh nhân phù hợp bộ lọc.</td>
                </tr>
              )}
              {!loading && filteredInpatients.map((item) => (
                <tr key={`${item.patientId}-${item.bedId}`} className="border-b border-slate-50 hover:bg-slate-50/80 transition-colors">
                  <td className="py-4 px-6 font-bold text-[#00A8E8]">{item.patientId}</td>
                  <td className="py-4 px-6 font-medium text-slate-900">{item.patientName || '-'}</td>
                  <td className="py-4 px-6">{item.roomName || '-'}</td>
                  <td className="py-4 px-6">
                    <span className="px-3 py-1 rounded-full text-xs font-bold bg-blue-50 text-blue-600">{item.bedId || '-'}</span>
                  </td>
                  <td className="py-4 px-6">{formatDateTime(item.admissionTime)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
