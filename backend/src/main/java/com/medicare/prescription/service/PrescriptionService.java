package com.medicare.prescription.service;

import com.medicare.appointment.entity.Appointment;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.pharmacy.entity.Medicine;
import com.medicare.pharmacy.repository.MedicineRepository;
import com.medicare.prescription.dto.PrescriptionDetail;
import com.medicare.prescription.dto.PrescriptionRequest;
import com.medicare.prescription.dto.PrescriptionSummary;
import com.medicare.prescription.entity.Prescription;
import com.medicare.prescription.entity.PrescriptionItem;
import com.medicare.prescription.repository.PrescriptionRepository;
import com.medicare.user.entity.Role;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Clock;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class PrescriptionService {

    private static final int PAGE_SIZE = 10;

    private final PrescriptionRepository prescriptionRepository;
    private final AppointmentRepository appointmentRepository;
    private final MedicineRepository medicineRepository;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final Clock clock;

    @Transactional
    public PrescriptionDetail create(AuthUser me, Long appointmentId, PrescriptionRequest req) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .filter(a -> me.role() == Role.ADMIN || a.getDoctor().getUser().getId().equals(me.id()))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Appointment not found"));

        if (appointment.getStatus() != AppointmentStatus.COMPLETED) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "A prescription can be written only after the visit is marked completed");
        }
        if (prescriptionRepository.existsByAppointmentId(appointmentId)) {
            throw new ApiException(HttpStatus.CONFLICT, "A prescription already exists for this appointment");
        }

        Prescription rx = new Prescription();
        rx.setAppointment(appointment);
        rx.setDoctor(appointment.getDoctor());
        rx.setPatient(appointment.getPatient());
        applyRequest(rx, req);
        prescriptionRepository.save(rx);
        return PrescriptionDetail.from(rx, LocalDate.now(clock));
    }

    @Transactional
    public PrescriptionDetail update(AuthUser me, Long id, PrescriptionRequest req) {
        Prescription rx = prescriptionRepository.findById(id)
                .filter(r -> me.role() == Role.ADMIN || r.getDoctor().getUser().getId().equals(me.id()))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Prescription not found"));
        rx.getItems().clear();
        applyRequest(rx, req);
        prescriptionRepository.saveAndFlush(rx);
        return PrescriptionDetail.from(rx, LocalDate.now(clock));
    }

    @Transactional(readOnly = true)
    public PageResponse<PrescriptionSummary> list(AuthUser me, String q, int page) {
        long patientId = 0;
        long doctorId = 0;
        if (me.role() == Role.PATIENT) {
            patientId = patientRepository.findByUserId(me.id())
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found")).getId();
        } else if (me.role() == Role.DOCTOR) {
            doctorId = doctorRepository.findByUserId(me.id())
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found")).getId();
        }
        return PageResponse.of(prescriptionRepository.search(patientId, doctorId,
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT),
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE, Sort.by(Sort.Direction.DESC, "createdAt")))
                .map(PrescriptionSummary::from));
    }

    @Transactional(readOnly = true)
    public PrescriptionDetail get(AuthUser me, Long id) {
        Prescription rx = prescriptionRepository.findById(id)
                .filter(r -> canView(me, r))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Prescription not found"));
        return PrescriptionDetail.from(rx, LocalDate.now(clock));
    }

    @Transactional(readOnly = true)
    public PrescriptionDetail getByAppointment(AuthUser me, Long appointmentId) {
        Prescription rx = prescriptionRepository.findByAppointmentId(appointmentId)
                .filter(r -> canView(me, r))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Prescription not found"));
        return PrescriptionDetail.from(rx, LocalDate.now(clock));
    }

    private boolean canView(AuthUser me, Prescription r) {
        return switch (me.role()) {
            case ADMIN, PHARMACIST -> true;
            case PATIENT -> r.getPatient().getUser().getId().equals(me.id());
            case DOCTOR -> r.getDoctor().getUser().getId().equals(me.id());
        };
    }

    private void applyRequest(Prescription rx, PrescriptionRequest req) {
        Set<Long> ids = new HashSet<>();
        for (PrescriptionRequest.Item item : req.items()) {
            if (!ids.add(item.medicineId())) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Each medicine can appear only once");
            }
        }
        Map<Long, Medicine> medicines = medicineRepository.findAllById(ids).stream()
                .filter(Medicine::isActive)
                .collect(Collectors.toMap(Medicine::getId, Function.identity()));

        rx.setNotes(req.notes() == null ? null : req.notes().trim());
        for (PrescriptionRequest.Item item : req.items()) {
            Medicine medicine = medicines.get(item.medicineId());
            if (medicine == null) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Unknown or inactive medicine: " + item.medicineId());
            }
            PrescriptionItem pi = new PrescriptionItem();
            pi.setMedicine(medicine);
            pi.setDose(item.dose().trim());
            pi.setFrequency(item.frequency().trim());
            pi.setDuration(item.duration().trim());
            pi.setQuantity(item.quantity());
            rx.addItem(pi);
        }
    }
}