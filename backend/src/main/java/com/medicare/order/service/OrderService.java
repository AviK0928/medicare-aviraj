package com.medicare.order.service;

import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.order.dto.OrderRequest;
import com.medicare.order.dto.OrderStatusRequest;
import com.medicare.order.dto.OrderView;
import com.medicare.order.entity.MedicineOrder;
import com.medicare.order.entity.OrderItem;
import com.medicare.order.entity.OrderStatus;
import com.medicare.order.repository.OrderRepository;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.pharmacy.entity.Medicine;
import com.medicare.pharmacy.repository.MedicineRepository;
import com.medicare.prescription.entity.Prescription;
import com.medicare.prescription.repository.PrescriptionRepository;
import com.medicare.user.entity.Role;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
public class OrderService {

    private static final int PAGE_SIZE = 10;

    private final OrderRepository orderRepository;
    private final MedicineRepository medicineRepository;
    private final PatientRepository patientRepository;
    private final PrescriptionRepository prescriptionRepository;
    private final Clock clock;

    @Transactional
    public OrderView place(AuthUser me, OrderRequest req) {
        Patient patient = currentPatient(me);

        Set<Long> seen = new HashSet<>();
        for (OrderRequest.Item item : req.items()) {
            if (!seen.add(item.medicineId())) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Each medicine can appear only once");
            }
        }

        MedicineOrder order = new MedicineOrder();
        order.setPatient(patient);
        if (req.prescriptionId() != null) {
            Prescription rx = prescriptionRepository.findById(req.prescriptionId())
                    .filter(r -> r.getPatient().getId().equals(patient.getId()))
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Prescription not found"));
            order.setPrescription(rx);
        }

        LocalDate today = LocalDate.now(clock);
        BigDecimal total = BigDecimal.ZERO;
        List<OrderRequest.Item> sorted = req.items().stream()
                .sorted(Comparator.comparing(OrderRequest.Item::medicineId))
                .toList();

        for (OrderRequest.Item item : sorted) {
            if (medicineRepository.decrementStock(item.medicineId(), item.qty(), today) == 0) {
                throw stockError(item.medicineId(), today);
            }
            Medicine medicine = medicineRepository.findById(item.medicineId()).orElseThrow();
            OrderItem line = new OrderItem();
            line.setMedicine(medicine);
            line.setQty(item.qty());
            line.setPrice(medicine.getPrice());
            order.addItem(line);
            total = total.add(medicine.getPrice().multiply(BigDecimal.valueOf(item.qty())));
        }

        order.setTotalAmount(total);
        orderRepository.save(order);
        return OrderView.from(order);
    }

    @Transactional(readOnly = true)
    public PageResponse<OrderView> list(AuthUser me, OrderStatus status, String q, int page) {
        long patientId = me.role() == Role.PATIENT ? currentPatient(me).getId() : 0;
        return PageResponse.of(orderRepository.search(patientId,
                        status == null ? EnumSet.allOf(OrderStatus.class) : List.of(status),
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT),
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE, Sort.by(Sort.Direction.DESC, "createdAt")))
                .map(OrderView::from));
    }

    @Transactional(readOnly = true)
    public OrderView get(AuthUser me, Long id) {
        return OrderView.from(findAccessible(me, id));
    }

    @Transactional
    public OrderView updateStatus(AuthUser me, Long id, OrderStatusRequest req) {
        MedicineOrder order = findAccessible(me, id);
        OrderStatus target = req.status();

        if (target == OrderStatus.PENDING) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Status must be DELIVERED or CANCELLED");
        }
        if (me.role() == Role.PATIENT && target != OrderStatus.CANCELLED) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Patients can only cancel their orders");
        }
        if (order.getStatus() != OrderStatus.PENDING) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "Only pending orders can be updated (current: " + order.getStatus() + ")");
        }

        if (target == OrderStatus.CANCELLED) {
            order.getItems().forEach(i -> medicineRepository.incrementStock(i.getMedicine().getId(), i.getQty()));
        }
        order.setStatus(target);
        return OrderView.from(order);
    }

    private ApiException stockError(Long medicineId, LocalDate today) {
        Medicine m = medicineRepository.findById(medicineId).filter(Medicine::isActive).orElse(null);
        if (m == null) {
            return new ApiException(HttpStatus.BAD_REQUEST, "Medicine " + medicineId + " is not available");
        }
        if (m.getExpiryDate().isBefore(today)) {
            return new ApiException(HttpStatus.BAD_REQUEST, m.getName() + " is expired and cannot be ordered");
        }
        if (m.getStock() == 0) {
            return new ApiException(HttpStatus.BAD_REQUEST, m.getName() + " is out of stock");
        }
        return new ApiException(HttpStatus.BAD_REQUEST, "Only " + m.getStock() + " left in stock for " + m.getName());
    }

    private MedicineOrder findAccessible(AuthUser me, Long id) {
        return orderRepository.findById(id)
                .filter(o -> me.role() != Role.PATIENT || o.getPatient().getUser().getId().equals(me.id()))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Order not found"));
    }

    private Patient currentPatient(AuthUser me) {
        return patientRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));
    }
}