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

function statusClass(status) {
  const normalized = String(status || '').toLowerCase();
  if (normalized.includes('cancel')) return 'bg-red-50 text-red-600';
  if (normalized.includes('complete') || normalized.includes('done')) return 'bg-emerald-50 text-emerald-600';
  if (normalized.includes('pending')) return 'bg-amber-50 text-amber-600';
  return 'bg-blue-50 text-blue-600';
}

export default function AppointmentSearchPage() {
  const [doctorId, setDoctorId] = useState('');
  const [date, setDate] = useState('');
  const [keyword, setKeyword] = useState('');
  const [appointments, setAppointments] = useState([]);
  const [loading, setLoading] = useState(false);
  const [hasSearched, setHasSearched] = useState(false);
  const [alert, setAlert] = useState({ show: false, message: '', type: '' });

  const filteredAppointments = useMemo(() => {
    const term = keyword.trim().toLowerCase();
    if (!term) return appointments;

    return appointments.filter((item) => {
      return [
        item.appointmentId,
        item.status,
        item.doctorName,
        item.roomName,
        item.departmentName,
      ].some((value) => String(value || '').toLowerCase().includes(term));
    });
  }, [appointments, keyword]);

  async function handleSearch(event) {
    event.preventDefault();

    if (!doctorId.trim()) {
      setAlert({ show: true, message: 'Mã bác sĩ không được để trống', type: 'error' });
      return;
    }

    if (!date) {
      setAlert({ show: true, message: 'Ngày khám không được để trống', type: 'error' });
      return;
    }

    setLoading(true);
    setHasSearched(true);
    setAlert({ show: false, message: '', type: '' });

    try {
      const data = await patientApi.searchAppointments(doctorId.trim(), date);
      setAppointments(data);
      if (data.length === 0) {
        setAlert({ show: true, message: 'Không có lịch khám phù hợp.', type: 'info' });
      }
    } catch (error) {
      setAppointments([]);
      setAlert({ show: true, message: error.message || 'Không thể lấy danh sách lịch khám', type: 'error' });
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="flex flex-col gap-6 h-full animate-fade-in-up">
      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6">
        <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4 mb-6">
          <div>
            <h1 className="text-2xl font-bold text-[#034EA2]">Tra cứu Lịch khám</h1>
          </div>
        </div>

        <form onSubmit={handleSearch} className="grid grid-cols-1 md:grid-cols-[1fr_1fr_1fr_auto] items-end gap-4">
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Mã bác sĩ (Doctor ID)</label>
            <input
              value={doctorId}
              onChange={(event) => setDoctorId(event.target.value)}
              placeholder="Ví dụ: BS01"
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Ngày khám</label>
            <input
              type="date"
              value={date}
              onChange={(event) => setDate(event.target.value)}
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Lọc trong kết quả</label>
            <input
              value={keyword}
              onChange={(event) => setKeyword(event.target.value)}
              placeholder="Mã lịch, phòng, khoa, trạng thái"
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700"
            />
          </div>
          <button type="submit" disabled={loading} className="px-8 py-3 bg-[#034EA2] hover:bg-blue-800 text-white font-bold rounded-xl transition-all shadow-md shadow-blue-200 whitespace-nowrap disabled:bg-slate-400">
            {loading ? 'Đang tìm...' : 'Tìm lịch'}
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
          <table className="w-full text-left border-collapse min-w-[900px]">
            <thead className="text-xs font-bold text-slate-500 uppercase bg-white sticky top-0 z-20 shadow-sm">
              <tr>
                <th className="py-5 px-6 border-b border-slate-200">Mã lịch</th>
                <th className="py-5 px-6 border-b border-slate-200">Bắt đầu</th>
                <th className="py-5 px-6 border-b border-slate-200">Kết thúc</th>
                <th className="py-5 px-6 border-b border-slate-200">Trạng thái</th>
                <th className="py-5 px-6 border-b border-slate-200">Bác sĩ</th>
                <th className="py-5 px-6 border-b border-slate-200">Phòng</th>
                <th className="py-5 px-6 border-b border-slate-200">Khoa</th>
              </tr>
            </thead>
            <tbody className="text-sm text-slate-700">
              {loading && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-500 font-semibold">Đang tải danh sách lịch khám...</td>
                </tr>
              )}
              {!loading && !hasSearched && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-400 italic">Nhập mã bác sĩ và ngày khám để tra cứu.</td>
                </tr>
              )}
              {!loading && hasSearched && appointments.length === 0 && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-400 italic">Không có lịch khám phù hợp.</td>
                </tr>
              )}
              {!loading && hasSearched && appointments.length > 0 && filteredAppointments.length === 0 && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-400 italic">Không tìm thấy kết quả theo bộ lọc.</td>
                </tr>
              )}
              {!loading && filteredAppointments.map((appointment) => (
                <tr key={appointment.appointmentId} className="border-b border-slate-50 hover:bg-slate-50/80 transition-colors">
                  <td className="py-4 px-6 font-bold text-[#00A8E8]">{appointment.appointmentId}</td>
                  <td className="py-4 px-6 font-medium text-slate-900">{formatDateTime(appointment.startTime)}</td>
                  <td className="py-4 px-6">{formatDateTime(appointment.endTime)}</td>
                  <td className="py-4 px-6">
                    <span className={`px-3 py-1 rounded-full text-xs font-bold ${statusClass(appointment.status)}`}>
                      {appointment.status || '-'}
                    </span>
                  </td>
                  <td className="py-4 px-6">{appointment.doctorName || '-'}</td>
                  <td className="py-4 px-6">{appointment.roomName || '-'}</td>
                  <td className="py-4 px-6">{appointment.departmentName || '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
