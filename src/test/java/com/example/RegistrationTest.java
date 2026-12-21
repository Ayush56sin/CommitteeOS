package com.example;

import com.example.Repository.LoginRepository;
import com.example.Repository.UsersRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class RegistrationTest {
    @Autowired MockMvc api;
    @Autowired LoginRepository logins;
    @Autowired UsersRepository profiles;

    @Test
    void databaseReady() throws Exception {
        api.perform(get("/ready")).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UP"));
    }

    @Test
    void studentRegistrationAndLogin() throws Exception {
        String email = "student@example.test";
        String body = """
                {"email":"student@example.test","name":"Sample Student","password":"sample-password-123"}
                """;
        api.perform(post("/api/auth/register").contentType("application/json").content(body))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.role").value("STUDENT"));
        assertTrue(profiles.findByLoginEmail(email).isPresent());
        api.perform(post("/api/auth/login").contentType("application/json").content(body))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.token").isNotEmpty());
        api.perform(post("/api/auth/register").contentType("application/json").content(body))
                .andExpect(status().isConflict());
    }

    @Test
    void acceptsEightCharactersAndRejectsSeven() throws Exception {
        String body = """
                {"email":"boundary@example.test","name":"Test Student","password":"Eight!23"}
                """;
        api.perform(post("/api/auth/register").contentType("application/json").content(body.replace("Eight!23","Eight!2")))
                .andExpect(status().isBadRequest());
        api.perform(post("/api/auth/register").contentType("application/json").content(body))
                .andExpect(status().isOk());
        api.perform(post("/api/auth/login").contentType("application/json").content(body))
                .andExpect(status().isOk());
    }

    @Test
    void invalidProfileLeavesNoLogin() throws Exception {
        api.perform(post("/api/auth/register").contentType("application/json").content("""
                {"email":"incomplete@example.test","name":"  ","password":"sample-password-123"}
                """)).andExpect(status().isBadRequest());
        assertFalse(logins.existsByEmail("incomplete@example.test"));
    }
}
