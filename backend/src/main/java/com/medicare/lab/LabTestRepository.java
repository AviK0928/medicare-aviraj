package com.medicare.lab;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LabTestRepository extends JpaRepository<LabTest, Long> {

    List<LabTest> findByNameContainingIgnoreCaseOrderByName(String q);
}