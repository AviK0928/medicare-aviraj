package com.medicare.lab.repository;

import com.medicare.lab.entity.LabBooking;
import com.medicare.lab.entity.LabStatus;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.Collection;

public interface LabBookingRepository extends JpaRepository<LabBooking, Long> {

    String SEARCH_WHERE = """
        FROM LabBooking b
        LEFT JOIN b.orderedByDoctor d
        WHERE (:patientId = 0 OR b.patient.id = :patientId)
          AND (:doctorId = 0 OR d.id = :doctorId)
          AND b.status IN :statuses
        """;

    @Query(value = "SELECT b " + SEARCH_WHERE, countQuery = "SELECT count(b) " + SEARCH_WHERE)
    Page<LabBooking> search(@Param("patientId") long patientId, @Param("doctorId") long doctorId,
                            @Param("statuses") Collection<LabStatus> statuses, Pageable pageable);
}