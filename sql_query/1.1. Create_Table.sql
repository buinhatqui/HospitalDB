use HospitalDB;

#DEPARTMENT
CREATE TABLE Department (
	id VARCHAR(10) PRIMARY KEY,
	name VARCHAR(50) UNIQUE NOT NULL,
   role VARCHAR(100),
   location VARCHAR(255)
);

CREATE TABLE Department_Phone_Number(
	department_id VARCHAR(10),
   phone_number VARCHAR(10),
   PRIMARY KEY(department_id, phone_number),
   FOREIGN KEY (department_id) REFERENCES Department(id) ON DELETE CASCADE
);

#PATIENT
CREATE TABLE Patient (
   id VARCHAR(10) PRIMARY KEY,
   name VARCHAR(100) NOT NULL,
   date_of_birth DATE,
   gender VARCHAR(10),
   address VARCHAR(255),
   email VARCHAR(100) UNIQUE
);

CREATE TABLE Patient_Phone_Number (
   patient_id VARCHAR(10),
   phone_number VARCHAR(10),
   PRIMARY KEY (patient_id, phone_number),
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE
);

# ACCOUNT(USER ACCOUNT - PATIENT ACCOUNT)
CREATE TABLE User_Account (
   id VARCHAR(10) PRIMARY KEY,
   username VARCHAR(50) UNIQUE NOT NULL,
   password VARCHAR(255) NOT NULL,
   status VARCHAR(20),
   role VARCHAR(20)
);

CREATE TABLE Patient_Account (
   patient_id VARCHAR(10) PRIMARY KEY,
   account_id VARCHAR(10) UNIQUE NOT NULL,
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE,
   FOREIGN KEY (account_id) REFERENCES User_Account(id) ON DELETE CASCADE
);

#STAFF
CREATE TABLE Staff(
	id VARCHAR(10) PRIMARY KEY,
   name VARCHAR(100) NOT NULL,
   gender VARCHAR(10),
   date_of_birth DATE,
   account_id VARCHAR(10) UNIQUE NOT NULL,
   department_id VARCHAR(10) NOT NULL,
   FOREIGN KEY (account_id) REFERENCES User_Account(id),
   FOREIGN KEY (department_id) REFERENCES Department(id) ON DELETE RESTRICT
);

CREATE TABLE Staff_Phone_Number(
	staff_id VARCHAR(10),
   phone_number VARCHAR(10),
   PRIMARY KEY (staff_id, phone_number),
   FOREIGN KEY (staff_id) REFERENCES Staff(id) ON DELETE CASCADE
);

#Specialization
CREATE TABLE Administrator(
	id VARCHAR(10) PRIMARY KEY,
   privilege VARCHAR(50),
   FOREIGN KEY (id) REFERENCES Staff(id) ON DELETE CASCADE
);

CREATE TABLE Nurse(
	id VARCHAR(10) PRIMARY KEY,
   years_of_exp INT,
   CHECK (years_of_exp >= 0),
   FOREIGN KEY (id) REFERENCES Staff(id) ON DELETE CASCADE
);

CREATE TABLE Cashier(
	id VARCHAR(10) PRIMARY KEY,
   counter VARCHAR(50),
   FOREIGN KEY (id) REFERENCES Staff(id) ON DELETE CASCADE
);

CREATE TABLE Doctor(
	id VARCHAR(10) PRIMARY KEY,
   qualification VARCHAR(50),
   specialty  VARCHAR(50),
   FOREIGN KEY (id) REFERENCES Staff(id) ON DELETE CASCADE
);

#ROOM
CREATE TABLE Room(
	department_id VARCHAR(10) NOT NULL,
   room_id VARCHAR(10) NOT NULL,
   room_name VARCHAR(50),
   room_type VARCHAR(50),
   number_of_bed INT,
   CHECK (number_of_bed >= 0),
   status VARCHAR(20),
   PRIMARY KEY (department_id, room_id),
   FOREIGN KEY (department_id) REFERENCES Department(id) ON DELETE CASCADE
);

#BED
CREATE TABLE Bed(
	department_id VARCHAR(10) NOT NULL,
   room_id VARCHAR(10) NOT NULL,
   bed_id VARCHAR(10),
   status VARCHAR(20),
   PRIMARY KEY (department_id, room_id, bed_id),
   FOREIGN KEY (department_id, room_id) REFERENCES Room(department_id, room_id) ON DELETE CASCADE
);
CREATE TABLE Assign_To(
	id VARCHAR(10) PRIMARY KEY, #Nhằm cho phép bệnh nhân tái nhập viện có thể nằm giường trùng với giường cũ
	patient_id VARCHAR(10) NOT NULL,
   department_id VARCHAR(10) NOT NULL,
   room_id VARCHAR(10) NOT NULL,
   bed_id VARCHAR(10) NOT NULL,
   admission_time DATETIME NOT NULL,
   discharge_time DATETIME,
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE,
   FOREIGN KEY (department_id, room_id, bed_id) REFERENCES Bed(department_id, room_id, bed_id) ON DELETE CASCADE,
   CHECK (discharge_time IS NULL OR discharge_time >= admission_time)
);

#WORK SHIFT
CREATE TABLE Work_Shift(
	id VARCHAR(10) PRIMARY KEY,
   start_time DATETIME,
   end_time DATETIME,
   CHECK (end_time > start_time),
   type VARCHAR(20)
);

