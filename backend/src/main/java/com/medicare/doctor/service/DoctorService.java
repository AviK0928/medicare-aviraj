package com.medicare.doctor.service;

import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.dto.*;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.entity.Review;
import com.medicare.doctor.entity.Timings;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.doctor.repository.ReviewRepository;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class DoctorService {

    public static final int PAGE_SIZE = 10;
    private static final Set<String> SORTS = Set.of("rating", "fee", "experience");
    private static final List<String> DAY_ORDER = List.of("MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN");
    private static final BigDecimal MAX_FEE = new BigDecimal("99999999.99");

    private final DoctorRepository doctorRepository;
    private final ReviewRepository reviewRepository;
    private final AppointmentRepository appointmentRepository;
    private final PatientRepository patientRepository;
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

    @Transactional
    public ReviewView addReview(AuthUser me, Long doctorId, ReviewRequest req) {
        Doctor doctor = doctorRepository.findByIdForUpdate(doctorId)
                .filter(d -> d.getUser().isActive())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor not found"));
        Patient patient = patientRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));

        if (!appointmentRepository.existsByDoctorIdAndPatientIdAndStatus(
                doctorId, patient.getId(), AppointmentStatus.COMPLETED)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "You can review a doctor only after a completed visit");
        }
        if (reviewRepository.existsByDoctorIdAndPatientId(doctorId, patient.getId())) {
            throw new ApiException(HttpStatus.CONFLICT, "You have already reviewed this doctor");
        }

        Review review = new Review();
        review.setDoctor(doctor);
        review.setPatient(patient);
        review.setRating(req.rating());
        review.setComment(blankToNull(req.comment()));
        reviewRepository.save(review);

        double average = reviewRepository.averageRating(doctorId);
        doctor.setRating(BigDecimal.valueOf(average).setScale(1, RoundingMode.HALF_UP));
        return ReviewView.from(review);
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

    public Timings toTimings(TimingsRequest t) {
        LocalTime start = LocalTime.parse(t.start());
        LocalTime end = LocalTime.parse(t.end());
        if (!start.isBefore(end)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Start time must be before end time");
        }
        if (Duration.between(start, end).toMinutes() < t.slotMinutes()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Working hours must fit at least one slot");
        }
        List<String> days = DAY_ORDER.stream().filter(t.days()::contains).toList();
        return new Timings(days, t.start(), t.end(), t.slotMinutes());
    }

    public void applyProfile(Doctor d, DoctorProfileRequest req) {
        d.setSpecialization(req.specialization().trim());
        d.setQualifications(blankToNull(req.qualifications()));
        d.setExperienceYears(req.experienceYears());
        d.setConsultationFee(req.consultationFee());
        d.setBio(blankToNull(req.bio()));
        d.setTimings(toTimings(req.timings()));
        d.setAvailable(req.available());
    }

    private String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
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