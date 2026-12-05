INSERT INTO users (name, email, password_hash, phone, role) VALUES
                                                                ('Admin',             'admin@medicare.in',     crypt('admin123',   gen_salt('bf', 10)), '9810000001', 'ADMIN'),
                                                                ('Pharmacy Desk',     'pharma@medicare.in',    crypt('pharma123',  gen_salt('bf', 10)), '9810000002', 'PHARMACIST'),
                                                                ('Dr. Arjun Rao',     'dr.rao@medicare.in',    crypt('doctor123',  gen_salt('bf', 10)), '9810000011', 'DOCTOR'),
                                                                ('Dr. Meera Kapoor',  'dr.meera@medicare.in',  crypt('doctor123',  gen_salt('bf', 10)), '9810000012', 'DOCTOR'),
                                                                ('Dr. Sanjay Gupta',  'dr.sanjay@medicare.in', crypt('doctor123',  gen_salt('bf', 10)), '9810000013', 'DOCTOR'),
                                                                ('Dr. Neha Verma',    'dr.neha@medicare.in',   crypt('doctor123',  gen_salt('bf', 10)), '9810000014', 'DOCTOR'),
                                                                ('Dr. Rahul Mehta',   'dr.mehta@medicare.in',  crypt('doctor123',  gen_salt('bf', 10)), '9810000015', 'DOCTOR'),
                                                                ('Dr. Kavita Iyer',   'dr.iyer@medicare.in',   crypt('doctor123',  gen_salt('bf', 10)), '9810000016', 'DOCTOR'),
                                                                ('Priya Sharma',      'priya@medicare.in',     crypt('patient123', gen_salt('bf', 10)), '9810000021', 'PATIENT'),
                                                                ('Rohan Das',         'rohan@medicare.in',     crypt('patient123', gen_salt('bf', 10)), '9810000022', 'PATIENT'),
                                                                ('Ananya Singh',      'ananya@medicare.in',    crypt('patient123', gen_salt('bf', 10)), '9810000023', 'PATIENT'),
                                                                ('Vikram Joshi',      'vikram@medicare.in',    crypt('patient123', gen_salt('bf', 10)), '9810000024', 'PATIENT'),
                                                                ('Sneha Patel',       'sneha@medicare.in',     crypt('patient123', gen_salt('bf', 10)), '9810000025', 'PATIENT'),
                                                                ('Karan Malhotra',    'karan@medicare.in',     crypt('patient123', gen_salt('bf', 10)), '9810000026', 'PATIENT');

INSERT INTO doctors (user_id, specialization, qualifications, experience_years, consultation_fee, rating, bio, timings) VALUES
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.rao@medicare.in'),    'Cardiologist',      'MBBS, MD, DM (Cardiology)',   15, 800, 4.7, 'Interventional cardiologist focused on preventive heart care.',
                                                                                                                             '{"days":["MON","TUE","WED","THU","FRI","SAT","SUN"],"start":"10:00","end":"17:00","slotMinutes":30}'),
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.meera@medicare.in'),  'Dermatologist',     'MBBS, MD (Dermatology)',      9,  600, 4.5, 'Treats acne, eczema and hair-fall with evidence-based care.',
                                                                                                                             '{"days":["MON","TUE","WED","THU","FRI","SAT"],"start":"11:00","end":"16:00","slotMinutes":30}'),
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.sanjay@medicare.in'), 'Pediatrician',      'MBBS, MD (Pediatrics)',       12, 500, 4.6, 'Child health, vaccinations and growth monitoring.',
                                                                                                                             '{"days":["MON","TUE","WED","THU","FRI","SAT"],"start":"09:00","end":"13:00","slotMinutes":20}'),
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.neha@medicare.in'),   'Orthopedic',        'MBBS, MS (Orthopaedics)',     10, 700, 4.3, 'Sports injuries, joint pain and fracture management.',
                                                                                                                             '{"days":["MON","WED","FRI","SAT"],"start":"10:00","end":"15:00","slotMinutes":30}'),
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.mehta@medicare.in'),  'General Physician', 'MBBS, MD (General Medicine)', 7,  400, 4.4, 'Fever, infections, diabetes and routine check-ups.',
                                                                                                                             '{"days":["MON","TUE","WED","THU","FRI","SAT"],"start":"09:00","end":"18:00","slotMinutes":15}'),
                                                                                                                            ((SELECT id FROM users WHERE email = 'dr.iyer@medicare.in'),   'Neurologist',       'MBBS, MD, DM (Neurology)',    18, 900, 4.8, 'Migraine, epilepsy and nerve disorders.',
                                                                                                                             '{"days":["TUE","THU","SAT"],"start":"12:00","end":"17:00","slotMinutes":30}');

