package com.medicare.doctor.repository;
import com.medicare.doctor.entity.Doctor;
import jakarta.persistence.LockModeType;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public interface DoctorRepository extends JpaRepository<Doctor, Long> {

    String SEARCH_WHERE = """
        FROM doctors d JOIN users u ON u.id = d.user_id
        WHERE d.is_available AND u.is_active
          AND (:q = ''
               OR u.name ILIKE CONCAT('%', :q, '%')
               OR d.specialization ILIKE CONCAT('%', :q, '%')
               OR d.specialization IN (SELECT s.specialization FROM symptom_map s
                                       WHERE s.symptom ILIKE CONCAT('%', :q, '%')
                                          OR :q ILIKE CONCAT('%', s.symptom, '%')))
          AND (:spec = '' OR lower(d.specialization) = lower(:spec))
          AND d.consultation_fee BETWEEN :minFee AND :maxFee
          AND d.rating >= :minRating
          AND d.experience_years >= :minExp
          AND (:day = '' OR d.timings -> 'days' @> jsonb_build_array(CAST(:day AS text)))
        """;

    Optional<Doctor> findByUserId(Long userId);

    @Query("""
        SELECT DISTINCT d.specialization FROM Doctor d
        WHERE d.available = true AND d.user.active = true
        ORDER BY d.specialization
        """)
    List<String> findActiveSpecializations();

    @Query(value = "SELECT d.* " + SEARCH_WHERE + """
        ORDER BY
          CASE WHEN :sort = 'fee' THEN d.consultation_fee END ASC,
          CASE WHEN :sort = 'experience' THEN d.experience_years END DESC,
          d.rating DESC, d.id
        """,
            countQuery = "SELECT count(*) " + SEARCH_WHERE,
            nativeQuery = true)
    Page<Doctor> search(@Param("q") String q, @Param("spec") String spec,
                        @Param("minFee") BigDecimal minFee, @Param("maxFee") BigDecimal maxFee,
                        @Param("minRating") BigDecimal minRating, @Param("minExp") int minExp,
                        @Param("day") String day, @Param("sort") String sort, Pageable pageable);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT d FROM Doctor d WHERE d.id = :id")
    Optional<Doctor> findByIdForUpdate(@Param("id") Long id);
}