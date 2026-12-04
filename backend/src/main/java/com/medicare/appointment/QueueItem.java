package com.medicare.appointment;

import com.fasterxml.jackson.annotation.JsonFormat;

import java.time.LocalTime;

public record QueueItem(
        Long id,
        @JsonFormat(pattern = "HH:mm") LocalTime slotTime,
        AppointmentStatus status,
        String reason,
        Long patientId,
        String patientName,
        Integer age,
        String gender
) {
    public static QueueItem from(Appointment a) {
        var p = a.getPatient();
        return new QueueItem(a.getId(), a.getSlotTime(), a.getStatus(), a.getReason(),
                p.getId(), p.getUser().getName(), p.getAge(), p.getGender());
    }
}