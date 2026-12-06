package com.medicare.appointment.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.medicare.appointment.entity.Appointment;
import com.medicare.appointment.entity.AppointmentStatus;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;

public record AppointmentView(
        Long id,
        LocalDate date,
        @JsonFormat(pattern = "HH:mm") LocalTime slotTime,
        AppointmentStatus status,
        String reason,
        Long doctorId,
        String doctorName,
        String specialization,
        BigDecimal consultationFee,
        Long patientId,
        String patientName,
        boolean reviewed
) {
    public static AppointmentView from(Appointment a) {
        return from(a, false);
    }

    public static AppointmentView from(Appointment a, boolean reviewed) {
        return new AppointmentView(a.getId(), a.getAppointmentDate(), a.getSlotTime(), a.getStatus(), a.getReason(),
                a.getDoctor().getId(), a.getDoctor().getUser().getName(), a.getDoctor().getSpecialization(),
                a.getDoctor().getConsultationFee(), a.getPatient().getId(), a.getPatient().getUser().getName(),
                reviewed);
    }
}