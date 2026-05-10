import { useEffect, useState } from 'react';
import { patientApi } from '../api/patientApi';

const emptyForm = { id: '', name: '', dob: '', gender: 'Male', address: '', email: '' };

function toForm(patient) {
  return {
    id: patient.id || '',
    name: patient.name || '',
    dob: patient.dateOfBirth || patient.dob || '',
    gender: patient.gender || 'Male',
    address: patient.address || '',
    email: patient.email || '',
  };
}

function validatePatient(form, isEditing) {
  if (!isEditing && !form.id.trim()) return 'ID không được để trống';
  if (!isEditing && !form.name.trim()) return 'Name không được để trống';
  if (form.dob && form.dob > new Date().toISOString().slice(0, 10)) return 'DOB không được lớn hơn ngày hiện tại';
  if (form.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) return 'Email không đúng định dạng';
  return '';
}

export default function PatientPage() {
  const [patients, setPatients] = useState([]);
  const [isFormOpen, setIsFormOpen] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState(emptyForm);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [alert, setAlert] = useState({ show: false, message: '', type: '' });
  const [deleteModal, setDeleteModal] = useState({ show: false, id: null });

  async function fetchPatients() {
    setLoading(true);
    try {
      const data = await patientApi.getPatients();
      setPatients(data);
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không tải được danh sách bệnh nhân', type: 'error' });
      setPatients([]);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    fetchPatients();
  }, []);

  function openAddForm() {
    setFormData(emptyForm);
    setIsEditing(false);
    setIsFormOpen(true);
    setAlert({ show: false, message: '', type: '' });
  }

  function openEditForm(patient) {
    setFormData(toForm(patient));
    setIsEditing(true);
    setIsFormOpen(true);
    setAlert({ show: false, message: '', type: '' });
  }

  function handleChange(event) {
    const { name, value } = event.target;
    setFormData((current) => ({ ...current, [name]: value }));
  }

  async function handleSave(event) {
    event.preventDefault();

    const validationError = validatePatient(formData, isEditing);
    if (validationError) {
      setAlert({ show: true, message: validationError, type: 'error' });
      return;
    }

    setSaving(true);
    setAlert({ show: false, message: '', type: '' });
    try {
      if (isEditing) {
        await patientApi.updatePatient(formData.id, {
          dob: formData.dob || null,
          gender: formData.gender,
          address: formData.address,
          email: formData.email,
        });
      } else {
        await patientApi.createPatient({
          id: formData.id.trim(),
          name: formData.name.trim(),
          dob: formData.dob || null,
          gender: formData.gender,
          address: formData.address,
          email: formData.email,
        });
      }

      setAlert({ show: true, message: isEditing ? 'Cập nhật thành công!' : 'Thêm mới thành công!', type: 'success' });
      setIsFormOpen(false);
      setFormData(emptyForm);
      await fetchPatients();
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không thể lưu bệnh nhân', type: 'error' });
    } finally {
      setSaving(false);
    }
  }

  async function confirmDelete() {
    const idToRemove = deleteModal.id;
    setDeleteModal({ show: false, id: null });
    setAlert({ show: false, message: '', type: '' });

    try {
      await patientApi.deletePatient(idToRemove);
      setAlert({ show: true, message: `Đã xóa bệnh nhân ${idToRemove} thành công!`, type: 'success' });
      if (formData.id === idToRemove) setIsFormOpen(false);
      await fetchPatients();
    } catch (error) {
      setAlert({ show: true, message: error.message || 'Không thể xóa bệnh nhân này', type: 'error' });
    }
  }

  return (
    <div className="flex gap-6 h-full animate-fade-in-up relative">
      <div className={`bg-white rounded-2xl shadow-sm border border-slate-200 flex flex-col transition-all duration-300 ${isFormOpen ? 'w-2/3' : 'w-full'}`}>
        <div className="flex justify-between items-center p-6 border-b border-slate-100">
          <div>
            <h1 className="text-xl font-bold text-[#034EA2]">Danh sách Bệnh nhân</h1>
          </div>
          <div className="flex gap-3">
            <button onClick={fetchPatients} disabled={loading} className="px-5 py-2.5 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold rounded-xl transition-all">
              {loading ? 'Đang tải...' : 'Reload'}
            </button>
            <button onClick={openAddForm} className="px-5 py-2.5 bg-[#034EA2] hover:bg-blue-800 text-white font-bold rounded-xl transition-all shadow-md shadow-blue-200">
              + Thêm Bệnh nhân
            </button>
          </div>
        </div>

        <div className="overflow-auto flex-1">
          <table className="w-full text-left border-collapse min-w-[800px]">
            <thead className="text-xs font-bold text-slate-500 uppercase bg-white sticky top-0 z-20 shadow-sm">
              <tr>
                <th className="py-4 px-6 border-b border-slate-200">ID</th>
                <th className="py-4 px-6 border-b border-slate-200">Họ và Tên</th>
                <th className="py-4 px-6 border-b border-slate-200">Ngày sinh</th>
                <th className="py-4 px-6 border-b border-slate-200">Giới tính</th>
                <th className="py-4 px-6 border-b border-slate-200">Địa chỉ</th>
                <th className="py-4 px-6 border-b border-slate-200">Email</th>
                <th className="py-4 px-6 border-b border-slate-200 text-center">Thao tác</th>
              </tr>
            </thead>
            <tbody className="text-sm text-slate-700">
              {loading && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-500 font-semibold">Đang tải danh sách bệnh nhân...</td>
                </tr>
              )}
              {!loading && patients.length === 0 && (
                <tr>
                  <td colSpan="7" className="text-center py-12 text-slate-400 italic">Không có bệnh nhân để hiển thị.</td>
                </tr>
              )}
              {!loading && patients.map((patient) => (
                <tr key={patient.id} className="border-b border-slate-50 hover:bg-slate-50/80 transition-colors">
                  <td className="py-4 px-6 font-bold text-[#00A8E8]">{patient.id}</td>
                  <td className="py-4 px-6 font-medium text-slate-900">{patient.name}</td>
                  <td className="py-4 px-6">{patient.dateOfBirth || '-'}</td>
                  <td className="py-4 px-6">
                    <span className={`px-3 py-1 rounded-full text-xs font-bold ${patient.gender === 'Male' ? 'bg-blue-50 text-blue-600' : 'bg-pink-50 text-pink-600'}`}>
                      {patient.gender || '-'}
                    </span>
                  </td>
                  <td className="py-4 px-6 truncate max-w-[150px]">{patient.address || '-'}</td>
                  <td className="py-4 px-6 truncate max-w-[150px]">{patient.email || '-'}</td>
                  <td className="py-4 px-6 flex justify-center gap-2">
                    <button onClick={() => openEditForm(patient)} className="px-4 py-2 bg-slate-100 text-slate-600 rounded-lg font-medium hover:bg-blue-50 hover:text-blue-600 transition-colors">Sửa</button>
                    <button onClick={() => setDeleteModal({ show: true, id: patient.id })} className="px-4 py-2 bg-red-50 text-red-600 rounded-lg font-medium hover:bg-red-100 transition-colors">Xóa</button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {isFormOpen && (
        <div className="w-1/3 bg-white rounded-2xl shadow-lg shadow-slate-200/50 border border-slate-200 flex flex-col overflow-hidden animate-fade-in-right">
          <div className="flex justify-between items-center p-6 border-b border-slate-100 bg-slate-50/50">
            <h2 className="text-xl font-bold text-[#034EA2]">{isEditing ? 'Sửa thông tin' : 'Hồ sơ mới'}</h2>
            <button onClick={() => setIsFormOpen(false)} className="w-8 h-8 flex items-center justify-center rounded-full hover:bg-slate-200 text-slate-500 transition-colors">x</button>
          </div>

          <form onSubmit={handleSave} className="flex-1 flex flex-col overflow-hidden">
            <div className="flex-1 overflow-auto p-6 space-y-5">
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Mã Bệnh Nhân (ID)</label>
                <input type="text" name="id" value={formData.id} onChange={handleChange} disabled={isEditing} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] disabled:bg-slate-50 font-medium text-slate-900 transition-all" />
              </div>
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Họ và Tên</label>
                <input type="text" name="name" value={formData.name} onChange={handleChange} disabled={isEditing} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-900 disabled:bg-slate-50" />
              </div>
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Ngày sinh</label>
                <input type="date" name="dob" value={formData.dob} onChange={handleChange} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-900" />
              </div>
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Giới tính</label>
                <select name="gender" value={formData.gender} onChange={handleChange} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-900 bg-white font-medium">
                  <option value="Male">Nam (Male)</option>
                  <option value="Female">Nữ (Female)</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Địa chỉ liên hệ</label>
                <input type="text" name="address" value={formData.address} onChange={handleChange} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-900" />
              </div>
              <div>
                <label className="block text-sm font-bold text-slate-700 mb-2">Email</label>
                <input type="email" name="email" value={formData.email} onChange={handleChange} className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-[#00A8E8] transition-all text-slate-900" />
              </div>
            </div>
            <div className="p-6 border-t border-slate-100 bg-slate-50/50">
              <button type="submit" disabled={saving} className="w-full bg-[#034EA2] hover:bg-blue-800 text-white font-bold py-3.5 rounded-xl transition-all shadow-md shadow-blue-200 disabled:bg-slate-400">
                {saving ? 'Đang lưu...' : 'Lưu Hồ Sơ'}
              </button>
            </div>
          </form>
        </div>
      )}

      {deleteModal.show && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 bg-slate-900/40 backdrop-blur-sm animate-fade-in">
          <div className="bg-white rounded-3xl shadow-2xl max-w-sm w-full p-8 animate-scale-in text-center border border-slate-100">
            <div className="w-20 h-20 bg-red-50 text-red-500 rounded-full flex items-center justify-center mx-auto mb-6">
              <svg className="w-10 h-10" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>
            </div>
            <h3 className="text-2xl font-black text-slate-800 mb-2">Xác nhận xóa?</h3>
            <p className="text-slate-500 mb-8 font-medium leading-relaxed">Bạn có chắc chắn muốn xóa bệnh nhân <span className="text-slate-900 font-bold">{deleteModal.id}</span>?</p>
            <div className="grid grid-cols-2 gap-4">
              <button onClick={() => setDeleteModal({ show: false, id: null })} className="py-3.5 px-4 bg-slate-100 hover:bg-slate-200 text-slate-600 font-bold rounded-2xl transition-all">Hủy bỏ</button>
              <button onClick={confirmDelete} className="py-3.5 px-4 bg-red-600 hover:bg-red-700 text-white font-bold rounded-2xl transition-all shadow-lg shadow-red-200">Đồng ý xóa</button>
            </div>
          </div>
        </div>
      )}

      {alert.show && (
        <div className="fixed inset-0 z-[110] flex items-center justify-center p-4 bg-slate-900/40 backdrop-blur-sm animate-fade-in">
          <div className="bg-white rounded-3xl shadow-2xl max-w-sm w-full p-8 animate-scale-in text-center border border-slate-100">
            <div className={`w-20 h-20 ${alert.type === 'error' ? 'bg-red-50 text-red-500' : 'bg-emerald-50 text-emerald-500'} rounded-full flex items-center justify-center mx-auto mb-6`}>
              <svg className="w-10 h-10" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d={alert.type === 'error' ? 'M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z' : 'M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z'}></path></svg>
            </div>
            <h3 className={`text-2xl font-black mb-3 ${alert.type === 'error' ? 'text-red-600' : 'text-emerald-600'}`}>
              {alert.type === 'error' ? 'Có lỗi xảy ra!' : 'Thành công!'}
            </h3>
            <p className="text-slate-600 mb-8 font-medium leading-relaxed">{alert.message}</p>
            <button onClick={() => setAlert({ show: false, message: '', type: '' })} className={`w-full py-3.5 px-4 font-bold rounded-2xl transition-all shadow-lg ${alert.type === 'error' ? 'bg-red-600 hover:bg-red-700 text-white shadow-red-200' : 'bg-emerald-600 hover:bg-emerald-700 text-white shadow-emerald-200'}`}>
              Đã hiểu
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
