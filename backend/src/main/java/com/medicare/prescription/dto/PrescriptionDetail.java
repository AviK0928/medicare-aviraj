package com.medicare.prescription.dto;

import com.medicare.doctor.entity.Doctor;
import com.medicare.patient.entity.Patient;
import com.medicare.pharmacy.entity.Medicine;
import com.medicare.prescription.entity.Prescription;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public record PrescriptionDetail(
        Long id,
        Long appointmentId,
        LocalDate visitDate,
        String notes,
        LocalDateTime createdAt,
        DoctorInfo doctor,
        PatientInfo patient,
        List<ItemInfo> items
) {
    public record DoctorInfo(Long id, String name, String specialization, String qualifications) {
    }

    public record PatientInfo(Long id, String name, Integer age, String gender) {
    }

    public record ItemInfo(Long id, Long medicineId, String medicineName, BigDecimal price, boolean orderable,
                           String dose, String frequency, String duration, int quantity) {
    }

    public static PrescriptionDetail from(Prescription r, LocalDate today) {
        Doctor d = r.getDoctor();
        Patient p = r.getPatient();
        List<ItemInfo> items = r.getItems().stream().map(i -> {
            Medicine m = i.getMedicine();
            boolean orderable = m.isActive() && m.getStock() > 0 && !m.getExpiryDate().isBefore(today);
            return new ItemInfo(i.getId(), m.getId(), m.getName(), m.getPrice(), orderable,
                    i.getDose(), i.getFrequency(), i.getDuration(), i.getQuantity());
        }).toList();
        return new PrescriptionDetail(r.getId(), r.getAppointment().getId(), r.getAppointment().getAppointmentDate(),
                r.getNotes(), r.getCreatedAt(),
                new DoctorInfo(d.getId(), d.getUser().getName(), d.getSpecialization(), d.getQualifications()),
                new PatientInfo(p.getId(), p.getUser().getName(), p.getAge(), p.getGender()),
                items);
    }
}