package com.medicare.dashboard;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.http.HttpHeaders.AUTHORIZATION;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class AdminRulesTest {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private Clock clock;

    @Test
    void nonAdminsAreForbiddenFromAdminEndpoints() throws Exception {
        mvc.perform(get("/api/admin/users").header(AUTHORIZATION, login("priya@medicare.in", "patient123")))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/dashboard/admin").header(AUTHORIZATION, login("dr.rao@medicare.in", "doctor123")))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/admin/export/appointments.csv").header(AUTHORIZATION, login("pharma@medicare.in", "pharma123")))
                .andExpect(status().isForbidden());
    }

    @Test
    void adminDashboardReflectsNewBooking() throws Exception {
        String admin = login("admin@medicare.in", "admin123");
        long before = totalAppointments(admin);

        mvc.perform(post("/api/appointments")
                        .header(AUTHORIZATION, login("priya@medicare.in", "patient123"))
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {"doctorId":1,"date":"%s","slotTime":"16:30"}
                                """.formatted(LocalDate.now(clock).plusDays(1))))
                .andExpect(status().isCreated());

        assertThat(totalAppointments(admin)).isEqualTo(before + 1);
    }

    @Test
    void duplicateEmailIsRejected() throws Exception {
        mvc.perform(post("/api/admin/users")
                        .header(AUTHORIZATION, login("admin@medicare.in", "admin123"))
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {"name":"Dup","email":"PRIYA@medicare.in","password":"secret1","phone":"9810000099","role":"PATIENT"}
                                """))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Email is already registered"));
    }

    private long totalAppointments(String auth) throws Exception {
        String body = mvc.perform(get("/api/dashboard/admin").header(AUTHORIZATION, auth))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return objectMapper.readTree(body).get("totalAppointments").asLong();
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