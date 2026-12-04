package com.medicare.lab.repository;
import com.medicare.lab.entity.LabTest;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LabTestRepository extends JpaRepository<LabTest, Long> {

    List<LabTest> findByNameContainingIgnoreCaseOrderByName(String q);
}