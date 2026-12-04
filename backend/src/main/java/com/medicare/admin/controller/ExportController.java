package com.medicare.admin.controller;

import com.medicare.common.ApiException;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

@RestController
@RequestMapping("/api/admin/export")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class ExportController {

    private static final DateTimeFormatter HH_MM = DateTimeFormatter.ofPattern("HH:mm");

    private final JdbcTemplate jdbc;

    @GetMapping("/appointments.csv")
    public ResponseEntity<String> appointments(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to) {
        LocalDate start = from == null ? LocalDate.of(2000, 1, 1) : from;
        LocalDate end = to == null ? LocalDate.of(2100, 12, 31) : to;
        if (start.isAfter(end)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "from must not be after to");
        }

        StringBuilder csv = new StringBuilder(
                "id,date,time,status,patient,patient_email,doctor,specialization,fee,reason\n");
        jdbc.query("""
                SELECT a.id, a.appointment_date, a.slot_time, a.status::text AS status,
                       pu.name AS patient, pu.email AS patient_email,
                       du.name AS doctor, d.specialization, d.consultation_fee, a.reason
                FROM appointments a
                JOIN patients p ON p.id = a.patient_id JOIN users pu ON pu.id = p.user_id
                JOIN doctors d ON d.id = a.doctor_id JOIN users du ON du.id = d.user_id
                WHERE a.appointment_date BETWEEN ? AND ?
                ORDER BY a.appointment_date, a.slot_time
                """, (RowCallbackHandler) rs -> csv
                .append(rs.getLong("id")).append(',')
                .append(rs.getObject("appointment_date", LocalDate.class)).append(',')
                .append(rs.getObject("slot_time", LocalTime.class).format(HH_MM)).append(',')
                .append(rs.getString("status")).append(',')
                .append(cell(rs.getString("patient"))).append(',')
                .append(cell(rs.getString("patient_email"))).append(',')
                .append(cell(rs.getString("doctor"))).append(',')
                .append(cell(rs.getString("specialization"))).append(',')
                .append(rs.getBigDecimal("consultation_fee")).append(',')
                .append(cell(rs.getString("reason"))).append('\n'), start, end);

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"appointments.csv\"")
                .contentType(new MediaType("text", "csv", java.nio.charset.StandardCharsets.UTF_8))
                .body(csv.toString());
    }

    private static String cell(String value) {
        if (value == null) {
            return "";
        }
        String s = value;
        if (!s.isEmpty() && "=+-@".indexOf(s.charAt(0)) >= 0) {
            s = "'" + s;
        }
        if (s.contains(",") || s.contains("\"") || s.contains("\n")) {
            s = "\"" + s.replace("\"", "\"\"") + "\"";
        }
        return s;
    }
}