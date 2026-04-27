package com.thebloghub.controller;

import org.junit.jupiter.api.*;
import org.mockito.*;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

public class BlogControllerTest {

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        // No mocks needed — BlogController has no DAO injected
        BlogController blogController = new BlogController();
        mockMvc = MockMvcBuilders
                    .standaloneSetup(blogController)
                    .build();
    }

    // ── /blogs/category Tests ────────────────────────────────────

    @Test
    void testBlogsByCategoryReturnsOk() throws Exception {
        mockMvc.perform(get("/blogs/category").param("type", "Lifestyle"))
               .andExpect(status().isOk());
    }

    @Test
    void testBlogsByCategoryReturnsCorrectView() throws Exception {
        mockMvc.perform(get("/blogs/category").param("type", "Technology"))
               .andExpect(view().name("visitor/categories"));
    }

    @Test
    void testBlogsByCategoryPassesCategoryToModel() throws Exception {
        mockMvc.perform(get("/blogs/category").param("type", "Travel"))
               .andExpect(model().attribute("selectedCategory", "Travel"));
    }

    // ── /blog/view/{id} Tests (Visitor) ──────────────────────────

    @Test
    void testViewBlogDetailsReturnsOk() throws Exception {
        mockMvc.perform(get("/blog/view/1"))
               .andExpect(status().isOk());
    }

    @Test
    void testViewBlogDetailsVisitorView() throws Exception {
        // No session → visitor layout
        mockMvc.perform(get("/blog/view/1"))
               .andExpect(view().name("visitor/blog_details"));
    }

    @Test
    void testViewBlogDetailsPassesBlogIdToModel() throws Exception {
        mockMvc.perform(get("/blog/view/1"))
               .andExpect(model().attribute("blogId", 1));
    }

    // ── /blog/view/{id} Tests (Author session) ───────────────────

    @Test
    void testViewBlogDetailsAuthorView() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("userRole", "author");

        mockMvc.perform(get("/blog/view/5").session(session))
               .andExpect(status().isOk())
               .andExpect(view().name("author/blog_details"));
    }

    @Test
    void testViewBlogDetailsAuthorSessionPassesBlogId() throws Exception {
        MockHttpSession session = new MockHttpSession();
        session.setAttribute("userRole", "author");

        mockMvc.perform(get("/blog/view/5").session(session))
               .andExpect(model().attribute("blogId", 5));
    }

    // ── /blogs/search Tests ──────────────────────────────────────

    @Test
    void testSearchBlogsReturnsOk() throws Exception {
        mockMvc.perform(get("/blogs/search").param("query", "weeding"))
               .andExpect(status().isOk());
    }

    @Test
    void testSearchBlogsReturnsCorrectView() throws Exception {
        mockMvc.perform(get("/blogs/search").param("query", "garden"))
               .andExpect(view().name("visitor/blogs"));
    }

    @Test
    void testSearchBlogsPassesQueryToModel() throws Exception {
        mockMvc.perform(get("/blogs/search").param("query", "lifestyle"))
               .andExpect(model().attribute("searchQuery", "lifestyle"));
    }
}