package com.medicare.doctor;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface DoctorRepository extends JpaRepository<Doctor, Long> {

    Optional<Doctor> findByUserId(Long userId);

    @Query("""
            SELECT DISTINCT d.specialization FROM Doctor d
            WHERE d.available = true AND d.user.active = true
            ORDER BY d.specialization
            """)
    List<String> findActiveSpecializations();
}