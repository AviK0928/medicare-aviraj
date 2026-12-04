package com.medicare.appointment;

import com.medicare.auth.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.Doctor;
import com.medicare.doctor.DoctorRepository;
import com.medicare.doctor.DoctorService;
import com.medicare.doctor.SlotService;
import com.medicare.patient.Patient;
import com.medicare.patient.PatientRepository;
import com.medicare.user.Role;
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

    private final AppointmentRepository appointmentRepository;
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

        return PageResponse.of(appointmentRepository.search(
                        patientId, doctorId,
                        status == null ? EnumSet.allOf(AppointmentStatus.class) : List.of(status),
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT), sc,
                        LocalDate.now(clock), LocalTime.now(clock), pageable)
                .map(AppointmentView::from));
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