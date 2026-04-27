package com.thebloghub.dao;

import org.junit.jupiter.api.*;
import org.mockito.*;
import com.thebloghub.dao.BlogDAO;
import com.thebloghub.model.Blog;
import java.util.Arrays;
import java.util.List;

public class BlogDAOTest {

    @Mock
    private BlogDAO blogDAO;

    @BeforeEach
    void setUp() {
        MockitoAnnotations.openMocks(this);
    }

    @Test
    void testGetAllBlogs() {
        Blog b1 = new Blog(); b1.setTitle("Blog 1");
        Blog b2 = new Blog(); b2.setTitle("Blog 2");

        Mockito.when(blogDAO.getAllBlogs())
               .thenReturn(Arrays.asList(b1, b2));

        List<Blog> blogs = blogDAO.getAllBlogs();

        Assertions.assertEquals(2, blogs.size());
        Assertions.assertEquals("Blog 1", blogs.get(0).getTitle());
    }

    @Test
    void testGetBlogById_NotNull() {
        Blog blog = new Blog();
        blog.setId(1);
        Mockito.when(blogDAO.getBlogById(1)).thenReturn(blog);

        Blog result = blogDAO.getBlogById(1);
        Assertions.assertNotNull(result);
    }
}