package com.medicare.pharmacy;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.http.HttpHeaders.AUTHORIZATION;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class PharmacyRulesTest {

    private static final long PARACETAMOL = 1;
    private static final long AZITHROMYCIN = 3;
    private static final long EXPIRED_SYRUP = 16;
    private static final long RAO_COMPLETED_APPOINTMENT = 2;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JdbcTemplate jdbc;

    @Test
    @Transactional
    void orderDecrementsStock() throws Exception {
        int before = stock(PARACETAMOL);

        order(login("priya@medicare.in", "patient123"), """
                {"items":[{"medicineId":%d,"qty":2}]}
                """.formatted(PARACETAMOL))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.totalAmount").value(60.00));

        assertThat(stock(PARACETAMOL)).isEqualTo(before - 2);
    }

    @Test
    void orderAboveStockFailsAndRollsBackEveryItem() throws Exception {
        int paracetamolBefore = stock(PARACETAMOL);
        int azithroBefore = stock(AZITHROMYCIN);

        order(login("priya@medicare.in", "patient123"), """
                {"items":[{"medicineId":%d,"qty":1},{"medicineId":%d,"qty":%d}]}
                """.formatted(PARACETAMOL, AZITHROMYCIN, azithroBefore + 1))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(containsString("left in stock")));

        assertThat(stock(PARACETAMOL)).isEqualTo(paracetamolBefore);
        assertThat(stock(AZITHROMYCIN)).isEqualTo(azithroBefore);
    }

    @Test
    void expiredMedicineCannotBeOrdered() throws Exception {
        order(login("priya@medicare.in", "patient123"), """
                {"items":[{"medicineId":%d,"qty":1}]}
                """.formatted(EXPIRED_SYRUP))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(containsString("expired")));
    }

    @Test
    void doctorCannotWritePrescriptionForAnotherDoctorsVisit() throws Exception {
        mvc.perform(post("/api/appointments/{id}/prescription", RAO_COMPLETED_APPOINTMENT)
                        .header(AUTHORIZATION, login("dr.meera@medicare.in", "doctor123"))
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {"items":[{"medicineId":1,"dose":"1 tablet","frequency":"Once daily","duration":"5 days","quantity":1}]}
                                """))
                .andExpect(status().isNotFound());
    }

    @Test
    void patientCannotManageMedicines() throws Exception {
        mvc.perform(post("/api/medicines")
                        .header(AUTHORIZATION, login("priya@medicare.in", "patient123"))
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {"name":"X","category":"Y","price":1,"stock":1,"expiryDate":"2030-01-01"}
                                """))
                .andExpect(status().isForbidden());
    }

    private int stock(long medicineId) {
        return jdbc.queryForObject("SELECT stock FROM medicines WHERE id = ?", Integer.class, medicineId);
    }

    private ResultActions order(String auth, String body) throws Exception {
        return mvc.perform(post("/api/orders")
                .header(AUTHORIZATION, auth)
                .contentType(APPLICATION_JSON)
                .content(body));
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