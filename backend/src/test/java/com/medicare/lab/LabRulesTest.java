package com.medicare.lab;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDate;

import static org.springframework.http.HttpHeaders.AUTHORIZATION;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class LabRulesTest {

    private static final long PRIYA_LIPID_BOOKED_TOMORROW = 2;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private Clock clock;

    @Test
    @Transactional
    void earlySampleKeepsBookingDateAndRecordsActualDates() throws Exception {
        String admin = login("admin@medicare.in", "admin123");
        String today = LocalDate.now(clock).toString();
        String tomorrow = LocalDate.now(clock).plusDays(1).toString();

        advance(admin, "SAMPLE_COLLECTED")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bookingDate").value(tomorrow))
                .andExpect(jsonPath("$.sampleCollectedOn").value(today));
        advance(admin, "REPORT_READY").andExpect(status().isOk());

        mvc.perform(get("/api/lab-bookings/{id}/report", PRIYA_LIPID_BOOKED_TOMORROW)
                        .header(AUTHORIZATION, admin))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.sampleDate").value(today))
                .andExpect(jsonPath("$.reportDate").value(today));
    }

    @Test
    void statusCannotSkipAStep() throws Exception {
        advance(login("admin@medicare.in", "admin123"), "REPORT_READY")
                .andExpect(status().isBadRequest());
    }

    private ResultActions advance(String auth, String status) throws Exception {
        return mvc.perform(patch("/api/lab-bookings/{id}/status", PRIYA_LIPID_BOOKED_TOMORROW)
                .header(AUTHORIZATION, auth)
                .contentType(APPLICATION_JSON)
                .content("""
                        {"status":"%s"}
                        """.formatted(status)));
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