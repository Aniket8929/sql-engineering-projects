# SQL Questions & Solutions (PostgreSQL)

## 1. Patient Analysis

### Q1. How many patients are registered in the hospital?

```sql
SELECT COUNT(*) AS total_patients
FROM patient;
```

### Q2. Which patients are assigned to each primary care physician?

```sql
SELECT
    p.ssn AS patient_id,
    p.name AS patient_name,
    ph.employee_id AS physician_id,
    ph.name AS physician_name
FROM patient AS p
LEFT JOIN physician AS ph
    ON p.primary_care_physician_id = ph.employee_id
ORDER BY ph.name, p.name;
```

### Q3. Which patients have visited the hospital more than once?

```sql
SELECT
    p.ssn AS patient_id,
    p.name AS patient_name,
    COUNT(a.appointment_id) AS total_appointments
FROM patient AS p
JOIN appointments AS a
    ON p.ssn = a.patient_id
GROUP BY p.ssn, p.name
HAVING COUNT(a.appointment_id) > 1
ORDER BY total_appointments DESC;
```

### Q4. Which patients have not been assigned a primary care physician?

```sql
SELECT
    ssn AS patient_id,
    name AS patient_name
FROM patient
WHERE primary_care_physician_id IS NULL;
```

### Q5. Which physicians handle the highest number of unique patients?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(DISTINCT a.patient_id) AS unique_patients
FROM physician AS ph
LEFT JOIN appointments AS a
    ON ph.employee_id = a.physician_id
GROUP BY ph.employee_id, ph.name
ORDER BY unique_patients DESC;
```

## 2. Physician Performance Analysis

### Q6. Which physician handles the highest number of appointments?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(a.appointment_id) AS total_appointments
FROM physician AS ph
LEFT JOIN appointments AS a
    ON ph.employee_id = a.physician_id
GROUP BY ph.employee_id, ph.name
ORDER BY total_appointments DESC
LIMIT 1;
```

### Q7. How many appointments does each physician handle by department?

```sql
SELECT
    d.name AS department_name,
    ph.name AS physician_name,
    COUNT(a.appointment_id) AS total_appointments
FROM department AS d
JOIN affiliated_with AS aw
    ON d.department_id = aw.department_id
JOIN physician AS ph
    ON aw.physician_id = ph.employee_id
LEFT JOIN appointments AS a
    ON ph.employee_id = a.physician_id
GROUP BY d.department_id, d.name, ph.employee_id, ph.name
ORDER BY d.name, total_appointments DESC;
```

### Q8. Which physicians are affiliated with multiple departments?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(DISTINCT aw.department_id) AS department_count
FROM physician AS ph
JOIN affiliated_with AS aw
    ON ph.employee_id = aw.physician_id
GROUP BY ph.employee_id, ph.name
HAVING COUNT(DISTINCT aw.department_id) > 1
ORDER BY department_count DESC;
```

### Q9. Which physicians are certified to perform the highest number of medical procedures?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(DISTINCT ti.procedure_id) AS certified_procedures
FROM physician AS ph
LEFT JOIN trained_in AS ti
    ON ph.employee_id = ti.physician_id
GROUP BY ph.employee_id, ph.name
ORDER BY certified_procedures DESC;
```

### Q10. Which physicians have expired procedure certifications?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    mp.name AS procedure_name,
    ti.certification_date,
    ti.certification_expires
FROM trained_in AS ti
JOIN physician AS ph
    ON ti.physician_id = ph.employee_id
JOIN medical_procedure AS mp
    ON ti.procedure_id = mp.code
WHERE ti.certification_expires < CURRENT_DATE
ORDER BY ti.certification_expires;
```

## 3. Appointment & Operations Analysis

### Q11. How many appointments are scheduled in each examination room?

```sql
SELECT
    examination_room,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY examination_room
ORDER BY total_appointments DESC;
```

### Q12. Which patients have the highest number of appointments?

```sql
SELECT
    p.ssn AS patient_id,
    p.name AS patient_name,
    COUNT(a.appointment_id) AS total_appointments
FROM patient AS p
JOIN appointments AS a
    ON p.ssn = a.patient_id
GROUP BY p.ssn, p.name
ORDER BY total_appointments DESC;
```

### Q13. Which appointments do not have an assigned preparation nurse?

```sql
SELECT
    a.appointment_id,
    p.name AS patient_name,
    ph.name AS physician_name,
    a.start_datetime,
    a.examination_room
FROM appointments AS a
JOIN patient AS p
    ON a.patient_id = p.ssn
JOIN physician AS ph
    ON a.physician_id = ph.employee_id
