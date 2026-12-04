package com.medicare.prescription.repository;
import com.medicare.prescription.entity.Prescription;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface PrescriptionRepository extends JpaRepository<Prescription, Long> {

    String SEARCH_WHERE = """
        FROM Prescription r
        JOIN r.patient p JOIN p.user pu
        JOIN r.doctor d JOIN d.user du
        WHERE (:patientId = 0 OR p.id = :patientId)
          AND (:doctorId = 0 OR d.id = :doctorId)
          AND (:q = '' OR lower(pu.name) LIKE CONCAT('%', :q, '%') OR lower(du.name) LIKE CONCAT('%', :q, '%'))
        """;

    boolean existsByAppointmentId(Long appointmentId);

    Optional<Prescription> findByAppointmentId(Long appointmentId);

    @Query(value = "SELECT r " + SEARCH_WHERE, countQuery = "SELECT count(r) " + SEARCH_WHERE)
    Page<Prescription> search(@Param("patientId") long patientId, @Param("doctorId") long doctorId,
                              @Param("q") String q, Pageable pageable);
}