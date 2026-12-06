package com.medicare.doctor.repository;

import com.medicare.doctor.entity.Review;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Set;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    long countByDoctorId(Long doctorId);

    boolean existsByDoctorIdAndPatientId(Long doctorId, Long patientId);

    @EntityGraph(attributePaths = {"patient", "patient.user"})
    Page<Review> findByDoctorIdOrderByCreatedAtDesc(Long doctorId, Pageable pageable);

    @Query("SELECT avg(r.rating) FROM Review r WHERE r.doctor.id = :doctorId")
    Double averageRating(@Param("doctorId") Long doctorId);

    @Query("SELECT r.doctor.id FROM Review r WHERE r.patient.id = :patientId")
    Set<Long> findReviewedDoctorIds(@Param("patientId") Long patientId);
}