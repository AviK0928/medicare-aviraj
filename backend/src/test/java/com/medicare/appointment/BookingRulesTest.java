package com.medicare.appointment;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;

import static org.springframework.http.HttpHeaders.AUTHORIZATION;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class BookingRulesTest {

    private static final long DR_RAO = 1;
    private static final long DR_IYER = 6;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private Clock clock;

    @Test
    void secondPatientCannotBookTheSameSlot() throws Exception {
        LocalDate tomorrow = LocalDate.now(clock).plusDays(1);

        book(login("priya@medicare.in", "patient123"), DR_RAO, tomorrow, "16:30")
                .andExpect(status().isCreated());

        book(login("rohan@medicare.in", "patient123"), DR_RAO, tomorrow, "16:30")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Slot already booked"));
    }

    @Test
    void pastSlotIsRejected() throws Exception {
        LocalDate yesterday = LocalDate.now(clock).minusDays(1);

        book(login("priya@medicare.in", "patient123"), DR_RAO, yesterday, "10:00")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Invalid date/slot"));
    }

    @Test
    void weeklyOffIsRejected() throws Exception {
        LocalDate nextMonday = LocalDate.now(clock).with(TemporalAdjusters.next(DayOfWeek.MONDAY));

        book(login("priya@medicare.in", "patient123"), DR_IYER, nextMonday, "12:00")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Invalid date/slot"));
    }

    @Test
    void patientCannotOpenDoctorQueue() throws Exception {
        mvc.perform(get("/api/doctor/queue").header(AUTHORIZATION, login("priya@medicare.in", "patient123")))
                .andExpect(status().isForbidden());
    }

    @Test
    void pharmacistCannotSearchDoctors() throws Exception {
        mvc.perform(get("/api/doctors").header(AUTHORIZATION, login("pharma@medicare.in", "pharma123")))
                .andExpect(status().isForbidden());
    }

    @Test
    void missingTokenReturnsUnauthorized() throws Exception {
        mvc.perform(get("/api/appointments"))
                .andExpect(status().isUnauthorized());
    }

    private ResultActions book(String auth, long doctorId, LocalDate date, String time) throws Exception {
        return mvc.perform(post("/api/appointments")
                .header(AUTHORIZATION, auth)
                .contentType(APPLICATION_JSON)
                .content("""
                        {"doctorId":%d,"date":"%s","slotTime":"%s"}
                        """.formatted(doctorId, date, time)));
    }

    private String login(String email, String password) throws Exception {
        String body = mvc.perform(post("/api/auth/login")
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {"email":"%s","password":"%s"}
                                """.formatted(email, password)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return "Bearer " + objectMapper.readTree(body).get("token").asText();
    }
}