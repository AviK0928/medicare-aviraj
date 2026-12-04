package com.medicare.doctor.repository;
import com.medicare.doctor.entity.Review;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    long countByDoctorId(Long doctorId);

    @EntityGraph(attributePaths = {"patient", "patient.user"})
    Page<Review> findByDoctorIdOrderByCreatedAtDesc(Long doctorId, Pageable pageable);
}