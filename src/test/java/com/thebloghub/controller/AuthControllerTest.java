package com.thebloghub.controller;

import org.junit.jupiter.api.*;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Unit tests for AuthController
 *
 * Tests all GET pages and all session-guard / validation logic
 * without touching the database or sending real emails.
 *
 * Place this file at:
 * src/test/java/com/thebloghub/controller/AuthControllerTest.java
 */
public class AuthControllerTest {

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        AuthController authController = new AuthController();
        mockMvc = MockMvcBuilders
                .standaloneSetup(authController)
                .build();
    }

    // ================================================================
    // GET PAGE TESTS
    // ================================================================

    @Test
    void testLandingPageLoads() throws Exception {
        mockMvc.perform(get("/auth/landing"))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/landing"));
    }

    @Test
    void testLoginPageLoads() throws Exception {
        mockMvc.perform(get("/auth/login"))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/login"));
    }

    @Test
    void testRegisterPageLoads() throws Exception {
        mockMvc.perform(get("/auth/register"))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/register"));
    }

    @Test
    void testForgotPasswordPageLoads() throws Exception {
        mockMvc.perform(get("/auth/forgot-password"))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/forgot-password"));
    }

    // ================================================================
    // GET /auth/verify-otp — session guard tests
    // ================================================================

    @Test
    void testVerifyOtpPage_WithoutSession_RedirectsToForgotPassword() throws Exception {
        // No session → should redirect
        mockMvc.perform(get("/auth/verify-otp"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=session_expired"));
    }

    @Test
    void testVerifyOtpPage_WithSession_LoadsPage() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("otpEmail", "rima@bloghub.com");

        mockMvc.perform(get("/auth/verify-otp").session(session))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/verify-otp"));
    }

    // ================================================================
    // GET /auth/reset-password — session guard tests
    // ================================================================

    @Test
    void testResetPasswordPage_WithoutOtpVerified_Redirects() throws Exception {
        // Session exists but otpVerified is false
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("otpVerified", false);

        mockMvc.perform(get("/auth/reset-password").session(session))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=otp_required"));
    }

    @Test
    void testResetPasswordPage_NoSession_Redirects() throws Exception {
        // No session at all
        mockMvc.perform(get("/auth/reset-password"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=otp_required"));
    }

    @Test
    void testResetPasswordPage_WithOtpVerifiedTrue_LoadsPage() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("otpVerified", true);

        mockMvc.perform(get("/auth/reset-password").session(session))
               .andExpect(status().isOk())
               .andExpect(view().name("auth/reset-password"));
    }

    // ================================================================
    // GET /auth/logout
    // ================================================================

    @Test
    void testLogout_InvalidatesSessionAndRedirects() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("user", "someUser");

        mockMvc.perform(get("/auth/logout").session(session))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?status=logged_out"));

        // Session must be invalidated after logout
        Assertions.assertTrue(session.isInvalid());
    }

    // ================================================================
    // POST /auth/login — empty field validation
    // ================================================================

    @Test
    void testLogin_EmptyEmail_RedirectsWithError() throws Exception {
        mockMvc.perform(post("/auth/login")
               .param("email", "")
               .param("password", "password123"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?error=empty_fields"));
    }

    @Test
    void testLogin_EmptyPassword_RedirectsWithError() throws Exception {
        mockMvc.perform(post("/auth/login")
               .param("email", "rima@bloghub.com")
               .param("password", ""))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?error=empty_fields"));
    }

    @Test
    void testLogin_BothFieldsEmpty_RedirectsWithError() throws Exception {
        mockMvc.perform(post("/auth/login")
               .param("email", "")
               .param("password", ""))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?error=empty_fields"));
    }

    // ================================================================
    // POST /auth/register
    // ================================================================

    @Test
    void testRegister_AlwaysRedirectsToLogin() throws Exception {
        mockMvc.perform(post("/auth/register"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?status=registered"));
    }

    // ================================================================
    // POST /auth/forgot-password — empty email validation
    // ================================================================

    @Test
    void testForgotPassword_EmptyEmail_RedirectsWithError() throws Exception {
        mockMvc.perform(post("/auth/forgot-password")
               .param("email", ""))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=email_required"));
    }

    @Test
    void testForgotPassword_BlankEmail_RedirectsWithError() throws Exception {
        mockMvc.perform(post("/auth/forgot-password")
               .param("email", "   "))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=email_required"));
    }

    // ================================================================
    // POST /auth/verify-otp — session guard
    // ================================================================

    @Test
    void testVerifyOtp_NoSessionEmail_RedirectsToForgotPassword() throws Exception {
        // No otpEmail in session → session expired
        mockMvc.perform(post("/auth/verify-otp")
               .param("otp", "123456"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=session_expired"));
    }

    // ================================================================
    // POST /auth/reset-password — validation tests (no DB needed)
    // ================================================================

    @Test
    void testResetPassword_NoOtpVerifiedInSession_Redirects() throws Exception {
        // Guard: no otpVerified in session
        mockMvc.perform(post("/auth/reset-password")
               .param("newPassword", "newpass123")
               .param("confirmPassword", "newpass123"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=otp_required"));
    }

    @Test
    void testResetPassword_PasswordMismatch_RedirectsWithError() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("otpVerified", true);
        session.setAttribute("otpEmail", "rima@bloghub.com");

        mockMvc.perform(post("/auth/reset-password").session(session)
               .param("newPassword", "password123")
               .param("confirmPassword", "differentPass"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/reset-password?error=password_mismatch"));
    }

    @Test
    void testResetPassword_PasswordTooShort_RedirectsWithError() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("otpVerified", true);
        session.setAttribute("otpEmail", "rima@bloghub.com");

        mockMvc.perform(post("/auth/reset-password").session(session)
               .param("newPassword", "abc")
               .param("confirmPassword", "abc"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/reset-password?error=password_too_short"));
    }

    // ================================================================
    // POST /auth/resend-otp — session guard
    // ================================================================

    @Test
    void testResendOtp_NoSessionEmail_RedirectsToForgotPassword() throws Exception {
        // No otpEmail in session → redirect
        mockMvc.perform(post("/auth/resend-otp"))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/forgot-password?error=session_expired"));
    }
}