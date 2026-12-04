package com.medicare.pharmacy;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface MedicineRepository extends JpaRepository<Medicine, Long> {

    String SEARCH_WHERE = """
        FROM Medicine m
        WHERE m.active = true
          AND (:q = '' OR lower(m.name) LIKE CONCAT('%', :q, '%'))
          AND (:category = '' OR lower(m.category) = :category)
          AND (:lowStockOnly = false OR m.stock < :threshold)
        """;

    Optional<Medicine> findByIdAndActiveTrue(Long id);

    @Query(value = "SELECT m " + SEARCH_WHERE, countQuery = "SELECT count(m) " + SEARCH_WHERE)
    Page<Medicine> search(@Param("q") String q, @Param("category") String category,
                          @Param("lowStockOnly") boolean lowStockOnly, @Param("threshold") int threshold,
                          Pageable pageable);

    @Query("SELECT DISTINCT m.category FROM Medicine m WHERE m.active = true ORDER BY m.category")
    List<String> findActiveCategories();
}