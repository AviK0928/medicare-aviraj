package com.medicare.dashboard.dto;

import com.medicare.appointment.dto.AppointmentView;

import java.math.BigDecimal;
import java.util.List;

public record PatientDashboard(
        long upcomingAppointments,
        long activePrescriptions,
        long labReportsReady,
        BigDecimal medicineSpendThisMonth,
        long notifications,
        AppointmentView nextAppointment,
        List<AppointmentView> recentVisits
) {
}