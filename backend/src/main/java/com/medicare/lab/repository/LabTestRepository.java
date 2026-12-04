package com.medicare.lab.repository;

import com.medicare.lab.entity.LabTest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface LabTestRepository extends JpaRepository<LabTest, Long> {

    String SEARCH_WHERE = """
        FROM LabTest t
        WHERE (:q = '' OR lower(t.name) LIKE CONCAT('%', :q, '%')
               OR lower(t.description) LIKE CONCAT('%', :q, '%'))
        """;

    @Query(value = "SELECT t " + SEARCH_WHERE, countQuery = "SELECT count(t) " + SEARCH_WHERE)
    Page<LabTest> search(@Param("q") String q, Pageable pageable);
}