INSERT INTO patients (user_id, age, gender, blood_group, address, allergies, emergency_contact) VALUES
                                                                                                    ((SELECT id FROM users WHERE email = 'priya@medicare.in'),  28, 'Female', 'B+',  'Dwarka, New Delhi',   'Penicillin',  '9811111111'),
                                                                                                    ((SELECT id FROM users WHERE email = 'rohan@medicare.in'),  45, 'Male',   'O+',  'Rohini, New Delhi',   NULL,          '9811111112'),
                                                                                                    ((SELECT id FROM users WHERE email = 'ananya@medicare.in'), 32, 'Female', 'A+',  'Noida, UP',           'Dust',        '9811111113'),
                                                                                                    ((SELECT id FROM users WHERE email = 'vikram@medicare.in'), 38, 'Male',   'AB+', 'Gurugram, Haryana',   NULL,          '9811111114'),
                                                                                                    ((SELECT id FROM users WHERE email = 'sneha@medicare.in'),  24, 'Female', 'O-',  'Lajpat Nagar, Delhi', NULL,          '9811111115'),
                                                                                                    ((SELECT id FROM users WHERE email = 'karan@medicare.in'),  51, 'Male',   'B-',  'Faridabad, Haryana',  'Sulfa drugs', '9811111116');

INSERT INTO appointments (patient_id, doctor_id, appointment_date, slot_time, reason, status, created_at) VALUES
                                                                                                              (1, 1, CURRENT_DATE - 10, '10:00', 'Chest pain on exertion', 'COMPLETED', now() - interval '12 days'),
                                                                                                              (2, 1, CURRENT_DATE - 6,  '10:30', 'Palpitations',           'COMPLETED', now() - interval '8 days'),
                                                                                                              (3, 2, CURRENT_DATE - 5,  '11:00', 'Skin rash on arms',      'COMPLETED', now() - interval '7 days'),
                                                                                                              (4, 5, CURRENT_DATE - 4,  '10:00', 'High fever for 3 days',  'COMPLETED', now() - interval '5 days'),
                                                                                                              (5, 4, CURRENT_DATE - 3,  '12:00', 'Knee pain',              'NO_SHOW',   now() - interval '5 days'),
                                                                                                              (1, 5, CURRENT_DATE - 2,  '11:30', 'Cold and cough',         'CANCELLED', now() - interval '4 days'),
                                                                                                              (6, 6, CURRENT_DATE - 1,  '12:00', 'Frequent migraine',      'COMPLETED', now() - interval '3 days'),
                                                                                                              (2, 1, CURRENT_DATE,      '11:00', 'Follow-up visit',        'CONFIRMED', now() - interval '2 days'),
                                                                                                              (3, 1, CURRENT_DATE,      '11:30', 'BP check',               'CONFIRMED', now() - interval '2 days'),
                                                                                                              (6, 1, CURRENT_DATE,      '15:00', 'ECG review',             'CONFIRMED', now() - interval '1 day'),
                                                                                                              (4, 3, CURRENT_DATE,      '10:20', 'Child vaccination',      'CONFIRMED', now() - interval '1 day'),
                                                                                                              (1, 1, CURRENT_DATE + 1,  '12:00', 'Follow-up ECG',          'CONFIRMED', now()),
                                                                                                              (5, 2, CURRENT_DATE + 2,  '11:00', 'Acne treatment',         'CONFIRMED', now());

