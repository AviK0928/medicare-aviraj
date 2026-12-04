package com.medicare.prescription.dto;
import com.medicare.prescription.entity.Prescription;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record PrescriptionSummary(
        Long id,
        Long appointmentId,
        LocalDate visitDate,
        String doctorName,
        String specialization,
        String patientName,
        int itemCount,
        LocalDateTime createdAt
) {
    public static PrescriptionSummary from(Prescription r) {
        return new PrescriptionSummary(r.getId(), r.getAppointment().getId(),
                r.getAppointment().getAppointmentDate(), r.getDoctor().getUser().getName(),
                r.getDoctor().getSpecialization(), r.getPatient().getUser().getName(),
                r.getItems().size(), r.getCreatedAt());
    }
}