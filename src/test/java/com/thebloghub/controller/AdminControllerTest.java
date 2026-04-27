package com.thebloghub.controller;

import org.junit.jupiter.api.*;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Unit Tests for AdminController
 *
 * Tests all security (isNotAdmin) guards and all GET page loads.
 * POST endpoints that reach the DB are tested only for their
 * unauthorized-access guard (which runs BEFORE any DB call).
 *
 * Place this file at:
 * src/test/java/com/thebloghub/controller/AdminControllerTest.java
 */
public class AdminControllerTest {

    private MockMvc mockMvc;

    // ── Helper: session with admin role ──────────────────────────────
    private MockHttpSession adminSession() {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("userEmail", "admin@bloghub.com");
        session.setAttribute("userRole",  "admin");
        return session;
    }

    // ── Helper: session with non-admin role ──────────────────────────
    private MockHttpSession viewerSession() {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("userEmail", "viewer@bloghub.com");
        session.setAttribute("userRole",  "viewer");
        return session;
    }

    // ── Helper: empty session (not logged in) ────────────────────────
    private MockHttpSession emptySession() {
        return new MockHttpSession();
    }

    @BeforeEach
    void setUp() {
        AdminController adminController = new AdminController();
        mockMvc = MockMvcBuilders
                .standaloneSetup(adminController)
                .build();
    }

    // ================================================================
    // SECURITY GUARD TESTS — isNotAdmin()
    // The most important tests: non-admin users must NEVER get in
    // ================================================================

    @Test
    void testDashboard_NoSession_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/dashboard").session(emptySession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?error=please_login"));
    }

    @Test
    void testDashboard_ViewerRole_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/dashboard").session(viewerSession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login?error=please_login"));
    }

    @Test
    void testManageUsers_NoSession_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/manage-users").session(emptySession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testManageUsers_ViewerRole_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/manage-users").session(viewerSession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testManageBlogs_NoSession_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/manage-blogs").session(emptySession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testManageBlogs_ViewerRole_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/manage-blogs").session(viewerSession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testManageResources_NoSession_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/manage-resources").session(emptySession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testEditContact_NoSession_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/edit-contact").session(emptySession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    @Test
    void testEditContact_ViewerRole_RedirectsToLogin() throws Exception {
        mockMvc.perform(get("/admin/edit-contact").session(viewerSession()))
               .andExpect(status().is3xxRedirection())
               .andExpect(redirectedUrl("/auth/login"));
    }

    // ================================================================
    // POST ENDPOINTS — Unauthorized access returns "error:unauthorized"
    // These test the guard BEFORE any DB call is made
    // ================================================================

    @Test
    void testAddUser_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/add-user").session(emptySession())
               .param("fullName", "Test User")
               .param("email",    "test@bloghub.com")
               .param("password", "pass123")
               .param("role",     "viewer"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testAddUser_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/add-user").session(viewerSession())
               .param("fullName", "Test User")
               .param("email",    "test@bloghub.com")
               .param("password", "pass123")
               .param("role",     "viewer"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testEditUser_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/edit-user").session(emptySession())
               .param("id",       "1")
               .param("fullName", "Updated Name")
               .param("email",    "updated@bloghub.com")
               .param("role",     "author"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testEditUser_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/edit-user").session(viewerSession())
               .param("id",       "1")
               .param("fullName", "Updated Name")
               .param("email",    "updated@bloghub.com")
               .param("role",     "author"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testDeleteUser_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/delete-user").session(emptySession())
               .param("id", "5"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testDeleteUser_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/delete-user").session(viewerSession())
               .param("id", "5"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testToggleUserStatus_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/toggle-user-status").session(emptySession())
               .param("id",       "3")
               .param("isActive", "0"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testToggleUserStatus_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/toggle-user-status").session(viewerSession())
               .param("id",       "3")
               .param("isActive", "0"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testSaveContact_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/save-contact").session(emptySession())
               .param("heroTitle", "Contact Us"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testSaveContact_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/save-contact").session(viewerSession())
               .param("heroTitle", "Contact Us"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testSaveResource_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/save-resource").session(emptySession())
               .param("title", "Test Resource"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testSaveResource_ViewerRole_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/save-resource").session(viewerSession())
               .param("title", "Test Resource"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }

    @Test
    void testUpdateResourceFull_NoSession_ReturnsUnauthorized() throws Exception {
        mockMvc.perform(post("/admin/update-resource-full").session(emptySession())
               .param("id",    "1")
               .param("title", "Updated Resource"))
               .andExpect(status().isOk())
               .andExpect(content().string("error:unauthorized"));
    }
}