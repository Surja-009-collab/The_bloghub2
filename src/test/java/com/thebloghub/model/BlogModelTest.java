package com.thebloghub.model;

import org.junit.jupiter.api.*;

public class BlogModelTest {

    private Blog blog;

    @BeforeEach
    void setUp() {
        blog = new Blog();
        blog.setTitle("Effective Weeding Planning");
        blog.setAuthorEmail("rima@bloghub.com");
        blog.setAuthorName("Rima Sahhh");
        blog.setStatus("published");
        blog.setCategory("Lifestyle");
        blog.setContent("This is a detailed blog content about weeding planning strategies for a beautiful garden.");
        blog.setViews(7);
        blog.setLikes(2);
    }

    // ── Title Tests ──────────────────────────────────────────────

    @Test
    void testBlogTitleNotNull() {
        Assertions.assertNotNull(blog.getTitle());
    }

    @Test
    void testBlogTitleValue() {
        Assertions.assertEquals("Effective Weeding Planning", blog.getTitle());
    }

    // ── Author Tests ─────────────────────────────────────────────

    @Test
    void testBlogAuthorNameNotNull() {
        Assertions.assertNotNull(blog.getAuthorName());
    }

    @Test
    void testBlogAuthorNameValue() {
        Assertions.assertEquals("Rima Sahhh", blog.getAuthorName());
    }

    @Test
    void testBlogAuthorEmailNotNull() {
        Assertions.assertNotNull(blog.getAuthorEmail());
    }

    @Test
    void testBlogAuthorEmailValue() {
        Assertions.assertEquals("rima@bloghub.com", blog.getAuthorEmail());
    }

    // ── Status Tests ─────────────────────────────────────────────

    @Test
    void testBlogStatusNotNull() {
        Assertions.assertNotNull(blog.getStatus());
    }

    @Test
    void testBlogStatusIsPublished() {
        Assertions.assertEquals("published", blog.getStatus());
    }

    // ── Category Tests ───────────────────────────────────────────

    @Test
    void testBlogCategoryNotNull() {
        Assertions.assertNotNull(blog.getCategory());
    }

    @Test
    void testBlogCategoryValue() {
        Assertions.assertEquals("Lifestyle", blog.getCategory());
    }

    // ── Content & Excerpt Tests ──────────────────────────────────

    @Test
    void testBlogContentNotNull() {
        Assertions.assertNotNull(blog.getContent());
    }

    @Test
    void testBlogExcerptNotNull() {
        Assertions.assertNotNull(blog.getExcerpt());
    }

    @Test
    void testBlogExcerptMaxLength() {
        // getExcerpt() returns max 150 chars + "..."
        Assertions.assertTrue(blog.getExcerpt().length() <= 153);
    }

    // ── Views & Likes Tests ──────────────────────────────────────

    @Test
    void testBlogViewsNotNegative() {
        Assertions.assertTrue(blog.getViews() >= 0);
    }

    @Test
    void testBlogViewsValue() {
        Assertions.assertEquals(7, blog.getViews());
    }

    @Test
    void testBlogLikesNotNegative() {
        Assertions.assertTrue(blog.getLikes() >= 0);
    }

    @Test
    void testBlogLikesValue() {
        Assertions.assertEquals(2, blog.getLikes());
    }

    // ── Like Flag Tests ──────────────────────────────────────────

    @Test
    void testLikedByCurrentUserDefaultFalse() {
        Blog freshBlog = new Blog();
        Assertions.assertFalse(freshBlog.isLikedByCurrentUser());
    }

    @Test
    void testSetLikedByCurrentUser() {
        blog.setLikedByCurrentUser(true);
        Assertions.assertTrue(blog.isLikedByCurrentUser());
    }

    // ── Default/Null Field Tests ─────────────────────────────────

    @Test
    void testBlogIdDefaultZero() {
        Blog freshBlog = new Blog();
        Assertions.assertEquals(0, freshBlog.getId());
    }

    @Test
    void testBlogThumbnailNullByDefault() {
        Blog freshBlog = new Blog();
        Assertions.assertNull(freshBlog.getThumbnail());
    }

    @Test
    void testBlogVideoUrlNullByDefault() {
        Blog freshBlog = new Blog();
        Assertions.assertNull(freshBlog.getVideoUrl());
    }

    @Test
    void testBlogGalleryImagesNullByDefault() {
        Blog freshBlog = new Blog();
        Assertions.assertNull(freshBlog.getGalleryImages());
    }
}