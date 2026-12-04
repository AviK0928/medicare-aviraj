package com.medicare.dashboard.service;

import com.medicare.appointment.dto.AppointmentView;
import com.medicare.appointment.dto.QueueItem;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.dashboard.dto.*;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.pharmacy.dto.MedicineView;
import com.medicare.pharmacy.repository.MedicineRepository;
import com.medicare.pharmacy.service.MedicineService;
import com.medicare.user.entity.Role;
import com.medicare.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.EnumSet;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DashboardService {

    private final JdbcTemplate jdbc;
    private final Clock clock;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final AppointmentRepository appointmentRepository;
    private final MedicineRepository medicineRepository;
    private final UserRepository userRepository;

    public PatientDashboard patient(AuthUser me) {
        Patient patient = patientRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));
        long pid = patient.getId();
        LocalDate today = LocalDate.now(clock);
        LocalTime now = LocalTime.now(clock);

        long upcoming = count("""
                SELECT count(*) FROM appointments
                WHERE patient_id = ? AND status = 'CONFIRMED'
                  AND (appointment_date > ? OR (appointment_date = ? AND slot_time >= ?))
                """, pid, today, today, now);
        long soon = count("""
                SELECT count(*) FROM appointments
                WHERE patient_id = ? AND status = 'CONFIRMED'
                  AND ((appointment_date = ? AND slot_time >= ?) OR appointment_date = ?)
                """, pid, today, now, today.plusDays(1));
        long activeRx = count("SELECT count(*) FROM prescriptions WHERE patient_id = ? AND created_at >= ?",
                pid, today.minusDays(30).atStartOfDay());
        long labReady = count("SELECT count(*) FROM lab_bookings WHERE patient_id = ? AND status = 'REPORT_READY'",
                pid);
        BigDecimal spend = sum("""
                SELECT COALESCE(SUM(total_amount), 0) FROM orders
                WHERE patient_id = ? AND status <> 'CANCELLED' AND created_at >= ?
                """, pid, today.withDayOfMonth(1).atStartOfDay());

        AppointmentView next = appointmentRepository.search(pid, 0, List.of(AppointmentStatus.CONFIRMED), "",
                        "upcoming", today, now,
                        PageRequest.of(0, 1, Sort.by(Sort.Direction.ASC, "appointmentDate", "slotTime")))
                .stream().map(AppointmentView::from).findFirst().orElse(null);
        List<AppointmentView> recent = appointmentRepository.search(pid, 0, EnumSet.allOf(AppointmentStatus.class),
                        "", "past", today, now,
                        PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "appointmentDate", "slotTime")))
                .stream().map(AppointmentView::from).toList();

        return new PatientDashboard(upcoming, activeRx, labReady, spend, soon + labReady, next, recent);
    }

    public DoctorDashboard doctor(AuthUser me) {
        Doctor doctor = doctorRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found"));
        long did = doctor.getId();
        LocalDate today = LocalDate.now(clock);

        Map<String, Long> byStatus = jdbc.query("""
                        SELECT status::text AS status, count(*) AS total FROM appointments
                        WHERE doctor_id = ? AND appointment_date = ?
                        GROUP BY status
                        """, (rs, i) -> Map.entry(rs.getString("status"), rs.getLong("total")), did, today)
                .stream().collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
        long pending = byStatus.getOrDefault("CONFIRMED", 0L);
        long completed = byStatus.getOrDefault("COMPLETED", 0L);
        long noShow = byStatus.getOrDefault("NO_SHOW", 0L);

        long patients = count("""
                SELECT count(DISTINCT patient_id) FROM appointments
                WHERE doctor_id = ? AND status <> 'CANCELLED'
                """, did);
        long rxMonth = count("SELECT count(*) FROM prescriptions WHERE doctor_id = ? AND created_at >= ?",
                did, today.withDayOfMonth(1).atStartOfDay());

        QueueItem next = appointmentRepository
                .findByDoctorIdAndAppointmentDateAndStatusNotOrderBySlotTime(did, today, AppointmentStatus.CANCELLED)
                .stream()
                .filter(a -> a.getStatus() == AppointmentStatus.CONFIRMED)
                .map(QueueItem::from)
                .findFirst().orElse(null);

        return new DoctorDashboard(pending + completed + noShow, pending, completed, noShow, patients, rxMonth,
                next, appointmentsPerDay(did, today.minusDays(6), today));
    }

    public PharmacistDashboard pharmacist() {
        LocalDate today = LocalDate.now(clock);
        long lowStock = count("SELECT count(*) FROM medicines WHERE is_active AND stock < ?",
                MedicineService.LOW_STOCK_THRESHOLD);
        long outOfStock = count("SELECT count(*) FROM medicines WHERE is_active AND stock = 0");
        long expired = count("SELECT count(*) FROM medicines WHERE is_active AND expiry_date < ?", today);
        long pending = count("SELECT count(*) FROM orders WHERE status = 'PENDING'");
        long ordersToday = count("SELECT count(*) FROM orders WHERE created_at >= ?", today.atStartOfDay());
        BigDecimal revenue = sum("""
                SELECT COALESCE(SUM(total_amount), 0) FROM orders
                WHERE status = 'DELIVERED' AND created_at >= ?
                """, today.withDayOfMonth(1).atStartOfDay());
        return new PharmacistDashboard(lowStock, outOfStock, expired, pending, ordersToday, revenue,
                lowStockMedicines(10, today));
    }

    public AdminDashboard admin() {
        LocalDate today = LocalDate.now(clock);
        long patients = count("SELECT count(*) FROM patients p JOIN users u ON u.id = p.user_id WHERE u.is_active");
        long doctors = count("SELECT count(*) FROM doctors d JOIN users u ON u.id = d.user_id WHERE u.is_active");
        long departments = count("""
                SELECT count(DISTINCT d.specialization) FROM doctors d JOIN users u ON u.id = d.user_id
                WHERE u.is_active
                """);
        long appointments = count("SELECT count(*) FROM appointments WHERE status <> 'CANCELLED'");
        long todays = count("SELECT count(*) FROM appointments WHERE appointment_date = ? AND status <> 'CANCELLED'",
                today);
        BigDecimal revenue = sum("""
                SELECT COALESCE((SELECT SUM(d.consultation_fee) FROM appointments a
                                 JOIN doctors d ON d.id = a.doctor_id WHERE a.status = 'COMPLETED'), 0)
                     + COALESCE((SELECT SUM(total_amount) FROM orders WHERE status = 'DELIVERED'), 0)
                """);

        List<LabelValue> byDepartment = jdbc.query("""
                SELECT d.specialization AS label, count(DISTINCT a.patient_id) AS total
                FROM appointments a JOIN doctors d ON d.id = a.doctor_id
                WHERE a.status <> 'CANCELLED'
                GROUP BY d.specialization
                ORDER BY total DESC, label
                """, (rs, i) -> new LabelValue(rs.getString("label"), rs.getLong("total")));

        List<DayAmount> revenueDays = jdbc.query("""
                SELECT g::date AS day,
                       COALESCE((SELECT SUM(d.consultation_fee) FROM appointments a
                                 JOIN doctors d ON d.id = a.doctor_id
                                 WHERE a.status = 'COMPLETED' AND a.appointment_date = g::date), 0)
                     + COALESCE((SELECT SUM(o.total_amount) FROM orders o
                                 WHERE o.status = 'DELIVERED' AND o.created_at::date = g::date), 0) AS amount
                FROM generate_series(?::date::timestamp, ?::date::timestamp, interval '1 day') g
                ORDER BY g
                """, (rs, i) -> new DayAmount(rs.getObject("day", LocalDate.class), rs.getBigDecimal("amount")),
                today.minusDays(6), today);

        List<AppointmentView> latest = appointmentRepository.findTop5ByOrderByCreatedAtDescIdDesc()
                .stream().map(AppointmentView::from).toList();
        List<AdminDashboard.RecentUser> registrations = userRepository.findTop5ByRoleOrderByCreatedAtDescIdDesc(Role.PATIENT)
                .stream().map(u -> new AdminDashboard.RecentUser(u.getId(), u.getName(), u.getEmail(), u.getCreatedAt()))
                .toList();

        return new AdminDashboard(patients, doctors, departments, appointments, todays, revenue,
                appointmentsPerDay(0, today.minusDays(6), today), byDepartment, revenueDays, latest,
                lowStockMedicines(5, today), registrations);
    }

    private List<DayCount> appointmentsPerDay(long doctorId, LocalDate from, LocalDate to) {
        return jdbc.query("""
                SELECT g::date AS day,
                       (SELECT count(*) FROM appointments a
                        WHERE a.appointment_date = g::date AND a.status <> 'CANCELLED'
                          AND (? = 0 OR a.doctor_id = ?)) AS total
                FROM generate_series(?::date::timestamp, ?::date::timestamp, interval '1 day') g
                ORDER BY g
                """, (rs, i) -> new DayCount(rs.getObject("day", LocalDate.class), rs.getLong("total")),
                doctorId, doctorId, from, to);
    }

    private List<MedicineView> lowStockMedicines(int limit, LocalDate today) {
        return medicineRepository.search("", "", true, MedicineService.LOW_STOCK_THRESHOLD,
                        PageRequest.of(0, limit, Sort.by("stock").and(Sort.by("name"))))
                .stream().map(m -> MedicineView.from(m, today)).toList();
    }

    private long count(String sql, Object... args) {
        Long value = jdbc.queryForObject(sql, Long.class, args);
        return value == null ? 0 : value;
    }

    private BigDecimal sum(String sql, Object... args) {
        BigDecimal value = jdbc.queryForObject(sql, BigDecimal.class, args);
        return value == null ? BigDecimal.ZERO : value;
    }
}