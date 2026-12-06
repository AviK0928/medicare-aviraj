package com.medicare.appointment.repository;

import com.medicare.appointment.entity.Appointment;
import com.medicare.appointment.entity.AppointmentStatus;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Collection;
import java.util.List;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {

    String SEARCH_WHERE = """
        FROM Appointment a
        JOIN a.patient p JOIN p.user pu
        JOIN a.doctor d JOIN d.user du
        WHERE (:patientId = 0 OR p.id = :patientId)
          AND (:doctorId = 0 OR d.id = :doctorId)
          AND a.status IN :statuses
          AND (:q = '' OR lower(pu.name) LIKE CONCAT('%', :q, '%') OR lower(du.name) LIKE CONCAT('%', :q, '%'))
          AND (:scope = 'all'
               OR (:scope = 'upcoming' AND (a.appointmentDate > :today
                                            OR (a.appointmentDate = :today AND a.slotTime >= :now)))
               OR (:scope = 'past' AND (a.appointmentDate < :today
                                        OR (a.appointmentDate = :today AND a.slotTime < :now))))
        """;

    @Query("""
        SELECT a.slotTime FROM Appointment a
        WHERE a.doctor.id = :doctorId AND a.appointmentDate = :date AND a.status <> :excluded
        """)
    List<LocalTime> findBookedSlots(@Param("doctorId") Long doctorId, @Param("date") LocalDate date,
                                    @Param("excluded") AppointmentStatus excluded);

    @Query("""
        SELECT a FROM Appointment a
        WHERE a.doctor.id IN :doctorIds AND a.appointmentDate BETWEEN :from AND :to AND a.status <> :excluded
        """)
    List<Appointment> findActiveBetween(@Param("doctorIds") Collection<Long> doctorIds,
                                        @Param("from") LocalDate from, @Param("to") LocalDate to,
                                        @Param("excluded") AppointmentStatus excluded);

    boolean existsByDoctorIdAndAppointmentDateAndSlotTimeAndStatusNot(
            Long doctorId, LocalDate date, LocalTime slotTime, AppointmentStatus excluded);

    boolean existsByPatientIdAndAppointmentDateAndSlotTimeAndStatusNot(
            Long patientId, LocalDate date, LocalTime slotTime, AppointmentStatus excluded);

    @Query(value = "SELECT a " + SEARCH_WHERE, countQuery = "SELECT count(a) " + SEARCH_WHERE)
    Page<Appointment> search(@Param("patientId") long patientId, @Param("doctorId") long doctorId,
                             @Param("statuses") Collection<AppointmentStatus> statuses,
                             @Param("q") String q, @Param("scope") String scope,
                             @Param("today") LocalDate today, @Param("now") LocalTime now,
                             Pageable pageable);

    @EntityGraph(attributePaths = {"patient", "patient.user"})
    List<Appointment> findByDoctorIdAndAppointmentDateAndStatusNotOrderBySlotTime(
            Long doctorId, LocalDate date, AppointmentStatus excluded);

    boolean existsByDoctorIdAndPatientId(Long doctorId, Long patientId);

    boolean existsByDoctorIdAndPatientIdAndStatus(Long doctorId, Long patientId, AppointmentStatus status);

    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user"})
    List<Appointment> findTop5ByOrderByCreatedAtDescIdDesc();
}