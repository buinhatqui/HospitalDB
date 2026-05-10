# HospitalDB

HospitalDB là project bài tập lớn Hệ cơ sở dữ liệu gồm backend Spring Boot, frontend React + Vite và các file SQL khởi tạo database bệnh viện.

## Cấu trúc thư mục

```text
HospitalDB/
├── backend/       Spring Boot REST API
├── frontend/      React + Vite frontend
├── sql_query/     SQL tạo bảng, dữ liệu mẫu, trigger, procedure, function
├── document/      Tài liệu báo cáo
└── README.md
```

## Yêu cầu môi trường

- Java JDK 19 hoặc mới hơn
- Maven 3.9+
- Node.js và npm
- MySQL

Backend mặc định kết nối MySQL:

```yaml
database: HospitalDB
username: root
password: root
```

Cấu hình nằm tại:

```text
backend/src/main/resources/application.yaml
```

## Khởi tạo database

Chạy các file SQL trong `sql_query/` theo thứ tự logic:

1. Tạo database và bảng.
2. Tạo dữ liệu mẫu.
3. Tạo trigger, procedure, function.
4. Chạy các file test SQL nếu cần kiểm tra nghiệp vụ.

Database cần có tên `HospitalDB` để khớp cấu hình backend.

## Chạy backend

```bash
cd backend
mvn spring-boot:run
```

Backend chạy tại:

```text
http://localhost:8080
```

## Chạy frontend

```bash
cd frontend
npm install
npm run dev
```

Frontend chạy tại:

```text
http://localhost:5173
```

Frontend gọi backend qua Vite proxy:

```text
/api -> http://localhost:8080
```

## Build frontend

```bash
cd frontend
npm run build
```

Nếu Windows khóa file trong `dist`, có thể đóng dev server/preview rồi build lại. Để build kiểm tra sang thư mục khác:

```bash
npm run build -- --configLoader runner --outDir dist-check
```

## Chức năng frontend

- Quản lý hồ sơ bệnh nhân: xem, thêm, sửa, xóa.
- Tra cứu lịch khám theo bác sĩ và ngày khám.
- Xem bệnh nhân nội trú hiện tại theo khoa.
- Thống kê doanh thu hóa đơn theo khoảng ngày.
- Đếm lượt sử dụng dịch vụ theo bệnh nhân và loại dịch vụ.
- Đếm số ngày làm việc của nhân viên.

## REST API chính

### Patient CRUD

- `GET /patients`
- `GET /patients/{id}`
- `POST /patients`
- `PUT /patients/{id}`
- `DELETE /patients/{id}`

### Appointment

- `GET /appointments/search?doctorId=...&date=yyyy-MM-dd`

### Inpatient

- `GET /inpatients/current?departmentId=...`

### Statistics

- `GET /statistics/patient-bills?startDate=yyyy-MM-dd&endDate=yyyy-MM-dd`
- `GET /statistics/service-count?patientId=...&serviceType=...`
- `GET /statistics/working-days?staffId=...`

## Ghi chú service type

Endpoint `/statistics/service-count` dùng đúng category trong bảng `Services`, ví dụ:

- `Laboratory`
- `Imaging`
- `Cardiology`
- `General`
- `Surgery`
- `Specialist`
- `Rehabilitation`
- `Nephrology`
- `Orthopedics`
- `Preventive`
- `Ophthalmology`
- `Dental`
- `ENT`
- `Dermatology`
- `Emergency`

## Lưu ý commit

Không nên commit:

- `node_modules/`
- `dist/`, `dist-check/`
- `backend/target/`
- file zip export
- cấu hình IDE cá nhân
