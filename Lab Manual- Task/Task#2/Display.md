##  Section-C — Display Queries (Using UNION / INTERSECT / EXCEPT)

### **Q1.** All CNICs of BIIT and NUST students (no repetition) → **UNION**
```sql
SELECT CNIC FROM BIIT_Student
UNION
SELECT CNIC FROM NUST_Student;
```

---

### **Q2.** Distinct student names from all three tables → **UNION**
```sql
SELECT sName FROM BIIT_Student
UNION
SELECT sName FROM NUST_Student
UNION
SELECT sName FROM UAAR_Student;
```

---

### **Q3.** Students studying in **both BIIT and UAAR** → **INTERSECT**
```sql
SELECT CNIC FROM BIIT_Student
INTERSECT
SELECT CNIC FROM UAAR_Student;
```

---

### **Q4.** Students in BIIT but **not** in NUST → **EXCEPT (Set Difference)**
```sql
SELECT sName FROM BIIT_Student
EXCEPT
SELECT sName FROM NUST_Student;
```

---

### **Q5.** All data of BIIT students enrolled in **all three** universities → **INTERSECT**
```sql
SELECT * FROM BIIT_Student
WHERE CNIC IN (
    SELECT CNIC FROM BIIT_Student
    INTERSECT
    SELECT CNIC FROM UAAR_Student
    INTERSECT
    SELECT CNIC FROM NUST_Student
);
```

---

### **Q6.** List of all cities (no repetition) → **UNION**
```sql
SELECT sCity FROM BIIT_Student
UNION
SELECT sCity FROM NUST_Student
UNION
SELECT sCity FROM UAAR_Student;
```

---

### **Q7.** Cities existing in **all three** tables → **INTERSECT**
```sql
SELECT sCity FROM BIIT_Student
INTERSECT
SELECT sCity FROM NUST_Student
INTERSECT
SELECT sCity FROM UAAR_Student;
```

---

### **Q8.** Total number of students enrolled **only in BIIT** → **EXCEPT + COUNT**
```sql
SELECT COUNT(*) AS Total_BIIT_Only FROM (
    SELECT CNIC FROM BIIT_Student
    EXCEPT
    SELECT CNIC FROM NUST_Student
    EXCEPT
    SELECT CNIC FROM UAAR_Student
) AS BIIT_Only;
```

---

### **Q9.** Total number of students enrolled in **all three** universities → **INTERSECT + COUNT**
```sql
SELECT COUNT(*) AS Total_All_Three FROM (
    SELECT CNIC FROM BIIT_Student
    INTERSECT
    SELECT CNIC FROM NUST_Student
    INTERSECT
    SELECT CNIC FROM UAAR_Student
) AS All_Three;
```

---

### **Q10.** NUST students also in BIIT but **not** in UAAR → **INTERSECT + EXCEPT**
```sql
SELECT * FROM NUST_Student
WHERE CNIC IN (
    SELECT CNIC FROM NUST_Student
    INTERSECT
    SELECT CNIC FROM BIIT_Student
    EXCEPT
    SELECT CNIC FROM UAAR_Student
);
```

---
| Query | Operator | Result |
|-------|----------|--------|
| Q1 | UNION | 10 unique CNICs |
| Q2 | UNION | 12 distinct names |
| Q3 | INTERSECT | 3 students (Ahmed, Fatima, Bilal) |
| Q4 | EXCEPT | 4 names (Ali, Ahmed, Hina, Bilal) |
| Q5 | INTERSECT | 1 student (Fatima — full BIIT row) |
| Q6 | UNION | 12 unique cities |
| Q7 | INTERSECT | 1 city (Rawalpindi) |
| Q8 | EXCEPT + COUNT | 2 students (Ali, Hina) |
| Q9 | INTERSECT + COUNT | 1 student (Fatima) |
| Q10 | INTERSECT + EXCEPT | 2 students (Sara, Usman from NUST) |