WHERE a.prep_nurse_id IS NULL
ORDER BY a.start_datetime;
```

### Q14. How many appointments does each nurse assist with?

```sql
SELECT
    n.employee_id AS nurse_id,
    n.name AS nurse_name,
    COUNT(a.appointment_id) AS assisted_appointments
FROM nurse AS n
LEFT JOIN appointments AS a
    ON n.employee_id = a.prep_nurse_id
GROUP BY n.employee_id, n.name
ORDER BY assisted_appointments DESC;
```

### Q15. Which physicians have the highest appointment workload?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(a.appointment_id) AS total_appointments,
    DENSE_RANK() OVER (
        ORDER BY COUNT(a.appointment_id) DESC
    ) AS workload_rank
FROM physician AS ph
LEFT JOIN appointments AS a
    ON ph.employee_id = a.physician_id
GROUP BY ph.employee_id, ph.name
ORDER BY workload_rank, ph.name;
```

## 4. Department Analysis

### Q16. Which department has the highest number of affiliated physicians?

```sql
SELECT
    d.department_id,
    d.name AS department_name,
    COUNT(DISTINCT aw.physician_id) AS physician_count
FROM department AS d
LEFT JOIN affiliated_with AS aw
    ON d.department_id = aw.department_id
GROUP BY d.department_id, d.name
ORDER BY physician_count DESC
LIMIT 1;
```

### Q17. Which department has the highest appointment volume?

```sql
SELECT
    d.department_id,
    d.name AS department_name,
    COUNT(a.appointment_id) AS total_appointments
FROM department AS d
JOIN affiliated_with AS aw
    ON d.department_id = aw.department_id
JOIN appointments AS a
    ON aw.physician_id = a.physician_id
GROUP BY d.department_id, d.name
ORDER BY total_appointments DESC;
```

### Q18. Which physicians have their primary affiliation in each department?

```sql
SELECT
    d.name AS department_name,
    ph.employee_id AS physician_id,
    ph.name AS physician_name
FROM affiliated_with AS aw
JOIN department AS d
    ON aw.department_id = d.department_id
JOIN physician AS ph
    ON aw.physician_id = ph.employee_id
WHERE aw.primary_affiliation IS TRUE
ORDER BY d.name, ph.name;
```

### Q19. Which departments have no affiliated physicians?

```sql
SELECT
    d.department_id,
    d.name AS department_name
FROM department AS d
LEFT JOIN affiliated_with AS aw
    ON d.department_id = aw.department_id
WHERE aw.physician_id IS NULL;
```

### Q20. What percentage of total physicians belong to each department?

```sql
SELECT
    d.name AS department_name,
    COUNT(DISTINCT aw.physician_id) AS physician_count,
    ROUND(
        100.0 * COUNT(DISTINCT aw.physician_id)
        / NULLIF((SELECT COUNT(*) FROM physician), 0),
        2
    ) AS percentage_of_all_physicians
FROM department AS d
LEFT JOIN affiliated_with AS aw
    ON d.department_id = aw.department_id
GROUP BY d.department_id, d.name
ORDER BY percentage_of_all_physicians DESC;
```

## 5. Room & Hospital Capacity Analysis

### Q21. How many rooms are available and unavailable?

```sql
SELECT
    CASE
        WHEN is_unavailable IS TRUE THEN 'Unavailable'
        WHEN is_unavailable IS FALSE THEN 'Available'
        ELSE 'Unknown'
    END AS room_status,
    COUNT(*) AS total_rooms
FROM room
GROUP BY is_unavailable;
```

### Q22. Which floors have the highest number of rooms?

```sql
SELECT
    block_floor_id AS floor_number,
    COUNT(*) AS total_rooms
FROM room
GROUP BY block_floor_id
ORDER BY total_rooms DESC;
```

### Q23. How many rooms are available in each block?

```sql
SELECT
    block_floor_id AS floor_number,
    block_code_id AS block_number,
    COUNT(*) AS total_rooms,
    SUM(CASE WHEN is_unavailable IS FALSE THEN 1 ELSE 0 END)
        AS available_rooms
FROM room
GROUP BY block_floor_id, block_code_id
ORDER BY block_floor_id, block_code_id;
```

### Q24. Which rooms are occupied based on patient stay records?

```sql
SELECT
    r.room_number,
    s.stay_id,
    p.name AS patient_name,
    s.start_time,
    s.end_time
FROM room AS r
JOIN stay AS s
    ON r.room_number = s.room_id
JOIN patient AS p
    ON s.patient_id = p.ssn
WHERE CURRENT_DATE BETWEEN s.start_time::date AND s.end_time::date
ORDER BY r.room_number;
```

