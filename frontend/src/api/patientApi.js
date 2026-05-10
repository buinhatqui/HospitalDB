import { apiClient } from './apiClient';

const encode = encodeURIComponent;

export const patientApi = {
  async getPatients() {
    const data = await apiClient.get('/patients');
    return data.result || [];
  },

  async getPatientById(id) {
    const data = await apiClient.get(`/patients/${encode(id)}`);
    return data.result;
  },

  async createPatient(patient) {
    return apiClient.post('/patients', patient);
  },

  async updatePatient(id, payload) {
    return apiClient.put(`/patients/${encode(id)}`, payload);
  },

  async deletePatient(id) {
    return apiClient.delete(`/patients/${encode(id)}`);
  },

  async getPatientBills(startDate, endDate) {
    const params = new URLSearchParams({ startDate, endDate });
    const data = await apiClient.get(`/statistics/patient-bills?${params.toString()}`);
    return data.result || [];
  },

  async searchAppointments(doctorId, date) {
    const params = new URLSearchParams({ doctorId, date });
    const data = await apiClient.get(`/appointments/search?${params.toString()}`);
    return data.result || [];
  },

  async getCurrentInpatients(departmentId) {
    const params = new URLSearchParams({ departmentId });
    const data = await apiClient.get(`/inpatients/current?${params.toString()}`);
    return data.result || [];
  },

  async countServiceByType(patientId, serviceType) {
    const params = new URLSearchParams({ patientId, serviceType });
    const data = await apiClient.get(`/statistics/service-count?${params.toString()}`);
    return data.result ?? 0;
  },

  async countWorkingDays(staffId) {
    const params = new URLSearchParams({ staffId });
    const data = await apiClient.get(`/statistics/working-days?${params.toString()}`);
    return data.result ?? 0;
  },
};
