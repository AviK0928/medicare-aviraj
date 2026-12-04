package com.medicare.pharmacy.repository;
import com.medicare.pharmacy.entity.Medicine;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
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

    @Modifying(flushAutomatically = true)
    @Query("""
        UPDATE Medicine m SET m.stock = m.stock - :qty
        WHERE m.id = :id AND m.active = true AND m.stock >= :qty AND m.expiryDate >= :today
        """)
    int decrementStock(@Param("id") Long id, @Param("qty") int qty, @Param("today") LocalDate today);

    @Modifying(flushAutomatically = true)
    @Query("UPDATE Medicine m SET m.stock = m.stock + :qty WHERE m.id = :id")
    int incrementStock(@Param("id") Long id, @Param("qty") int qty);

}