### Q25. What is the room availability percentage for each floor?

```sql
SELECT
    block_floor_id AS floor_number,
    COUNT(*) AS total_rooms,
    SUM(CASE WHEN is_unavailable IS FALSE THEN 1 ELSE 0 END)
        AS available_rooms,
    ROUND(
        100.0 * SUM(CASE WHEN is_unavailable IS FALSE THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS availability_percentage
FROM room
GROUP BY block_floor_id
ORDER BY block_floor_id;
```

## 6. Medical Procedure Analysis

### Q26. Which medical procedures have the highest cost?

```sql
SELECT
    code AS procedure_id,
    name AS procedure_name,
    cost
FROM medical_procedure
ORDER BY cost DESC;
```

### Q27. Which physicians perform the highest number of procedures?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(u.procedure_id) AS procedures_performed
FROM physician AS ph
LEFT JOIN undergoes AS u
    ON ph.employee_id = u.physician_id
GROUP BY ph.employee_id, ph.name
ORDER BY procedures_performed DESC;
```

### Q28. What is the total cost of procedures performed for each patient?

```sql
SELECT
    p.ssn AS patient_id,
    p.name AS patient_name,
    COALESCE(SUM(mp.cost), 0) AS total_procedure_cost
FROM patient AS p
LEFT JOIN undergoes AS u
    ON p.ssn = u.patient_id
LEFT JOIN medical_procedure AS mp
    ON u.procedure_id = mp.code
GROUP BY p.ssn, p.name
ORDER BY total_procedure_cost DESC;
```

### Q29. Which procedures are performed most frequently?

```sql
SELECT
    mp.code AS procedure_id,
    mp.name AS procedure_name,
    COUNT(u.procedure_id) AS times_performed
FROM medical_procedure AS mp
LEFT JOIN undergoes AS u
    ON mp.code = u.procedure_id
GROUP BY mp.code, mp.name
ORDER BY times_performed DESC;
```

### Q30. Which procedures are performed without an assisting nurse?

```sql
SELECT
    u.patient_id,
    p.name AS patient_name,
    mp.name AS procedure_name,
    u.date AS procedure_date,
    ph.name AS physician_name
FROM undergoes AS u
JOIN patient AS p
    ON u.patient_id = p.ssn
JOIN medical_procedure AS mp
    ON u.procedure_id = mp.code
JOIN physician AS ph
    ON u.physician_id = ph.employee_id
WHERE u.assisting_nurse_id IS NULL
ORDER BY u.date;
```

## 7. Medication & Prescription Analysis

### Q31. Which physicians prescribe the highest number of medications?

```sql
SELECT
    ph.employee_id AS physician_id,
    ph.name AS physician_name,
    COUNT(*) AS total_prescriptions
FROM prescribes AS pr
JOIN physician AS ph
    ON pr.physician_id = ph.employee_id
GROUP BY ph.employee_id, ph.name
ORDER BY total_prescriptions DESC;
```

### Q32. Which patients receive the highest number of prescriptions?

```sql
SELECT
    p.ssn AS patient_id,
    p.name AS patient_name,
    COUNT(*) AS total_prescriptions
FROM patient AS p
JOIN prescribes AS pr
    ON p.ssn = pr.patient_id
GROUP BY p.ssn, p.name
ORDER BY total_prescriptions DESC;
```

### Q33. Which medications are prescribed most frequently?

```sql
SELECT
    m.code AS medication_id,
    m.name AS medication_name,
    COUNT(*) AS prescription_count
FROM medication AS m
JOIN prescribes AS pr
    ON m.code = pr.medication_id
GROUP BY m.code, m.name
ORDER BY prescription_count DESC;
```

### Q34. Which prescriptions are not associated with any appointment?

```sql
SELECT
    pr.physician_id,
    ph.name AS physician_name,
    pr.patient_id,
    p.name AS patient_name,
    m.name AS medication_name,
    pr.date,
    pr.dose
FROM prescribes AS pr
JOIN physician AS ph
    ON pr.physician_id = ph.employee_id
JOIN patient AS p
    ON pr.patient_id = p.ssn
JOIN medication AS m
    ON pr.medication_id = m.code
WHERE pr.appointment_id IS NULL
ORDER BY pr.date;
```

### Q35. Which pharmaceutical brands have the highest prescription count?

```sql
SELECT
    COALESCE(m.brand, 'Unbranded') AS pharmaceutical_brand,
    COUNT(pr.medication_id) AS prescription_count
FROM medication AS m
LEFT JOIN prescribes AS pr
    ON m.code = pr.medication_id
GROUP BY m.brand
ORDER BY prescription_count DESC;
```