INSERT INTO medicines (name, category, description, price, stock, expiry_date) VALUES
                                                                                   ('Paracetamol 500mg',      'Analgesic',     'Fever and mild pain relief', 30,  200, CURRENT_DATE + 400),
                                                                                   ('Cetirizine 10mg',        'Antihistamine', 'Allergy relief',             25,  150, CURRENT_DATE + 300),
                                                                                   ('Azithromycin 500mg',     'Antibiotic',    'Bacterial infections',       120, 8,   CURRENT_DATE + 250),
                                                                                   ('Vitamin C 500mg',        'Supplement',    'Immunity support',           60,  100, CURRENT_DATE + 500),
                                                                                   ('Omeprazole 20mg',        'Antacid',       'Acidity and GERD',           45,  0,   CURRENT_DATE + 365),
                                                                                   ('Amoxicillin 500mg',      'Antibiotic',    'Bacterial infections',       90,  80,  CURRENT_DATE + 200),
                                                                                   ('Ibuprofen 400mg',        'Analgesic',     'Pain and inflammation',      35,  120, CURRENT_DATE + 365),
                                                                                   ('Metformin 500mg',        'Antidiabetic',  'Type 2 diabetes',            40,  90,  CURRENT_DATE + 450),
                                                                                   ('Atorvastatin 10mg',      'Cardiac',       'Cholesterol control',        110, 60,  CURRENT_DATE + 365),
                                                                                   ('Amlodipine 5mg',         'Cardiac',       'Blood pressure control',     55,  70,  CURRENT_DATE + 365),
                                                                                   ('Pantoprazole 40mg',      'Antacid',       'Acidity',                    65,  5,   CURRENT_DATE + 300),
                                                                                   ('Montelukast 10mg',       'Antiasthmatic', 'Asthma and allergies',       140, 40,  CURRENT_DATE + 365),
                                                                                   ('Sumatriptan 50mg',       'Neurology',     'Migraine relief',            180, 35,  CURRENT_DATE + 365),
                                                                                   ('Clotrimazole Cream',     'Antifungal',    'Fungal skin infections',     85,  30,  CURRENT_DATE + 365),
                                                                                   ('ORS Sachet',             'Electrolyte',   'Rehydration',                20,  300, CURRENT_DATE + 600),
                                                                                   ('Dextromethorphan Syrup', 'Cough',         'Dry cough relief',           95,  25,  CURRENT_DATE - 10),
                                                                                   ('Calcium + D3',           'Supplement',    'Bone health',                150, 50,  CURRENT_DATE + 365);

INSERT INTO prescriptions (appointment_id, doctor_id, patient_id, notes, created_at) VALUES
                                                                                         (1, 1, 1, 'Low-fat diet, 30 min walk daily. Review after 2 weeks.', now() - interval '10 days'),
                                                                                         (3, 2, 3, 'Avoid harsh soaps. Keep the area dry.',                  now() - interval '5 days'),
                                                                                         (4, 5, 4, 'Plenty of fluids and rest.',                             now() - interval '4 days'),
                                                                                         (7, 6, 6, 'Maintain sleep schedule, limit screen time.',            now() - interval '1 day');

INSERT INTO prescription_items (prescription_id, medicine_id, dose, frequency, duration, quantity) VALUES
                                                                                                       (1, 9,  '1 tablet',         'Once daily (night)',     '30 days', 3),
                                                                                                       (1, 10, '1 tablet',         'Once daily (morning)',   '30 days', 3),
                                                                                                       (1, 4,  '1 tablet',         'Once daily',             '15 days', 1),
                                                                                                       (2, 14, 'Apply thin layer', 'Twice daily',            '14 days', 1),
                                                                                                       (2, 2,  '1 tablet',         'Once daily (night)',     '7 days',  1),
                                                                                                       (3, 1,  '1 tablet',         'Thrice daily',           '5 days',  2),
                                                                                                       (3, 15, '1 sachet',         'Twice daily',            '3 days',  1),
                                                                                                       (3, 3,  '1 tablet',         'Once daily',             '3 days',  1),
                                                                                                       (4, 13, '1 tablet',         'When needed',            '10 days', 1),
                                                                                                       (4, 7,  '1 tablet',         'Twice daily after food', '5 days',  1);

