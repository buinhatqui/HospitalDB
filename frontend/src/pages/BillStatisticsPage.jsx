import { useMemo, useState } from 'react';
import { patientApi } from '../api/patientApi';

const sortOptions = [
  { value: 'patientId-asc', label: 'Mã bệnh nhân A-Z' },
  { value: 'patientId-desc', label: 'Mã bệnh nhân Z-A' },
  { value: 'name-asc', label: 'Tên A-Z' },
  { value: 'name-desc', label: 'Tên Z-A' },
  { value: 'totalSpent-asc', label: 'Chi tiêu tăng dần' },
  { value: 'totalSpent-desc', label: 'Chi tiêu giảm dần' },
];

function formatVnd(value) {
  return `${Number(value || 0).toLocaleString('vi-VN')} VND`;
}

export default function BillStatisticsPage() {
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [keyword, setKeyword] = useState('');
  const [sortBy, setSortBy] = useState('totalSpent-desc');
  const [bills, setBills] = useState([]);
  const [loading, setLoading] = useState(false);
  const [alert, setAlert] = useState({ show: false, message: '', type: '' });
  const [editingPatient, setEditingPatient] = useState(null);
  const [deleteModal, setDeleteModal] = useState({ show: false, id: null });

  const filteredBills = useMemo(() => {
    const term = keyword.trim().toLowerCase();
    const [field, direction] = sortBy.split('-');
    const modifier = direction === 'desc' ? -1 : 1;

    return bills
      .filter((bill) => {
        if (!term) return true;
        return String(bill.patientId || '').toLowerCase().includes(term) || String(bill.name || '').toLowerCase().includes(term);
      })
      .sort((a, b) => {
        if (field === 'totalSpent') return (Number(a.totalSpent || 0) - Number(b.totalSpent || 0)) * modifier;
        return String(a[field] || '').localeCompare(String(b[field] || ''), 'vi') * modifier;
      });
  }, [bills, keyword, sortBy]);

  function validateDates() {
    if (!startDate) return 'Vui lòng chọn ngày bắt đầu';
    if (!endDate) return 'Vui lòng chọn ngày kết thúc';
    if (endDate < startDate) return 'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu';
    return '';
  }

  async function handleFetchBills(event) {
    event?.preventDefault();
    const validationError = validateDates();
    if (validationError) {
      setAlert({ show: true, message: validationError, type: 'error' });
      return;
    }

    setLoading(true);
    setAlert({ show: false, message: '', type: '' });
    try {
      const resultList = await patientApi.getPatientBills(startDate, endDate);
      setBills(resultList);
      if (resultList.length === 0) {
        setAlert({ show: true, message: 'Không có dữ liệu hóa đơn trong khoảng thời gian này.', type: 'info' });
      }
    } catch (error) {
      setBills([]);
      setAlert({ show: true, message: error.message || 'Lỗi kết nối máy chủ. Hãy chắc chắn Backend đang chạy.', type: 'error' });
    } finally {
      setLoading(false);
    }
  }

  async function openEdit(patientId) {
    setAlert({ show: false, message: '', type: '' });
    try {
      const patient = await patientApi.getPatientById(patientId);
      setEditingPatient({
        id: patient.id,
        address: patient.address || '',
        email: patient.email || '',
      });
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không lấy được thông tin bệnh nhân', type: 'error' });
    }
  }

  async function saveEdit(event) {
    event.preventDefault();
    if (editingPatient.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(editingPatient.email)) {
      setAlert({ show: true, message: 'Email không đúng định dạng', type: 'error' });
      return;
    }

    try {
      await patientApi.updatePatient(editingPatient.id, {
        address: editingPatient.address,
        email: editingPatient.email,
      });
      setEditingPatient(null);
      setAlert({ show: true, message: 'Cập nhật bệnh nhân thành công!', type: 'success' });
      await handleFetchBills();
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không cập nhật được bệnh nhân', type: 'error' });
    }
  }

  async function confirmDelete() {
    const id = deleteModal.id;
    setDeleteModal({ show: false, id: null });
    try {
      await patientApi.deletePatient(id);
      setAlert({ show: true, message: `Đã xóa bệnh nhân ${id} thành công!`, type: 'success' });
      await handleFetchBills();
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không xóa được bệnh nhân', type: 'error' });
    }
  }

  return (
    <div className="flex flex-col gap-6 h-full animate-fade-in-up">
      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6">
        <h1 className="text-2xl font-bold text-[#034EA2] mb-6">Thống kê Doanh thu theo Bệnh nhân</h1>

        <form onSubmit={handleFetchBills} className="grid grid-cols-1 md:grid-cols-5 items-end gap-4">
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Từ ngày (Start Date)</label>
            <input type="date" value={startDate} onChange={(event) => setStartDate(event.target.value)} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700" />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Đến ngày (End Date)</label>
            <input type="date" value={endDate} onChange={(event) => setEndDate(event.target.value)} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700" />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Tìm kiếm</label>
            <input value={keyword} onChange={(event) => setKeyword(event.target.value)} placeholder="Tên hoặc mã BN" className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700" />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Sắp xếp</label>
            <select value={sortBy} onChange={(event) => setSortBy(event.target.value)} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700 bg-white">
              {sortOptions.map((option) => (
                <option key={option.value} value={option.value}>{option.label}</option>
              ))}
            </select>
          </div>
          <button type="submit" disabled={loading} className="px-8 py-3 bg-[#034EA2] hover:bg-blue-800 text-white font-bold rounded-xl transition-all shadow-md shadow-blue-200 whitespace-nowrap disabled:bg-slate-400">
            {loading ? 'Đang tải...' : 'Lấy Thống Kê'}
          </button>
        </form>

        {alert.show && (
          <div className={`mt-6 p-4 rounded-xl font-medium flex items-center gap-3 ${alert.type === 'error' ? 'bg-red-50 text-red-700 border border-red-100' : alert.type === 'success' ? 'bg-emerald-50 text-emerald-700 border border-emerald-100' : 'bg-blue-50 text-blue-700 border border-blue-100'}`}>
            {alert.message}
          </div>
        )}

        {editingPatient && (
          <form onSubmit={saveEdit} className="mt-6 grid grid-cols-1 md:grid-cols-[auto_1fr_1fr_auto_auto] items-end gap-3 bg-slate-50 border border-slate-200 rounded-2xl p-4">
            <div className="font-black text-[#034EA2] pb-3">{editingPatient.id}</div>
            <div>
              <label className="block text-sm font-bold text-slate-700 mb-2">Địa chỉ</label>
              <input value={editingPatient.address} onChange={(event) => setEditingPatient((current) => ({ ...current, address: event.target.value }))} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700" />
            </div>
            <div>
              <label className="block text-sm font-bold text-slate-700 mb-2">Email</label>
              <input type="email" value={editingPatient.email} onChange={(event) => setEditingPatient((current) => ({ ...current, email: event.target.value }))} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-700" />
            </div>
            <button type="submit" className="px-5 py-3 bg-[#034EA2] text-white font-bold rounded-xl">Lưu</button>
            <button type="button" onClick={() => setEditingPatient(null)} className="px-5 py-3 bg-slate-200 text-slate-700 font-bold rounded-xl">Hủy</button>
          </form>
        )}
      </div>

      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 flex-1 flex flex-col overflow-hidden">
        <div className="overflow-auto flex-1">
          <table className="w-full text-left border-collapse min-w-[760px]">
            <thead className="text-xs font-bold text-slate-500 uppercase bg-white sticky top-0 z-20 shadow-sm">
              <tr>
                <th className="py-5 px-6 border-b border-slate-200">Mã Bệnh Nhân</th>
                <th className="py-5 px-6 border-b border-slate-200">Tên Bệnh Nhân</th>
                <th className="py-5 px-6 border-b border-slate-200 text-right">Tổng Chi Tiêu</th>
                <th className="py-5 px-6 border-b border-slate-200 text-center">Thao tác</th>
              </tr>
            </thead>
            <tbody className="text-sm text-slate-700">
              {loading && (
                <tr>
                  <td colSpan="4" className="text-center py-12 text-slate-500 font-semibold">Đang tải thống kê hóa đơn...</td>
                </tr>
              )}
              {!loading && bills.length === 0 && (
                <tr>
                  <td colSpan="4" className="text-center py-12 text-slate-400 italic">Chưa có dữ liệu thống kê. Vui lòng chọn khoảng thời gian.</td>
                </tr>
              )}
              {!loading && bills.length > 0 && filteredBills.length === 0 && (
                <tr>
                  <td colSpan="4" className="text-center py-12 text-slate-400 italic">Không tìm thấy bệnh nhân phù hợp bộ lọc.</td>
                </tr>
              )}
              {!loading && filteredBills.map((bill) => (
                <tr key={bill.patientId} className="border-b border-slate-50 hover:bg-slate-50/80 transition-colors">
                  <td className="py-4 px-6 font-bold text-slate-900">{bill.patientId}</td>
                  <td className="py-4 px-6 font-medium">{bill.name}</td>
                  <td className="py-4 px-6 text-right font-bold text-emerald-600 text-base">{formatVnd(bill.totalSpent)}</td>
                  <td className="py-4 px-6">
                    <div className="flex justify-center gap-2">
                      <button onClick={() => openEdit(bill.patientId)} className="px-4 py-2 bg-slate-100 text-slate-600 rounded-lg font-medium hover:bg-blue-50 hover:text-blue-600 transition-colors">Sửa</button>
                      <button onClick={() => setDeleteModal({ show: true, id: bill.patientId })} className="px-4 py-2 bg-red-50 text-red-600 rounded-lg font-medium hover:bg-red-100 transition-colors">Xóa</button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {deleteModal.show && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 bg-slate-900/40 backdrop-blur-sm animate-fade-in">
          <div className="bg-white rounded-3xl shadow-2xl max-w-sm w-full p-8 animate-scale-in text-center border border-slate-100">
            <h3 className="text-2xl font-black text-slate-800 mb-2">Xác nhận xóa?</h3>
            <p className="text-slate-500 mb-8 font-medium leading-relaxed">Bạn có chắc chắn muốn xóa bệnh nhân <span className="text-slate-900 font-bold">{deleteModal.id}</span>?</p>
            <div className="grid grid-cols-2 gap-4">
              <button onClick={() => setDeleteModal({ show: false, id: null })} className="py-3.5 px-4 bg-slate-100 hover:bg-slate-200 text-slate-600 font-bold rounded-2xl transition-all">Hủy bỏ</button>
              <button onClick={confirmDelete} className="py-3.5 px-4 bg-red-600 hover:bg-red-700 text-white font-bold rounded-2xl transition-all shadow-lg shadow-red-200">Đồng ý xóa</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
