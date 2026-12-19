/*
 * Copyright (c) 2026 Debajyoti Nath. Licensed under the MIT License; see LICENSE.
 */
package com.example.items;

import org.easymock.EasyMock;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.powermock.api.easymock.PowerMock;
import org.powermock.core.classloader.annotations.PrepareForTest;
import org.powermock.modules.junit4.PowerMockRunner;
import org.springframework.boot.SpringApplication;

import static org.assertj.core.api.Assertions.assertThatNoException;

@RunWith(PowerMockRunner.class)
@PrepareForTest(SpringApplication.class)
public class ItemsServicePowerMockTests {

    @Test
    public void mainDelegatesStartupToSpringApplication() {
        PowerMock.mockStatic(SpringApplication.class);
        EasyMock.expect(SpringApplication.run(ItemsServiceApplication.class, new String[0]))
                .andReturn(null);
        PowerMock.replay(SpringApplication.class);

        assertThatNoException().isThrownBy(() -> ItemsServiceApplication.main(new String[0]));

        PowerMock.verify(SpringApplication.class);
    }
}
