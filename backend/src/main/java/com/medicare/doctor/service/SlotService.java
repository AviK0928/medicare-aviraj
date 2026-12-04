package com.medicare.doctor.service;

import com.medicare.appointment.dto.BookedSlot;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import com.medicare.doctor.dto.DaySlots;
import com.medicare.doctor.dto.SlotView;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.entity.Timings;
import lombok.RequiredArgsConstructor;

import org.springframework.stereotype.Service;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SlotService {

    private static final int LOOKAHEAD_DAYS = 7;

    private final AppointmentRepository appointmentRepository;
    private final Clock clock;

    public static String dayCode(LocalDate date) {
        return date.getDayOfWeek().name().substring(0, 3);
    }

    public LocalDate today() {
        return LocalDate.now(clock);
    }

    public boolean isWorkingDay(Timings timings, LocalDate date) {
        return timings.days() != null && timings.days().contains(dayCode(date));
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

    public Map<Long, LocalDateTime> nextSlots(Collection<Doctor> doctors) {
        if (doctors.isEmpty()) {
            return Map.of();
        }
        LocalDate today = today();
        List<Long> ids = doctors.stream().map(Doctor::getId).toList();
        Set<BookedSlot> booked = appointmentRepository.findActiveBetween(
                        ids, today, today.plusDays(LOOKAHEAD_DAYS - 1), AppointmentStatus.CANCELLED)
                .stream()
                .map(a -> new BookedSlot(a.getDoctor().getId(), a.getAppointmentDate(), a.getSlotTime()))
                .collect(Collectors.toSet());

        Map<Long, LocalDateTime> result = new HashMap<>();
        for (Doctor d : doctors) {
            LocalDateTime next = nextSlot(d, today, booked);
            if (next != null) {
                result.put(d.getId(), next);
            }
        }
        return result;
    }

    private LocalDateTime nextSlot(Doctor doctor, LocalDate today, Set<BookedSlot> booked) {
        for (int i = 0; i < LOOKAHEAD_DAYS; i++) {
            LocalDate date = today.plusDays(i);
            if (!isWorkingDay(doctor.getTimings(), date)) {
                continue;
            }
            for (LocalTime t : allSlots(doctor.getTimings())) {
                if (!isPast(date, t) && !booked.contains(new BookedSlot(doctor.getId(), date, t))) {
                    return LocalDateTime.of(date, t);
                }
            }
        }
        return null;
    }
}