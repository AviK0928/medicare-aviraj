package com.medicare.doctor.dto;

import jakarta.validation.constraints.*;

import java.util.List;

public record TimingsRequest(
        @NotEmpty List<@Pattern(regexp = "MON|TUE|WED|THU|FRI|SAT|SUN", message = "must be a day code like MON") String> days,
        @NotBlank @Pattern(regexp = "^([01]\\d|2[0-3]):[0-5]\\d$", message = "must be HH:mm") String start,
        @NotBlank @Pattern(regexp = "^([01]\\d|2[0-3]):[0-5]\\d$", message = "must be HH:mm") String end,
        @NotNull @Min(5) @Max(120) Integer slotMinutes
) {
}