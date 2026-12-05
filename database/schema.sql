CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE user_role AS ENUM ('ADMIN', 'DOCTOR', 'PATIENT', 'PHARMACIST');
CREATE TYPE appointment_status AS ENUM ('CONFIRMED', 'COMPLETED', 'CANCELLED', 'NO_SHOW');
CREATE TYPE order_status AS ENUM ('PENDING', 'DELIVERED', 'CANCELLED');
CREATE TYPE lab_status AS ENUM ('BOOKED', 'SAMPLE_COLLECTED', 'REPORT_READY');

CREATE TABLE users (
                       id            BIGSERIAL PRIMARY KEY,
                       name          VARCHAR(100) NOT NULL,
                       email         VARCHAR(150) NOT NULL UNIQUE,
                       password_hash VARCHAR(100) NOT NULL,
                       phone         VARCHAR(10) CHECK (phone ~ '^[6-9][0-9]{9}$'),
    role          user_role    NOT NULL,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP    NOT NULL DEFAULT now(),
    updated_at    TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE doctors (
                         id               BIGSERIAL PRIMARY KEY,
                         user_id          BIGINT        NOT NULL UNIQUE REFERENCES users (id),
                         specialization   VARCHAR(60)   NOT NULL,
                         qualifications   VARCHAR(200),
                         experience_years INT           NOT NULL DEFAULT 0 CHECK (experience_years >= 0),
                         consultation_fee NUMERIC(10, 2) NOT NULL CHECK (consultation_fee >= 0),
                         rating           NUMERIC(2, 1) NOT NULL DEFAULT 0 CHECK (rating BETWEEN 0 AND 5),
                         bio              TEXT,
                         timings          JSONB         NOT NULL,
                         is_available     BOOLEAN       NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_doctors_specialization ON doctors (specialization);

CREATE TABLE patients (
                          id                BIGSERIAL PRIMARY KEY,
                          user_id           BIGINT NOT NULL UNIQUE REFERENCES users (id),
                          age               INT CHECK (age BETWEEN 0 AND 130),
                          gender            VARCHAR(10),
                          blood_group       VARCHAR(5),
                          address           TEXT,
                          allergies         TEXT,
                          emergency_contact VARCHAR(10)
);

CREATE TABLE appointments (
                              id               BIGSERIAL PRIMARY KEY,
                              patient_id       BIGINT             NOT NULL REFERENCES patients (id),
                              doctor_id        BIGINT             NOT NULL REFERENCES doctors (id),
                              appointment_date DATE               NOT NULL,
                              slot_time        TIME               NOT NULL,
                              reason           TEXT,
                              status           appointment_status NOT NULL DEFAULT 'CONFIRMED',
                              created_at       TIMESTAMP          NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX uq_doctor_slot ON appointments (doctor_id, appointment_date, slot_time) WHERE status <> 'CANCELLED';
CREATE UNIQUE INDEX uq_patient_slot ON appointments (patient_id, appointment_date, slot_time) WHERE status <> 'CANCELLED';
CREATE INDEX idx_appointments_doctor_date ON appointments (doctor_id, appointment_date);
CREATE INDEX idx_appointments_patient ON appointments (patient_id);

CREATE TABLE prescriptions (
                               id             BIGSERIAL PRIMARY KEY,
                               appointment_id BIGINT    NOT NULL UNIQUE REFERENCES appointments (id),
                               doctor_id      BIGINT    NOT NULL REFERENCES doctors (id),
                               patient_id     BIGINT    NOT NULL REFERENCES patients (id),
                               notes          TEXT,
                               created_at     TIMESTAMP NOT NULL DEFAULT now()
);
CREATE INDEX idx_prescriptions_patient ON prescriptions (patient_id);

CREATE TABLE medicines (
                           id          BIGSERIAL PRIMARY KEY,
                           name        VARCHAR(100)   NOT NULL,
                           category    VARCHAR(50)    NOT NULL,
                           description TEXT,
                           price       NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
                           stock       INT            NOT NULL DEFAULT 0 CHECK (stock >= 0),
                           expiry_date DATE           NOT NULL,
                           is_active   BOOLEAN        NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_medicines_name ON medicines (lower(name));

CREATE TABLE prescription_items (
                                    id              BIGSERIAL PRIMARY KEY,
                                    prescription_id BIGINT      NOT NULL REFERENCES prescriptions (id) ON DELETE CASCADE,
                                    medicine_id     BIGINT      NOT NULL REFERENCES medicines (id),
                                    dose            VARCHAR(50) NOT NULL,
                                    frequency       VARCHAR(50) NOT NULL,
                                    duration        VARCHAR(50) NOT NULL,
                                    quantity        INT         NOT NULL CHECK (quantity >= 1)
);

CREATE TABLE orders (
                        id              BIGSERIAL PRIMARY KEY,
                        patient_id      BIGINT         NOT NULL REFERENCES patients (id),
                        prescription_id BIGINT REFERENCES prescriptions (id),
                        total_amount    NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0),
                        status          order_status   NOT NULL DEFAULT 'PENDING',
                        created_at      TIMESTAMP      NOT NULL DEFAULT now()
);
CREATE INDEX idx_orders_patient ON orders (patient_id);

CREATE TABLE order_items (
                             id          BIGSERIAL PRIMARY KEY,
                             order_id    BIGINT         NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
                             medicine_id BIGINT         NOT NULL REFERENCES medicines (id),
                             qty         INT            NOT NULL CHECK (qty >= 1),
                             price       NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE lab_tests (
                           id               BIGSERIAL PRIMARY KEY,
                           name             VARCHAR(100)   NOT NULL UNIQUE,
                           description      TEXT,
                           price            NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
                           turnaround_hours INT            NOT NULL CHECK (turnaround_hours > 0)
);

CREATE TABLE lab_bookings (
                              id                   BIGSERIAL PRIMARY KEY,
                              patient_id           BIGINT     NOT NULL REFERENCES patients (id),
                              lab_test_id          BIGINT     NOT NULL REFERENCES lab_tests (id),
                              ordered_by_doctor_id BIGINT REFERENCES doctors (id),
                              booking_date         DATE       NOT NULL,
                              status               lab_status NOT NULL DEFAULT 'BOOKED',
                              sample_collected_on  DATE,
                              report_ready_on      DATE,
                              report_url           VARCHAR(255),
                              created_at           TIMESTAMP  NOT NULL DEFAULT now(),
                              CHECK (report_ready_on IS NULL OR report_ready_on >= sample_collected_on)
);
CREATE INDEX idx_lab_bookings_patient ON lab_bookings (patient_id);

CREATE TABLE reviews (
                         id         BIGSERIAL PRIMARY KEY,
                         doctor_id  BIGINT    NOT NULL REFERENCES doctors (id),
                         patient_id BIGINT    NOT NULL REFERENCES patients (id),
                         rating     INT       NOT NULL CHECK (rating BETWEEN 1 AND 5),
                         comment    TEXT,
                         created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE INDEX idx_reviews_doctor ON reviews (doctor_id);

CREATE TABLE symptom_map (
                             id             BIGSERIAL PRIMARY KEY,
                             symptom        VARCHAR(50) NOT NULL UNIQUE,
                             specialization VARCHAR(60) NOT NULL
);