INSERT INTO orders (patient_id, prescription_id, total_amount, status, created_at) VALUES
                                                                                       (1, 1, 165, 'DELIVERED', now() - interval '9 days'),
                                                                                       (3, 2, 110, 'PENDING',   now() - interval '5 days'),
                                                                                       (4, 3, 160, 'DELIVERED', now() - interval '4 days');

INSERT INTO order_items (order_id, medicine_id, qty, price) VALUES
                                                                (1, 9, 1, 110), (1, 10, 1, 55),
                                                                (2, 14, 1, 85), (2, 2, 1, 25),
                                                                (3, 1, 2, 30),  (3, 15, 5, 20);

INSERT INTO lab_tests (name, description, price, turnaround_hours) VALUES
                                                                       ('Complete Blood Count (CBC)', 'Haemoglobin, WBC, platelets',          300,  24),
                                                                       ('Lipid Profile',              'Cholesterol, HDL, LDL, triglycerides', 600,  24),
                                                                       ('HbA1c',                      '3-month average blood sugar',          450,  24),
                                                                       ('Liver Function Test (LFT)',  'Liver enzymes and bilirubin',          700,  36),
                                                                       ('Thyroid Profile',            'T3, T4, TSH',                          550,  24),
                                                                       ('Vitamin D',                  '25-OH Vitamin D level',                1200, 48);

INSERT INTO lab_bookings (patient_id, lab_test_id, ordered_by_doctor_id, booking_date, status, sample_collected_on, report_ready_on, report_url) VALUES
                                                                                                                                                     (1, 1, NULL, CURRENT_DATE - 8, 'REPORT_READY',     CURRENT_DATE - 8, CURRENT_DATE - 7, '/reports/sample-report.pdf'),
                                                                                                                                                     (1, 2, 1,    CURRENT_DATE + 1, 'BOOKED',           NULL,             NULL,             NULL),
                                                                                                                                                     (2, 3, 1,    CURRENT_DATE - 1, 'SAMPLE_COLLECTED', CURRENT_DATE - 1, NULL,             NULL),
                                                                                                                                                     (6, 5, 6,    CURRENT_DATE - 2, 'REPORT_READY',     CURRENT_DATE - 2, CURRENT_DATE - 1, '/reports/sample-report.pdf');

INSERT INTO reviews (doctor_id, patient_id, rating, comment) VALUES
                                                                 (1, 1, 5, 'Very thorough and explained everything clearly.'),
                                                                 (1, 2, 4, 'Good doctor, slight wait time.'),
                                                                 (2, 3, 5, 'Rash cleared up within a week.'),
                                                                 (2, 5, 4, 'Helpful advice on skincare.'),
                                                                 (3, 4, 5, 'Great with kids.'),
                                                                 (3, 1, 4, 'Patient and friendly.'),
                                                                 (4, 5, 4, 'Clear treatment plan.'),
                                                                 (4, 2, 4, 'Good physiotherapy advice.'),
                                                                 (5, 4, 5, 'Quick diagnosis, fever gone in 3 days.'),
                                                                 (5, 6, 4, 'Affordable and helpful.'),
                                                                 (6, 6, 5, 'Finally found relief from migraines.'),
                                                                 (6, 3, 5, 'Excellent neurologist.');

INSERT INTO symptom_map (symptom, specialization) VALUES
                                                      ('fever', 'General Physician'), ('cough', 'General Physician'), ('cold', 'General Physician'),
                                                      ('diabetes', 'General Physician'), ('infection', 'General Physician'),
                                                      ('chest pain', 'Cardiologist'), ('palpitations', 'Cardiologist'), ('blood pressure', 'Cardiologist'), ('bp', 'Cardiologist'),
                                                      ('rash', 'Dermatologist'), ('acne', 'Dermatologist'), ('itching', 'Dermatologist'), ('hair fall', 'Dermatologist'),
                                                      ('child', 'Pediatrician'), ('vaccination', 'Pediatrician'), ('baby', 'Pediatrician'),
                                                      ('fracture', 'Orthopedic'), ('joint pain', 'Orthopedic'), ('back pain', 'Orthopedic'), ('knee pain', 'Orthopedic'),
                                                      ('headache', 'Neurologist'), ('migraine', 'Neurologist'), ('seizure', 'Neurologist'), ('numbness', 'Neurologist');