import { useState } from 'react';
import { patientApi } from '../api/patientApi';

const serviceTypes = [
  { value: 'Laboratory', label: 'Xét nghiệm (Laboratory)' },
  { value: 'Imaging', label: 'Chẩn đoán hình ảnh (Imaging)' },
  { value: 'Cardiology', label: 'Tim mạch (Cardiology)' },
  { value: 'General', label: 'Khám tổng quát (General)' },
  { value: 'Surgery', label: 'Phẫu thuật (Surgery)' },
  { value: 'Specialist', label: 'Khám chuyên khoa (Specialist)' },
  { value: 'Rehabilitation', label: 'Phục hồi chức năng (Rehabilitation)' },
  { value: 'Nephrology', label: 'Thận học (Nephrology)' },
  { value: 'Orthopedics', label: 'Chỉnh hình (Orthopedics)' },
  { value: 'Preventive', label: 'Dự phòng (Preventive)' },
  { value: 'Ophthalmology', label: 'Nhãn khoa (Ophthalmology)' },
  { value: 'Dental', label: 'Nha khoa (Dental)' },
  { value: 'ENT', label: 'Tai mũi họng (ENT)' },
  { value: 'Dermatology', label: 'Da liễu (Dermatology)' },
  { value: 'Emergency', label: 'Cấp cứu (Emergency)' },
];

export default function ServiceStatisticsPage() {
  const [patientId, setPatientId] = useState('');
  const [serviceType, setServiceType] = useState('Laboratory');
  const [count, setCount] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function handleCheckService(event) {
    event.preventDefault();

    if (!patientId.trim()) {
      setError('patientId không được để trống');
      return;
    }

    if (!serviceType) {
      setError('serviceType không được để trống');
      return;
    }

    setLoading(true);
    setError('');
    setCount(null);

    try {
      const result = await patientApi.countServiceByType(patientId.trim(), serviceType);
      setCount(result);
    } catch (err) {
      setError(err.message || 'Lỗi kết nối máy chủ. Hãy chắc chắn Backend đang chạy.');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="p-6 h-[calc(100vh-2rem)] flex flex-col gap-6 animate-fade-in-up">
      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-8 max-w-2xl mx-auto w-full mt-10">
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-blue-100 text-blue-600 mb-4">
            <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"></path></svg>
          </div>
          <h1 className="text-3xl font-bold text-slate-800">Kiểm tra Lịch sử Dịch vụ</h1>
          <p className="text-slate-500 mt-2">Đếm số lần sử dụng nhóm dịch vụ của bệnh nhân</p>
        </div>

        <form onSubmit={handleCheckService} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Mã Bệnh Nhân (ID)</label>
            <input
              type="text"
              placeholder="Ví dụ: BN01"
              value={patientId}
              onChange={(event) => setPatientId(event.target.value)}
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-slate-500 uppercase"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-slate-700 mb-2">Nhóm Dịch Vụ (Service Type)</label>
            <select
              value={serviceType}
              onChange={(event) => setServiceType(event.target.value)}
              className="w-full border border-slate-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-slate-500 bg-white"
            >
              <option value="">Chọn loại dịch vụ</option>
              {serviceTypes.map((type) => (
                <option key={type.value} value={type.value}>{type.label}</option>
              ))}
            </select>
          </div>

          <button type="submit" disabled={loading} className="w-full bg-slate-800 hover:bg-slate-900 text-white font-bold py-4 rounded-xl transition-all shadow-md disabled:bg-slate-400">
            {loading ? 'Đang kiểm tra...' : 'Bắt đầu đếm'}
          </button>
        </form>

        {error && <div className="mt-6 p-4 bg-red-50 text-red-700 border border-red-200 rounded-xl text-center font-medium">{error}</div>}

        {count !== null && !error && (
          <div className="mt-8 p-6 bg-slate-50 border border-slate-200 rounded-xl text-center animate-fade-in-up">
            <p className="text-slate-700 font-medium mb-1">
              Bệnh nhân <span className="text-slate-900 font-bold">{patientId.trim()}</span> đã sử dụng{' '}
              <span className="text-slate-900 font-bold">{count}</span> dịch vụ loại{' '}
              <span className="text-slate-900 font-bold">{serviceType}</span>
            </p>
            <div className="text-5xl font-black text-blue-600 mt-2">{count} <span className="text-2xl text-slate-500 font-bold">lần</span></div>
          </div>
        )}
      </div>
    </div>
  );
}
