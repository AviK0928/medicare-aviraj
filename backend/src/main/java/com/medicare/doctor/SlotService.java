package com.medicare.doctor;

import com.medicare.appointment.AppointmentRepository;
import com.medicare.appointment.AppointmentStatus;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.*;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class SlotService {

    private final AppointmentRepository appointmentRepository;
    private final Clock clock;

    public boolean isWorkingDay(Timings timings, LocalDate date) {
        String code = date.getDayOfWeek().name().substring(0, 3);
        return timings.days() != null && timings.days().contains(code);
    }

    public List<LocalTime> allSlots(Timings timings) {
        int start = LocalTime.parse(timings.start()).toSecondOfDay() / 60;
        int end = LocalTime.parse(timings.end()).toSecondOfDay() / 60;
        int step = timings.slotMinutes();
        List<LocalTime> slots = new ArrayList<>();
        for (int m = start; m + step <= end; m += step) {
            slots.add(LocalTime.ofSecondOfDay(m * 60L));
        }
        return slots;
    }

    public boolean isValidSlot(Timings timings, LocalDate date, LocalTime time) {
        return isWorkingDay(timings, date) && allSlots(timings).contains(time);
    }

    public boolean isPast(LocalDate date, LocalTime time) {
        return LocalDateTime.of(date, time).isBefore(LocalDateTime.now(clock));
    }

    public DaySlots slotsFor(Doctor doctor, LocalDate date) {
        Timings timings = doctor.getTimings();
        if (!isWorkingDay(timings, date)) {
            return new DaySlots(date, false, List.of());
        }
        Set<LocalTime> booked = new HashSet<>(
                appointmentRepository.findBookedSlots(doctor.getId(), date, AppointmentStatus.CANCELLED));
        List<SlotView> slots = allSlots(timings).stream()
                .map(t -> new SlotView(t, !booked.contains(t) && !isPast(date, t)))
                .toList();
        return new DaySlots(date, true, slots);
    }
}