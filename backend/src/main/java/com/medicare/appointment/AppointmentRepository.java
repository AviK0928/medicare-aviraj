package com.medicare.appointment;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {

    @Query("""
        SELECT a.slotTime FROM Appointment a
        WHERE a.doctor.id = :doctorId AND a.appointmentDate = :date AND a.status <> :excluded
        """)
    List<LocalTime> findBookedSlots(@Param("doctorId") Long doctorId, @Param("date") LocalDate date,
                                    @Param("excluded") AppointmentStatus excluded);
}