CREATE TABLE Participate_In(
	staff_id VARCHAR(10) NOT NULL,
   work_shift_id VARCHAR(10) NOT NULL,
   working_hours FLOAT,
   CHECK (working_hours >= 0),
   check_in_time DATETIME,
   check_out_time DATETIME,
   CHECK (check_out_time IS NULL OR check_out_time >= check_in_time),
   PRIMARY KEY (staff_id, work_shift_id),
   FOREIGN KEY (staff_id) REFERENCES Staff(id) ON DELETE CASCADE,
   FOREIGN KEY (work_shift_id) REFERENCES Work_Shift(id) ON DELETE CASCADE
);

#APPOINTMENT
CREATE TABLE Appointment(
	id VARCHAR(10) PRIMARY KEY,
   start_time DATETIME NOT NULL,
   end_time DATETIME NOT NULL,
   CHECK (end_time > start_time),
   type VARCHAR(20),
   status VARCHAR(20),
   doctor_id VARCHAR(10) NOT NULL,
   department_id VARCHAR(10) NOT NULL,
   room_id VARCHAR(10) NOT NULL,
   FOREIGN KEY (doctor_id) REFERENCES Doctor(id) ON DELETE RESTRICT,
   FOREIGN KEY (department_id, room_id) REFERENCES Room(department_id, room_id)
);

CREATE TABLE Sign_Up_For(
	patient_id VARCHAR(10) NOT NULL,
   appointment_id VARCHAR(10) PRIMARY KEY,
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE,
	FOREIGN KEY (appointment_id) REFERENCES Appointment(id) ON DELETE CASCADE
);

#PRESCRIPTION
CREATE TABLE Prescription(
	id VARCHAR(10) PRIMARY KEY,
   date DATE NOT NULL,
	note text,
   doctor_id VARCHAR(10) NOT NULL,
   nurse_id VARCHAR(10) NOT NULL,
   FOREIGN KEY (doctor_id) REFERENCES Doctor(id) ON DELETE RESTRICT,
   FOREIGN KEY (nurse_id) REFERENCES Nurse(id) ON DELETE RESTRICT
);

#MEDICAL RECORD
CREATE TABLE Medical_Record(
	id VARCHAR(10) PRIMARY KEY,
   time DATETIME,
   diagnosis TEXT,
   symptoms TEXT,
   patient_id VARCHAR(10) NOT NULL,
   appointment_id VARCHAR(10) UNIQUE NOT NULL,
   prescription_id VARCHAR(10) UNIQUE NOT NULL,
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE,
   FOREIGN KEY (appointment_id) REFERENCES Appointment(id),
   FOREIGN KEY (prescription_id) REFERENCES Prescription(id) ON DELETE CASCADE
);

#Services
CREATE TABLE Services(
	id VARCHAR(10) PRIMARY KEY,
	name VARCHAR(50) NOT NULL,
   type VARCHAR(20),
   cost INT NOT NULL,
   CHECK (cost >= 0),
   description TEXT
);

CREATE TABLE Use_Service( #Patient use Service
	patient_id VARCHAR(10),
   services_id VARCHAR(10),
   PRIMARY KEY (patient_id, services_id),
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE CASCADE,
   FOREIGN KEY (services_id) REFERENCES Services(id) ON DELETE CASCADE
);

CREATE TABLE Include_Service( #Medical record include Service
	medical_record_id VARCHAR(10),
   services_id VARCHAR(10),
	PRIMARY KEY (medical_record_id, services_id),
   FOREIGN KEY (medical_record_id) REFERENCES Medical_Record(id) ON DELETE CASCADE,
   FOREIGN KEY (services_id) REFERENCES Services(id) ON DELETE CASCADE
);

#Medicine
CREATE TABLE Medicine(
	id VARCHAR(10) PRIMARY KEY,
   name VARCHAR(100) NOT NULL,
   unit VARCHAR(20),
   producer VARCHAR(100),
   price INT NOT NULL,
   CHECK (price >= 0),
   expiry_date DATE
);

CREATE TABLE Contain(#Prescription contain Medicine
	prescription_id VARCHAR(10),
   medicine_id VARCHAR(10),
   quantity INT NOT NULL,
   CHECK (quantity >= 0) ,
   dosage VARCHAR(100),
   PRIMARY KEY (prescription_id, medicine_id),
   FOREIGN KEY (prescription_id) REFERENCES Prescription(id) ON DELETE CASCADE,
   FOREIGN KEY (medicine_id) REFERENCES Medicine(id) ON DELETE CASCADE
);

#BILL
CREATE TABLE Bill(
	id VARCHAR(10) PRIMARY KEY,
   time DATETIME NOT NULL,
   status VARCHAR(20),
   method VARCHAR(20),
   total_cost INT NOT NULL,
   CHECK (total_cost >= 0),
   patient_id VARCHAR(10) NOT NULL,
   medical_record_id VARCHAR(10) UNIQUE NOT NULL,
   cashier_id VARCHAR(10) NOT NULL,
   FOREIGN KEY (patient_id) REFERENCES Patient(id) ON DELETE RESTRICT,
   FOREIGN KEY (medical_record_id) REFERENCES Medical_Record(id) ON DELETE CASCADE,
   FOREIGN KEY (cashier_id) REFERENCES Cashier(id) ON DELETE RESTRICT
);