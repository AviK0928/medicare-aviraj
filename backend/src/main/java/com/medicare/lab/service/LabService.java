package com.medicare.lab.service;

import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.lab.dto.*;
import com.medicare.lab.entity.LabBooking;
import com.medicare.lab.entity.LabStatus;
import com.medicare.lab.entity.LabTest;
import com.medicare.lab.repository.LabBookingRepository;
import com.medicare.lab.repository.LabTestRepository;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.user.entity.Role;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Clock;
import java.time.LocalDate;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class LabService {

    private static final int PAGE_SIZE = 10;

    private final LabTestRepository labTestRepository;
    private final LabBookingRepository labBookingRepository;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final AppointmentRepository appointmentRepository;
    private final Clock clock;

    public static String reportPath(Long bookingId) {
        return "/api/lab-bookings/" + bookingId + "/report";
    }

    @Transactional(readOnly = true)
    public PageResponse<LabTestView> tests(String q, int page) {
        return PageResponse.of(labTestRepository.search(
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT),
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE, Sort.by("name")))
                .map(LabTestView::from));
    }

    @Transactional
    public LabBookingView book(AuthUser me, LabBookingRequest req) {
        if (req.date().isBefore(LocalDate.now(clock))) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Booking date cannot be in the past");
        }
        LabTest test = labTestRepository.findById(req.labTestId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Lab test not found"));

        LabBooking booking = new LabBooking();
        booking.setLabTest(test);
        booking.setBookingDate(req.date());

        switch (me.role()) {
            case PATIENT -> booking.setPatient(currentPatient(me));
            case DOCTOR -> {
                Doctor doctor = currentDoctor(me);
                Patient patient = requirePatient(req.patientId());
                if (!appointmentRepository.existsByDoctorIdAndPatientId(doctor.getId(), patient.getId())) {
                    throw new ApiException(HttpStatus.FORBIDDEN, "You can order tests only for your own patients");
                }
                booking.setPatient(patient);
                booking.setOrderedByDoctor(doctor);
            }
            case ADMIN -> booking.setPatient(requirePatient(req.patientId()));
            default -> throw new ApiException(HttpStatus.FORBIDDEN, "Not allowed");
        }

        labBookingRepository.save(booking);
        return LabBookingView.from(booking);
    }

    @Transactional(readOnly = true)
    public PageResponse<LabBookingView> list(AuthUser me, LabStatus status, int page) {
        long patientId = me.role() == Role.PATIENT ? currentPatient(me).getId() : 0;
        long doctorId = me.role() == Role.DOCTOR ? currentDoctor(me).getId() : 0;
        return PageResponse.of(labBookingRepository.search(patientId, doctorId,
                        status == null ? EnumSet.allOf(LabStatus.class) : List.of(status),
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE,
                                Sort.by(Sort.Direction.DESC, "bookingDate").and(Sort.by(Sort.Direction.DESC, "id"))))
                .map(LabBookingView::from));
    }

    @Transactional(readOnly = true)
    public LabBookingView get(AuthUser me, Long id) {
        return LabBookingView.from(findAccessible(me, id));
    }

    @Transactional
    public LabBookingView updateStatus(Long id, LabStatusRequest req) {
        LabBooking booking = labBookingRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Lab booking not found"));
        LabStatus current = booking.getStatus();
        if (req.status().ordinal() != current.ordinal() + 1) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "Invalid status change: " + current + " -> " + req.status());
        }
        LocalDate today = LocalDate.now(clock);
        booking.setStatus(req.status());
        if (req.status() == LabStatus.SAMPLE_COLLECTED) {
            booking.setSampleCollectedOn(today);
        }
        if (req.status() == LabStatus.REPORT_READY) {
            booking.setReportReadyOn(today);
            booking.setReportUrl(reportPath(booking.getId()));
        }
        return LabBookingView.from(booking);
    }

    @Transactional(readOnly = true)
    public LabReport report(AuthUser me, Long id) {
        LabBooking booking = findAccessible(me, id);
        if (booking.getStatus() != LabStatus.REPORT_READY) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Report is not ready yet");
        }
        return LabReport.from(booking);
    }

    private LabBooking findAccessible(AuthUser me, Long id) {
        return labBookingRepository.findById(id)
                .filter(b -> switch (me.role()) {
                    case ADMIN -> true;
                    case PATIENT -> b.getPatient().getUser().getId().equals(me.id());
                    case DOCTOR -> b.getOrderedByDoctor() != null
                            && b.getOrderedByDoctor().getUser().getId().equals(me.id());
                    default -> false;
                })
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Lab booking not found"));
    }

    private Patient requirePatient(Long patientId) {
        if (patientId == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "patientId is required");
        }
        return patientRepository.findById(patientId)
                .filter(p -> p.getUser().isActive())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient not found"));
    }

    private Patient currentPatient(AuthUser me) {
        return patientRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));
    }

    private Doctor currentDoctor(AuthUser me) {
        return doctorRepository.findByUserId(me.id())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found"));
    }
}