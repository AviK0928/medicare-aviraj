package com.medicare.doctor;

import com.medicare.common.ApiException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class DoctorService {

    private final DoctorRepository doctorRepository;
    private final SlotService slotService;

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
}