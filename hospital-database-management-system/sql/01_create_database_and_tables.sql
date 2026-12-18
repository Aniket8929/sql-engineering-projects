-- Create the hospital management database
CREATE DATABASE hospital_management_system;


CREATE TABLE physician(
  employee_id INT PRIMARY KEY,
  name VARCHAR(20),
  position VARCHAR(50),
  ssn INT
);

CREATE TABLE department(
  department_id INT PRIMARY KEY, 
  name VARCHAR(20), 
  head INT
);

CREATE TABLE affiliated_with(
  physician_id INT, 
  department_id INT, 
  primary_affiliation VARCHAR(5),
  FOREIGN KEY (physician_id) REFERENCES physician(employee_id),
  FOREIGN KEY (department_id) REFERENCES department(department_id)
);

CREATE TABLE medical_procedure(
  code INT PRIMARY KEY, 
  name VARCHAR(30),
  cost INT
);

CREATE TABLE trained_in(
  physician_id INT,
  procedure_id INT, 
  certification_date VARCHAR(10),
  certification_expires VARCHAR(10),
  FOREIGN KEY(physician_id) REFERENCES physician(employee_id),
  FOREIGN KEY(procedure_id) REFERENCES medical_procedure(code)
);

CREATE TABLE patient(
  ssn INT PRIMARY KEY, 
  name VARCHAR(20), 
  address VARCHAR(50), 
  phone_number VARCHAR(13), 
  insurance_id INT UNIQUE,
  primary_care_physician_id INT,
  FOREIGN KEY(primary_care_physician_id) REFERENCES physician(employee_id)
);

CREATE TABLE nurse(
  employee_id INT PRIMARY KEY, 
  name VARCHAR(20),
  position VARCHAR(20),
  is_registered VARCHAR(1), 
  ssn INT
);

CREATE TABLE appointments(
  appointment_id INT PRIMARY KEY, 
  patient_id INT,
  prep_nurse_id INT,
  physician_id INT,
  start_datetime VARCHAR(10),
  end_datetime VARCHAR(10), 
  examination_room VARCHAR(5),
  FOREIGN KEY(patient_id) REFERENCES patient(ssn),
  FOREIGN KEY(prep_nurse_id) REFERENCES nurse(employee_id),
  FOREIGN KEY(physician_id) REFERENCES physician(employee_id)
);

CREATE TABLE medication(
  code INT PRIMARY KEY, 
  name VARCHAR(20), 
  brand VARCHAR(30), 
  description VARCHAR(100)
);

CREATE TABLE prescribes(
  physician_id INT, 
  patient_id INT, 
  medication_id INT, 
  `date` VARCHAR(10), 
  appointment_id INT,
  dose INT,
  FOREIGN KEY(physician_id)REFERENCES physician(employee_id),
  FOREIGN KEY(patient_id)REFERENCES patient(ssn),
  FOREIGN KEY(medication_id) REFERENCES medication(code),
  FOREIGN KEY(appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE `block`(
  block_floor_id INT, 
  block_code_id INT,
  PRIMARY KEY (block_floor_id,block_code_id)
);

CREATE TABLE room(
  room_number INT PRIMARY KEY,
  room_type VARCHAR(8),
  block_floor_id INT,
  block_code_id INT, 
  is_unavailable VARCHAR(3),
  FOREIGN KEY(block_floor_id,block_code_id) REFERENCES `block`(block_floor_id,block_code_id)
);

CREATE TABLE on_call(
  nurse_id INT,
  block_floor_id INT,
  block_code_id INT,
  on_call_start VARCHAR(10),
  on_call_end VARCHAR(10),
  FOREIGN KEY (nurse_id) REFERENCES nurse(employee_id),
  FOREIGN KEY(block_floor_id,block_code_id) REFERENCES `block`(block_floor_id,block_code_id)
);

CREATE TABLE stay(
  stay_id INT PRIMARY KEY,
  patient_id INT,
  room_id INT,
  start_time VARCHAR(10),
  end_time VARCHAR(10),
  FOREIGN KEY(patient_id)REFERENCES patient(ssn),
  FOREIGN KEY(room_id) REFERENCES room(room_number)
);

CREATE TABLE undergoes(
  patient_id INT, 
  procedure_id INT,
  stay_id INT,
  `date` VARCHAR(10), 
  physician_id INT,
  assisting_nurse_id INT,
  FOREIGN KEY (patient_id)REFERENCES patient(ssn),
  FOREIGN KEY (procedure_id)REFERENCES medical_procedure(code),
  FOREIGN KEY (stay_id) REFERENCES stay(stay_id),
  FOREIGN KEY(physician_id) REFERENCES physician(employee_id),
  FOREIGN KEY(assisting_nurse_id) REFERENCES nurse(employee_id)
);
