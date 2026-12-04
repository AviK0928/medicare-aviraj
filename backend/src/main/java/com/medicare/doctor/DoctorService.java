package com.medicare.doctor;

import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class DoctorService {

    public static final int PAGE_SIZE = 10;
    private static final Set<String> SORTS = Set.of("rating", "fee", "experience");
    private static final BigDecimal MAX_FEE = new BigDecimal("99999999.99");

    private final DoctorRepository doctorRepository;
    private final ReviewRepository reviewRepository;
    private final SlotService slotService;

    @Transactional(readOnly = true)
    public PageResponse<DoctorCard> search(DoctorSearch s) {
        String sort = s.sort() == null ? "rating" : s.sort().trim().toLowerCase(Locale.ROOT);
        if (!SORTS.contains(sort)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "sort must be one of rating, fee, experience");
        }

        Page<Doctor> page = doctorRepository.search(
                clean(s.q()), clean(s.spec()),
                s.minFee() == null ? BigDecimal.ZERO : s.minFee(),
                s.maxFee() == null ? MAX_FEE : s.maxFee(),
                s.minRating() == null ? BigDecimal.ZERO : s.minRating(),
                s.minExp() == null ? 0 : s.minExp(),
                dayFilter(s.available()), sort,
                PageRequest.of(Math.max(s.page(), 0), PAGE_SIZE));

        Map<Long, LocalDateTime> next = slotService.nextSlots(page.getContent());
        return PageResponse.of(page.map(d -> DoctorCard.from(d, next.get(d.getId()))));
    }

    @Transactional(readOnly = true)
    public DoctorProfile profile(Long doctorId) {
        Doctor doctor = findBookable(doctorId);
        LocalDateTime next = slotService.nextSlots(List.of(doctor)).get(doctor.getId());
        return DoctorProfile.from(doctor, reviewRepository.countByDoctorId(doctorId), next);
    }

    @Transactional(readOnly = true)
    public PageResponse<ReviewView> reviews(Long doctorId, int page) {
        findBookable(doctorId);
        return PageResponse.of(reviewRepository
                .findByDoctorIdOrderByCreatedAtDesc(doctorId, PageRequest.of(Math.max(page, 0), PAGE_SIZE))
                .map(ReviewView::from));
    }

    @Transactional(readOnly = true)
    public DaySlots slots(Long doctorId, LocalDate date) {
        return slotService.slotsFor(findBookable(doctorId), date);
    }

    @Transactional(readOnly = true)
    public List<String> specializations() {
        return doctorRepository.findActiveSpecializations();
    }

    public Doctor findBookable(Long doctorId) {
        return doctorRepository.findById(doctorId)
                .filter(d -> d.isAvailable() && d.getUser().isActive())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor not found"));
    }

    private String dayFilter(String available) {
        if (available == null || available.isBlank()) {
            return "";
        }
        LocalDate today = slotService.today();
        return switch (available.trim().toLowerCase(Locale.ROOT)) {
            case "today" -> SlotService.dayCode(today);
            case "tomorrow" -> SlotService.dayCode(today.plusDays(1));
            default -> throw new ApiException(HttpStatus.BAD_REQUEST, "available must be today or tomorrow");
        };
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }
}