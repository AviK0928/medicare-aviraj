package com.medicare.pharmacy.service;

import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.pharmacy.dto.MedicineRequest;
import com.medicare.pharmacy.dto.MedicineView;
import com.medicare.pharmacy.entity.Medicine;
import com.medicare.pharmacy.repository.MedicineRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class MedicineService {

    public static final int LOW_STOCK_THRESHOLD = 10;
    private static final int PAGE_SIZE = 10;

    private final MedicineRepository medicineRepository;
    private final Clock clock;

    @Transactional(readOnly = true)
    public PageResponse<MedicineView> list(String q, String category, boolean lowStockOnly, int page) {
        LocalDate today = LocalDate.now(clock);
        return PageResponse.of(medicineRepository.search(
                        normalize(q), normalize(category), lowStockOnly, LOW_STOCK_THRESHOLD,
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE, Sort.by("name")))
                .map(m -> MedicineView.from(m, today)));
    }

    @Transactional(readOnly = true)
    public MedicineView get(Long id) {
        return MedicineView.from(findActive(id), LocalDate.now(clock));
    }

    @Transactional(readOnly = true)
    public List<String> categories() {
        return medicineRepository.findActiveCategories();
    }

    @Transactional
    public MedicineView create(MedicineRequest req) {
        Medicine m = new Medicine();
        apply(m, req);
        medicineRepository.save(m);
        return MedicineView.from(m, LocalDate.now(clock));
    }

    @Transactional
    public MedicineView update(Long id, MedicineRequest req) {
        Medicine m = findActive(id);
        apply(m, req);
        return MedicineView.from(m, LocalDate.now(clock));
    }

    @Transactional
    public void delete(Long id) {
        findActive(id).setActive(false);
    }

    public Medicine findActive(Long id) {
        return medicineRepository.findByIdAndActiveTrue(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Medicine not found"));
    }

    private void apply(Medicine m, MedicineRequest req) {
        m.setName(req.name().trim());
        m.setCategory(req.category().trim());
        m.setDescription(req.description() == null ? null : req.description().trim());
        m.setPrice(req.price());
        m.setStock(req.stock());
        m.setExpiryDate(req.expiryDate());
    }

    private String normalize(String value) {
        return value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
    }
}