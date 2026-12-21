package com.example;

import com.example.Repository.UsersRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(properties = "app.review-students=true")
@AutoConfigureMockMvc
@Transactional
class StudentReviewTest {
    @Autowired MockMvc api;
    @Autowired UsersRepository users;

    @Test
    @WithMockUser(roles = "ADMIN")
    void studentWaitsForReview() throws Exception {
        String body = """
                {"email":"review@example.test","name":"Review Student","password":"demo-password-123"}
                """;
        api.perform(post("/api/auth/register").contentType("application/json").content(body))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.pendingReview").value(true));
        api.perform(post("/api/auth/login").contentType("application/json").content(body))
                .andExpect(status().is4xxClientError());
        int id = users.findByLoginEmail("review@example.test").orElseThrow().getUserId();
        api.perform(patch("/api/admin/students/{id}/review",id).contentType("application/json")
                .content("{\"decision\":\"APPROVE\"}"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data").value("ACTIVE"));
        api.perform(post("/api/auth/login").contentType("application/json").content(body))
                .andExpect(status().isOk());
    }
}
