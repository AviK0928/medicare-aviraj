package com.medicare.dashboard;

import com.medicare.appointment.AppointmentView;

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