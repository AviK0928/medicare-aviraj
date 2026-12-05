package com.medicare.lab.dto;

import com.medicare.lab.entity.LabBooking;
import com.medicare.lab.entity.LabStatus;
import com.medicare.lab.entity.LabTest;
import com.medicare.lab.service.LabService;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

public record LabBookingView(
        Long id,
        Long labTestId,
        String testName,
        BigDecimal price,
        int turnaroundHours,
        LocalDate bookingDate,
        LabStatus status,
        LocalDate sampleCollectedOn,
        LocalDate reportReadyOn,
        Long patientId,
        String patientName,
        String orderedBy,
        String reportUrl,
        LocalDateTime createdAt
) {
    public static LabBookingView from(LabBooking b) {
        LabTest t = b.getLabTest();
        return new LabBookingView(b.getId(), t.getId(), t.getName(), t.getPrice(), t.getTurnaroundHours(),
                b.getBookingDate(), b.getStatus(), b.getSampleCollectedOn(), b.getReportReadyOn(),
                b.getPatient().getId(), b.getPatient().getUser().getName(),
                b.getOrderedByDoctor() == null ? null : b.getOrderedByDoctor().getUser().getName(),
                b.getStatus() == LabStatus.REPORT_READY ? LabService.reportPath(b.getId()) : null,
                b.getCreatedAt());
    }
}