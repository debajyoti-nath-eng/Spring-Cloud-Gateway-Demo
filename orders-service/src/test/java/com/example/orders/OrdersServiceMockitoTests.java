/*
 * Copyright (c) 2026 Debajyoti Nath. Licensed under the MIT License; see LICENSE.
 */
package com.example.orders;

import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;
import org.springframework.boot.SpringApplication;

import static org.mockito.Mockito.mockStatic;

class OrdersServiceMockitoTests {

    @Test
    void mainDelegatesStartupToSpringApplication() {
        try (MockedStatic<SpringApplication> springApplication = mockStatic(SpringApplication.class)) {
            OrdersServiceApplication.main(new String[0]);

            springApplication.verify(() -> SpringApplication.run(OrdersServiceApplication.class, new String[0]));
        }
    }
}
