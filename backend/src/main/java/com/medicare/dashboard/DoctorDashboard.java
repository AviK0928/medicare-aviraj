package com.medicare.dashboard;

import com.medicare.appointment.QueueItem;

import java.util.List;

public record DoctorDashboard(
        long todayTotal,
        long todayPending,
        long todayCompleted,
        long todayNoShow,
        long totalPatients,
        long prescriptionsThisMonth,
        QueueItem nextPatient,
        List<DayCount> last7Days
) {
}