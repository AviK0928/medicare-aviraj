package com.medicare.lab.dto;

import com.medicare.lab.entity.LabBooking;
import com.medicare.lab.entity.LabTest;

import java.time.LocalDate;

public record LabReport(
        Long bookingId,
        String testName,
        String testDescription,
        String patientName,
        Integer age,
        String gender,
        String orderedBy,
        LocalDate sampleDate,
        LocalDate reportDate,
        String remarks
) {
    public static LabReport from(LabBooking b) {
        LabTest t = b.getLabTest();
        var p = b.getPatient();
        return new LabReport(b.getId(), t.getName(), t.getDescription(), p.getUser().getName(), p.getAge(),
                p.getGender(),
                b.getOrderedByDoctor() == null ? "Self" : b.getOrderedByDoctor().getUser().getName(),
                b.getBookingDate(),
                b.getBookingDate().plusDays(Math.max(1, t.getTurnaroundHours() / 24)),
                "Simulated report for demonstration purposes. Not for clinical use.");
    }
}