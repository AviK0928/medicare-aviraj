package com.medicare.appointment.service;

import com.medicare.appointment.dto.*;
import com.medicare.appointment.entity.Appointment;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.doctor.repository.ReviewRepository;
import com.medicare.doctor.service.DoctorService;
import com.medicare.doctor.service.SlotService;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.user.entity.Role;
import lombok.RequiredArgsConstructor;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AppointmentService {

    private static final Set<String> SCOPES = Set.of("all", "upcoming", "past");
    private static final Set<AppointmentStatus> DOCTOR_STATUSES =
            EnumSet.of(AppointmentStatus.COMPLETED, AppointmentStatus.NO_SHOW);

    private final AppointmentRepository appointmentRepository;
    private final ReviewRepository reviewRepository;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final DoctorService doctorService;
    private final SlotService slotService;
    private final Clock clock;

    @Transactional
    public AppointmentView book(AuthUser me, BookRequest req) {
        Patient patient = resolvePatient(me, req.patientId());
        Doctor doctor = doctorService.findBookable(req.doctorId());

        assertBookable(doctor, patient, req.date(), req.slotTime());

        Appointment appointment = new Appointment();
        appointment.setPatient(patient);
        appointment.setDoctor(doctor);
        appointment.setAppointmentDate(req.date());
        appointment.setSlotTime(req.slotTime());
        appointment.setReason(req.reason() == null ? null : req.reason().trim());
        saveGuarded(appointment);

        return AppointmentView.from(appointment);
    }

    @Transactional(readOnly = true)
    public PageResponse<AppointmentView> list(AuthUser me, String scope, AppointmentStatus status, String q, int page) {
        String sc = scope == null ? "all" : scope.trim().toLowerCase(Locale.ROOT);
        if (!SCOPES.contains(sc)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "scope must be upcoming, past or all");
        }

        long patientId = 0;
        long doctorId = 0;
        if (me.role() == Role.PATIENT) {
            patientId = currentPatient(me).getId();
        } else if (me.role() == Role.DOCTOR) {
            doctorId = currentDoctor(me).getId();
        }

        Sort.Direction dir = sc.equals("upcoming") ? Sort.Direction.ASC : Sort.Direction.DESC;
        PageRequest pageable = PageRequest.of(Math.max(page, 0), DoctorService.PAGE_SIZE,
                Sort.by(dir, "appointmentDate", "slotTime"));

        Set<Long> reviewed = patientId == 0 ? Set.of() : reviewRepository.findReviewedDoctorIds(patientId);
        return PageResponse.of(appointmentRepository.search(
                        patientId, doctorId,
                        status == null ? EnumSet.allOf(AppointmentStatus.class) : List.of(status),
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT), sc,
                        LocalDate.now(clock), LocalTime.now(clock), pageable)
                .map(a -> AppointmentView.from(a, reviewed.contains(a.getDoctor().getId()))));
    }

    @Transactional
    public AppointmentView cancel(AuthUser me, Long id) {
        Appointment a = findAccessible(me, id);
        assertChangeable(a, "cancelled");
        a.setStatus(AppointmentStatus.CANCELLED);
        return AppointmentView.from(a);
    }

    @Transactional
    public AppointmentView reschedule(AuthUser me, Long id, RescheduleRequest req) {
        Appointment a = findAccessible(me, id);
        assertChangeable(a, "rescheduled");
        Doctor doctor = doctorService.findBookable(a.getDoctor().getId());

        assertBookable(doctor, a.getPatient(), req.date(), req.slotTime());

        a.setAppointmentDate(req.date());
        a.setSlotTime(req.slotTime());
        saveGuarded(a);
        return AppointmentView.from(a);
    }

    @Transactional
    public AppointmentView updateStatus(AuthUser me, Long id, StatusUpdateRequest req) {
        if (!DOCTOR_STATUSES.contains(req.status())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Status must be COMPLETED or NO_SHOW");
        }
        Appointment a = findAccessible(me, id);
        if (a.getStatus() != AppointmentStatus.CONFIRMED) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "Only confirmed appointments can be updated (current: " + a.getStatus() + ")");
        }
        if (a.getAppointmentDate().isAfter(LocalDate.now(clock))) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Future appointments cannot be marked yet");
        }
        a.setStatus(req.status());
        return AppointmentView.from(a);
    }

    @Transactional(readOnly = true)
    public List<QueueItem> queue(AuthUser me, LocalDate date) {
        Doctor doctor = currentDoctor(me);
        LocalDate day = date == null ? LocalDate.now(clock) : date;
        return appointmentRepository
                .findByDoctorIdAndAppointmentDateAndStatusNotOrderBySlotTime(doctor.getId(), day, AppointmentStatus.CANCELLED)
                .stream()
                .map(QueueItem::from)
                .toList();
    }

    void assertBookable(Doctor doctor, Patient patient, LocalDate date, LocalTime time) {
        if (!slotService.isValidSlot(doctor.getTimings(), date, time) || slotService.isPast(date, time)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid date/slot");
        }
        if (appointmentRepository.existsByDoctorIdAndAppointmentDateAndSlotTimeAndStatusNot(
                doctor.getId(), date, time, AppointmentStatus.CANCELLED)) {
            throw new ApiException(HttpStatus.CONFLICT, "Slot already booked");
        }
        if (appointmentRepository.existsByPatientIdAndAppointmentDateAndSlotTimeAndStatusNot(
                patient.getId(), date, time, AppointmentStatus.CANCELLED)) {
            throw new ApiException(HttpStatus.CONFLICT, "You already have an appointment at this time");
        }
    }

    void saveGuarded(Appointment appointment) {
        try {
            appointmentRepository.saveAndFlush(appointment);
        } catch (DataIntegrityViolationException ex) {
            String cause = String.valueOf(ex.getMostSpecificCause().getMessage());
            if (cause.contains("uq_patient_slot")) {
                throw new ApiException(HttpStatus.CONFLICT, "You already have an appointment at this time");
            }
            throw new ApiException(HttpStatus.CONFLICT, "Slot already booked");
        }
    }

    private void assertChangeable(Appointment a, String action) {
        if (a.getStatus() != AppointmentStatus.CONFIRMED) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "A " + a.getStatus().name().toLowerCase(Locale.ROOT).replace('_', '-')
                            + " appointment cannot be " + action);
        }
        if (slotService.isPast(a.getAppointmentDate(), a.getSlotTime())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "A past appointment cannot be " + action);
        }
    }

    private Appointment findAccessible(AuthUser me, Long id) {
        Appointment a = appointmentRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Appointment not found"));
        boolean allowed = switch (me.role()) {
            case ADMIN -> true;
            case PATIENT -> a.getPatient().getUser().getId().equals(me.id());
            case DOCTOR -> a.getDoctor().getUser().getId().equals(me.id());
            default -> false;
        };
        if (!allowed) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Appointment not found");
        }
        return a;
    }

    private Patient resolvePatient(AuthUser me, Long patientId) {
        if (me.role() == Role.PATIENT) {
            return currentPatient(me);
        }
        if (patientId == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "patientId is required");
        }
        return patientRepository.findById(patientId)
                .filter(p -> p.getUser().isActive())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient not found"));
    }

    Patient currentPatient(AuthUser me) {
        return patientRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));
    }

    Doctor currentDoctor(AuthUser me) {
        return doctorRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found"));
    }
}