package com.medicare.order.repository;

import com.medicare.order.entity.MedicineOrder;
import com.medicare.order.entity.OrderStatus;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.Collection;

public interface OrderRepository extends JpaRepository<MedicineOrder, Long> {

    String SEARCH_WHERE = """
        FROM MedicineOrder o JOIN o.patient p JOIN p.user pu
        WHERE (:patientId = 0 OR p.id = :patientId)
          AND o.status IN :statuses
          AND (:q = ''
               OR lower(pu.name) LIKE CONCAT('%', :q, '%')
               OR EXISTS (SELECT 1 FROM OrderItem i
                          WHERE i.medicineOrder = o AND lower(i.medicine.name) LIKE CONCAT('%', :q, '%')))
        """;

    @Query(value = "SELECT o " + SEARCH_WHERE, countQuery = "SELECT count(o) " + SEARCH_WHERE)
    Page<MedicineOrder> search(@Param("patientId") long patientId,
                               @Param("statuses") Collection<OrderStatus> statuses,
                               @Param("q") String q, Pageable pageable);
}