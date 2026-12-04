package com.medicare.dashboard.dto;

import com.medicare.appointment.dto.AppointmentView;
import com.medicare.pharmacy.dto.MedicineView;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record AdminDashboard(
        long totalPatients,
        long totalDoctors,
        long departments,
        long totalAppointments,
        long todaysAppointments,
        BigDecimal revenue,
        List<DayCount> appointmentsLast7Days,
        List<LabelValue> patientsByDepartment,
        List<DayAmount> revenueLast7Days,
        List<AppointmentView> latestAppointments,
        List<MedicineView> lowStockMedicines,
        List<RecentUser> recentRegistrations
) {
    public record RecentUser(Long id, String name, String email, LocalDateTime createdAt) {
    }
}