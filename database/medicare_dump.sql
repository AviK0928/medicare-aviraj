--
-- PostgreSQL database dump
--


-- Dumped from database version 15.20 (Debian 15.20-1.pgdg13+1)
-- Dumped by pg_dump version 15.20 (Debian 15.20-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: appointment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.appointment_status AS ENUM (
    'CONFIRMED',
    'COMPLETED',
    'CANCELLED',
    'NO_SHOW'
);


--
-- Name: lab_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.lab_status AS ENUM (
    'BOOKED',
    'SAMPLE_COLLECTED',
    'REPORT_READY'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'PENDING',
    'DELIVERED',
    'CANCELLED'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'ADMIN',
    'DOCTOR',
    'PATIENT',
    'PHARMACIST'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointments (
    id bigint NOT NULL,
    patient_id bigint NOT NULL,
    doctor_id bigint NOT NULL,
    appointment_date date NOT NULL,
    slot_time time without time zone NOT NULL,
    reason text,
    status public.appointment_status DEFAULT 'CONFIRMED'::public.appointment_status NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: appointments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.appointments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: appointments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.appointments_id_seq OWNED BY public.appointments.id;


--
-- Name: doctors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.doctors (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    specialization character varying(60) NOT NULL,
    qualifications character varying(200),
    experience_years integer DEFAULT 0 NOT NULL,
    consultation_fee numeric(10,2) NOT NULL,
    rating numeric(2,1) DEFAULT 0 NOT NULL,
    bio text,
    timings jsonb NOT NULL,
    is_available boolean DEFAULT true NOT NULL,
    CONSTRAINT doctors_consultation_fee_check CHECK ((consultation_fee >= (0)::numeric)),
    CONSTRAINT doctors_experience_years_check CHECK ((experience_years >= 0)),
    CONSTRAINT doctors_rating_check CHECK (((rating >= (0)::numeric) AND (rating <= (5)::numeric)))
);


--
-- Name: doctors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.doctors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: doctors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.doctors_id_seq OWNED BY public.doctors.id;


--
-- Name: lab_bookings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lab_bookings (
    id bigint NOT NULL,
    patient_id bigint NOT NULL,
    lab_test_id bigint NOT NULL,
    ordered_by_doctor_id bigint,
    booking_date date NOT NULL,
    status public.lab_status DEFAULT 'BOOKED'::public.lab_status NOT NULL,
    sample_collected_on date,
    report_ready_on date,
    report_url character varying(255),
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT lab_bookings_check CHECK (((report_ready_on IS NULL) OR (report_ready_on >= sample_collected_on)))
);


--
-- Name: lab_bookings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lab_bookings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lab_bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lab_bookings_id_seq OWNED BY public.lab_bookings.id;


--
-- Name: lab_tests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lab_tests (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    turnaround_hours integer NOT NULL,
    CONSTRAINT lab_tests_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT lab_tests_turnaround_hours_check CHECK ((turnaround_hours > 0))
);


--
-- Name: lab_tests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lab_tests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lab_tests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lab_tests_id_seq OWNED BY public.lab_tests.id;


--
-- Name: medicines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medicines (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    category character varying(50) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    stock integer DEFAULT 0 NOT NULL,
    expiry_date date NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT medicines_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT medicines_stock_check CHECK ((stock >= 0))
);


--
-- Name: medicines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.medicines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: medicines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.medicines_id_seq OWNED BY public.medicines.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    medicine_id bigint NOT NULL,
    qty integer NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT order_items_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT order_items_qty_check CHECK ((qty >= 1))
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    patient_id bigint NOT NULL,
    prescription_id bigint,
    total_amount numeric(10,2) NOT NULL,
    status public.order_status DEFAULT 'PENDING'::public.order_status NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT orders_total_amount_check CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: patients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patients (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    age integer,
    gender character varying(10),
    blood_group character varying(5),
    address text,
    allergies text,
    emergency_contact character varying(10),
    CONSTRAINT patients_age_check CHECK (((age >= 0) AND (age <= 130)))
);


--
-- Name: patients_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.patients_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: patients_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.patients_id_seq OWNED BY public.patients.id;


--
-- Name: prescription_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prescription_items (
    id bigint NOT NULL,
    prescription_id bigint NOT NULL,
    medicine_id bigint NOT NULL,
    dose character varying(50) NOT NULL,
    frequency character varying(50) NOT NULL,
    duration character varying(50) NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT prescription_items_quantity_check CHECK ((quantity >= 1))
);


--
-- Name: prescription_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prescription_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prescription_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prescription_items_id_seq OWNED BY public.prescription_items.id;


--
-- Name: prescriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prescriptions (
    id bigint NOT NULL,
    appointment_id bigint NOT NULL,
    doctor_id bigint NOT NULL,
    patient_id bigint NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: prescriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prescriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prescriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prescriptions_id_seq OWNED BY public.prescriptions.id;


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id bigint NOT NULL,
    doctor_id bigint NOT NULL,
    patient_id bigint NOT NULL,
    rating integer NOT NULL,
    comment text,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reviews_id_seq OWNED BY public.reviews.id;


--
-- Name: symptom_map; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.symptom_map (
    id bigint NOT NULL,
    symptom character varying(50) NOT NULL,
    specialization character varying(60) NOT NULL
);


--
-- Name: symptom_map_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.symptom_map_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: symptom_map_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.symptom_map_id_seq OWNED BY public.symptom_map.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(100) NOT NULL,
    phone character varying(10),
    role public.user_role NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT users_phone_check CHECK (((phone)::text ~ '^[6-9][0-9]{9}$'::text))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: appointments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments ALTER COLUMN id SET DEFAULT nextval('public.appointments_id_seq'::regclass);


--
-- Name: doctors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doctors ALTER COLUMN id SET DEFAULT nextval('public.doctors_id_seq'::regclass);


--
-- Name: lab_bookings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_bookings ALTER COLUMN id SET DEFAULT nextval('public.lab_bookings_id_seq'::regclass);


--
-- Name: lab_tests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_tests ALTER COLUMN id SET DEFAULT nextval('public.lab_tests_id_seq'::regclass);


--
-- Name: medicines id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines ALTER COLUMN id SET DEFAULT nextval('public.medicines_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: patients id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients ALTER COLUMN id SET DEFAULT nextval('public.patients_id_seq'::regclass);


--
-- Name: prescription_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription_items ALTER COLUMN id SET DEFAULT nextval('public.prescription_items_id_seq'::regclass);


--
-- Name: prescriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions ALTER COLUMN id SET DEFAULT nextval('public.prescriptions_id_seq'::regclass);


--
-- Name: reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews ALTER COLUMN id SET DEFAULT nextval('public.reviews_id_seq'::regclass);


--
-- Name: symptom_map id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.symptom_map ALTER COLUMN id SET DEFAULT nextval('public.symptom_map_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: appointments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.appointments (id, patient_id, doctor_id, appointment_date, slot_time, reason, status, created_at) FROM stdin;
1	1	1	2026-11-25	10:00:00	Chest pain on exertion	COMPLETED	2026-11-23 15:05:07.239804
2	2	1	2026-11-29	10:30:00	Palpitations	COMPLETED	2026-11-27 15:05:07.239804
3	3	2	2026-11-30	11:00:00	Skin rash on arms	COMPLETED	2026-11-28 15:05:07.239804
4	4	5	2026-12-01	10:00:00	High fever for 3 days	COMPLETED	2026-11-30 15:05:07.239804
5	5	4	2026-12-02	12:00:00	Knee pain	NO_SHOW	2026-11-30 15:05:07.239804
6	1	5	2026-12-03	11:30:00	Cold and cough	CANCELLED	2026-12-01 15:05:07.239804
7	6	6	2026-12-04	12:00:00	Frequent migraine	COMPLETED	2026-12-02 15:05:07.239804
8	2	1	2026-12-05	11:00:00	Follow-up visit	CONFIRMED	2026-12-03 15:05:07.239804
9	3	1	2026-12-05	11:30:00	BP check	CONFIRMED	2026-12-03 15:05:07.239804
10	6	1	2026-12-05	15:00:00	ECG review	CONFIRMED	2026-12-04 15:05:07.239804
11	4	3	2026-12-05	10:20:00	Child vaccination	CONFIRMED	2026-12-04 15:05:07.239804
12	1	1	2026-12-06	12:00:00	Follow-up ECG	CONFIRMED	2026-12-05 15:05:07.239804
13	5	2	2026-12-07	11:00:00	Acne treatment	CONFIRMED	2026-12-05 15:05:07.239804
\.


--
-- Data for Name: doctors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.doctors (id, user_id, specialization, qualifications, experience_years, consultation_fee, rating, bio, timings, is_available) FROM stdin;
1	3	Cardiologist	MBBS, MD, DM (Cardiology)	15	800.00	4.7	Interventional cardiologist focused on preventive heart care.	{"end": "17:00", "days": ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"], "start": "10:00", "slotMinutes": 30}	t
2	4	Dermatologist	MBBS, MD (Dermatology)	9	600.00	4.5	Treats acne, eczema and hair-fall with evidence-based care.	{"end": "16:00", "days": ["MON", "TUE", "WED", "THU", "FRI", "SAT"], "start": "11:00", "slotMinutes": 30}	t
3	5	Pediatrician	MBBS, MD (Pediatrics)	12	500.00	4.6	Child health, vaccinations and growth monitoring.	{"end": "13:00", "days": ["MON", "TUE", "WED", "THU", "FRI", "SAT"], "start": "09:00", "slotMinutes": 20}	t
4	6	Orthopedic	MBBS, MS (Orthopaedics)	10	700.00	4.3	Sports injuries, joint pain and fracture management.	{"end": "15:00", "days": ["MON", "WED", "FRI", "SAT"], "start": "10:00", "slotMinutes": 30}	t
5	7	General Physician	MBBS, MD (General Medicine)	7	400.00	4.4	Fever, infections, diabetes and routine check-ups.	{"end": "18:00", "days": ["MON", "TUE", "WED", "THU", "FRI", "SAT"], "start": "09:00", "slotMinutes": 15}	t
6	8	Neurologist	MBBS, MD, DM (Neurology)	18	900.00	4.8	Migraine, epilepsy and nerve disorders.	{"end": "17:00", "days": ["TUE", "THU", "SAT"], "start": "12:00", "slotMinutes": 30}	t
\.


--
-- Data for Name: lab_bookings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lab_bookings (id, patient_id, lab_test_id, ordered_by_doctor_id, booking_date, status, sample_collected_on, report_ready_on, report_url, created_at) FROM stdin;
1	1	1	\N	2026-11-27	REPORT_READY	2026-11-27	2026-11-28	/reports/sample-report.pdf	2026-12-05 15:05:07.24296
2	1	2	1	2026-12-06	BOOKED	\N	\N	\N	2026-12-05 15:05:07.24296
3	2	3	1	2026-12-04	SAMPLE_COLLECTED	2026-12-04	\N	\N	2026-12-05 15:05:07.24296
4	6	5	6	2026-12-03	REPORT_READY	2026-12-03	2026-12-04	/reports/sample-report.pdf	2026-12-05 15:05:07.24296
\.


--
-- Data for Name: lab_tests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lab_tests (id, name, description, price, turnaround_hours) FROM stdin;
1	Complete Blood Count (CBC)	Haemoglobin, WBC, platelets	300.00	24
2	Lipid Profile	Cholesterol, HDL, LDL, triglycerides	600.00	24
3	HbA1c	3-month average blood sugar	450.00	24
4	Liver Function Test (LFT)	Liver enzymes and bilirubin	700.00	36
5	Thyroid Profile	T3, T4, TSH	550.00	24
6	Vitamin D	25-OH Vitamin D level	1200.00	48
\.


--
-- Data for Name: medicines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.medicines (id, name, category, description, price, stock, expiry_date, is_active) FROM stdin;
1	Paracetamol 500mg	Analgesic	Fever and mild pain relief	30.00	200	2028-01-09	t
2	Cetirizine 10mg	Antihistamine	Allergy relief	25.00	150	2027-10-01	t
3	Azithromycin 500mg	Antibiotic	Bacterial infections	120.00	8	2027-08-12	t
4	Vitamin C 500mg	Supplement	Immunity support	60.00	100	2028-04-18	t
5	Omeprazole 20mg	Antacid	Acidity and GERD	45.00	0	2027-12-05	t
6	Amoxicillin 500mg	Antibiotic	Bacterial infections	90.00	80	2027-06-23	t
7	Ibuprofen 400mg	Analgesic	Pain and inflammation	35.00	120	2027-12-05	t
8	Metformin 500mg	Antidiabetic	Type 2 diabetes	40.00	90	2028-02-28	t
9	Atorvastatin 10mg	Cardiac	Cholesterol control	110.00	60	2027-12-05	t
10	Amlodipine 5mg	Cardiac	Blood pressure control	55.00	70	2027-12-05	t
11	Pantoprazole 40mg	Antacid	Acidity	65.00	5	2027-10-01	t
12	Montelukast 10mg	Antiasthmatic	Asthma and allergies	140.00	40	2027-12-05	t
13	Sumatriptan 50mg	Neurology	Migraine relief	180.00	35	2027-12-05	t
14	Clotrimazole Cream	Antifungal	Fungal skin infections	85.00	30	2027-12-05	t
15	ORS Sachet	Electrolyte	Rehydration	20.00	300	2028-07-27	t
16	Dextromethorphan Syrup	Cough	Dry cough relief	95.00	25	2026-11-25	t
17	Calcium + D3	Supplement	Bone health	150.00	50	2027-12-05	t
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (id, order_id, medicine_id, qty, price) FROM stdin;
1	1	9	1	110.00
2	1	10	1	55.00
3	2	14	1	85.00
4	2	2	1	25.00
5	3	1	2	30.00
6	3	15	5	20.00
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, patient_id, prescription_id, total_amount, status, created_at) FROM stdin;
1	1	1	165.00	DELIVERED	2026-11-26 15:05:07.241929
2	3	2	110.00	PENDING	2026-11-30 15:05:07.241929
3	4	3	160.00	DELIVERED	2026-12-01 15:05:07.241929
\.


--
-- Data for Name: patients; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.patients (id, user_id, age, gender, blood_group, address, allergies, emergency_contact) FROM stdin;
1	9	28	Female	B+	Dwarka, New Delhi	Penicillin	9811111111
2	10	45	Male	O+	Rohini, New Delhi	\N	9811111112
3	11	32	Female	A+	Noida, UP	Dust	9811111113
4	12	38	Male	AB+	Gurugram, Haryana	\N	9811111114
5	13	24	Female	O-	Lajpat Nagar, Delhi	\N	9811111115
6	14	51	Male	B-	Faridabad, Haryana	Sulfa drugs	9811111116
\.


--
-- Data for Name: prescription_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prescription_items (id, prescription_id, medicine_id, dose, frequency, duration, quantity) FROM stdin;
1	1	9	1 tablet	Once daily (night)	30 days	3
2	1	10	1 tablet	Once daily (morning)	30 days	3
3	1	4	1 tablet	Once daily	15 days	1
4	2	14	Apply thin layer	Twice daily	14 days	1
5	2	2	1 tablet	Once daily (night)	7 days	1
6	3	1	1 tablet	Thrice daily	5 days	2
7	3	15	1 sachet	Twice daily	3 days	1
8	3	3	1 tablet	Once daily	3 days	1
9	4	13	1 tablet	When needed	10 days	1
10	4	7	1 tablet	Twice daily after food	5 days	1
\.


--
-- Data for Name: prescriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prescriptions (id, appointment_id, doctor_id, patient_id, notes, created_at) FROM stdin;
1	1	1	1	Low-fat diet, 30 min walk daily. Review after 2 weeks.	2026-11-25 15:05:07.241007
2	3	2	3	Avoid harsh soaps. Keep the area dry.	2026-11-30 15:05:07.241007
3	4	5	4	Plenty of fluids and rest.	2026-12-01 15:05:07.241007
4	7	6	6	Maintain sleep schedule, limit screen time.	2026-12-04 15:05:07.241007
\.


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reviews (id, doctor_id, patient_id, rating, comment, created_at) FROM stdin;
1	1	1	5	Very thorough and explained everything clearly.	2026-12-05 15:05:07.243439
2	1	2	4	Good doctor, slight wait time.	2026-12-05 15:05:07.243439
3	2	3	5	Rash cleared up within a week.	2026-12-05 15:05:07.243439
4	2	5	4	Helpful advice on skincare.	2026-12-05 15:05:07.243439
5	3	4	5	Great with kids.	2026-12-05 15:05:07.243439
6	3	1	4	Patient and friendly.	2026-12-05 15:05:07.243439
7	4	5	4	Clear treatment plan.	2026-12-05 15:05:07.243439
8	4	2	4	Good physiotherapy advice.	2026-12-05 15:05:07.243439
9	5	4	5	Quick diagnosis, fever gone in 3 days.	2026-12-05 15:05:07.243439
10	5	6	4	Affordable and helpful.	2026-12-05 15:05:07.243439
11	6	6	5	Finally found relief from migraines.	2026-12-05 15:05:07.243439
12	6	3	5	Excellent neurologist.	2026-12-05 15:05:07.243439
\.


--
-- Data for Name: symptom_map; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.symptom_map (id, symptom, specialization) FROM stdin;
1	fever	General Physician
2	cough	General Physician
3	cold	General Physician
4	diabetes	General Physician
5	infection	General Physician
6	chest pain	Cardiologist
7	palpitations	Cardiologist
8	blood pressure	Cardiologist
9	bp	Cardiologist
10	rash	Dermatologist
11	acne	Dermatologist
12	itching	Dermatologist
13	hair fall	Dermatologist
14	child	Pediatrician
15	vaccination	Pediatrician
16	baby	Pediatrician
17	fracture	Orthopedic
18	joint pain	Orthopedic
19	back pain	Orthopedic
20	knee pain	Orthopedic
21	headache	Neurologist
22	migraine	Neurologist
23	seizure	Neurologist
24	numbness	Neurologist
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, password_hash, phone, role, is_active, created_at, updated_at) FROM stdin;
1	Admin	admin@medicare.in	$2a$10$/.2RIDp4r8r9.TWcWQLyqeygrACm58EgAccMm5PFLAdcsDm9x2kVC	9810000001	ADMIN	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
2	Pharmacy Desk	pharma@medicare.in	$2a$10$iZBg2sghw05nh7rfygZUrOzY.Am7d3b/HftobCisLbABkRR6yCjYu	9810000002	PHARMACIST	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
3	Dr. Arjun Rao	dr.rao@medicare.in	$2a$10$/VjCSTl3wU4rPK0Mf.NJgO9uc8Z/dmXfxKS8IuwgopA6SoPqmL/eG	9810000011	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
4	Dr. Meera Kapoor	dr.meera@medicare.in	$2a$10$g9sfzQ7PjHLvvvGxp7ix8uP0s45THHQCqy8qbv/SwncdkhlW/Yaau	9810000012	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
5	Dr. Sanjay Gupta	dr.sanjay@medicare.in	$2a$10$.1GzMQ8.zsEqcCEs64XeVuqWTtJvRfDuzOi3snEoLuTBtX7JSRNme	9810000013	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
6	Dr. Neha Verma	dr.neha@medicare.in	$2a$10$J6kRBhZHnC1n2T31S7X5W.HBGVpauu90cG7MRnpZmBllYgjXIA5PO	9810000014	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
7	Dr. Rahul Mehta	dr.mehta@medicare.in	$2a$10$CkGJwSo0lJLMB6egaNtWZu54WxrU5ATX20kajuwSpGK/azXSarDD6	9810000015	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
8	Dr. Kavita Iyer	dr.iyer@medicare.in	$2a$10$7E0XaKeWka4AQGcCbTYql.fWDM8/RWtMoW8fpBzQO48NwQNaZKFlW	9810000016	DOCTOR	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
9	Priya Sharma	priya@medicare.in	$2a$10$qXUzjKPpmJhAUW8u.EoB1OWeS5GZzTIRadNbzBk.hC4uHfpR41MgS	9810000021	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
10	Rohan Das	rohan@medicare.in	$2a$10$gCjUO/6EzoHpJ0xbGAzru.X0TSutcIXfdY1dLJlA8s26fcGjra6Zq	9810000022	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
11	Ananya Singh	ananya@medicare.in	$2a$10$uSPyl.yKttqkMBDtk4EAROccC5oQZkR6iLXTnOx8DJdO8Rmi31ZYu	9810000023	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
12	Vikram Joshi	vikram@medicare.in	$2a$10$mWJMR0bZB3h/vUXlHKJZZuq.hkH89iuAgJZLveejvp9NIiCYezYZC	9810000024	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
13	Sneha Patel	sneha@medicare.in	$2a$10$2gSAieAQy.D4jtxn2Fe83eoVV.7lyE69kC4exlx.pK8jxC9amt3ke	9810000025	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
14	Karan Malhotra	karan@medicare.in	$2a$10$cabMxY3iFH7nPrCXMaLvYeEtFGoCMmipGBEDRhmBIpJRXItIFMSx6	9810000026	PATIENT	t	2026-12-05 15:05:06.676257	2026-12-05 15:05:06.676257
\.


--
-- Name: appointments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.appointments_id_seq', 13, true);


--
-- Name: doctors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.doctors_id_seq', 6, true);


--
-- Name: lab_bookings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lab_bookings_id_seq', 4, true);


--
-- Name: lab_tests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lab_tests_id_seq', 6, true);


--
-- Name: medicines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.medicines_id_seq', 17, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 6, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 3, true);


--
-- Name: patients_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.patients_id_seq', 6, true);


--
-- Name: prescription_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prescription_items_id_seq', 10, true);


--
-- Name: prescriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prescriptions_id_seq', 4, true);


--
-- Name: reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reviews_id_seq', 12, true);


--
-- Name: symptom_map_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.symptom_map_id_seq', 24, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 14, true);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: doctors doctors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_pkey PRIMARY KEY (id);


--
-- Name: doctors doctors_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_user_id_key UNIQUE (user_id);


--
-- Name: lab_bookings lab_bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_bookings
    ADD CONSTRAINT lab_bookings_pkey PRIMARY KEY (id);


--
-- Name: lab_tests lab_tests_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT lab_tests_name_key UNIQUE (name);


--
-- Name: lab_tests lab_tests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT lab_tests_pkey PRIMARY KEY (id);


--
-- Name: medicines medicines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT medicines_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: patients patients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (id);


--
-- Name: patients patients_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_user_id_key UNIQUE (user_id);


--
-- Name: prescription_items prescription_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription_items
    ADD CONSTRAINT prescription_items_pkey PRIMARY KEY (id);


--
-- Name: prescriptions prescriptions_appointment_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_appointment_id_key UNIQUE (appointment_id);


--
-- Name: prescriptions prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: symptom_map symptom_map_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.symptom_map
    ADD CONSTRAINT symptom_map_pkey PRIMARY KEY (id);


--
-- Name: symptom_map symptom_map_symptom_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.symptom_map
    ADD CONSTRAINT symptom_map_symptom_key UNIQUE (symptom);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_appointments_doctor_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appointments_doctor_date ON public.appointments USING btree (doctor_id, appointment_date);


--
-- Name: idx_appointments_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appointments_patient ON public.appointments USING btree (patient_id);


--
-- Name: idx_doctors_specialization; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_doctors_specialization ON public.doctors USING btree (specialization);


--
-- Name: idx_lab_bookings_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lab_bookings_patient ON public.lab_bookings USING btree (patient_id);


--
-- Name: idx_medicines_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_medicines_name ON public.medicines USING btree (lower((name)::text));


--
-- Name: idx_orders_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_patient ON public.orders USING btree (patient_id);


--
-- Name: idx_prescriptions_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prescriptions_patient ON public.prescriptions USING btree (patient_id);


--
-- Name: idx_reviews_doctor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reviews_doctor ON public.reviews USING btree (doctor_id);


--
-- Name: uq_doctor_slot; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_doctor_slot ON public.appointments USING btree (doctor_id, appointment_date, slot_time) WHERE (status <> 'CANCELLED'::public.appointment_status);


--
-- Name: uq_patient_slot; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_patient_slot ON public.appointments USING btree (patient_id, appointment_date, slot_time) WHERE (status <> 'CANCELLED'::public.appointment_status);


--
-- Name: appointments appointments_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES public.doctors(id);


--
-- Name: appointments appointments_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: doctors doctors_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: lab_bookings lab_bookings_lab_test_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_bookings
    ADD CONSTRAINT lab_bookings_lab_test_id_fkey FOREIGN KEY (lab_test_id) REFERENCES public.lab_tests(id);


--
-- Name: lab_bookings lab_bookings_ordered_by_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_bookings
    ADD CONSTRAINT lab_bookings_ordered_by_doctor_id_fkey FOREIGN KEY (ordered_by_doctor_id) REFERENCES public.doctors(id);


--
-- Name: lab_bookings lab_bookings_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_bookings
    ADD CONSTRAINT lab_bookings_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: order_items order_items_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: orders orders_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.prescriptions(id);


--
-- Name: patients patients_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: prescription_items prescription_items_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription_items
    ADD CONSTRAINT prescription_items_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: prescription_items prescription_items_prescription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription_items
    ADD CONSTRAINT prescription_items_prescription_id_fkey FOREIGN KEY (prescription_id) REFERENCES public.prescriptions(id) ON DELETE CASCADE;


--
-- Name: prescriptions prescriptions_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id);


--
-- Name: prescriptions prescriptions_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES public.doctors(id);


--
-- Name: prescriptions prescriptions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: reviews reviews_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES public.doctors(id);


--
-- Name: reviews reviews_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- PostgreSQL database dump complete
--


