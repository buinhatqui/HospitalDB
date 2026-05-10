# HospitalDB Frontend

React + Vite frontend cho HospitalDB. Frontend gọi REST API backend thật qua Vite proxy, không dùng mock data.

## Chạy project

Backend Spring Boot cần chạy trước tại:

```bash
http://localhost:8080
```

Frontend:

```bash
npm install
npm run dev
```

Mở:

```bash
http://localhost:5173
```

## Kết nối API

Frontend gọi `/api/...`; `vite.config.js` proxy sang `http://localhost:8080`.

Các endpoint đang dùng:

- `GET /patients`
- `GET /patients/{id}`
- `POST /patients`
- `PUT /patients/{id}`
- `DELETE /patients/{id}`
- `GET /patients/bills?startDate=yyyy-MM-dd&endDate=yyyy-MM-dd`
- `GET /patients/service-count?patientId=...&serviceType=...`

## Ghi chú

Không cần sửa backend để thêm CORS khi chạy qua Vite dev server, vì browser chỉ gọi cùng origin `http://localhost:5173/api`.
