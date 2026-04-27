package com.thebloghub.model;

import org.junit.jupiter.api.*;

public class UserModelTest {

    private User user;

    @BeforeEach
    void setUp() {
        user = new User();
        user.setFullName("Rima Sahhh");
        user.setEmail("rima@bloghub.com");
        user.setRole("author");
        user.setIsActive(1);
    }

    @Test
    void testUserFullNameNotNull() {
        Assertions.assertNotNull(user.getFullName());
    }

    @Test
    void testUserRole() {
        Assertions.assertEquals("author", user.getRole());
    }

    @Test
    void testUserIsActive() {
        Assertions.assertEquals(1, user.getIsActive());
    }

    @Test
    void testUserEmailNotEmpty() {
        Assertions.assertFalse(user.getEmail().isEmpty());
    }

    @Test
    void testContentCountDefaultZero() {
        Assertions.assertEquals(0, user.getContentCount());
    }
}