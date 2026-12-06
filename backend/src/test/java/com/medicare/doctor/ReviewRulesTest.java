package com.medicare.doctor;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.repository.AppointmentRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import static org.hamcrest.Matchers.contains;
import static org.springframework.http.HttpHeaders.AUTHORIZATION;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class ReviewRulesTest {

    private static final long DR_RAO = 1;
    private static final long DR_MEHTA = 5;
    private static final long ANANYA_WITH_RAO_TODAY = 9;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private AppointmentRepository appointmentRepository;

    @Test
    void reviewWithoutCompletedVisitIsRejected() throws Exception {
        String priya = login("priya@medicare.in", "patient123");
        review(priya, DR_MEHTA, 5).andExpect(status().isBadRequest());
    }

    @Test
    void secondReviewForSameDoctorIsRejected() throws Exception {
        String priya = login("priya@medicare.in", "patient123");
        review(priya, DR_RAO, 5).andExpect(status().isConflict());
    }

    @Test
    void ratingOutOfRangeIsRejected() throws Exception {
        String priya = login("priya@medicare.in", "patient123");
        review(priya, DR_RAO, 6)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.rating").exists());
    }

    @Test
    void onlyPatientsCanReview() throws Exception {
        String admin = login("admin@medicare.in", "admin123");
        review(admin, DR_RAO, 5).andExpect(status().isForbidden());
    }

    @Test
    void reviewAfterCompletedVisitUpdatesRating() throws Exception {
        appointmentRepository.findById(ANANYA_WITH_RAO_TODAY).orElseThrow()
                .setStatus(AppointmentStatus.COMPLETED);
        appointmentRepository.flush();
        String ananya = login("ananya@medicare.in", "patient123");

        review(ananya, DR_RAO, 1)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.rating").value(1))
                .andExpect(jsonPath("$.patientName").value("Ananya Singh"));

        mvc.perform(get("/api/doctors/{id}", DR_RAO).header(AUTHORIZATION, ananya))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.rating").value(3.3))
                .andExpect(jsonPath("$.reviewCount").value(3));

        mvc.perform(get("/api/appointments?status=COMPLETED").header(AUTHORIZATION, ananya))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content[?(@.id == %d)].reviewed".formatted(ANANYA_WITH_RAO_TODAY),
                        contains(true)));
    }

    private ResultActions review(String auth, long doctorId, int rating) throws Exception {
        return mvc.perform(post("/api/doctors/{id}/reviews", doctorId)
                .header(AUTHORIZATION, auth)
                .contentType(APPLICATION_JSON)
                .content("""
                        {"rating":%d,"comment":"Test review"}
                        """.formatted(rating)));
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